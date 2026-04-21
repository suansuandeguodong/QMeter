import QtQuick 2.15
import QtCharts 2.15

ChartView {
    id: chart
    antialiasing: true
    backgroundColor: "#ffffff"
    legend.visible: true
    legend.alignment: Qt.AlignBottom
    legend.labelColor: "#2c3e50"
    legend.font.pixelSize: 11

    // 公共属性
    property string chartTitle: "Chart"
    property var dataSeries: []
    property int maxDataPoints: 60

    // 内部属性
    property var seriesMap: {}
    property int currentTimeIndex: 0

    // 初始化
    Component.onCompleted: {
        initializeChart()
    }

    // 初始化图表
    function initializeChart() {
        // 清除现有系列
        removeAllSeries()
        seriesMap = {}

        // 创建系列
        if (dataSeries && dataSeries.length > 0) {
            for (var i = 0; i < dataSeries.length; i++) {
                var seriesInfo = dataSeries[i]
                if (seriesInfo && seriesInfo.name && seriesInfo.color) {
                    var lineSeries = createSeries(ChartView.SeriesTypeLine, seriesInfo.name, axisX, axisY)
                    lineSeries.color = seriesInfo.color
                    lineSeries.width = seriesInfo.width || 2
                    if (seriesInfo.style === "dashed") {
                        lineSeries.style = Qt.DashLine
                    }
                    seriesMap[seriesInfo.name] = lineSeries
                }
            }
        }
    }

    // 添加数据点
    function addDataPoint(name, value) {
        var series = seriesMap[name]
        if (series) {
            if (series.count >= maxDataPoints) {
                series.remove(0)
            }
            series.append(currentTimeIndex, value)
        }
    }

    // 批量添加数据
    function addDataPoints(data) {
        if (data && typeof data === 'object') {
            for (var name in data) {
                if (data.hasOwnProperty(name)) {
                    addDataPoint(name, data[name])
                }
            }
            currentTimeIndex++
            
            // 限制X轴范围
            if (currentTimeIndex > maxDataPoints) {
                axisX.min = currentTimeIndex - maxDataPoints
                axisX.max = currentTimeIndex
            } else {
                axisX.min = 0
                axisX.max = Math.max(maxDataPoints, currentTimeIndex + 1)
            }
        }
    }

    // 清除所有数据
    function clearData() {
        for (var name in seriesMap) {
            if (seriesMap.hasOwnProperty(name)) {
                var series = seriesMap[name]
                series.clear()
            }
        }
        currentTimeIndex = 0
    }

    // 更新系列颜色
    function updateSeriesColor(name, color) {
        var series = seriesMap[name]
        if (series) {
            series.color = color
        }
    }

    // 更新标题
    function updateTitle(newTitle) {
        chartTitle = newTitle
    }
}