#include "Common.hpp"

#include <Windows.h>

#include <cmath>
#include <cstring>

namespace MenuMod
{
RED4ext::v1::PluginHandle g_handle = nullptr;
const RED4ext::v1::Sdk* g_sdk = nullptr;

uintptr_t Resolve(RED4ext::v1::PluginHandle aHandle, const RED4ext::v1::Sdk* aSdk, uint32_t aHash)
{
    // Call the resolver RED4ext.dll exports directly: the SDK's own wrapper terminates the game on an unknown hash
    using Resolve_t = uintptr_t (*)(uint32_t);

    const HMODULE red4ext = GetModuleHandleW(L"RED4ext.dll");
    const auto resolve = red4ext ? reinterpret_cast<Resolve_t>(GetProcAddress(red4ext, "RED4ext_ResolveAddress"))
                                 : nullptr;
    const uintptr_t address = resolve ? resolve(aHash) : 0;

    if (!address)
    {
        aSdk->logger->DebugF(aHandle, "Game function %u was not found in this game build.", aHash);
    }

    return address;
}

bool Hook(RED4ext::v1::PluginHandle aHandle, const RED4ext::v1::Sdk* aSdk, uint32_t aHash, void* aDetour,
          void** aOriginal)
{
    const uintptr_t address = Resolve(aHandle, aSdk, aHash);

    if (!address)
    {
        return false;
    }

    if (!aSdk->hooking->Attach(aHandle, reinterpret_cast<void*>(address), aDetour, aOriginal))
    {
        aSdk->logger->DebugF(aHandle, "Game function %u could not be hooked.", aHash);

        return false;
    }

    return true;
}

bool ReadMemory(uintptr_t aAddress, void* aOut, size_t aSize)
{
    __try
    {
        std::memcpy(aOut, reinterpret_cast<const void*>(aAddress), aSize);

        return true;
    }
    __except (EXCEPTION_EXECUTE_HANDLER)
    {
        return false;
    }
}

bool IsFinite(const RED4ext::Vector4& aValue)
{
    return std::isfinite(aValue.X) && std::isfinite(aValue.Y) && std::isfinite(aValue.Z);
}

void WriteLimited(uint8_t* aPlace, const RED4ext::Vector4& aValue, float aLimit)
{
    const float length = std::sqrt(aValue.X * aValue.X + aValue.Y * aValue.Y + aValue.Z * aValue.Z);
    const float scale = length > aLimit ? aLimit / length : 1.0f;
    const float numbers[3] = {aValue.X * scale, aValue.Y * scale, aValue.Z * scale};

    std::memcpy(aPlace, numbers, sizeof(numbers));
}
} // namespace MenuMod
