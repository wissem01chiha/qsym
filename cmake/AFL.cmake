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

if(NOT DEFINED AFL_INSTALL_DIR)
    set(AFL_INSTALL_DIR "${CMAKE_BINARY_DIR}/_deps/afl-install")
endif()

ExternalProject_Add(
    AFL
    PREFIX "${CMAKE_BINARY_DIR}/_deps/afl"
    GIT_REPOSITORY mirrorer/afl
    BUILD_COMMAND make AFL_NO_X86=1 && make install .
    DOWNLOAD_EXTRACT_TIMESTAMP TRUE
)
