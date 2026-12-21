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
# LLVM.cmake
# ---------------
#
#  Install and Configure LLVM on Ubuntu 14.04
#  Supported Versions : 3.4 - 3.4.1 - 3.9.0 -3.9.1
#
#  Required Variables:
#     LLVM_VERSION
#
#  Optional Varibales:
#     None
#
#   Info : https://ubuntu.com/developers/docs/reference/availability/llvm/

cmake_minimum_required(VERSION 3.16 FATAL_ERROR)

if(NOT DEFINED LLVM_VERSION)
  message(FATAL_ERROR "LLVM version must be specified with the LLVM_VERSION variable.")
endif()

find_package(LLVM ${LLVM_VERSION} CONFIG QUIET)
if(LLVM_FOUND)
  message(STATUS "Found LLVM : ${LLVM_INCLUDE_DIRS}")
  return()
endif()


if(LLVM_VERSION VERSION_EQUAL "3.9.0")
  set(LLVM_FILENAME "clang+llvm-3.9.0-x86_64-linux-gnu-ubuntu-14.04")
elseif(LLVM_VERSION VERSION_EQUAL "3.4")
  set(LLVM_FILENAME "clang+llvm-3.4-x86_64-unknown-ubuntu12.04")
endif()


set(LLVM_FILEEXT ".tar.xz")
set(LLVM_FILE "${LLVM_FILENAME}${LLVM_FILEEXT}")
set(LLVM_URL "https://releases.llvm.org/${LLVM_VERSION}/${LLVM_FILE}")

set(LLVM_DOWNLOAD_DIR "${CMAKE_BINARY_DIR}/_deps/llvm-${LLVM_VERSION}")
set(LLVM_ARCHIVE "${CMAKE_BINARY_DIR}/llvm-${LLVM_VERSION}")

if(EXISTS "${LLVM_ARCHIVE}")
    message(STATUS "LLVM archive already downloaded: ${LLVM_ARCHIVE} skip")
else()
    file(DOWNLOAD "${LLVM_URL}" "${LLVM_ARCHIVE}" TIMEOUT 1800 SHOW_PROGRESS STATUS status)
    list(GET status 0 code)
    if(NOT code EQUAL 0)
      file(REMOVE "${CMAKE_BINARY_DIR}/${LLVM_URL}")
      message(FATAL_ERROR "Download failed: ${LLVM_URL}\n${status}")
    endif()
endif()

file(GLOB directory_content LIST_DIRECTORIES TRUE "${LLVM_DOWNLOAD_DIR}/*")
if(directory_content)
  message(STATUS "${LLVM_DOWNLOAD_DIR} is not empty")
else()
  file(ARCHIVE_EXTRACT INPUT "${LLVM_ARCHIVE}" DESTINATION "${LLVM_DOWNLOAD_DIR}")
endif()

# LLVM should be set to the Varibales where LLVMConfig.cmake lives
set(LLVM_DIR "${LLVM_DOWNLOAD_DIR}/${LLVM_FILENAME}/lib/cmake/llvm")
set(LLVM_ROOT_DIR "${LLVM_DOWNLOAD_DIR}/${LLVM_FILENAME}")
message(STATUS "${LLVM_DIR}")
find_package(LLVM 3.4 REQUIRED)
add_definitions(${LLVM_DEFINITIONS})
include_directories(SYSTEM ${LLVM_INCLUDE_DIRS})

