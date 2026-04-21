import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: responseViewer
    width: parent.width
    height: parent.height

    // 响应数据
    property string statusCode: "200"
    property string statusText: "OK"
    property string responseHeaders: "Content-Type: application/json\nContent-Length: 1234"
    property string responseBody: "{\n  \"message\": \"Hello, world!\"\n}"
    property double responseTime: 123.45 // ms
    property int responseSize: 1234 // bytes

    // 主布局
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 20

        // 标题
        Label {
            text: "📄 响应查看器"
            font.pixelSize: 24
            font.bold: true
            color: "#2c3e50"
        }

        // 状态信息行
        RowLayout {
            Layout.fillWidth: true
            spacing: 20

            // 状态码徽章
            Rectangle {
                radius: 6
                color: statusCode.startsWith("2") ? "#27ae60" : 
                       statusCode.startsWith("4") ? "#f39c12" : 
                       statusCode.startsWith("5") ? "#e74c3c" : "#3498db"
                Layout.preferredWidth: 80
                Layout.preferredHeight: 40

                Label {
                    anchors.centerIn: parent
                    text: statusCode
                    font.pixelSize: 18
                    font.bold: true
                    color: "#ffffff"
                }
            }

            // 状态文本
            Label {
                text: statusText
                font.pixelSize: 18
                font.bold: true
                color: "#2c3e50"
                Layout.fillWidth: true
            }

            // 响应时间
            Rectangle {
                radius: 8
                color: "#f8f9fa"
                Layout.preferredWidth: 120
                Layout.preferredHeight: 40

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 5

                    Label {
                        text: "⏱️"
                        font.pixelSize: 14
                    }

                    Label {
                        text: responseTime.toFixed(2) + " ms"
                        font.pixelSize: 14
                        font.bold: true
                        color: "#2c3e50"
                        Layout.fillWidth: true
                    }
                }
            }

            // 响应大小
            Rectangle {
                radius: 8
                color: "#f8f9fa"
                Layout.preferredWidth: 100
                Layout.preferredHeight: 40

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 5

                    Label {
                        text: "📦"
                        font.pixelSize: 14
                    }

                    Label {
                        text: formatSize(responseSize)
                        font.pixelSize: 14
                        font.bold: true
                        color: "#2c3e50"
                        Layout.fillWidth: true
                    }
                }
            }
        }

        // 标签页控件
        TabBar {
            id: tabBar
            Layout.fillWidth: true
            currentIndex: 0

            TabButton {
                text: "📋 响应头"
            }
            TabButton {
                text: "📝 响应体"
            }
            TabButton {
                text: "📄 原始数据"
            }
        }

        // 标签页内容
        StackLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            currentIndex: tabBar.currentIndex

            // 响应头标签页
            ScrollView {
                clip: true
                ScrollBar.vertical.policy: ScrollBar.AlwaysOn

                TextArea {
                    id: headersTextArea
                    text: responseHeaders
                    font.family: "Consolas, 'Courier New', monospace"
                    font.pixelSize: 12
                    readOnly: true
                    wrapMode: Text.Wrap
                    selectByMouse: true
                    background: Rectangle {
                        color: "#ffffff"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 4
                    }
                    padding: 10
                }
            }

            // 响应体标签页
            ScrollView {
                clip: true
                ScrollBar.vertical.policy: ScrollBar.AlwaysOn

                TextArea {
                    id: bodyTextArea
                    text: formatJson(responseBody)
                    font.family: "Consolas, 'Courier New', monospace"
                    font.pixelSize: 12
                    readOnly: true
                    wrapMode: Text.Wrap
                    selectByMouse: true
                    background: Rectangle {
                        color: "#ffffff"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 4
                    }
                    padding: 10
                }
            }

            // 原始数据标签页
            ScrollView {
                clip: true
                ScrollBar.vertical.policy: ScrollBar.AlwaysOn

                TextArea {
                    id: rawTextArea
                    text: formatRawData()
                    font.family: "Consolas, 'Courier New', monospace"
                    font.pixelSize: 12
                    readOnly: true
                    wrapMode: Text.Wrap
                    selectByMouse: true
                    background: Rectangle {
                        color: "#ffffff"
                        border.color: "#e0e0e0"
                        border.width: 1
                        radius: 4
                    }
                    padding: 10
                }
            }
        }

        // 控制按钮
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Button {
                text: "📋 复制"
                onClicked: copyResponse()
                Layout.fillWidth: true
            }

            Button {
                text: "🔍 搜索"
                onClicked: searchInResponse()
                Layout.fillWidth: true
            }

            Button {
                text: "🔄 刷新"
                onClicked: refreshResponse()
                Layout.fillWidth: true
            }

            CheckBox {
                id: wordWrapCheck
                text: "自动换行"
                checked: true
                onCheckedChanged: {
                    headersTextArea.wrapMode = checked ? Text.Wrap : Text.NoWrap
                    bodyTextArea.wrapMode = checked ? Text.Wrap : Text.NoWrap
                    rawTextArea.wrapMode = checked ? Text.Wrap : Text.NoWrap
                }
                Layout.fillWidth: true
            }
        }
    }

    // 格式化JSON
    function formatJson(jsonString) {
        try {
            var jsonObj = JSON.parse(jsonString)
            return JSON.stringify(jsonObj, null, 2)
        } catch (e) {
            return jsonString // 不是JSON，返回原始文本
        }
    }

    // 格式化原始数据
    function formatRawData() {
        return "HTTP/1.1 " + statusCode + " " + statusText + "\n" +
               responseHeaders + "\n\n" +
               responseBody
    }

    // 格式化文件大小
    function formatSize(bytes) {
        if (bytes < 1024) return bytes + " B"
        if (bytes < 1024 * 1024) return (bytes / 1024).toFixed(2) + " KB"
        return (bytes / (1024 * 1024)).toFixed(2) + " MB"
    }

    // 复制到剪贴板
    function copyResponse() {
        var textToCopy = ""
        switch(tabBar.currentIndex) {
            case 0: textToCopy = responseHeaders; break
            case 1: textToCopy = responseBody; break
            case 2: textToCopy = formatRawData(); break
        }
        console.log("复制到剪贴板: " + textToCopy.substring(0, 50) + "...")
        // 实现复制到剪贴板逻辑
    }

    // 搜索响应内容
    function searchInResponse() {
        console.log("搜索响应内容")
        // 实现搜索逻辑
    }

    // 刷新响应
    function refreshResponse() {
        console.log("刷新响应")
        // 实现刷新逻辑
    }
}