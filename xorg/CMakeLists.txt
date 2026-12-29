cmake_minimum_required(VERSION 3.13)

project(XorgForkPlugin)
# /usr/share/cmake-3.30/Modules/FindPkgConfig.cmake
# set(PKG_CONFIG_EXECUTABLE "$ENV{PKG_CONFIG}" CACHE FILEPATH "pkg-config executable")
# mark_as_advanced(PKG_CONFIG_EXECUTABLE)
find_package(PkgConfig REQUIRED)

# This results in "Cmake Debug Log:" during the cmake --configure run
set(CMAKE_DEBUG_TARGET_PROPERTIES
  #INCLUDE_DIRECTORIES
  # COMPILE_DEFINITIONS
  COMPILE_OPTIONS
  AUTOUIC_OPTIONS
  POSITION_INDEPENDENT_CODE
  )

find_package(forking_machine CONFIG REQUIRED)

# source only library:
# the header file?

# not GLOB_RECURSE
# file(GLOB sources "*.cpp"  "*.c")
set(sources
  fork-plugin.cpp
  xmachine.cpp
  event_ops.cpp

  # header files?
  # machine.h
  # colors.h
  # platform.h
  # xorg.h
)

# enable warnings:
# Wall
add_compile_options("-Wall")

pkg_search_module(xorg-server REQUIRED xorg-server
  IMPORTED_TARGET GLOBAL)
# /usr/lib/x86_64-linux-gnu/pkgconfig/xorg-server.pc
# or SDK?
pkg_get_variable(XORG_MODULEDIR xorg-server moduledir)
pkg_get_variable(XORG_SDKDIR xorg-server sdkdir)
message(STATUS "Building Fork & install in " ${XORG_MODULEDIR})
message(STATUS "USing Xorg headers from " ${XORG_SDKDIR})


add_library(fork MODULE ${sources})
target_link_libraries(fork PRIVATE forking_machine::forking_machine)
target_include_directories(fork AFTER PUBLIC PRIVATE ".")
target_compile_definitions(fork PRIVATE
    VERSION_STRING="git-local-3"
    ASSERT_DEFINED
)

set_target_properties(fork PROPERTIES PREFIX "" # drop lib
  NO_SONAME "fork.so"
  OUTPUT_NAME "fork"
)

target_link_libraries(fork PRIVATE PkgConfig::xorg-server)

# set(CMAKE_MY_NAME "" CACHE STRING "Flags used by the compiler during all build types.")

install(TARGETS fork
  EXPORT fork
  LIBRARY    DESTINATION ${XORG_MODULEDIR})
# fixme: /input

find_path(FM_INCLUDE_DIR forking_machine/fork_enums.h REQUIRED NO_CACHE)   # CMake 3.21+

install(FILES
        ${FM_INCLUDE_DIR}/forking_machine/fork_enums.h
        ${FM_INCLUDE_DIR}/forking_machine/fork_requests.h
        DESTINATION ${XORG_SDKDIR}/forking_machine)


