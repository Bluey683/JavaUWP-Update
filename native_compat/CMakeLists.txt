cmake_minimum_required(VERSION 3.21)
project(win_shims LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Never emit a DLL named Ole32.dll or Pdh.dll: those names collide with
# Windows system libraries during native-library lookup.
add_library(BanditVaultPdhShim SHARED pdh_shim.cpp)
set_target_properties(BanditVaultPdhShim PROPERTIES
    OUTPUT_NAME "BanditVaultPdhShim"
    PREFIX ""
)
target_compile_definitions(BanditVaultPdhShim PRIVATE WIN32_LEAN_AND_MEAN NOMINMAX)
