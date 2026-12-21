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
# Z3.cmake
# ---------------
#
#
# - Build Z3 Prover .
#  This Script add and build Z3 Throem Prover as a cmake ExternalProject
#  Writitin for qsym project https://github.com/wissem01chiha/qsym
#  Require the follwing varibale to be set before calling
#       Z3_VERSION
#       Z3_TRUST_SYSTEM_VERSION
#       Python3_EXECUTABLE for old versions only
# Note this needs a suitbale version of python to be installed
# properlly, older Z3 version smay not work with last python3 release,
# python2 is out of support
# This script conatin patches for very old z3 version for compatibilty with projects
# using leagcy versions
# note for old z3 version that require specila python packages this cretes a virtuel
# envirment in the current invoktion script diretory ${CMAKE_SOURCE_DIR} and install
# all required package in it for python3 it should have python3.14-venv installed on your system
# on ubuntu this could be done via
#  sudo apt install python3.14-venv
# this step is not managed by the Z3.cmake script for now
# https://github.com/Z3Prover/z3.git
# Supported Z3 versions


cmake_minimum_required(VERSION 3.16 FATAL_ERROR)

if(NOT DEFINED Z3_VERSION)
  message(FATAL_ERROR "Z3 version must be specified with the Z3_VERSION variable.")
endif()

find_package(Z3 ${Z3_VERSION} CONFIG QUIET)
if(Z3_FOUND)
  message(STATUS "Found Z3 : ${Z3_SOURCE_DIR}")
  return()
endif()

include(ExternalProject)

if(NOT DEFINED Z3_INSTALL_DIR)
  set(Z3_INSTALL_DIR "${CMAKE_CURRENT_BINARY_DIR}/third_party/z3")
endif()

if(Z3_VERSION VERSION_LESS "4.8.0")
  find_package(Python3 REQUIRED COMPONENTS Interpreter)
  # older version of Z3 update_api.py and mk_util.py scripts uses
  # python distutils.sysconfig which is removed in newer python
  # versions > 3.12 so we chekc the current python version, if it
  # > 3.12 we install the  setuptools package which now provide the
  # distutils module
  execute_process(
    COMMAND ${Python3_EXECUTABLE} -c
    "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')"
    OUTPUT_VARIABLE PYTHON_VERSION_STR
    OUTPUT_STRIP_TRAILING_WHITESPACE
  )
  if(PYTHON_VERSION_STR VERSION_GREATER_EQUAL "3.12")
    execute_process(
      COMMAND virtualenv venv
      OUTPUT_QUIET
    )
    execute_process(
      COMMAND ${Python3_EXECUTABLE} -m venv "${CMAKE_SOURCE_DIR}/venv"
      OUTPUT_QUIET
    )
    execute_process(
      COMMAND "${CMAKE_SOURCE_DIR}/venv/bin/python3" -m pip install setuptools
      RESULT_VARIABLE SETUPTOOLS_RESULT
    )
    if(NOT SETUPTOOLS_RESULT EQUAL 0)
      message(FATAL_ERROR "Failed to install setuptools for Python >= 3.12")
    endif()
  endif()

  set(Z3_PATCH_SCRIPT "${CMAKE_CURRENT_LIST_DIR}/patches/Z3.cmake")

  # check if the patches script for z3 exist or not, Z3 patches
  # should be all distributed along this script inside the patches/
  # subdirectory wrt to this file location
  if(NOT EXISTS "${Z3_PATCH_SCRIPT}")
    message(FATAL_ERROR "Missing ${Z3_PATCH_SCRIPT} script file.")
  endif()

  ExternalProject_Add(z3
    GIT_REPOSITORY https://github.com/Z3Prover/z3.git
    GIT_TAG z3-${Z3_VERSION}
    CMAKE_ARGS
    -DBUILD_LIBZ3_SHARED=${BUILD_SHARED_LIBS}
    -DENABLE_EXAMPLE_TARGETS=OFF
    -DUSE_LIB_GMP=OFF
    -DUSE_OPENMP=OFF
    -DPYTHON_EXECUTABLE=${Python3_EXECUTABLE}
    -DBUILD_PYTHON_BINDINGS=OFF
    -DBUILD_DOTNET_BINDINGS=OFF
    -DBUILD_JAVA_BINDINGS=OFF
    -DENABLE_TRACING_FOR_NON_DEBUG=FALSE
    -DCMAKE_INSTALL_PREFIX=${Z3_INSTALL_DIR}
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5
    PATCH_COMMAND
      ${CMAKE_COMMAND} "-DZ3_SOURCE_DIR=<SOURCE_DIR>" -P "${Z3_PATCH_SCRIPT}"
  )
  ExternalProject_Add_Step(
      z3
      bootstrap
      COMMAND ${Python3_EXECUTABLE}
              <SOURCE_DIR>/contrib/cmake/bootstrap.py create
      DEPENDEES download
      DEPENDERS configure
  )
  ExternalProject_Get_Property(z3 SOURCE_DIR)
  set(Z3_SOURCE_DIR ${SOURCE_DIR})
elseif(Z3_VERSION VERSION_LESS "4.11.0")

else()
  ExternalProject_Add(z3
    GIT_REPOSITORY https://github.com/Z3Prover/z3.git
    GIT_TAG z3-${Z3_VERSION}
    CMAKE_ARGS
    -DBUILD_LIBZ3_SHARED=${BUILD_SHARED_LIBS}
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
  )
endif()

if(Z3_VERSION VERSION_LESS "4.8.0")
  set(Z3_FOUND TRUE)
  set(Z3_LIBRARIES "${Z3_INSTALL_DIR}/lib/libz3.lib")
  set(Z3_INCLUDE_DIRS "${Z3_INSTALL_DIR}/include")
  set(Z3_LIBRARY "${Z3_INSTALL_DIR}/lib/libz3.lib")
elseif(Z3_VERSION VERSION_LESS "4.11.0")
else()
  find_package(Z3 CONFIG REQUIRED)
endif()
