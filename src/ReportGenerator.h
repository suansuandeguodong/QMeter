#ifndef REPORTGENERATOR_H
#define REPORTGENERATOR_H

#include <QString>
#include <QDateTime>
#include <QVector>

struct TestSummary
{
    QDateTime startTime;
    QDateTime endTime;
    int totalRequests = 0;
    int successCount = 0;
    int failedCount = 0;
    double avgLatency = 0.0;
    double p50Latency = 0.0;
    double p95Latency = 0.0;
    double p99Latency = 0.0;
    double avgQps = 0.0;
    double successRate = 0.0;
    qint64 duration = 0; // milliseconds
    int concurrency = 1;
    qint64 totalBytes = 0;
    double maxQps = 0.0;
    QVector<double> qpsSamples;
    QVector<double> latencySamples;
};

class ReportGenerator
{
public:
    static bool generate(const QString &filePath, const TestSummary &summary);
};

#endif // REPORTGENERATOR_H