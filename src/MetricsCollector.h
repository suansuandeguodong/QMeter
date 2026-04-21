#ifndef METRICSCOLLECTOR_H
#define METRICSCOLLECTOR_H

#include <QObject>
#include <atomic>
#include <chrono>
#include <vector>

class MetricsCollector : public QObject
{
    Q_OBJECT
    Q_PROPERTY(double qps READ qps NOTIFY statsUpdated)
    Q_PROPERTY(int successCount READ successCount NOTIFY statsUpdated)
    Q_PROPERTY(int failedCount READ failedCount NOTIFY statsUpdated)
    Q_PROPERTY(double avgLatency READ avgLatency NOTIFY statsUpdated)
    Q_PROPERTY(double p95Latency READ p95Latency NOTIFY statsUpdated)
    Q_PROPERTY(double p99Latency READ p99Latency NOTIFY statsUpdated)
public:
    static MetricsCollector* instance();

    void recordRequest(bool success, std::chrono::microseconds duration);
    void reset();

    double qps() const { return m_qps; }
    int successCount() const { return m_successCount.load(std::memory_order_relaxed); }
    int failedCount() const { return m_failedCount.load(std::memory_order_relaxed); }
    double avgLatency() const { return m_avgLatency; }
    double p95Latency() const { return m_p95Latency; }
    double p99Latency() const { return m_p99Latency; }

    ~MetricsCollector();

signals:
    void statsUpdated();

private:
    explicit MetricsCollector(QObject *parent = nullptr);
    void calculateStats();

    std::atomic<int64_t> m_totalRequests{0};
    std::atomic<int64_t> m_successCount{0};
    std::atomic<int64_t> m_failedCount{0};
    std::atomic<int64_t> m_totalDuration{0}; // microseconds
    std::vector<std::chrono::microseconds> m_recentDurations; // 简化实现，实际需要更复杂的数据结构

    double m_qps = 0.0;
    double m_avgLatency = 0.0;
    double m_p95Latency = 0.0;
    double m_p99Latency = 0.0;

    static QScopedPointer<MetricsCollector> s_instance;
};

#endif // METRICSCOLLECTOR_H