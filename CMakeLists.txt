# Copyright (c) 2015, The Regents of the University of California
# All rights reserved.
#
# Redistribution and use in source and binary forms, with or without
# modification, are permitted provided that the following conditions are met:
#
# * Redistributions of source code must retain the above copyright notice, this
#   list of conditions and the following disclaimer.
#
# * Redistributions in binary form must reproduce the above copyright notice,
#   this list of conditions and the following disclaimer in the documentation
#   and/or other materials provided with the distribution.
#
# THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
# AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
# IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
# DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
# FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
# DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
# SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
# CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
# OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
# OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

cmake_minimum_required(VERSION 3.24 FATAL_ERROR)

if(NOT UNIX)
    message(FATAL_ERROR "Qsym is supported only on unix platforms")
endif()

project(Qsym VERSION 0.1.0)

set(PROJECT_DESCRIPTION  "A Practical Concolic Execution Engine Tailored for Hybrid Fuzzing")
set(PROJECT_HOMEPAGE_URL "https://github.com/wissem01chiha/qsym")

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_MODULE_PATH ${CMAKE_MODULE_PATH} "${CMAKE_SOURCE_DIR}/cmake")

option(QSYM_TESTS_TARGETS "Enable building Qsym custom cmake test targts" OFF)
option(QSYM_BUILD_INSTALL_AFL "Enable builidng and install Qsym AFL toolchain" OFF)
option(QSYM_BUILD_SHARED_LIBS "Enable building Qsym shared targets" OFF)
option(QSYM_BUILD_INSTALL "Enable Qsym install rules generation" ON)

set(QSYM_TARGET_ARCH_IA32 1)
set(Z3_VERSION "4.5.0" CACHE STRING "Z3 version to use.")
set(QSYM_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/qsym/pintool")

include(LLVM)
include(Z3)
if(QSYM_BUILD_INSTALL_AFL)
    include(AFL)
endif()

add_subdirectory(third_party)

add_compile_options(-fabi-version=2)
add_compile_definitions(TARGET_IA32E HOST_IA32E TARGET_LINUX)

set(QsymSrc
    ${QSYM_SOURCE_DIR}/expr__gen.cpp
    ${QSYM_SOURCE_DIR}/expr_builder__gen.cpp
    ${QSYM_SOURCE_DIR}/expr_cache.cpp
    ${QSYM_SOURCE_DIR}/expr_evaluate.cpp
    ${QSYM_SOURCE_DIR}/solver.cpp
    ${QSYM_SOURCE_DIR}/dependency.cpp
    ${QSYM_SOURCE_DIR}/logging.cpp
    ${QSYM_SOURCE_DIR}/afl_trace_map.cpp
    ${QSYM_SOURCE_DIR}/allocation.cpp
    ${QSYM_SOURCE_DIR}/call_stack_manager.cpp
    ${CMAKE_SOURCE_DIR}/third_party/xxhash/xxhash.cpp)

add_library(QsymStatic STATIC ${QsymSrc})
set_property(TARGET QsymStatic PROPERTY POSITION_INDEPENDENT_CODE 1)
add_dependencies(QsymStatic z3 LLVM)

if(QSYM_BUILD_SHARED_LIBS)
    add_library(QsymShared SHARED ${QsymSrc})
    add_dependencies(QsymShared z3 LLVM)
endif()

target_include_directories(
    QsymStatic
    PUBLIC "${Z3_SOURCE_DIR}/src/api/c++" "${Z3_SOURCE_DIR}/src/api"
           "${QSYM_SOURCE_DIR}" ${CMAKE_SOURCE_DIR}
           "${CMAKE_CURRENT_SOURCE_DIR}/qsym/pintool")

set(QsymDeps ${Z3_LIBRARIES} ${QSYM_LLVM_DEPS})

if(QSYM_BUILD_SHARED_LIBS)
    target_link_libraries(QsymShared ${QsymDeps})
    target_include_directories(QsymShared PUBLIC ${PIN_INCLUDE_DIRS})
endif()
target_link_libraries(QsymStatic ${QsymDeps})

target_include_directories(QsymStatic PUBLIC ${PIN_INCLUDE_DIRS})

if(QSYM_TESTS_TARGETS)
    add_subdirectory(tests)
endif()

if(QSYM_BUILD_INSTALL)
    include(insatll)
endif()
