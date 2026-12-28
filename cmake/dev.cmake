if(PROJECT_IS_TOP_LEVEL)   # CMake 3.21+
  set(CMAKE_CXX_STANDARD 20)
  set(CMAKE_CXX_STANDARD_REQUIRED ON)
endif()

message(WARNING "######## test color output")



# https://medium.com/@alasher/colored-c-compiler-output-with-ninja-clang-gcc-10bfe7f2b949
# force for Ninja:
option(FORCE_COLORED_OUTPUT "Always produce ANSI-colored output (GNU/Clang only)." FALSE)
if (${FORCE_COLORED_OUTPUT})
    if ("${CMAKE_CXX_COMPILER_ID}" STREQUAL "GNU")
       add_compile_options(-fdiagnostics-color=always)
       add_link_options(-fdiagnostics-color=always)
    elseif ("${CMAKE_CXX_COMPILER_ID}" STREQUAL "Clang")
       add_compile_options(-fcolor-diagnostics -ferror-limit=2)
       add_link_options(-fcolor-diagnostics)
    else()
      error("unknown compiler")
    endif ()
endif ()
#end

# why this? it builds everything with -lgcov !!
if(CMAKE_CXX_COMPILER_ID MATCHES "GNU|Clang|Flang")
  # ai cmake-extras
    include(cmake/CodeCoverage.cmake)
    # whatever append_coverage_compiler_flags() / setup_target_for_coverage_* calls follow
else()
    message(STATUS "Skipping code coverage setup: compiler is ${CMAKE_CXX_COMPILER_ID}, not GNU/Clang/Flang")
endif()

add_compile_options(-fmax-errors=5)



# target_compile_features(forking_machine PUBLIC cxx_std_20)
# set_target_properties(forking_machine PROPERTIES
#     INTERFACE_CXX_STANDARD 20
#     INTERFACE_CXX_STANDARD_REQUIRED OFF
# )
