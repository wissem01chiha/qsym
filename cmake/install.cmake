include(CMakePackageConfigHelpers)

configure_package_config_file(
    "${CMAKE_SOURCE_DIR}/cmake/qsym-config.cmake.in"
    "${CMAKE_BINARY_DIR}/qsym-config.cmake"
    INSTALL_DESTINATION share/qsym
)
write_basic_package_version_file(
    "${CMAKE_BINARY_DIR}/QsymConfigVersion.cmake"
    VERSION ${PROJECT_VERSION}
    COMPATIBILITY SameMajorVersion
)

configure_file(
    "${PROJECT_SOURCE_DIR}/qsym.pc.in"
    "${CMAKE_BINARY_DIR}/qsym.pc"
    @ONLY
)

