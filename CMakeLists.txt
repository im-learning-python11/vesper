cmake_minimum_required(VERSION 3.21)
project(Vesper VERSION 0.7.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 6.4 REQUIRED COMPONENTS Quick QuickControls2 Quick3D)

qt_standard_project_setup(REQUIRES 6.4)

qt_add_executable(vesper
    src/main.cpp
)

qt_add_qml_module(vesper
    URI Vesper
    VERSION 1.0
    RESOURCE_PREFIX "/"
    QML_FILES
        qml/Main.qml
)

target_link_libraries(vesper PRIVATE
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Quick3D
)

install(TARGETS vesper
    RUNTIME DESTINATION bin
)

install(FILES packaging/vesper.desktop
    DESTINATION share/applications
)
