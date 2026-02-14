cmake_minimum_required(VERSION 3.16)
project(QtDashboard LANGUAGES CXX)

set(CMAKE_AUTOMOC ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2 Graphs)

qt_standard_project_setup(REQUIRES 6.5)
qt_policy(SET QTP0004 NEW)

qt_add_executable(QtDashboard src/main.cpp)

set_target_properties(QtDashboard PROPERTIES
    MACOSX_BUNDLE TRUE
    MACOSX_BUNDLE_GUI_IDENTIFIER "com.example.qtdashboard"
)

target_include_directories(QtDashboard PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)

target_link_libraries(QtDashboard PRIVATE
    Qt::Core
    Qt::Gui
    Qt::Qml
    Qt::Quick
    Qt::QuickControls2
    Qt::Graphs
)

qt_add_qml_module(QtDashboard
    URI Dashboard
    VERSION 1.0
    SOURCES
        src/systemmonitor.h src/systemmonitor.cpp
        src/cpuprovider.h src/cpuprovider.cpp
        src/memoryprovider.h src/memoryprovider.cpp
        src/networkprovider.h src/networkprovider.cpp
        src/processmodel.h src/processmodel.cpp
    QML_FILES
        qml/Main.qml
        qml/CpuGauge.qml
        qml/CpuChart.qml
        qml/CpuCores.qml
        qml/MemoryBar.qml
        qml/NetworkChart.qml
        qml/ProcessList.qml
)
