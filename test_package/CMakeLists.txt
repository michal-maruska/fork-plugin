cmake_minimum_required(VERSION 3.21)
project(test_package CXX)

find_package(forking_machine CONFIG REQUIRED)

add_executable(smoke main.cpp)
target_link_libraries(smoke PRIVATE forking_machine::forking_machine)
# deliberately too low: forking_machine must raise it
set_target_properties(smoke PROPERTIES CXX_STANDARD 14)
