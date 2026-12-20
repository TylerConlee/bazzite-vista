cmake_minimum_required(VERSION 3.16)
project(vistathemeplasma-sounds)

set(soundthemes
    "Windows Vista Default"
    "Windows Vista Glass"
    "Windows Vista Pearl"
    "Windows Vista Tinker"
)

foreach(theme IN LISTS soundthemes)
    install(DIRECTORY "${CMAKE_SOURCE_DIR}/${theme}" DESTINATION ${CMAKE_INSTALL_PREFIX}/share/sounds)
endforeach()

install()

