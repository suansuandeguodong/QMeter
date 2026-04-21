cmake_minimum_required(VERSION 3.20)
project(QMeter VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTORCC ON)

# 指定 Qt6 安装路径
set(CMAKE_PREFIX_PATH "F:/QT/6.7.3/msvc2022_64")

find_package(Qt6 REQUIRED COMPONENTS Core Quick QuickControls2 Charts Network QuickDialogs2)

qt6_standard_project_setup()

# 源文件
set(SOURCES
    src/main.cpp
    src/RequestEngine.cpp
    src/HttpTask.cpp
    src/WorkerPool.cpp
    src/MetricsCollector.cpp
    src/PostmanParser.cpp
    src/ReportGenerator.cpp
)

set(HEADERS
    src/RequestEngine.h
    src/HttpTask.h
    src/WorkerPool.h
    src/MetricsCollector.h
    src/PostmanParser.h
    src/ReportGenerator.h
)

# QML 资源
set(QML_FILES
    qml/Main.qml
    qml/RequestPanel.qml
    qml/MetricsPanel.qml
    qml/ResponseViewer.qml
    qml/ChartView.qml
)

# 首先创建可执行文件
add_executable(${PROJECT_NAME} ${SOURCES} ${HEADERS})

# 然后为可执行文件添加QML模块支持
qt6_add_qml_module(${PROJECT_NAME}
    URI "QMeter"
    VERSION 1.0
    QML_FILES ${QML_FILES}
    RESOURCES resources/qml.qrc
)

target_link_libraries(${PROJECT_NAME} PRIVATE
    Qt6::Core
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Charts
    Qt6::Network
    Qt6::QuickDialogs2
)

if (MSVC)
    target_compile_options(${PROJECT_NAME} PRIVATE /W4 /utf-8)
endif()