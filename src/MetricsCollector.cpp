#include "MetricsCollector.h"
#include <QTimer>
#include <algorithm>

QScopedPointer<MetricsCollector> MetricsCollector::s_instance;

MetricsCollector::MetricsCollector(QObject *parent)
    : QObject(parent)
{
    m_recentDurations.reserve(10000);
    QTimer* timer = new QTimer(this);
    connect(timer, &QTimer::timeout, this, &MetricsCollector::calculateStats);
    timer->start(1000); // 每秒计算一次统计
}

MetricsCollector::~MetricsCollector()
{
}

MetricsCollector* MetricsCollector::instance()
{
    if (s_instance.isNull()) {
        s_instance.reset(new MetricsCollector());
    }
    return s_instance.data();
}

void MetricsCollector::recordRequest(bool success, std::chrono::microseconds duration)
{
    m_totalRequests.fetch_add(1, std::memory_order_relaxed);
    if (success) {
        m_successCount.fetch_add(1, std::memory_order_relaxed);
    } else {
        m_failedCount.fetch_add(1, std::memory_order_relaxed);
    }
    m_totalDuration.fetch_add(duration.count(), std::memory_order_relaxed);
    m_recentDurations.push_back(duration);
    if (m_recentDurations.size() > 10000) {
        m_recentDurations.erase(m_recentDurations.begin(), m_recentDurations.begin() + 5000);
    }
}

void MetricsCollector::reset()
{
    m_totalRequests = 0;
    m_successCount = 0;
    m_failedCount = 0;
    m_totalDuration = 0;
    m_recentDurations.clear();
    m_qps = 0.0;
    m_avgLatency = 0.0;
    m_p95Latency = 0.0;
    m_p99Latency = 0.0;
    emit statsUpdated();
}

void MetricsCollector::calculateStats()
{
    int64_t total = m_totalRequests.load(std::memory_order_relaxed);
    int64_t success = m_successCount.load(std::memory_order_relaxed);
    int64_t failed = m_failedCount.load(std::memory_order_relaxed);
    int64_t duration = m_totalDuration.load(std::memory_order_relaxed);

    // 计算QPS（每秒请求数） - 这里简化，使用最近一秒的请求数
    static int64_t lastTotal = 0;
    int64_t newRequests = total - lastTotal;
    m_qps = newRequests; // 因为定时器是1秒，所以newRequests就是QPS
    lastTotal = total;

    // 计算平均延迟
    if (total > 0) {
        m_avgLatency = duration / 1000.0 / total; // 微秒转毫秒
    } else {
        m_avgLatency = 0.0;
    }

    // 计算百分位数（简化实现）
    if (!m_recentDurations.empty()) {
        std::vector<std::chrono::microseconds> sorted = m_recentDurations;
        std::sort(sorted.begin(), sorted.end(),
                  [](const std::chrono::microseconds &a, const std::chrono::microseconds &b) {
                      return a < b;
                  });
        size_t p95_idx = static_cast<size_t>(sorted.size() * 0.95);
        size_t p99_idx = static_cast<size_t>(sorted.size() * 0.99);
        if (p95_idx >= sorted.size()) p95_idx = sorted.size() - 1;
        if (p99_idx >= sorted.size()) p99_idx = sorted.size() - 1;
        m_p95Latency = sorted[p95_idx].count() / 1000.0;
        m_p99Latency = sorted[p99_idx].count() / 1000.0;
    } else {
        m_p95Latency = 0.0;
        m_p99Latency = 0.0;
    }

    emit statsUpdated();
}