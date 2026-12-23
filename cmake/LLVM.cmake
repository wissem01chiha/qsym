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

include(ExternalProject)

if(NOT DEFINED LLVM_INSTALL_DIR)
    set(LLVM_INSTALL_DIR "${CMAKE_BINARY_DIR}/_deps/llvm-install")
endif()

ExternalProject_Add(
    LLVM
    PREFIX "${CMAKE_BINARY_DIR}/_deps/llvm"
    URL https://releases.llvm.org/3.4/llvm-3.4.src.tar.gz
    DOWNLOAD_EXTRACT_TIMESTAMP TRUE
    CMAKE_ARGS
        -DLLVM_INCLUDE_TESTS=OFF
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5
        -DCMAKE_INSTALL_PREFIX=${LLVM_INSTALL_DIR})

include_directories(SYSTEM "${LLVM_INSTALL_DIR}/include")
