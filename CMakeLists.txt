# when this is the top project, we do more
# otherwise just define the ... library
if(CMAKE_SOURCE_DIR STREQUAL CMAKE_CURRENT_SOURCE_DIR)
    set(FORKING_MACHINE_IS_TOP_LEVEL TRUE)
else()
    set(FORKING_MACHINE_IS_TOP_LEVEL FALSE)
endif()


cmake_minimum_required(VERSION 3.13)
set(CMAKE_EXPORT_COMPILE_COMMANDS true)
set(CMAKE_COLOR_DIAGNOSTICS ON)
project(fork-plugin)

# CMakeLists.txt, after project()
if(PROJECT_IS_TOP_LEVEL)
    include(cmake/dev.cmake)
endif()

set(CMAKE_VISIBILITY_INLINES_HIDDEN 1)
include_directories(include/)

# option(WITH_LIBINPUT "Build plugin for libinput." ON)
# option(WITH_XORG "Build plugin for Xorg server" ON)
# /usr/share/cmake-3.30/Modules/CMakeDependentOption.cmake

# configure_file(CMake/config.h.in ${PROJECT_BINARY_DIR}/include/config.h)

add_library(forking_machine INTERFACE)
target_include_directories(forking_machine INTERFACE
    ${CMAKE_CURRENT_SOURCE_DIR}/include
    ${CMAKE_CURRENT_SOURCE_DIR}/src
)
target_compile_features(forking_machine INTERFACE cxx_std_17)

# `ALIAS'
add_library(forking_machine::forking_machine ALIAS forking_machine)



## Coverage:
# why this? it builds everything with -lgcov !!
option(FORKING_MACHINE_COVERAGE "Instrument tests for coverage" OFF)
if(FORKING_MACHINE_COVERAGE)
    if(NOT CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang|Flang")
        message(FATAL_ERROR "Coverage is not supported with ${CMAKE_CXX_COMPILER_ID}")
    endif()
    include(cmake/CodeCoverage.cmake)
    append_coverage_compiler_flags()   # plus your setup_target_for_coverage_* calls
endif()


if (FORKING_MACHINE_IS_TOP_LEVEL AND NOT WIN32)
    find_package(PkgConfig)
    if(PkgConfig_FOUND)
        pkg_search_module(xorg-server IMPORTED_TARGET GLOBAL xorg-server)
    endif()
    if(xorg-server_FOUND)
      add_subdirectory(xorg)
    else()
      message(STATUS "xorg-server NOT FOUND, hence not building xorg")
    endif()
else()
    message(STATUS "Skipping Xorg subproject")
endif()


if(FORKING_MACHINE_IS_TOP_LEVEL)
  # check to have
  find_package(GTest)
  # Conan should provide it!
  if(NOT GTest_FOUND)
    include(FetchContent)
    FetchContent_Declare(
      googletest
      URL https://github.com/google/googletest/archive/refs/tags/v1.14.0.tar.gz
      DOWNLOAD_EXTRACT_TIMESTAMP true
    )
  set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)
  FetchContent_MakeAvailable(googletest)
  endif()


  enable_testing()
  add_subdirectory(test)
endif()
