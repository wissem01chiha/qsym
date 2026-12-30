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
#   Patch for Z3 versions older then 4.8.0, to work under new cmake versions
#   mostly for > 4.0.0 cmake releases which break compatibilty with older ones
#   CMP0054 OLD is not supported by CMake >= 4.0.Retain the original behavior when
#   using CMake 3.x.

cmake_minimum_required(VERSION 3.16 FATAL_ERROR)

if(NOT DEFINED Z3_SOURCE_DIR)
    message(FATAL_ERROR "Z3_SOURCE_DIR is not defined")
endif()

set(Z3_CMAKE_FILE "${Z3_SOURCE_DIR}/CMakeLists.txt")

if(NOT EXISTS "${Z3_CMAKE_FILE}")
    message(FATAL_ERROR "Missing ${Z3_CMAKE_FILE}")
endif()

file(READ "${Z3_CMAKE_FILE}" CONTENT)
string(REPLACE "cmake_minimum_required(VERSION 2.8.12)"
               "cmake_minimum_required(VERSION 2.8.12...3.5)" CONTENT
               "${CONTENT}")
string(
    REPLACE
        "cmake_policy(SET CMP0054 OLD)"
        "if(CMAKE_VERSION VERSION_LESS \"4.0\")\n
         cmake_policy(SET CMP0054 OLD)\n else()\n
         cmake_policy(SET CMP0054 NEW)\n endif()"
        CONTENT
        "${CONTENT}")

file(WRITE "${Z3_CMAKE_FILE}" "${CONTENT}")
message(STATUS "Patched ${Z3_CMAKE_FILE}.")
