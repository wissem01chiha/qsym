# Copyright 2026, Wissem Chiha.
#
# SPDX-License-Identifier: MIT
#
# Distributed under the MIT Software License.
# (See accompanying file LICENSE.txt or copy at
# https://opensource.org/license/MIT)
#
# Original Author:
# 2026 Wissem Chiha <chihawissem08@gmail.com>

#.rst:
#
# FetchZ3.cmake
# -------------
#
# Build Z3 Theorem Prover.
#
# This script adds and builds Z3 Theorem Prover as a CMake ExternalProject.
# Written for the qsym project: https://github.com/wissem01chiha/qsym
#
# Requires the following variables to be set before calling:
# - Z3_VERSION
# - Python3_EXECUTABLE (for older versions only)
#
# Note that a suitable version of Python must be installed properly.
# Older Z3 versions may not work with the latest Python 3 release.
# Python 2 is no longer supported.
#
# This script contains patches for very old Z3 versions to maintain
# compatibility with projects using legacy versions.
#
# For older Z3 versions that require special Python packages, this script
# creates a virtual environment in the current invoking script directory
# (${CMAKE_SOURCE_DIR}) and installs all required packages.
#
# For Python 3, python3.14-venv should be installed on your system.
# On Ubuntu, this can be done using:
#
# sudo apt install python3.14-venv
#
# This step is not managed by the Z3.cmake script for now.
#
# Z3 Repository: https://github.com/Z3Prover/z3.git
# Module Repository : https://github.com/wissem01chiha/cmake-modules
#
# Supported Z3 versions:
# 4.5.0 - latest release

include(ExternalProject)

function(get_python_version OUTPUT_VAR)
    set(${OUTPUT_VAR}
        "${Python3_VERSION_MAJOR}.${Python3_VERSION_MINOR}"
        PARENT_SCOPE)
endfunction()

macro(fetch_python_module module)
    execute_process(
        COMMAND
            ${Python3_EXECUTABLE} -c
            "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')"
        OUTPUT_VARIABLE PYTHON_VERSION_STR
        OUTPUT_STRIP_TRAILING_WHITESPACE)
    execute_process(COMMAND virtualenv venv OUTPUT_QUIET)
    execute_process(
        COMMAND ${Python3_EXECUTABLE} -m venv "${CMAKE_BINARY_DIR}/venv"
        RESULT_VARIABLE PYTHON_VENV_RESULT)
    if(NOT PYTHON_VENV_RESULT EQUAL 0)
        message(
            FATAL_ERROR
                "Failed to create virtual enviroment for Python ${PYTHON_VERSION_STR}"
        )
    endif()
    if(UNIX)
        set(Python3_VENV_EXECUTABLE "${CMAKE_BINARY_DIR}/venv/bin/python3")
        execute_process(COMMAND ${Python3_VENV_EXECUTABLE} -m pip install
                                ${module} RESULT_VARIABLE PIP_INSTALL_RESULT)
    elseif(WIN32)
        set(Python3_VENV_EXECUTABLE "${CMAKE_BINARY_DIR}/venv/Scripts/python3")
        execute_process(COMMAND ${Python3_VENV_EXECUTABLE} -m pip install
                                ${module} RESULT_VARIABLE PIP_INSTALL_RESULT)
    endif()
    if(NOT PIP_INSTALL_RESULT EQUAL 0)
        message(
            FATAL_ERROR
                "Failed to install ${module} for Python ${PYTHON_VERSION_STR}")
    endif()
endmacro()

if(NOT DEFINED Z3_VERSION)
    message(
        FATAL_ERROR "Z3 version must be specified with the Z3_VERSION variable."
    )
endif()
if(NOT DEFINED Z3_INSTALL_DIR)
    set(Z3_INSTALL_DIR "${CMAKE_BINARY_DIR}/_deps/z3-install")
endif()

set(Z3_INSTALL "${Z3_INSTALL_DIR}")
set(Z3_LIB
    "${Z3_INSTALL}/lib/${CMAKE_STATIC_LIBRARY_PREFIX}z3${CMAKE_STATIC_LIBRARY_SUFFIX}"
)
if(WIN32)
    set(Z3_LIB "${Z3_INSTALL}/lib/libz3.lib")
endif()

if(Z3_VERSION VERSION_LESS_EQUAL "4.16.0")
    find_package(Python3 REQUIRED COMPONENTS Interpreter)
    # older version of Z3 update_api.py and mk_util.py scripts uses
    # python distutils.sysconfig which is removed in newer python
    # versions > 3.12 so we chekc the current python version, if it
    # > 3.12 we install the  setuptools package which now provide the
    # distutils module
    get_python_version(_z3_python_version)
    if(_z3_python_version VERSION_GREATER_EQUAL "3.12")
        fetch_python_module(setuptools)
    endif()

    set(_z3_patch_args "")
    if(CMAKE_VERSION VERSION_GREATER_EQUAL "4.0")
        set(Z3_PATCH_SCRIPT
            "${CMAKE_CURRENT_LIST_DIR}/module-patches/Z3/Z3.cmake")
        # check if the patches script for z3 exist or not, Z3 patches
        # should be all distributed along this script inside the patches/
        # subdirectory wrt to this file location
        if(NOT EXISTS "${Z3_PATCH_SCRIPT}")
            message(FATAL_ERROR "Missing ${Z3_PATCH_SCRIPT} script file.")
        endif()
        set(_z3_patch_args
            PATCH_COMMAND "${CMAKE_COMMAND}" "-DZ3_SOURCE_DIR=<SOURCE_DIR>" -P
            "${Z3_PATCH_SCRIPT}")
    endif()

    # older z3 uses std::unary_function, which MSVC 14.44 headers
    # no longer provide here c++17 removed it, without /std:c++17
    # qe_vartest.h never includes <functional> and causes compilation issues
    # with newer toolchains
    set(_z3_cxx_flags "${CMAKE_CXX_FLAGS}")
    if(MSVC)
        string(APPEND _z3_cxx_flags " /FIfunctional /D_HAS_AUTO_PTR_ETC=1")
    elseif(WIN32 AND CMAKE_CXX_COMPILER_ID MATCHES "Clang")
        string(APPEND _z3_cxx_flags
               " -include functional -D_HAS_AUTO_PTR_ETC=1")
    endif()

    # Z3 seems to use old cmake configuration for runtime on windows with MSVC
    # toolchains
    set(_z3_runtime_args)
    if(MSVC)
        list(APPEND _z3_runtime_args
             "-DCMAKE_MSVC_RUNTIME_LIBRARY=${CMAKE_MSVC_RUNTIME_LIBRARY}"
             "-DCMAKE_POLICY_DEFAULT_CMP0091=NEW")
    endif()

    ExternalProject_Add(
        z3
        PREFIX "${CMAKE_BINARY_DIR}/_deps/z3"
        GIT_REPOSITORY https://github.com/Z3Prover/z3.git
        GIT_TAG z3-${Z3_VERSION}
        CMAKE_ARGS -DBUILD_LIBZ3_SHARED=${BUILD_SHARED_LIBS}
                   -DENABLE_EXAMPLE_TARGETS=OFF
                   -DCMAKE_CXX_FLAGS=${_z3_cxx_flags}
                   -DUSE_LIB_GMP=OFF
                   -DUSE_OPENMP=OFF
                   -DPYTHON_EXECUTABLE=${Python3_EXECUTABLE}
                   -DBUILD_PYTHON_BINDINGS=OFF
                   -DBUILD_DOTNET_BINDINGS=OFF
                   -DBUILD_JAVA_BINDINGS=OFF
                   -DENABLE_TRACING_FOR_NON_DEBUG=FALSE
                   -DCMAKE_INSTALL_PREFIX=${Z3_INSTALL_DIR}
                   -DCMAKE_POLICY_VERSION_MINIMUM=3.5
                   ${_z3_runtime_args}
        BUILD_BYPRODUCTS "${Z3_LIB}" ${_z3_patch_args})
    ExternalProject_Add_Step(
        z3 bootstrap
        COMMAND ${Python3_EXECUTABLE} <SOURCE_DIR>/contrib/cmake/bootstrap.py
                create
        DEPENDEES download
        DEPENDERS configure)
    ExternalProject_Get_Property(z3 SOURCE_DIR)
else()
    ExternalProject_Add(
        z3
        PREFIX "${CMAKE_BINARY_DIR}/_deps/z3"
        GIT_REPOSITORY https://github.com/Z3Prover/z3.git
        GIT_TAG z3-${Z3_VERSION}
        CMAKE_ARGS -DBUILD_LIBZ3_SHARED=${BUILD_SHARED_LIBS}
                   -DPYTHON_EXECUTABLE=${Python3_EXECUTABLE}
                   -DZ3_BUILD_EXECUTABLE=OFF
                   -DZ3_BUILD_TEST_EXECUTABLES=OFF
                   -DZ3_ENABLE_EXAMPLE_TARGETS=OFF
                   -DZ3_SINGLE_THREADED=OFF
                   -DZ3_USE_LIB_GMP=OFF
                   -DZ3_LINK_TIME_OPTIMIZATION=OFF
                   -DZ3_BUILD_DOCUMENTATION=OFF
                   -DWARNINGS_AS_ERRORS=OFF
                   -DZ3_BUILD_PYTHON_BINDINGS=OFF
                   -DZ3_BUILD_DOTNET_BINDINGS=OFF
                   -DCMAKE_INSTALL_PREFIX=${Z3_INSTALL_DIR}
        BUILD_BYPRODUCTS "${Z3_LIB}")
endif()

file(MAKE_DIRECTORY "${Z3_INSTALL}/include")
if(NOT TARGET z3::libz3)
    add_library(z3::libz3 UNKNOWN IMPORTED GLOBAL)
    set_target_properties(
        z3::libz3
        PROPERTIES IMPORTED_LOCATION "${Z3_LIB}" INTERFACE_INCLUDE_DIRECTORIES
                                                 "${Z3_INSTALL}/include")
    add_dependencies(z3::libz3 z3)
endif()

set(Z3_FOUND TRUE)
set(Z3_INCLUDE_DIR "${Z3_INSTALL}/include")
set(Z3_INCLUDE_DIRS "${Z3_INCLUDE_DIR}")
set(Z3_C_INCLUDE_DIRS "${Z3_INCLUDE_DIR}")
set(Z3_CXX_INCLUDE_DIRS "${Z3_INCLUDE_DIR}")
set(Z3_LIBRARY z3::libz3)
set(Z3_LIBRARIES z3::libz3)
set(Z3_VERSION_STRING "${Z3_VERSION}")
