import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtCharts 2.15
import QMeter.Core 1.0

Item {
    id: metricsPanel
    width: parent.width
    height: parent.height

    property var collector: MetricsCollector

    // 图表数据缓存
    property var qpsData: []
    property var latencyData: []
    property int maxDataPoints: 60 // 最多显示60个数据点

    // 定时更新图表
    Timer {
        interval: 1000 // 每秒更新一次图表
        running: true
        repeat: true
        onTriggered: updateCharts()
    }

    // 主布局
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        // 标题
        Label {
            text: "📊 实时监控"
            font.pixelSize: 28
            font.bold: true
            color: "#2c3e50"
            Layout.alignment: Qt.AlignHCenter
        }

        // 关键指标卡片
        GridLayout {
            Layout.fillWidth: true
            columns: 5
            rowSpacing: 15
            columnSpacing: 15

            // QPS 卡片
            Rectangle {
                radius: 10
                color: "#ffffff"
                border.color: "#e0e0e0"
                border.width: 1
                Layout.fillWidth: true
                Layout.preferredHeight: 120

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 10

                    RowLayout {
                        spacing: 10
                        Label {
                            text: "📈"
                            font.pixelSize: 20
                        }
                        Label {
                            text: "QPS"
                            font.pixelSize: 16
                            font.bold: true
                            color: "#2c3e50"
                            Layout.fillWidth: true
                        }
                    }

                    RowLayout {
                        spacing: 5
                        Label {
                            text: collector.qps.toFixed(2)
                            font.pixelSize: 32
                            font.bold: true
                            color: "#3498db"
                        }
                        Label {
                            text: "请求/秒"
                            font.pixelSize: 14
                            color: "#7f8c8d"
                            verticalAlignment: Text.AlignBottom
                            bottomPadding: 5
                        }
                    }

                    Label {
                        text: "每秒请求数"
                        font.pixelSize: 12
                        color: "#7f8c8d"
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }
            }

            // 成功率卡片
            Rectangle {
                radius: 10
                color: "#ffffff"
                border.color: "#e0e0e0"
                border.width: 1
                Layout.fillWidth: true
                Layout.preferredHeight: 120

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 10

                    RowLayout {
                        spacing: 10
                        Label {
                            text: "✅"
                            font.pixelSize: 20
                        }
                        Label {
                            text: "成功率"
                            font.pixelSize: 16
                            font.bold: true
                            color: "#2c3e50"
                            Layout.fillWidth: true
                        }
                    }

                    RowLayout {
                        spacing: 5
                        Label {
                            text: (collector.successCount + collector.failedCount > 0 ?
                                ((collector.successCount / (collector.successCount + collector.failedCount)) * 100).toFixed(2) : "0.00")
                            font.pixelSize: 32
                            font.bold: true
                            color: "#27ae60"
                        }
                        Label {
                            text: "%"
                            font.pixelSize: 14
                            color: "#7f8c8d"
                            verticalAlignment: Text.AlignBottom
                            bottomPadding: 5
                        }
                    }

                    Label {
                        text: "成功请求比例"
                        font.pixelSize: 12
                        color: "#7f8c8d"
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }
            }

            // 平均延迟卡片
            Rectangle {
                radius: 10
                color: "#ffffff"
                border.color: "#e0e0e0"
                border.width: 1
                Layout.fillWidth: true
                Layout.preferredHeight: 120

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 10

                    RowLayout {
                        spacing: 10
                        Label {
                            text: "⏱️"
                            font.pixelSize: 20
                        }
                        Label {
                            text: "平均延迟"
                            font.pixelSize: 16
                            font.bold: true
                            color: "#2c3e50"
                            Layout.fillWidth: true
                        }
                    }

                    RowLayout {
                        spacing: 5
                        Label {
                            text: collector.avgLatency.toFixed(2)
                            font.pixelSize: 32
                            font.bold: true
                            color: "#f39c12"
                        }
                        Label {
                            text: "ms"
                            font.pixelSize: 14
                            color: "#7f8c8d"
                            verticalAlignment: Text.AlignBottom
                            bottomPadding: 5
                        }
                    }

                    Label {
                        text: "平均响应时间"
                        font.pixelSize: 12
                        color: "#7f8c8d"
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }
            }

            // P95延迟卡片
            Rectangle {
                radius: 10
                color: "#ffffff"
                border.color: "#e0e0e0"
                border.width: 1
                Layout.fillWidth: true
                Layout.preferredHeight: 120

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 10

                    RowLayout {
                        spacing: 10
                        Label {
                            text: "⚡"
                            font.pixelSize: 20
                        }
                        Label {
                            text: "P95延迟"
                            font.pixelSize: 16
                            font.bold: true
                            color: "#2c3e50"
                            Layout.fillWidth: true
                        }
                    }

                    RowLayout {
                        spacing: 5
                        Label {
                            text: collector.p95Latency.toFixed(2)
                            font.pixelSize: 32
                            font.bold: true
                            color: "#e74c3c"
                        }
                        Label {
                            text: "ms"
                            font.pixelSize: 14
                            color: "#7f8c8d"
                            verticalAlignment: Text.AlignBottom
                            bottomPadding: 5
                        }
                    }

                    Label {
                        text: "95%请求快于此值"
                        font.pixelSize: 12
                        color: "#7f8c8d"
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }
            }

            // P99延迟卡片
            Rectangle {
                radius: 10
                color: "#ffffff"
                border.color: "#e0e0e0"
                border.width: 1
                Layout.fillWidth: true
                Layout.preferredHeight: 120

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 15
                    spacing: 10

                    RowLayout {
                        spacing: 10
                        Label {
                            text: "🚀"
                            font.pixelSize: 20
                        }
                        Label {
                            text: "P99延迟"
                            font.pixelSize: 16
                            font.bold: true
                            color: "#2c3e50"
                            Layout.fillWidth: true
                        }
                    }

                    RowLayout {
                        spacing: 5
                        Label {
                            text: collector.p99Latency.toFixed(2)
                            font.pixelSize: 32
                            font.bold: true
                            color: "#9b59b6"
                        }
                        Label {
                            text: "ms"
                            font.pixelSize: 14
                            color: "#7f8c8d"
                            verticalAlignment: Text.AlignBottom
                            bottomPadding: 5
                        }
                    }

                    Label {
                        text: "99%请求快于此值"
                        font.pixelSize: 12
                        color: "#7f8c8d"
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }
            }
        }

        // 统计数字行
        RowLayout {
            Layout.fillWidth: true
            spacing: 30

            // 总请求数
            Rectangle {
                radius: 8
                color: "#f8f9fa"
                Layout.fillWidth: true
                Layout.preferredHeight: 80

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    Rectangle {
                        width: 36
                        height: 36
                        radius: 18
                        color: "#3498db"
                        opacity: 0.1

                        Label {
                            anchors.centerIn: parent
                            text: "🔢"
                            font.pixelSize: 16
                        }
                    }

                    ColumnLayout {
                        spacing: 2
                        Label {
                            text: "总请求数"
                            font.pixelSize: 12
                            color: "#7f8c8d"
                        }
                        Label {
                            text: collector.successCount + collector.failedCount
                            font.pixelSize: 20
                            font.bold: true
                            color: "#2c3e50"
                        }
                    }
                }
            }

            // 成功请求
            Rectangle {
                radius: 8
                color: "#f8f9fa"
                Layout.fillWidth: true
                Layout.preferredHeight: 80

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    Rectangle {
                        width: 36
                        height: 36
                        radius: 18
                        color: "#27ae60"
                        opacity: 0.1

                        Label {
                            anchors.centerIn: parent
                            text: "✅"
                            font.pixelSize: 16
                        }
                    }

                    ColumnLayout {
                        spacing: 2
                        Label {
                            text: "成功请求"
                            font.pixelSize: 12
                            color: "#7f8c8d"
                        }
                        Label {
                            text: collector.successCount
                            font.pixelSize: 20
                            font.bold: true
                            color: "#2c3e50"
                        }
                    }
                }
            }

            // 失败请求
            Rectangle {
                radius: 8
                color: "#f8f9fa"
                Layout.fillWidth: true
                Layout.preferredHeight: 80

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    Rectangle {
                        width: 36
                        height: 36
                        radius: 18
                        color: "#e74c3c"
                        opacity: 0.1

                        Label {
                            anchors.centerIn: parent
                            text: "❌"
                            font.pixelSize: 16
                        }
                    }

                    ColumnLayout {
                        spacing: 2
                        Label {
                            text: "失败请求"
                            font.pixelSize: 12
                            color: "#7f8c8d"
                        }
                        Label {
                            text: collector.failedCount
                            font.pixelSize: 20
                            font.bold: true
                            color: "#2c3e50"
                        }
                    }
                }
            }

            // 运行时间
            Rectangle {
                radius: 8
                color: "#f8f9fa"
                Layout.fillWidth: true
                Layout.preferredHeight: 80

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 10

                    Rectangle {
                        width: 36
                        height: 36
                        radius: 18
                        color: "#f39c12"
                        opacity: 0.1

                        Label {
                            anchors.centerIn: parent
                            text: "⏰"
                            font.pixelSize: 16
                        }
                    }

                    ColumnLayout {
                        spacing: 2
                        Label {
                            text: "运行时间"
                            font.pixelSize: 12
                            color: "#7f8c8d"
                        }
                        Label {
                            text: "0s"
                            font.pixelSize: 20
                            font.bold: true
                            color: "#2c3e50"
                        }
                    }
                }
            }
        }

        // 图表区域
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 20

            // QPS 图表
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                Label {
                    text: "📈 QPS 曲线"
                    font.pixelSize: 18
                    font.bold: true
                    color: "#2c3e50"
                    Layout.fillWidth: true
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 10
                    color: "#ffffff"
                    border.color: "#e0e0e0"
                    border.width: 1

                    ChartView {
                        id: qpsChart
                        anchors.fill: parent
                        anchors.margins: 10
                        antialiasing: true
                        backgroundColor: "#ffffff"
                        title: "每秒请求数 (QPS)"
                        titleColor: "#2c3e50"
                        titleFont.bold: true

                        LineSeries {
                            id: qpsSeries
                            name: "QPS"
                            color: "#3498db"
                            width: 3
                            axisX: ValueAxis {
                                id: qpsAxisX
                                min: 0
                                max: maxDataPoints
                                labelFormat: "%d"
                                titleText: "时间 (秒)"
                            }
                            axisY: ValueAxis {
                                id: qpsAxisY
                                min: 0
                                max: 100
                                labelFormat: "%d"
                                titleText: "请求/秒"
                            }
                        }
                    }
                }
            }

            // 延迟图表
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                Label {
                    text: "⏱️ 延迟曲线"
                    font.pixelSize: 18
                    font.bold: true
                    color: "#2c3e50"
                    Layout.fillWidth: true
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    radius: 10
                    color: "#ffffff"
                    border.color: "#e0e0e0"
                    border.width: 1

                    ChartView {
                        id: latencyChart
                        anchors.fill: parent
                        anchors.margins: 10
                        antialiasing: true
                        backgroundColor: "#ffffff"
                        title: "响应延迟 (ms)"
                        titleColor: "#2c3e50"
                        titleFont.bold: true

                        LineSeries {
                            id: latencySeries
                            name: "平均延迟"
                            color: "#f39c12"
                            width: 3
                            axisX: ValueAxis {
                                id: latencyAxisX
                                min: 0
                                max: maxDataPoints
                                labelFormat: "%d"
                                titleText: "时间 (秒)"
                            }
                            axisY: ValueAxis {
                                id: latencyAxisY
                                min: 0
                                max: 1000
                                labelFormat: "%d"
                                titleText: "延迟 (ms)"
                            }
                        }

                        LineSeries {
                            id: p95Series
                            name: "P95延迟"
                            color: "#e74c3c"
                            width: 2
                            style: Qt.DashLine
                        }

                        LineSeries {
                            id: p99Series
                            name: "P99延迟"
                            color: "#9b59b6"
                            width: 2
                            style: Qt.DashLine
                        }
                    }
                }
            }
        }

        // 控制按钮
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Button {
                text: "🔄 重置统计"
                onClicked: collector.reset()
                Layout.fillWidth: true
            }

            Button {
                text: "📊 导出数据"
                onClicked: exportData()
                Layout.fillWidth: true
            }

            Button {
                text: "📸 截图"
                onClicked: takeScreenshot()
                Layout.fillWidth: true
            }

            CheckBox {
                id: autoScaleCheck
                text: "自动缩放"
                checked: true
                Layout.fillWidth: true
            }
        }
    }

    // 更新图表数据
    function updateCharts() {
        var currentQps = collector.qps
        var currentLatency = collector.avgLatency
        var currentP95 = collector.p95Latency
        var currentP99 = collector.p99Latency

        // 添加新数据点
        qpsData.push(currentQps)
        latencyData.push(currentLatency)

        // 限制数据点数量
        if (qpsData.length > maxDataPoints) {
            qpsData.shift()
            latencyData.shift()
        }

        // 更新 QPS 图表
        qpsSeries.clear()
        for (var i = 0; i < qpsData.length; i++) {
            qpsSeries.append(i, qpsData[i])
        }

        // 更新延迟图表
        latencySeries.clear()
        p95Series.clear()
        p99Series.clear()
        for (var j = 0; j < latencyData.length; j++) {
            latencySeries.append(j, latencyData[j])
            p95Series.append(j, currentP95)
            p99Series.append(j, currentP99)
        }

        // 自动调整Y轴范围
        if (autoScaleCheck.checked) {
            adjustAxisRanges()
        }
    }

    // 调整坐标轴范围
    function adjustAxisRanges() {
        // QPS Y轴
        var maxQps = Math.max(...qpsData, 10)
        qpsAxisY.max = Math.ceil(maxQps * 1.2)

        // 延迟 Y轴
        var maxLatency = Math.max(...latencyData, collector.p99Latency, 100)
        latencyAxisY.max = Math.ceil(maxLatency * 1.2)
    }

    // 导出数据
    function exportData() {
        console.log("导出监控数据")
        // 实现数据导出逻辑
    }

    // 截图
    function takeScreenshot() {
        console.log("截图保存")
        // 实现截图逻辑
    }

    // 初始化
    Component.onCompleted: {
        qpsData = []
        latencyData = []
    }
}