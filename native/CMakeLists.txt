cmake_minimum_required(VERSION 3.23)

# MenuMod native library: the things that neither Lua nor the game's scripts can do. See src/Main.cpp.
# It is a RED4ext plugin (https://github.com/wopss/RED4ext); build.ps1 next to this file builds it.
project(
  menu_mod_native
  VERSION 2.1.0
  LANGUAGES CXX
)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

include(FetchContent)

# The SDK the plugin uses to talk to the game. The pinned commit is the one that supports patch 2.51 of the game
# (3.0.88.65183): a plugin tells RED4ext which game version it was built for, and RED4ext does not load it into any
# other. After a game patch, change the commit to one that supports that patch and rebuild the library.
#
# Support for 2.51 is not merged into the SDK yet: the commit is the head of its pull request
# (https://github.com/WopsS/RED4ext.SDK/pull/241). It is on no branch of the repository, so GIT_CONFIG makes the
# clone fetch the pull request's ref as well. Once it is merged, pin the merged commit and remove GIT_CONFIG.
set(RED4EXT_HEADER_ONLY ON CACHE BOOL "" FORCE)

FetchContent_Declare(
  red4ext_sdk
  GIT_REPOSITORY https://github.com/WopsS/RED4ext.SDK.git
  GIT_TAG b7dcc7406965258dcf65539e6a753c4b910b94e6
  GIT_CONFIG "remote.origin.fetch=+refs/pull/241/head:refs/remotes/origin/pull-241"
)

FetchContent_MakeAvailable(red4ext_sdk)

# Main.cpp is the plugin's entry point; every other pair of files is one part of the library with its script functions
add_library(
  menu_mod SHARED
  src/Bodies.cpp
  src/Bodies.hpp
  src/Common.cpp
  src/Common.hpp
  src/DebugView.cpp
  src/DebugView.hpp
  src/Main.cpp
  src/Placement.cpp
  src/Placement.hpp
  src/Spawning.cpp
  src/Spawning.hpp
  src/Vehicles.cpp
  src/Vehicles.hpp
  src/View.cpp
  src/View.hpp
  src/World.cpp
  src/World.hpp
)

target_link_libraries(menu_mod PRIVATE RED4ext::SDK)
target_compile_definitions(menu_mod PRIVATE WIN32_LEAN_AND_MEAN NOMINMAX UNICODE _UNICODE)

# The compiler's runtime is linked statically, so the library does not need that exact runtime to be installed
set_target_properties(
  menu_mod
  PROPERTIES
    OUTPUT_NAME "menu_mod"
    MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>"
)

if(MSVC)
  target_compile_options(menu_mod PRIVATE /W4 /utf-8)
endif()
