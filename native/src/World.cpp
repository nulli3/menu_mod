#include "World.hpp"

#include "Common.hpp"

#include <RED4ext/RED4ext.hpp>

#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstdint>

namespace MenuMod
{
namespace
{
// Everything below was read from the disassembly of build 3.0.88.65183 (patch 2.51).
//
// Weather. The engine's weather system cycles through the weather states of the environment definition
// (worldEnvironmentDefinition.weatherStates): a state lasts a random time between its minDuration and maxDuration,
// in hours of game time, and the next one is picked by the transition probabilities. The system is reached the way
// the game's GetWeatherSystem script native reaches it: the pointer at +0x78 of the game instance, then the pointer
// at +0x280 of that object. Its fields used here:
//  - +0x60: the environment system (worldRuntimeSystemEnvironment), which holds the environment definition at +0x120;
//  - +0x84: a byte, non-zero while an override state (+0x88) is shown in place of the cycle's state;
//  - +0x90: the index of the cycle's state in weatherStates.
//
// The shipping scripts only declare the rain queries of WeatherSystem: there is no script native that sets a
// weather. Quests set it through the node questPlayEnv_SetWeather, whose handler (the function's only caller) calls
// kSetWeatherHash: bool SetWeather(system, CName state, CName source, float blendTime, uint32_t priority). It finds
// the state by name and starts a transition to it, and returns false without doing anything for the state which
// is set already. blendTime is in seconds, and a negative one takes the duration from the transition table.
// The priority is the one of the state's environment layer: the cycle itself uses 0.
//
// The cycle is run by kWeatherTickHash, void Tick(system, float timeOfDayInHours), which the time system calls on
// every frame. When the byte at +0x8C of the weather system is 0, the tick leaves the cycle alone and only passes
// the time on to the environment system (kKeepTimeHash). Quests clear that byte when they set a weather and set it
// again to resume the cycle, and the byte is stored in saves. Freezing does not touch it: the tick is hooked, and
// while the weather is frozen the detour does what the tick does for a cleared byte. Nothing is left in a save
// that way, and what a quest has set is not overwritten.
//
// Clock. gameTimeSystem's update (kTimeUpdateHash), void Update(system, float delta, context), runs on every frame.
// Unless a quest has paused the clock, it advances the time of day by the delta multiplied by the time scale, a
// float at +0x6EB90 of the time system (game seconds per real second, also used by RealTimeSecondsToGameTime),
// and then runs the weather tick. The engine's own pause (the script native SetPausedState) is not used here:
// it is kept per source name and its script declaration has no parameters in this build, so a pause left in
// a save could not be released without this library. Freezing hooks the update instead: while the clock is frozen,
// the detour zeroes the time scale for the duration of the update and puts it back. Nothing else sees the zero,
// nothing is left in a save, IsPausedState() stays false, and the time can still be set (SetGameTimeByHMS).
//
// Environment. The look of the sky, the fog, the wind and the rest is described by area settings objects
// (WindAreaSettings, VolumetricFogAreaSettings and so on), which hold a curve over the time of day per property.
// On every frame the environment system fills a context for the frame: kFillEnvironmentHash,
// void Fill(environment, context). It resets the blended area parameters, a plain struct at +0x420 of the context,
// to the defaults, applies the settings of the environment definition, and then blends in the environment layers
// by priority (the weather state, area and quest overrides). When it returns, the blended parameters are final
// for the frame: the weather system takes the wind from them right after the call, and the renderer gets them
// with the context. The overrides here change them at that point, in a detour, so no object is created and nothing
// is registered with the engine. Because the parameters are built anew on every call, a factor is applied once.
// The offsets below are relative to the blended parameters and were read from the apply functions (virtual 0xD8)
// of WindAreaSettings, VolumetricFogAreaSettings, DistantFogAreaSettings and ColorGradingAreaSettings.
constexpr uintptr_t kSceneOffset = 0x78;
constexpr uintptr_t kWeatherOffset = 0x280;
constexpr uintptr_t kWeatherEnvironmentOffset = 0x60;
constexpr uintptr_t kWeatherIsOverriddenOffset = 0x84;
constexpr uintptr_t kWeatherOverrideOffset = 0x88;
constexpr uintptr_t kWeatherStateOffset = 0x90;
constexpr uintptr_t kEnvironmentDefinitionOffset = 0x120;

// worldEnvironmentDefinition.weatherStates, a DynArray of handles: the entries, then the capacity and the size
constexpr uintptr_t kDefinitionStatesOffset = 0x188;
constexpr uintptr_t kDefinitionStateCountOffset = 0x194;
constexpr uintptr_t kHandleSize = 0x10;

// worldWeatherState: the engine takes a state without environment parameters for one without a name
constexpr uintptr_t kStateParametersOffset = 0xA0;
constexpr uintptr_t kStateNameOffset = 0xC0;

constexpr uintptr_t kTimeScaleOffset = 0x6EB90;

// A time scale outside this range means the field was not read correctly
constexpr float kMaxTimeScale = 100000.0f;

// The blended area parameters in the context the environment system fills
constexpr uintptr_t kBlendedParametersOffset = 0x420;

// Fields of the blended area parameters. Colours are HDRColor: red, green, blue and alpha as floats.
constexpr uintptr_t kColorContrastOffset = 0x240;       // ColorGradingAreaSettings.contrast, 1 by default
constexpr uintptr_t kColorSaturationOffset = 0x248;     // ColorGradingAreaSettings.saturation, 1 by default
constexpr uintptr_t kColorBrightnessOffset = 0x250;     // ColorGradingAreaSettings.brightness, 1 by default
constexpr uintptr_t kFogDensityOffset = 0x434;          // VolumetricFogAreaSettings.density
constexpr uintptr_t kFogAlbedoOffset = 0x450;           // VolumetricFogAreaSettings.albedo
constexpr uintptr_t kFogDistantAlbedoOffset = 0x460;    // VolumetricFogAreaSettings.distantAlbedo
constexpr uintptr_t kDistantFogDensityOffset = 0x4B0;   // DistantFogAreaSettings.density
constexpr uintptr_t kDistantFogSecondDensityOffset = 0x4BC; // DistantFogAreaSettings.densitySecond
constexpr uintptr_t kDistantFogRangeOffset = 0x4C8;     // DistantFogAreaSettings.range
constexpr uintptr_t kDistantFogNearAlbedoOffset = 0x4D0; // DistantFogAreaSettings.albedoNear
constexpr uintptr_t kDistantFogFarAlbedoOffset = 0x4E0; // DistantFogAreaSettings.albedoFar
constexpr uintptr_t kDistantFogNearDistanceOffset = 0x4F0; // DistantFogAreaSettings.nearDistance
constexpr uintptr_t kDistantFogFarDistanceOffset = 0x4F4; // DistantFogAreaSettings.farDistance
constexpr uintptr_t kWindStrengthOffset = 0x710;        // WindAreaSettings.strength
constexpr uintptr_t kWindDirectionOffset = 0x720;       // WindAreaSettings.direction, a Vector4

// The greatest values the overrides accept: sanity bounds, well above what the menu offers. The game's own weather
// has a wind strength up to 0.6 and fog colours up to about 1.
constexpr float kMaxWindStrength = 100.0f;
constexpr float kMaxFogDensityFactor = 100.0f;
constexpr float kMaxFogColor = 4.0f;
constexpr float kMaxColorFactor = 4.0f;

// The distances of the distant fog are 90 to 20000 in the game's own weather. They are kept above zero and apart
// from each other: what the renderer does with a zero distance or with equal near and far distances is not known.
constexpr float kMinFogDistance = 1.0f;
constexpr float kMaxFogDistance = 100000.0f;

constexpr uint32_t kWeatherVtableHash = 112137041u;
constexpr uint32_t kEnvironmentVtableHash = 705695411u;
constexpr uint32_t kTimeSystemVtableHash = 1763051579u;
constexpr uint32_t kSetWeatherHash = 2334794340u;
constexpr uint32_t kWeatherTickHash = 3840414342u;
constexpr uint32_t kKeepTimeHash = 989664331u;
constexpr uint32_t kTimeUpdateHash = 4103279179u;
constexpr uint32_t kFillEnvironmentHash = 4266402138u;

// More states than this means the array was not read correctly
constexpr uint32_t kMaxStates = 256;

// The longest transition MenuModSetWeather accepts, in seconds
constexpr float kMaxBlendTime = 600.0f;

// What the script functions return in place of a result when they fail
enum Failure : int32_t
{
    kNoGame = -1,         // there is no game instance yet
    kNoScene = -2,        // the game instance has no object at kSceneOffset
    kNoSystem = -3,       // the weather system or the time system is not there: no save is loaded
    kWrongObject = -4,    // the object found does not have the expected virtual table
    kUnknownState = -5,   // the environment definition has no weather state with that name
    kNoDefinition = -6,   // the environment system has no environment definition
    kUnreadable = -7,     // one of the pointers leads to memory that cannot be read
    kNoFunction = -8,     // RED4ext does not know a function or a virtual table this needs in this game build
    kRefused = -9,        // the engine did not start the transition
};

// CName arguments are passed as their hash: that is what the engine's functions get in the register
using SetWeatherFn = bool (*)(void* aWeather, uint64_t aState, uint64_t aSource, float aBlendTime,
                              uint32_t aPriority);
using WeatherTickFn = void (*)(void* aWeather, float aTimeOfDay);
using KeepTimeFn = void (*)(void* aEnvironment, float aTimeOfDay);
using TimeUpdateFn = void (*)(void* aTimeSystem, float aDelta, void* aContext);
using FillEnvironmentFn = void (*)(void* aEnvironment, void* aContext);

uintptr_t g_weatherVtable = 0;
uintptr_t g_environmentVtable = 0;
uintptr_t g_timeSystemVtable = 0;
SetWeatherFn g_setWeather = nullptr;
KeepTimeFn g_keepTime = nullptr;
WeatherTickFn g_weatherTickOriginal = nullptr;
TimeUpdateFn g_timeUpdateOriginal = nullptr;
FillEnvironmentFn g_fillEnvironmentOriginal = nullptr;
bool g_isWeatherTickHooked = false;
bool g_isTimeUpdateHooked = false;
bool g_isFillEnvironmentHooked = false;

// Set from the script thread, read by the weather tick and the time system's update
std::atomic<bool> g_isWeatherFrozen{false};
std::atomic<bool> g_isClockFrozen{false};

// The environment overrides: set from the script thread, read by the environment fill. Each value is read on its
// own, so a frame may see a mix of two settings, which does no harm.
struct WindOverride
{
    std::atomic<bool> isOn{false};
    std::atomic<float> strength{0.0f};

    // The direction as a horizontal unit vector
    std::atomic<float> x{0.0f};
    std::atomic<float> y{1.0f};
};

struct FogOverride
{
    std::atomic<bool> isOn{false};

    // What the fog densities are multiplied by
    std::atomic<float> density{1.0f};

    // The fog colours are replaced only while this is set
    std::atomic<bool> isTinted{false};
    std::atomic<float> red{1.0f};
    std::atomic<float> green{1.0f};
    std::atomic<float> blue{1.0f};

    // The distances of the distant fog: a negative one keeps the weather's value
    std::atomic<float> range{-1.0f};
    std::atomic<float> nearDistance{-1.0f};
    std::atomic<float> farDistance{-1.0f};
};

struct ColorOverride
{
    std::atomic<bool> isOn{false};

    // What the colour grading values are multiplied by
    std::atomic<float> saturation{1.0f};
    std::atomic<float> contrast{1.0f};
    std::atomic<float> brightness{1.0f};
};

WindOverride g_wind;
FogOverride g_fog;
ColorOverride g_color;

// How many times the environment fill has applied an override: tells that the detour runs
std::atomic<uint32_t> g_environmentPatchCount{0};

// The weather states of the environment definition
struct States
{
    uintptr_t entries = 0;
    uint32_t count = 0;
};

template<typename T>
bool Read(uintptr_t aAddress, T* aOut)
{
    return ReadMemory(aAddress, aOut, sizeof(T));
}

// Detour for the weather tick: while the weather is frozen, the cycle is not run and only the time is passed on
// to the environment system, which is what the tick itself does while a quest holds the weather
void WeatherTick(void* aWeather, float aTimeOfDay)
{
    if (g_isWeatherFrozen.load(std::memory_order_relaxed) && g_keepTime)
    {
        void* const environment =
            *reinterpret_cast<void**>(reinterpret_cast<uintptr_t>(aWeather) + kWeatherEnvironmentOffset);

        if (environment)
        {
            g_keepTime(environment, aTimeOfDay);

            return;
        }
    }

    g_weatherTickOriginal(aWeather, aTimeOfDay);
}

bool IsTimeScale(float aScale)
{
    return std::isfinite(aScale) && aScale >= 0.0f && aScale <= kMaxTimeScale;
}

// Detour for the time system's update: while the clock is frozen, the update runs with a zero time scale, so
// the time of day does not advance
void TimeUpdate(void* aTimeSystem, float aDelta, void* aContext)
{
    if (g_isClockFrozen.load(std::memory_order_relaxed))
    {
        const auto timeSystem = reinterpret_cast<uintptr_t>(aTimeSystem);

        if (timeSystem && *reinterpret_cast<uintptr_t*>(timeSystem) == g_timeSystemVtable)
        {
            float* const scale = reinterpret_cast<float*>(timeSystem + kTimeScaleOffset);
            const float savedScale = *scale;

            if (IsTimeScale(savedScale))
            {
                *scale = 0.0f;
                g_timeUpdateOriginal(aTimeSystem, aDelta, aContext);
                *scale = savedScale;

                return;
            }
        }
    }

    g_timeUpdateOriginal(aTimeSystem, aDelta, aContext);
}

// Returns aValue limited to aMin..aMax, or aDefault if it is not a number
float Limit(float aValue, float aMin, float aMax, float aDefault)
{
    return std::isfinite(aValue) ? std::clamp(aValue, aMin, aMax) : aDefault;
}

float* FloatAt(uint8_t* aParameters, uintptr_t aOffset)
{
    return reinterpret_cast<float*>(aParameters + aOffset);
}

// Multiplies a float of the blended parameters. A value which is not a number is left alone.
void Scale(uint8_t* aParameters, uintptr_t aOffset, float aFactor)
{
    float* const value = FloatAt(aParameters, aOffset);

    if (std::isfinite(*value))
    {
        *value *= aFactor;
    }
}

// Replaces the red, green and blue of an HDRColor of the blended parameters. The alpha is kept.
void Tint(uint8_t* aParameters, uintptr_t aOffset, float aRed, float aGreen, float aBlue)
{
    float* const color = FloatAt(aParameters, aOffset);

    color[0] = aRed;
    color[1] = aGreen;
    color[2] = aBlue;
}

// Detour for the environment fill: the overrides which are on are written over the blended parameters of the frame
void FillEnvironment(void* aEnvironment, void* aContext)
{
    g_fillEnvironmentOriginal(aEnvironment, aContext);

    const bool isWindOn = g_wind.isOn.load(std::memory_order_relaxed);
    const bool isFogOn = g_fog.isOn.load(std::memory_order_relaxed);
    const bool isColorOn = g_color.isOn.load(std::memory_order_relaxed);

    if (!isWindOn && !isFogOn && !isColorOn)
    {
        return;
    }

    const auto environment = reinterpret_cast<uintptr_t>(aEnvironment);

    if (!aContext || !environment || *reinterpret_cast<uintptr_t*>(environment) != g_environmentVtable)
    {
        return;
    }

    uint8_t* const parameters = reinterpret_cast<uint8_t*>(aContext) + kBlendedParametersOffset;

    if (isWindOn)
    {
        float* const direction = FloatAt(parameters, kWindDirectionOffset);

        *FloatAt(parameters, kWindStrengthOffset) = g_wind.strength.load(std::memory_order_relaxed);
        direction[0] = g_wind.x.load(std::memory_order_relaxed);
        direction[1] = g_wind.y.load(std::memory_order_relaxed);
        direction[2] = 0.0f;
    }

    if (isFogOn)
    {
        const float density = g_fog.density.load(std::memory_order_relaxed);

        Scale(parameters, kFogDensityOffset, density);
        Scale(parameters, kDistantFogDensityOffset, density);
        Scale(parameters, kDistantFogSecondDensityOffset, density);

        if (g_fog.isTinted.load(std::memory_order_relaxed))
        {
            const float red = g_fog.red.load(std::memory_order_relaxed);
            const float green = g_fog.green.load(std::memory_order_relaxed);
            const float blue = g_fog.blue.load(std::memory_order_relaxed);

            Tint(parameters, kFogAlbedoOffset, red, green, blue);
            Tint(parameters, kFogDistantAlbedoOffset, red, green, blue);
            Tint(parameters, kDistantFogNearAlbedoOffset, red, green, blue);
            Tint(parameters, kDistantFogFarAlbedoOffset, red, green, blue);
        }

        const float range = g_fog.range.load(std::memory_order_relaxed);
        const float nearDistance = g_fog.nearDistance.load(std::memory_order_relaxed);
        const float farDistance = g_fog.farDistance.load(std::memory_order_relaxed);

        if (range >= 0.0f)
        {
            *FloatAt(parameters, kDistantFogRangeOffset) = range;
        }

        if (nearDistance >= 0.0f)
        {
            *FloatAt(parameters, kDistantFogNearDistanceOffset) = nearDistance;
        }

        if (farDistance >= 0.0f)
        {
            *FloatAt(parameters, kDistantFogFarDistanceOffset) = farDistance;
        }

        // Whichever of the two came from the weather, the far distance stays beyond the near one
        float* const nearValue = FloatAt(parameters, kDistantFogNearDistanceOffset);
        float* const farValue = FloatAt(parameters, kDistantFogFarDistanceOffset);

        if ((nearDistance >= 0.0f || farDistance >= 0.0f) && std::isfinite(*nearValue) &&
            !(*farValue >= *nearValue + kMinFogDistance))
        {
            *farValue = *nearValue + kMinFogDistance;
        }
    }

    if (isColorOn)
    {
        Scale(parameters, kColorSaturationOffset, g_color.saturation.load(std::memory_order_relaxed));
        Scale(parameters, kColorContrastOffset, g_color.contrast.load(std::memory_order_relaxed));
        Scale(parameters, kColorBrightnessOffset, g_color.brightness.load(std::memory_order_relaxed));
    }

    g_environmentPatchCount.fetch_add(1, std::memory_order_relaxed);
}

// Finds the weather system. Returns 0 and its address in *aWeather, or a Failure.
int32_t FindWeather(uintptr_t* aWeather)
{
    *aWeather = 0;

    if (!g_weatherVtable)
    {
        return kNoFunction;
    }

    const auto engine = RED4ext::CGameEngine::Get();

    if (!engine || !engine->framework || !engine->framework->gameInstance)
    {
        return kNoGame;
    }

    const auto game = reinterpret_cast<uintptr_t>(engine->framework->gameInstance);
    uintptr_t scene = 0;
    uintptr_t weather = 0;
    uintptr_t vtable = 0;

    if (!Read(game + kSceneOffset, &scene))
    {
        return kUnreadable;
    }

    if (!scene)
    {
        return kNoScene;
    }

    if (!Read(scene + kWeatherOffset, &weather))
    {
        return kUnreadable;
    }

    if (!weather)
    {
        return kNoSystem;
    }

    if (!Read(weather, &vtable))
    {
        return kUnreadable;
    }

    if (vtable != g_weatherVtable)
    {
        return kWrongObject;
    }

    *aWeather = weather;

    return 0;
}

// Finds the environment system the weather system works with. Returns 0 and its address in *aEnvironment, or
// a Failure.
int32_t FindEnvironment(uintptr_t aWeather, uintptr_t* aEnvironment)
{
    *aEnvironment = 0;

    if (!g_environmentVtable)
    {
        return kNoFunction;
    }

    uintptr_t environment = 0;
    uintptr_t vtable = 0;

    if (!Read(aWeather + kWeatherEnvironmentOffset, &environment))
    {
        return kUnreadable;
    }

    if (!environment)
    {
        return kNoDefinition;
    }

    if (!Read(environment, &vtable))
    {
        return kUnreadable;
    }

    if (vtable != g_environmentVtable)
    {
        return kWrongObject;
    }

    *aEnvironment = environment;

    return 0;
}

// Finds the weather states of the environment definition the weather system works with. Returns 0 and the states
// in *aStates, or a Failure.
int32_t FindStates(uintptr_t aWeather, States* aStates)
{
    *aStates = {};

    uintptr_t environment = 0;
    uintptr_t definition = 0;
    States states;
    const int32_t result = FindEnvironment(aWeather, &environment);

    if (result != 0)
    {
        return result;
    }

    if (!Read(environment + kEnvironmentDefinitionOffset, &definition))
    {
        return kUnreadable;
    }

    if (!definition)
    {
        return kNoDefinition;
    }

    if (!Read(definition + kDefinitionStatesOffset, &states.entries) ||
        !Read(definition + kDefinitionStateCountOffset, &states.count))
    {
        return kUnreadable;
    }

    if (!states.entries || states.count == 0 || states.count > kMaxStates)
    {
        return kNoDefinition;
    }

    *aStates = states;

    return 0;
}

// Returns the name of a weather state, or None if it has none or cannot be read
RED4ext::CName ReadStateName(const States& aStates, uint32_t aIndex)
{
    uintptr_t state = 0;
    uintptr_t parameters = 0;
    uint64_t name = 0;

    if (aIndex >= aStates.count || !Read(aStates.entries + aIndex * kHandleSize, &state) || !state)
    {
        return {};
    }

    if (!Read(state + kStateParametersOffset, &parameters) || !parameters)
    {
        return {};
    }

    if (!Read(state + kStateNameOffset, &name))
    {
        return {};
    }

    return RED4ext::CName(name);
}

// Returns the index of the weather state shown now, or a Failure
int32_t ReadCurrentState(uintptr_t aWeather, const States& aStates)
{
    uint8_t isOverridden = 0;
    uint32_t index = 0;

    if (!Read(aWeather + kWeatherIsOverriddenOffset, &isOverridden) ||
        !Read(aWeather + (isOverridden ? kWeatherOverrideOffset : kWeatherStateOffset), &index))
    {
        return kUnreadable;
    }

    return index < aStates.count ? static_cast<int32_t>(index) : kUnknownState;
}

// Finds the time system. Returns 0 and its address in *aTimeSystem, or a Failure.
int32_t FindTimeSystem(uintptr_t* aTimeSystem)
{
    *aTimeSystem = 0;

    if (!g_timeSystemVtable)
    {
        return kNoFunction;
    }

    const auto engine = RED4ext::CGameEngine::Get();

    if (!engine || !engine->framework || !engine->framework->gameInstance)
    {
        return kNoGame;
    }

    static RED4ext::CClass* const type = RED4ext::CRTTISystem::Get()->GetClass("gameTimeSystem");
    const auto timeSystem =
        type ? reinterpret_cast<uintptr_t>(engine->framework->gameInstance->GetSystem(type)) : uintptr_t{0};
    uintptr_t vtable = 0;
    float scale = 0.0f;

    if (!timeSystem)
    {
        return kNoSystem;
    }

    if (!Read(timeSystem, &vtable) || !Read(timeSystem + kTimeScaleOffset, &scale))
    {
        return kUnreadable;
    }

    if (vtable != g_timeSystemVtable || !IsTimeScale(scale))
    {
        return kWrongObject;
    }

    *aTimeSystem = timeSystem;

    return 0;
}

// MenuModGetWeatherCount() -> Int32
//
// Returns the number of weather states in the environment definition of the loaded world, or a Failure.
void GetWeatherCount(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, int32_t* aOut,
                     const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    aFrame->code++; // skip ParamEnd

    uintptr_t weather = 0;
    States states;
    int32_t result = FindWeather(&weather);

    if (result == 0)
    {
        result = FindStates(weather, &states);
    }

    if (aOut)
    {
        *aOut = result == 0 ? static_cast<int32_t>(states.count) : result;
    }
}

// MenuModGetWeatherName(index: Int32) -> CName
//
// Returns the name of the weather state with the given index in the environment definition ("24h_weather_rain"),
// from 0 to MenuModGetWeatherCount() - 1. Returns None if there is no such state, or if the state cannot be set
// by name (the engine does not find a state that has no environment parameters).
void GetWeatherName(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, RED4ext::CName* aOut,
                    const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    int32_t index = -1;

    RED4ext::GetParameter(aFrame, &index);

    aFrame->code++; // skip ParamEnd

    RED4ext::CName name;
    uintptr_t weather = 0;
    States states;

    if (index >= 0 && FindWeather(&weather) == 0 && FindStates(weather, &states) == 0)
    {
        name = ReadStateName(states, static_cast<uint32_t>(index));
    }

    if (aOut)
    {
        *aOut = name;
    }
}

// MenuModGetWeather() -> Int32
//
// Returns the index of the weather state shown now (the one a transition is going to, if one is in progress),
// or a Failure.
void GetWeather(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, int32_t* aOut,
                const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    aFrame->code++; // skip ParamEnd

    uintptr_t weather = 0;
    States states;
    int32_t result = FindWeather(&weather);

    if (result == 0)
    {
        result = FindStates(weather, &states);
    }

    if (result == 0)
    {
        result = ReadCurrentState(weather, states);
    }

    if (aOut)
    {
        *aOut = result;
    }
}

// MenuModSetWeather(state: CName, blendTime: Float) -> Int32
//
// Starts a transition to the weather state with the given name, the way a quest does it. blendTime is the length
// of the transition in seconds: 0 changes the weather at once, a negative one takes the length from the engine's
// transition table. The weather cycle goes on from the new state. Returns the state's index, or a Failure.
void SetWeather(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, int32_t* aOut,
                const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    RED4ext::CName name;
    float blendTime = -1.0f;

    RED4ext::GetParameter(aFrame, &name);
    RED4ext::GetParameter(aFrame, &blendTime);

    aFrame->code++; // skip ParamEnd

    if (!std::isfinite(blendTime) || blendTime < 0.0f)
    {
        blendTime = -1.0f;
    }
    else if (blendTime > kMaxBlendTime)
    {
        blendTime = kMaxBlendTime;
    }

    uintptr_t weather = 0;
    States states;
    int32_t result = g_setWeather ? FindWeather(&weather) : kNoFunction;

    if (result == 0)
    {
        result = FindStates(weather, &states);
    }

    if (result == 0)
    {
        result = kUnknownState;

        for (uint32_t i = 0; i < states.count && !name.IsNone(); i++)
        {
            if (ReadStateName(states, i) == name)
            {
                result = static_cast<int32_t>(i);

                break;
            }
        }
    }

    if (result >= 0)
    {
        // The engine does nothing for the state which is shown already, and that is not a failure
        const bool isStarted = g_setWeather(reinterpret_cast<void*>(weather), name.hash, 0, blendTime, 0);

        if (!isStarted && ReadCurrentState(weather, states) != result)
        {
            result = kRefused;
        }
    }

    if (g_sdk)
    {
        g_sdk->logger->DebugF(g_handle, "Weather '%s' in %.1f s: %d.", name.ToString(), blendTime, result);
    }

    if (aOut)
    {
        *aOut = result;
    }
}

// MenuModSetWeatherFrozen(isFrozen: Bool) -> Bool
//
// Stops or resumes the weather cycle: while it is stopped, the weather stays as it is (and a weather set with
// MenuModSetWeather stays until another one is set). The setting belongs to the library, not to the game: it is not
// stored in saves and lasts until the game is closed. Returns true if the weather is frozen now.
void SetWeatherFrozen(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                      const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    bool isFrozen = false;

    RED4ext::GetParameter(aFrame, &isFrozen);

    aFrame->code++; // skip ParamEnd

    isFrozen = isFrozen && g_isWeatherTickHooked;
    g_isWeatherFrozen.store(isFrozen, std::memory_order_relaxed);

    if (g_sdk)
    {
        g_sdk->logger->DebugF(g_handle, "Weather cycle: %s.", isFrozen ? "frozen" : "running");
    }

    if (aOut)
    {
        *aOut = isFrozen;
    }
}

// MenuModSetClockFrozen(isFrozen: Bool) -> Int32
//
// Stops or resumes the game clock (the time of day). The game itself keeps running, and the time can still be
// set. The setting belongs to the library, not to the game: it is not stored in saves and lasts until the game is
// closed. Returns 1 if the clock is frozen now, 0 if it is not, or a Failure (the clock is not frozen then).
void SetClockFrozen(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, int32_t* aOut,
                    const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    bool isFrozen = false;

    RED4ext::GetParameter(aFrame, &isFrozen);

    aFrame->code++; // skip ParamEnd

    int32_t result = 0;

    if (isFrozen)
    {
        // The detour only acts on the object checked here, so a failure is reported rather than silently ignored
        uintptr_t timeSystem = 0;

        result = g_isTimeUpdateHooked ? FindTimeSystem(&timeSystem) : kNoFunction;
        result = result == 0 ? 1 : result;
    }

    g_isClockFrozen.store(result == 1, std::memory_order_relaxed);

    if (g_sdk)
    {
        g_sdk->logger->DebugF(g_handle, "Clock %s: %d.", isFrozen ? "frozen" : "released", result);
    }

    if (aOut)
    {
        *aOut = result;
    }
}

// Tells if an environment override can be turned on now: the fill is hooked, and the environment system of
// the loaded world is the object the detour recognizes. Returns 0 or a Failure.
int32_t CheckEnvironment()
{
    if (!g_isFillEnvironmentHooked)
    {
        return kNoFunction;
    }

    uintptr_t weather = 0;
    uintptr_t environment = 0;
    int32_t result = FindWeather(&weather);

    if (result == 0)
    {
        result = FindEnvironment(weather, &environment);
    }

    return result;
}

// Turns an environment override on or off. Returns 1 if it is on now, 0 if it is not, or a Failure (it is off
// then).
int32_t SwitchOverride(std::atomic<bool>& aIsOn, bool aIsWanted, const char* aName)
{
    int32_t result = 0;

    if (aIsWanted)
    {
        result = CheckEnvironment();
        result = result == 0 ? 1 : result;
    }

    const bool isOn = result == 1;

    // The values are sent again on every change, so only a switch is worth a log line
    if (aIsOn.exchange(isOn, std::memory_order_relaxed) != isOn && g_sdk)
    {
        g_sdk->logger->DebugF(g_handle, "%s override: %s.", aName, isOn ? "on" : "off");
    }

    return result;
}

// MenuModSetWind(isOn: Bool, strength: Float, direction: Float) -> Int32
//
// Overrides the wind of the weather, or stops overriding it. strength is what WindAreaSettings.strength holds
// (the game's own weather has 0 to 0.6). direction is in degrees clockwise from north (the world's +Y axis):
// the wind vector the weather system reports is this direction multiplied by the strength. The setting belongs to
// the library, not to the game: it is not stored in saves and lasts until the game is closed. Returns 1 if the wind
// is overridden now, 0 if it is not, or a Failure (it is not overridden then).
void SetWind(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, int32_t* aOut,
             const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    bool isOn = false;
    float strength = 0.0f;
    float direction = 0.0f;

    RED4ext::GetParameter(aFrame, &isOn);
    RED4ext::GetParameter(aFrame, &strength);
    RED4ext::GetParameter(aFrame, &direction);

    aFrame->code++; // skip ParamEnd

    if (isOn)
    {
        const float radians = Limit(direction, -3600.0f, 3600.0f, 0.0f) * 3.14159265f / 180.0f;

        g_wind.strength.store(Limit(strength, 0.0f, kMaxWindStrength, 0.0f), std::memory_order_relaxed);
        g_wind.x.store(std::sin(radians), std::memory_order_relaxed);
        g_wind.y.store(std::cos(radians), std::memory_order_relaxed);
    }

    const int32_t result = SwitchOverride(g_wind.isOn, isOn, "Wind");

    if (aOut)
    {
        *aOut = result;
    }
}

// MenuModSetFog(isOn: Bool, density: Float, isTinted: Bool, red: Float, green: Float, blue: Float, range: Float,
//               nearDistance: Float, farDistance: Float) -> Int32
//
// Overrides the fog of the weather, or stops overriding it. density is what the densities of the volumetric and
// the distant fog are multiplied by. With isTinted set, the fog colours (the albedo of both) are replaced by
// the given one, whose components are 0 to 1 in the game's own weather. range, nearDistance and farDistance replace
// the distant fog's values of the same names (90, 150 and 2200 to 20000 in the game's own weather); a negative
// one keeps the weather's value. The setting belongs to the library, not to the game: it is not stored in saves and
// lasts until the game is closed. Returns 1 if the fog is overridden now, 0 if it is not, or a Failure (it is not
// overridden then).
void SetFog(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, int32_t* aOut, const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    bool isOn = false;
    float density = 1.0f;
    bool isTinted = false;
    float red = 1.0f;
    float green = 1.0f;
    float blue = 1.0f;
    float range = -1.0f;
    float nearDistance = -1.0f;
    float farDistance = -1.0f;

    RED4ext::GetParameter(aFrame, &isOn);
    RED4ext::GetParameter(aFrame, &density);
    RED4ext::GetParameter(aFrame, &isTinted);
    RED4ext::GetParameter(aFrame, &red);
    RED4ext::GetParameter(aFrame, &green);
    RED4ext::GetParameter(aFrame, &blue);
    RED4ext::GetParameter(aFrame, &range);
    RED4ext::GetParameter(aFrame, &nearDistance);
    RED4ext::GetParameter(aFrame, &farDistance);

    aFrame->code++; // skip ParamEnd

    if (isOn)
    {
        // A distance which is negative or not a number keeps the weather's value
        const auto limitDistance = [](float aDistance)
        {
            return std::isfinite(aDistance) && aDistance >= 0.0f
                       ? std::clamp(aDistance, kMinFogDistance, kMaxFogDistance)
                       : -1.0f;
        };

        g_fog.density.store(Limit(density, 0.0f, kMaxFogDensityFactor, 1.0f), std::memory_order_relaxed);
        g_fog.red.store(Limit(red, 0.0f, kMaxFogColor, 1.0f), std::memory_order_relaxed);
        g_fog.green.store(Limit(green, 0.0f, kMaxFogColor, 1.0f), std::memory_order_relaxed);
        g_fog.blue.store(Limit(blue, 0.0f, kMaxFogColor, 1.0f), std::memory_order_relaxed);
        g_fog.isTinted.store(isTinted, std::memory_order_relaxed);
        g_fog.range.store(limitDistance(range), std::memory_order_relaxed);
        g_fog.nearDistance.store(limitDistance(nearDistance), std::memory_order_relaxed);
        g_fog.farDistance.store(limitDistance(farDistance), std::memory_order_relaxed);
    }

    const int32_t result = SwitchOverride(g_fog.isOn, isOn, "Fog");

    if (aOut)
    {
        *aOut = result;
    }
}

// MenuModSetColorGrading(isOn: Bool, saturation: Float, contrast: Float, brightness: Float) -> Int32
//
// Overrides the colour grading of the picture, or stops overriding it. Each value is what the colour grading value
// of the same name is multiplied by: those are 1 unless the weather or an area sets them. The setting belongs to
// the library, not to the game: it is not stored in saves and lasts until the game is closed. Returns 1 if
// the colour grading is overridden now, 0 if it is not, or a Failure (it is not overridden then).
void SetColorGrading(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, int32_t* aOut,
                     const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    bool isOn = false;
    float saturation = 1.0f;
    float contrast = 1.0f;
    float brightness = 1.0f;

    RED4ext::GetParameter(aFrame, &isOn);
    RED4ext::GetParameter(aFrame, &saturation);
    RED4ext::GetParameter(aFrame, &contrast);
    RED4ext::GetParameter(aFrame, &brightness);

    aFrame->code++; // skip ParamEnd

    if (isOn)
    {
        g_color.saturation.store(Limit(saturation, 0.0f, kMaxColorFactor, 1.0f), std::memory_order_relaxed);
        g_color.contrast.store(Limit(contrast, 0.0f, kMaxColorFactor, 1.0f), std::memory_order_relaxed);
        g_color.brightness.store(Limit(brightness, 0.0f, kMaxColorFactor, 1.0f), std::memory_order_relaxed);
    }

    const int32_t result = SwitchOverride(g_color.isOn, isOn, "Colour grading");

    if (aOut)
    {
        *aOut = result;
    }
}

// MenuModGetEnvironmentPatchCount() -> Int32
//
// Returns how many times an environment override has been applied since the game started (the count wraps
// around). It grows on every frame while an override is on and the world is drawn, which tells that the detour
// runs.
void GetEnvironmentPatchCount(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, int32_t* aOut,
                              const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    aFrame->code++; // skip ParamEnd

    if (aOut)
    {
        *aOut = static_cast<int32_t>(g_environmentPatchCount.load(std::memory_order_relaxed) & 0x7FFFFFFFu);
    }
}

// MenuModCanOverrideEnvironment() -> Bool
//
// Returns true if the wind, the fog and the colour grading can be overridden in this game build, i.e.
// the environment fill was hooked.
void CanOverrideEnvironment(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                            const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    aFrame->code++; // skip ParamEnd

    if (aOut)
    {
        *aOut = g_isFillEnvironmentHooked;
    }
}

// MenuModCanSetWeather() -> Bool
//
// Returns true if the weather can be listed and set in this game build.
void CanSetWeather(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                   const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    aFrame->code++; // skip ParamEnd

    if (aOut)
    {
        *aOut = g_weatherVtable && g_environmentVtable && g_setWeather;
    }
}

// MenuModCanFreezeWeather() -> Bool
//
// Returns true if the weather cycle can be frozen in this game build, i.e. the weather tick was hooked.
void CanFreezeWeather(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                      const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    aFrame->code++; // skip ParamEnd

    if (aOut)
    {
        *aOut = g_isWeatherTickHooked;
    }
}

// MenuModCanFreezeClock() -> Bool
//
// Returns true if the game clock can be frozen in this game build, i.e. the time system's update was hooked.
void CanFreezeClock(RED4ext::IScriptable* aContext, RED4ext::CStackFrame* aFrame, bool* aOut,
                    const RED4ext::rtti::IType* a4)
{
    RED4EXT_UNUSED_PARAMETER(aContext);
    RED4EXT_UNUSED_PARAMETER(a4);

    aFrame->code++; // skip ParamEnd

    if (aOut)
    {
        *aOut = g_isTimeUpdateHooked;
    }
}
} // namespace

WorldAbilities FindWorldFunctions(RED4ext::v1::PluginHandle aHandle, const RED4ext::v1::Sdk* aSdk)
{
    g_weatherVtable = Resolve(aHandle, aSdk, kWeatherVtableHash);
    g_environmentVtable = Resolve(aHandle, aSdk, kEnvironmentVtableHash);
    g_timeSystemVtable = Resolve(aHandle, aSdk, kTimeSystemVtableHash);
    g_setWeather = reinterpret_cast<SetWeatherFn>(Resolve(aHandle, aSdk, kSetWeatherHash));
    g_keepTime = reinterpret_cast<KeepTimeFn>(Resolve(aHandle, aSdk, kKeepTimeHash));

    // The detour needs the function the tick ends with: without it the tick is left alone
    g_isWeatherTickHooked = g_keepTime && Hook(aHandle, aSdk, kWeatherTickHash, &WeatherTick,
                                               reinterpret_cast<void**>(&g_weatherTickOriginal));

    // The detour recognizes the time system by its virtual table
    g_isTimeUpdateHooked = g_timeSystemVtable && Hook(aHandle, aSdk, kTimeUpdateHash, &TimeUpdate,
                                                      reinterpret_cast<void**>(&g_timeUpdateOriginal));

    // The detour recognizes the environment system by its virtual table, and the overrides are checked against
    // the weather system's environment before they are turned on
    g_isFillEnvironmentHooked = g_weatherVtable && g_environmentVtable &&
                                Hook(aHandle, aSdk, kFillEnvironmentHash, &FillEnvironment,
                                     reinterpret_cast<void**>(&g_fillEnvironmentOriginal));

    WorldAbilities abilities;

    abilities.canSetWeather = g_weatherVtable && g_environmentVtable && g_setWeather;
    abilities.canFreezeWeather = g_isWeatherTickHooked;
    abilities.canFreezeClock = g_isTimeUpdateHooked;
    abilities.canOverrideEnvironment = g_isFillEnvironmentHooked;

    return abilities;
}

void RegisterWorldFunctions()
{
    auto rtti = RED4ext::CRTTISystem::Get();
    const RED4ext::CBaseFunction::Flags flags = {.isNative = true, .isStatic = true};

    {
        auto func =
            RED4ext::CGlobalFunction::Create("MenuModGetWeatherCount", "MenuModGetWeatherCount", &GetWeatherCount);

        func->flags = flags;
        func->SetReturnType("Int32");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModGetWeatherName", "MenuModGetWeatherName", &GetWeatherName);

        func->flags = flags;
        func->AddParam("Int32", "index");
        func->SetReturnType("CName");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModGetWeather", "MenuModGetWeather", &GetWeather);

        func->flags = flags;
        func->SetReturnType("Int32");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModSetWeather", "MenuModSetWeather", &SetWeather);

        func->flags = flags;
        func->AddParam("CName", "state");
        func->AddParam("Float", "blendTime");
        func->SetReturnType("Int32");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModSetWeatherFrozen", "MenuModSetWeatherFrozen",
                                                     &SetWeatherFrozen);

        func->flags = flags;
        func->AddParam("Bool", "isFrozen");
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModSetClockFrozen", "MenuModSetClockFrozen", &SetClockFrozen);

        func->flags = flags;
        func->AddParam("Bool", "isFrozen");
        func->SetReturnType("Int32");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModCanSetWeather", "MenuModCanSetWeather", &CanSetWeather);

        func->flags = flags;
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModCanFreezeWeather", "MenuModCanFreezeWeather",
                                                     &CanFreezeWeather);

        func->flags = flags;
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModCanFreezeClock", "MenuModCanFreezeClock", &CanFreezeClock);

        func->flags = flags;
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModSetWind", "MenuModSetWind", &SetWind);

        func->flags = flags;
        func->AddParam("Bool", "isOn");
        func->AddParam("Float", "strength");
        func->AddParam("Float", "direction");
        func->SetReturnType("Int32");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModSetFog", "MenuModSetFog", &SetFog);

        func->flags = flags;
        func->AddParam("Bool", "isOn");
        func->AddParam("Float", "density");
        func->AddParam("Bool", "isTinted");
        func->AddParam("Float", "red");
        func->AddParam("Float", "green");
        func->AddParam("Float", "blue");
        func->AddParam("Float", "range");
        func->AddParam("Float", "nearDistance");
        func->AddParam("Float", "farDistance");
        func->SetReturnType("Int32");
        rtti->RegisterFunction(func);
    }

    {
        auto func =
            RED4ext::CGlobalFunction::Create("MenuModSetColorGrading", "MenuModSetColorGrading", &SetColorGrading);

        func->flags = flags;
        func->AddParam("Bool", "isOn");
        func->AddParam("Float", "saturation");
        func->AddParam("Float", "contrast");
        func->AddParam("Float", "brightness");
        func->SetReturnType("Int32");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModGetEnvironmentPatchCount",
                                                     "MenuModGetEnvironmentPatchCount", &GetEnvironmentPatchCount);

        func->flags = flags;
        func->SetReturnType("Int32");
        rtti->RegisterFunction(func);
    }

    {
        auto func = RED4ext::CGlobalFunction::Create("MenuModCanOverrideEnvironment", "MenuModCanOverrideEnvironment",
                                                     &CanOverrideEnvironment);

        func->flags = flags;
        func->SetReturnType("Bool");
        rtti->RegisterFunction(func);
    }
}
} // namespace MenuMod
