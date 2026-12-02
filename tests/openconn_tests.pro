QT += core gui quick quickcontrols2 testlib network widgets

CONFIG += c++17 testcase
macx: CONFIG -= app_bundle
TARGET = openconn_tests
TEMPLATE = app

INCLUDEPATH += ../src

HEADERS += \
    ../src/backend.h \
    ../src/theme.h

SOURCES += \
    openconn_tests.cpp \
    ../src/backend.cpp \
    ../src/theme.cpp
