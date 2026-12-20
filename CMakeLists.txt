cmake_minimum_required(VERSION 3.16)
project(wmp-toolbar)

set(PROJECT_VERSION "1.0.0")
set(QT_MAJOR_VERSION 6)
set(KF6_MIN_VERSION "6.0.0")

find_package(ECM ${KF6_MIN_VERSION} REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})

find_package(Plasma REQUIRED)

include(KDEInstallDirs)
include(KDECMakeSettings)
include(FeatureSummary)

feature_summary(WHAT ALL FATAL_ON_MISSING_REQUIRED_PACKAGES)

plasma_install_package(package io.gitgud.catpswin56.wmptoolbar)
install(DIRECTORY styles DESTINATION ${CMAKE_INSTALL_PREFIX}/share/wmptoolbar)
