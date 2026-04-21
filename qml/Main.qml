import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Window 2.15
import QtCharts 2.15
import QMeter.Core 1.0

ApplicationWindow {
    id: root
    width: 1200
    height: 800
    visible: true
    title: "QMeter - HTTP Load Testing Tool"

    // 单例引用
    property var workerPool: WorkerPool
    property var metricsCollector: MetricsCollector
    property var requestEngine: RequestEngine

    // 状态管理
    property bool testRunning: workerPool.isRunning

    // 主题颜色
    readonly property color primaryColor: "#3498db"
    readonly property color successColor: "#27ae60"
    readonly property color warningColor: "#f39c12"
    readonly property color dangerColor: "#e74c3c"
    readonly property color backgroundColor: "#f5f5f5"

    // 页面枚举值
    readonly property int pageRequestConfig: 0
    readonly property int pageRealTimeMetrics: 1
    readonly property int pageHistoryReports: 2

    property int currentPage: 0  // 0=RequestConfig, 1=RealTimeMetrics, 2=HistoryReports

    // 应用栏
    header: ToolBar {
        height: 60
        background: Rectangle {
            color: primaryColor
        }

        RowLayout {
            anchors.fill: parent
            spacing: 20

            // Logo/标题
            Label {
                text: "🚀 QMeter"
                font.pixelSize: 22
                font.bold: true
                color: "white"
                leftPadding: 20
            }

            // 页面切换按钮
            ButtonGroup { id: pageButtonGroup }

            TabButton {
                text: "⚙️ 请求配置"
                checked: currentPage === pageRequestConfig
                onClicked: currentPage = pageRequestConfig
                ButtonGroup.group: pageButtonGroup
                background: Rectangle {
                    color: parent.checked ? Qt.darker(primaryColor, 1.2) : "transparent"
                    radius: 5
                }
                contentItem: Label {
                    text: parent.text
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            TabButton {
                text: "📊 实时监控"
                checked: currentPage === pageRealTimeMetrics
                onClicked: currentPage = pageRealTimeMetrics
                ButtonGroup.group: pageButtonGroup
                background: Rectangle {
                    color: parent.checked ? Qt.darker(primaryColor, 1.2) : "transparent"
                    radius: 5
                }
                contentItem: Label {
                    text: parent.text
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            TabButton {
                text: "📋 历史报告"
                checked: currentPage === pageHistoryReports
                onClicked: currentPage = pageHistoryReports
                ButtonGroup.group: pageButtonGroup
                background: Rectangle {
                    color: parent.checked ? Qt.darker(primaryColor, 1.2) : "transparent"
                    radius: 5
                }
                contentItem: Label {
                    text: parent.text
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            // 状态指示器
            Item { Layout.fillWidth: true }

            Rectangle {
                width: 12
                height: 12
                radius: 6
                color: testRunning ? successColor : warningColor
                Layout.rightMargin: 10
            }

            Label {
                text: testRunning ? "测试运行中" : "就绪"
                color: "white"
                font.pixelSize: 14
                Layout.rightMargin: 20
            }
        }
    }

    // 主内容区
    StackLayout {
        anchors.fill: parent
        currentIndex: currentPage

        // 页面1: 请求配置
        RequestPanel {
            id: requestPanel
            width: parent.width
            height: parent.height
        }

        // 页面2: 实时监控
        MetricsPanel {
            id: metricsPanel
            width: parent.width
            height: parent.height
        }

        // 页面3: 历史报告（待实现）
        ScrollView {
            width: parent.width
            height: parent.height
            clip: true

            Column {
                width: parent.width
                spacing: 20
                anchors.margins: 30
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right

                Label {
                    text: "📋 历史报告"
                    font.pixelSize: 28
                    font.bold: true
                    color: primaryColor
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Label {
                    text: "此功能正在开发中..."
                    font.pixelSize: 16
                    color: "#7f8c8d"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Button {
                    text: "📁 打开报告文件夹"
                    font.pixelSize: 16
                    highlighted: true
                    anchors.horizontalCenter: parent.horizontalCenter
                    onClicked: {
                        // 打开报告文件夹的逻辑
                        console.log("打开报告文件夹")
                    }
                }
            }
        }
    }

    // 底部状态栏
    footer: ToolBar {
        height: 40
        background: Rectangle {
            color: "#2c3e50"
        }

        RowLayout {
            anchors.fill: parent
            spacing: 20

            Label {
                text: "状态: " + (testRunning ? "压测进行中" : "空闲")
                color: "white"
                font.pixelSize: 12
                leftPadding: 20
            }

            Item { Layout.fillWidth: true }

            Label {
                text: "QPS: " + metricsCollector.qps.toFixed(2)
                color: "white"
                font.pixelSize: 12
            }

            Label {
                text: "成功率: " + (metricsCollector.successCount + metricsCollector.failedCount > 0 ?
                    ((metricsCollector.successCount / (metricsCollector.successCount + metricsCollector.failedCount)) * 100).toFixed(2) + "%" : "0%")
                color: "white"
                font.pixelSize: 12
            }

            Label {
                text: "平均延迟: " + metricsCollector.avgLatency.toFixed(2) + " ms"
                color: "white"
                font.pixelSize: 12
                rightPadding: 20
            }
        }
    }

    // 全局快捷键
    Shortcut {
        sequence: "Ctrl+S"
        onActivated: if (!testRunning) requestPanel.startTest()
        context: Qt.ApplicationShortcut
    }

    Shortcut {
        sequence: "Ctrl+Q"
        onActivated: if (testRunning) requestPanel.stopTest()
        context: Qt.ApplicationShortcut
    }

    // 启动时初始化
    Component.onCompleted: {
        console.log("QMeter application started")
    }
}