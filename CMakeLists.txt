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

cmake_minimum_required(VERSION 3.16 FATAL_ERROR)


if(NOT UNIX)
  message(FATAL_ERROR "Qsym is Supported Only On Unix Platforms")
endif()

project(Qsym)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

option(Z3_TRUST_SYSTEM_VERSION "trust a suitable z3 installed version" ON)
option(QSYM_TESTS_TARGETS "Enable building Qsym custom cmake test targts" OFF)

# Qsym doesn't work with old versions of Z3
set(Z3_VERSION "4.5.0" CACHE STRING "Z3 version")

# Qsym do not support newer LLVM versions
set(LLVM_VERSION "22.1.8")

set(CMAKE_MODULE_PATH ${CMAKE_MODULE_PATH} "${CMAKE_SOURCE_DIR}/cmake")
set(QSYM_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/qsym/pintool")

find_package(LLVM ${LLVM_VERSION} REQUIRED CONFIG)
add_definitions(${LLVM_DEFINITIONS})
include_directories(SYSTEM ${LLVM_INCLUDE_DIRS})

include(LLVM)
include(Z3)
add_subdirectory(third_party)

add_compile_options(-fabi-version=2)
add_compile_definitions(TARGET_IA32E TARGET_LINUX FUND_TC_HOSTCPU)

set(QsymSrc
  ${QSYM_SOURCE_DIR}/codegen/expr.cpp
  ${QSYM_SOURCE_DIR}/codegen/expr_builder.cpp
  ${QSYM_SOURCE_DIR}/expr_cache.cpp
  ${QSYM_SOURCE_DIR}/expr_evaluate.cpp
  ${QSYM_SOURCE_DIR}/solver.cpp
  ${QSYM_SOURCE_DIR}/dependency.cpp
  ${QSYM_SOURCE_DIR}/logging.cpp
  ${QSYM_SOURCE_DIR}/afl_trace_map.cpp
  ${QSYM_SOURCE_DIR}/allocation.cpp
  ${QSYM_SOURCE_DIR}/call_stack_manager.cpp
  ${CMAKE_SOURCE_DIR}/third_party/llvm/range.cpp
  ${CMAKE_SOURCE_DIR}/third_party/xxhash/xxhash.cpp)

add_library(QsymStatic STATIC ${QsymSrc})
set_property(TARGET QsymStatic PROPERTY POSITION_INDEPENDENT_CODE 1)
add_dependencies(QsymStatic z3)

if(BUILD_SHARED_LIBS)
  add_library(QsymShared SHARED ${QsymSrc})
  add_dependencies(QsymShared z3)
endif()

target_include_directories(QsymStatic PUBLIC
  "${Z3_SOURCE_DIR}/src/api/c++"
  "${Z3_SOURCE_DIR}/src/api"
  "${CMAKE_CURRENT_SOURCE_DIR}"
  "${QSYM_SOURCE_DIR}")

# We need to get the LLVM support component for llvm::APInt.
llvm_map_components_to_libnames(QSYM_LLVM_DEPS support)

set(QsymDeps ${Z3_LIBRARIES} ${QSYM_LLVM_DEPS})

# Object libraries cannot be linked directly,
# so we link the final libraries one by one
# https://gitlab.kitware.com/cmake/cmake/-/issues/18090
if(BUILD_SHARED_LIBS)
  target_link_libraries(QsymShared ${QsymDeps})
  target_include_directories(QsymShared PUBLIC ${PIN_INCLUDE_DIRS})
endif()
target_link_libraries(QsymStatic ${QsymDeps})

target_include_directories(QsymStatic PUBLIC ${PIN_INCLUDE_DIRS})

if(QSYM_TESTS_TARGETS)
  add_subdirectory(tests)
endif()
