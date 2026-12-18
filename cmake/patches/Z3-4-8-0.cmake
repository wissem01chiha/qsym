# patch for legacy z3 versions
# to work under new cmake versions

cmake_minimum_required(VERSION 3.16 FATAL_ERROR)


if(NOT DEFINED Z3_SOURCE_DIR)
  message(FATAL_ERROR "Z3_SOURCE_DIR is not defined")
endif()

set(Z3_CMAKE_FILE "${Z3_SOURCE_DIR}/CMakeLists.txt")

if(NOT EXISTS "${Z3_CMAKE_FILE}")
  message(FATAL_ERROR "Missing ${Z3_CMAKE_FILE}")
endif()

file(READ "${Z3_CMAKE_FILE}" CONTENT)

string(REPLACE
  "cmake_minimum_required(VERSION 2.8.12)"
  "cmake_minimum_required(VERSION 2.8.12...3.5)"
  CONTENT "${CONTENT}"
)

# CMP0054 OLD is not supported by CMake >= 4.0.
# Retain the original behavior when using CMake 3.x.
string(REPLACE
  "cmake_policy(SET CMP0054 OLD)"
  "if(CMAKE_VERSION VERSION_LESS \"4.0\")\n    cmake_policy(SET CMP0054 OLD)\n  else()\n    cmake_policy(SET CMP0054 NEW)\n  endif()"
  CONTENT "${CONTENT}"
)

file(WRITE "${Z3_CMAKE_FILE}" "${CONTENT}")

message(STATUS "Applied legacy Z3 CMake compatibility patch")
