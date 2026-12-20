cmake_minimum_required(VERSION 3.16)
project(vistathemeplasma-icons)

install(DIRECTORY "${CMAKE_SOURCE_DIR}/Windows Vista Aero" DESTINATION ${CMAKE_INSTALL_PREFIX}/share/icons)
install(DIRECTORY ${CMAKE_SOURCE_DIR}/vista-aero-drop DESTINATION ${CMAKE_INSTALL_PREFIX}/share/icons)
