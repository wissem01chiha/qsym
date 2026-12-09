# - Build Z3 Prover .
#  This Script build Z3 as ExternalProject
#  Require the follwing varibale to be set before calling 
#       Z3_VERSION
#       Python3_EXECUTABLE
include(ExternalProject)

find_package(Python3 REQUIRED COMPONENTS Interpreter)

set(Z3_INSTALL_DIR "${CMAKE_BINARY_DIR}/third_party/z3")
ExternalProject_Add(z3_external
    GIT_REPOSITORY https://github.com/Z3Prover/z3.git
    GIT_TAG z3-${Z3_VERSION}
    CMAKE_ARGS
    -DCMAKE_INSTALL_PREFIX=<INSTALL_DIR>
    -DBUILD_LIBZ3_SHARED=ON
    -DPYTHON_EXECUTABLE=${Python3_EXECUTABLE}
    BUILD_COMMAND ${CMAKE_COMMAND} --build <BINARY_DIR> --config $<CONFIG>
    INSTALL_COMMAND ${CMAKE_COMMAND} --install <BINARY_DIR> --config $<CONFIG>
    INSTALL_DIR "${Z3_INSTALL_DIR}"
)
ExternalProject_Add_Step(z3_external bootstrap
    COMMAND ${Python3_EXECUTABLE} <SOURCE_DIR>/contrib/cmake/bootstrap.py create
    DEPENDEES download
    DEPENDERS configure
)

add_library(z3_external_library INTERFACE)
add_dependencies(z3_external_library z3_external)
target_include_directories(z3_external_library INTERFACE
    "${Z3_INSTALL_DIR}/include")
if (MSVC)
    set(Z3_LIBRARY "${Z3_INSTALL_DIR}/lib/libz3.lib")
else()
    set(Z3_LIBRARY
    "${Z3_INSTALL_DIR}/lib/${CMAKE_SHARED_LIBRARY_PREFIX}z3${CMAKE_SHARED_LIBRARY_SUFFIX}")
endif()
target_link_libraries(z3_external_library INTERFACE "${Z3_LIBRARY}")
add_library(Z3::z3 ALIAS z3_external_library)

set(Z3_INCLUDE_DIRS "${Z3_INSTALL_DIR}/include")
set(Z3_LIBRARIES Z3::z3)
endif()