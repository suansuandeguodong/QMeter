import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtQuick.Dialogs
import QtCore
import QMeter.Core 1.0

Item {
    id: requestPanel
    width: parent.width
    height: parent.height

    property bool testRunning: WorkerPool.isRunning

    // 请求配置
    property string targetUrl: "http://httpbin.org/get"
    property string httpMethod: "GET"
    property string requestHeaders: "User-Agent: QMeter/1.0\nAccept: application/json"
    property string requestBody: ""
    property int concurrency: 10
    property int requestCount: 100

    // 导入的请求列表
    property var importedRequests: []

    // 文件对话框
    FileDialog {
        id: importDialog
        title: "导入 Postman Collection"
        currentFolder: StandardPaths.standardLocations(StandardPaths.HomeLocation)[0]
        nameFilters: ["Postman Collection (*.json)"]
        onAccepted: {
            var requests = PostmanParser.parse(fileUrl.toString().replace("file:///", ""))
            importedRequests = requests
            requestListModel.clear()
            for (var i = 0; i < requests.length; i++) {
                requestListModel.append({url: requests[i].url.toString(), method: "GET"})
            }
            console.log("导入了 " + requests.length + " 个请求")
        }
    }

    FileDialog {
        id: reportDialog
        title: "保存测试报告"
        nameFilters: ["HTML 文件 (*.html)"]
        defaultSuffix: "html"
        onAccepted: {
            // 生成报告的逻辑
            console.log("保存报告到: " + fileUrl)
        }
    }

    // 请求列表模型
    ListModel {
        id: requestListModel
    }

    // 主布局
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        // 标题和操作按钮
        RowLayout {
            Layout.fillWidth: true
            spacing: 15

            Label {
                text: "⚙️ 请求配置"
                font.pixelSize: 24
                font.bold: true
                color: "#2c3e50"
            }

            Item { Layout.fillWidth: true }

            Button {
                text: "📁 导入 Postman"
                icon.source: "qrc:/icons/import.svg"
                onClicked: importDialog.open()
                enabled: !testRunning
                ToolTip.text: "导入 Postman Collection JSON 文件"
            }

            Button {
                text: "🔄 清空列表"
                onClicked: {
                    requestListModel.clear()
                    importedRequests = []
                }
                enabled: !testRunning && requestListModel.count > 0
                ToolTip.text: "清空所有请求"
            }
        }

        // 分割布局：左侧配置，右侧列表
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 20

            // 左侧：配置面板
            ColumnLayout {
                Layout.preferredWidth: parent.width * 0.4
                Layout.fillHeight: true
                spacing: 15

                GroupBox {
                    title: "📝 请求设置"
                    Layout.fillWidth: true
                    Layout.preferredHeight: parent.height * 0.7

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 10

                        RowLayout {
                            Label {
                                text: "URL:"
                                Layout.preferredWidth: 80
                            }
                            TextField {
                                id: urlField
                                Layout.fillWidth: true
                                placeholderText: "输入目标 URL"
                                text: targetUrl
                                onTextChanged: targetUrl = text
                            }
                        }

                        RowLayout {
                            Label {
                                text: "方法:"
                                Layout.preferredWidth: 80
                            }
                            ComboBox {
                                id: methodCombo
                                Layout.fillWidth: true
                                model: ["GET", "POST", "PUT", "DELETE", "PATCH"]
                                currentIndex: model.indexOf(httpMethod)
                                onCurrentTextChanged: httpMethod = currentText
                            }
                        }

                        RowLayout {
                            Label {
                                text: "并发数:"
                                Layout.preferredWidth: 80
                            }
                            SpinBox {
                                id: concurrencySpin
                                from: 1
                                to: 100
                                value: concurrency
                                onValueChanged: concurrency = value
                                Layout.fillWidth: true
                            }
                        }

                        RowLayout {
                            Label {
                                text: "请求数:"
                                Layout.preferredWidth: 80
                            }
                            SpinBox {
                                id: requestCountSpin
                                from: 1
                                to: 10000
                                value: requestCount
                                onValueChanged: requestCount = value
                                Layout.fillWidth: true
                            }
                        }

                        Label {
                            text: "请求头:"
                        }
                        TextArea {
                            id: headersArea
                            Layout.fillWidth: true
                            Layout.preferredHeight: 120
                            placeholderText: "每行一个请求头，格式: Key: Value"
                            text: requestHeaders
                            onTextChanged: requestHeaders = text
                            wrapMode: TextEdit.Wrap
                        }

                        Label {
                            text: "请求体 (仅 POST/PUT):"
                            visible: methodCombo.currentText === "POST" || methodCombo.currentText === "PUT"
                        }
                        TextArea {
                            id: bodyArea
                            Layout.fillWidth: true
                            Layout.preferredHeight: 100
                            placeholderText: "输入 JSON 或其他请求体内容"
                            text: requestBody
                            onTextChanged: requestBody = text
                            wrapMode: TextEdit.Wrap
                            visible: methodCombo.currentText === "POST" || methodCombo.currentText === "PUT"
                        }
                    }
                }

                // 操作按钮
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Button {
                        id: startButton
                        text: testRunning ? "🛑 停止测试" : "▶️ 开始测试"
                        Layout.fillWidth: true
                        highlighted: true
                        font.bold: true
                        font.pixelSize: 16
                        onClicked: {
                            if (testRunning) {
                                stopTest()
                            } else {
                                startTest()
                            }
                        }
                    }

                    Button {
                        text: "📄 生成报告"
                        Layout.fillWidth: true
                        onClicked: reportDialog.open()
                        enabled: !testRunning
                    }
                }
            }

            // 右侧：请求列表
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                Label {
                    text: "📋 请求列表 (" + requestListModel.count + " 个请求)"
                    font.pixelSize: 16
                    font.bold: true
                }

                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    ListView {
                        id: requestListView
                        model: requestListModel
                        spacing: 5

                        delegate: Rectangle {
                            width: ListView.view.width
                            height: 50
                            radius: 5
                            color: index % 2 === 0 ? "#f8f9fa" : "#ffffff"
                            border.color: "#e0e0e0"
                            border.width: 1

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 10

                                Label {
                                    text: (index + 1) + "."
                                    font.bold: true
                                    color: "#7f8c8d"
                                    Layout.preferredWidth: 30
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2

                                    Label {
                                        text: url
                                        elide: Text.ElideRight
                                        font.pixelSize: 14
                                    }

                                    Label {
                                        text: "方法: " + method
                                        color: "#7f8c8d"
                                        font.pixelSize: 12
                                    }
                                }

                                Button {
                                    text: "❌"
                                    flat: true
                                    onClicked: {
                                        requestListModel.remove(index)
                                        importedRequests.splice(index, 1)
                                    }
                                    enabled: !testRunning
                                }
                            }
                        }
                    }
                }

                // 添加请求按钮
                Button {
                    text: "➕ 添加当前配置到列表"
                    Layout.fillWidth: true
                    onClicked: addCurrentRequest()
                    enabled: !testRunning && urlField.text.trim() !== ""
                }
            }
        }

        // 进度条
        ProgressBar {
            id: progressBar
            Layout.fillWidth: true
            visible: testRunning
            indeterminate: testRunning
            value: testRunning ? 0.5 : 0
        }
    }

    // 添加当前配置到列表
    function addCurrentRequest() {
        var url = urlField.text.trim()
        if (url === "") return

        var request = {
            url: url,
            method: methodCombo.currentText
        }

        // 创建 QNetworkRequest (简化)
        requestListModel.append(request)
        // 在实际实现中，需要创建 QNetworkRequest 对象并添加到 importedRequests
        console.log("添加请求: " + url)
    }

    // 开始测试
    function startTest() {
        if (testRunning) return

        // 构建请求列表
        var requests = []
        if (importedRequests.length > 0) {
            // 使用导入的请求
            requests = importedRequests
        } else {
            // 使用当前配置生成请求
            for (var i = 0; i < requestCount; i++) {
                // 这里应该创建 QNetworkRequest 对象
                // 简化实现：使用单个请求
            }
        }
        
        if (requests.length === 0 && requestCount > 0) {
            // 创建单个请求
            // 这里需要调用 C++ 方法来开始测试
            WorkerPool.startTestUrls([targetUrl], concurrency)
        } else if (requests.length > 0) {
            // 如果requests是QNetworkRequest对象列表，调用startTest
            // 否则假设是URL字符串列表，调用startTestUrls
            if (requests.length > 0 && typeof requests[0] === 'string') {
                WorkerPool.startTestUrls(requests, concurrency)
            } else {
                WorkerPool.startTest(requests, concurrency)
            }
        }
    }

    // 停止测试
    function stopTest() {
        WorkerPool.stopTest()
    }

    // 监听 WorkerPool 信号
    Connections {
        target: WorkerPool
        function onAllTasksCompleted() {
            console.log("所有测试任务完成")
        }
    }
}