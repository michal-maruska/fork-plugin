from conan import ConanFile
from conan.tools.build import check_min_cppstd
from conan.tools.cmake import CMake, cmake_layout
from conan.tools.files import copy
import os


class ForkingMachine(ConanFile):
    name = "forking_machine"
    version = "0.7"
    package_type = "header-library"
    settings = "os", "arch", "compiler", "build_type"
    no_copy_source = True
    generators = "CMakeToolchain", "CMakeDeps"
    exports_sources = "include/forking_machine/*.h", "cmake/*.cmake", "CMakeLists.txt", "tests/*"

    def validate(self):
        check_min_cppstd(self, 17)

    def layout(self):
            cmake_layout(self)

    def _has_tests(self):
        return os.path.isdir(os.path.join(self.recipe_folder, "test"))

    def build_requirements(self):
        if self._has_tests():
            self.test_requires("gtest/1.14.0")   # if you use GoogleTest

    def build(self):
        if self._has_tests():
        # if not self.conf.get("tools.build:skip_test", check_type=bool):
            cmake = CMake(self)
            cmake.configure()
            cmake.build()
            cmake.test()


    def package(self):
        copy(self, "*.h", os.path.join(self.source_folder, "include/forking_machine"),
             os.path.join(self.package_folder, "include/forking_machine"))
        # plus the existing header copy
        copy(self, "*.cmake", os.path.join(self.source_folder, "cmake"),
            os.path.join(self.package_folder, "cmake"))

    def package_id(self):
        self.info.clear()

    def package_info(self):
        self.cpp_info.bindirs = []
        self.cpp_info.libdirs = []
        # plus the existing bindirs/libdirs lines
        self.cpp_info.set_property("cmake_build_modules",
                                ["cmake/forking_machine-std.cmake"])

