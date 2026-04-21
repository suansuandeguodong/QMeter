#include "ReportGenerator.h"
#include <QFile>
#include <QTextStream>
#include <QDateTime>

bool ReportGenerator::generate(const QString &filePath, const TestSummary &summary)
{
    QFile file(filePath);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Text)) {
        return false;
    }

    QTextStream out(&file);
#if QT_VERSION < QT_VERSION_CHECK(6, 0, 0)
    out.setCodec("UTF-8");
#else
    out.setEncoding(QStringConverter::Utf8);
#endif

    out << "<!DOCTYPE html>\n";
    out << "<html lang=\"en\">\n";
    out << "<head>\n";
    out << "    <meta charset=\"UTF-8\">\n";
    out << "    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1.0\">\n";
    out << "    <title>QMeter Test Report</title>\n";
    out << "    <style>\n";
    out << "        body { font-family: Arial, sans-serif; margin: 20px; background-color: #f5f5f5; }\n";
    out << "        .container { max-width: 1200px; margin: 0 auto; background-color: #fff; padding: 20px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }\n";
    out << "        .header { border-bottom: 2px solid #3498db; padding-bottom: 10px; margin-bottom: 20px; }\n";
    out << "        h1 { color: #2c3e50; margin-bottom: 5px; }\n";
    out << "        .summary { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 15px; margin-bottom: 30px; }\n";
    out << "        .card { background-color: #f8f9fa; border-radius: 6px; padding: 15px; border-left: 4px solid #3498db; }\n";
    out << "        .card h3 { margin-top: 0; color: #2c3e50; }\n";
    out << "        .metric { font-size: 24px; font-weight: bold; color: #3498db; }\n";
    out << "        .label { font-size: 14px; color: #7f8c8d; }\n";
    out << "        .success { color: #27ae60; }\n";
    out << "        .warning { color: #f39c12; }\n";
    out << "        .error { color: #e74c3c; }\n";
    out << "        .table { width: 100%; border-collapse: collapse; margin-top: 20px; }\n";
    out << "        .table th, .table td { border: 1px solid #ddd; padding: 10px; text-align: left; }\n";
    out << "        .table th { background-color: #f8f9fa; }\n";
    out << "        .footer { margin-top: 30px; text-align: center; color: #7f8c8d; font-size: 12px; }\n";
    out << "    </style>\n";
    out << "</head>\n";
    out << "<body>\n";
    out << "    <div class=\"container\">\n";
    out << "        <div class=\"header\">\n";
    out << "            <h1>📊 QMeter Test Report</h1>\n";
    out << "            <p>Generated on " << QDateTime::currentDateTime().toString("yyyy-MM-dd HH:mm:ss") << "</p>\n";
    out << "        </div>\n";
    out << "        \n";
    out << "        <div class=\"summary\">\n";
    out << "            <div class=\"card\">\n";
    out << "                <h3>📈 Total Requests</h3>\n";
    out << "                <div class=\"metric\">" << summary.totalRequests << "</div>\n";
    out << "                <div class=\"label\">Requests processed</div>\n";
    out << "            </div>\n";
    out << "            \n";
    out << "            <div class=\"card\">\n";
    out << "                <h3>✅ Success Rate</h3>\n";
    out << "                <div class=\"metric success\">" << QString::number(summary.successRate * 100, 'f', 2) << "%</div>\n";
    out << "                <div class=\"label\">" << summary.successCount << " successful / " << summary.failedCount << " failed</div>\n";
    out << "            </div>\n";
    out << "            \n";
    out << "            <div class=\"card\">\n";
    out << "                <h3>⚡ Average QPS</h3>\n";
    out << "                <div class=\"metric\">" << QString::number(summary.avgQps, 'f', 2) << "</div>\n";
    out << "                <div class=\"label\">Requests per second</div>\n";
    out << "            </div>\n";
    out << "            \n";
    out << "            <div class=\"card\">\n";
    out << "                <h3>⏱️ Avg Latency</h3>\n";
    out << "                <div class=\"metric\">" << QString::number(summary.avgLatency, 'f', 2) << " ms</div>\n";
    out << "                <div class=\"label\">Response time</div>\n";
    out << "            </div>\n";
    out << "        </div>\n";
    out << "        \n";
    out << "        <h2>Percentile Latency</h2>\n";
    out << "        <div class=\"summary\">\n";
    out << "            <div class=\"card\">\n";
    out << "                <h3>P50</h3>\n";
    out << "                <div class=\"metric\">" << QString::number(summary.p50Latency, 'f', 2) << " ms</div>\n";
    out << "                <div class=\"label\">Median latency</div>\n";
    out << "            </div>\n";
    out << "            \n";
    out << "            <div class=\"card\">\n";
    out << "                <h3>P95</h3>\n";
    out << "                <div class=\"metric warning\">" << QString::number(summary.p95Latency, 'f', 2) << " ms</div>\n";
    out << "                <div class=\"label\">95% of requests faster</div>\n";
    out << "            </div>\n";
    out << "            \n";
    out << "            <div class=\"card\">\n";
    out << "                <h3>P99</h3>\n";
    out << "                <div class=\"metric error\">" << QString::number(summary.p99Latency, 'f', 2) << " ms</div>\n";
    out << "                <div class=\"label\">99% of requests faster</div>\n";
    out << "            </div>\n";
    out << "            \n";
    out << "            <div class=\"card\">\n";
    out << "                <h3>⏰ Duration</h3>\n";
    out << "                <div class=\"metric\">" << QString::number(summary.duration / 1000.0, 'f', 2) << " s</div>\n";
    out << "                <div class=\"label\">Test duration</div>\n";
    out << "            </div>\n";
    out << "        </div>\n";
    out << "        \n";
    out << "        <h2>Test Details</h2>\n";
    out << "        <table class=\"table\">\n";
    out << "            <tr>\n";
    out << "                <th>Parameter</th>\n";
    out << "                <th>Value</th>\n";
    out << "            </tr>\n";
    out << "            <tr>\n";
    out << "                <td>Start Time</td>\n";
    out << "                <td>" << summary.startTime.toString("yyyy-MM-dd HH:mm:ss") << "</td>\n";
    out << "            </tr>\n";
    out << "            <tr>\n";
    out << "                <td>End Time</td>\n";
    out << "                <td>" << summary.endTime.toString("yyyy-MM-dd HH:mm:ss") << "</td>\n";
    out << "            </tr>\n";
    out << "            <tr>\n";
    out << "                <td>Concurrency</td>\n";
    out << "                <td>" << summary.concurrency << "</td>\n";
    out << "            </tr>\n";
    out << "            <tr>\n";
    out << "                <td>Total Duration</td>\n";
    out << "                <td>" << QString::number(summary.duration / 1000.0, 'f', 2) << " seconds</td>\n";
    out << "            </tr>\n";
    out << "            <tr>\n";
    out << "                <td>Total Data Transferred</td>\n";
    out << "                <td>" << QString::number(summary.totalBytes / (1024.0 * 1024.0), 'f', 2) << " MB</td>\n";
    out << "            </tr>\n";
    out << "        </table>\n";
    out << "        \n";
    out << "        <div class=\"footer\">\n";
    out << "            <p>Report generated by QMeter - HTTP Load Testing Tool</p>\n";
    out << "            <p>© 2024 QMeter Project. All rights reserved.</p>\n";
    out << "        </div>\n";
    out << "    </div>\n";
    out << "</body>\n";
    out << "</html>\n";

    return file.flush();
}