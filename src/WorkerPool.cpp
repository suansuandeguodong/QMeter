#include "WorkerPool.h"
#include "HttpTask.h"
#include "MetricsCollector.h"
#include <QTimer>
#include <QDebug>

QScopedPointer<WorkerPool> WorkerPool::s_instance;

WorkerPool::WorkerPool(QObject *parent)
    : QObject(parent)
{
    m_threadPool.setMaxThreadCount(QThread::idealThreadCount() * 2);
}

WorkerPool::~WorkerPool()
{
    stopTest();
}

WorkerPool* WorkerPool::instance()
{
    if (s_instance.isNull()) {
        s_instance.reset(new WorkerPool());
    }
    return s_instance.data();
}

void WorkerPool::startTest(const QList<QNetworkRequest> &requests, int concurrency)
{
    if (m_running) {
        stopTest();
    }

    m_requests = requests;
    m_concurrency = concurrency;
    m_currentIndex = 0;
    m_running = true;
    MetricsCollector::instance()->reset();

    startNextBatch();
}

void WorkerPool::startTestUrls(const QStringList &urls, int concurrency)
{
    if (m_running) {
        stopTest();
    }

    m_requests.clear();
    for (const QString &url : urls) {
        QUrl qurl(url);
        if (qurl.isValid()) {
            QNetworkRequest req(qurl);
            m_requests.append(req);
        } else {
            qWarning() << "Invalid URL:" << url;
        }
    }
    
    m_concurrency = concurrency;
    m_currentIndex = 0;
    m_running = true;
    MetricsCollector::instance()->reset();

    startNextBatch();
}

void WorkerPool::stopTest()
{
    if (!m_running) return;

    m_running = false;
    m_threadPool.clear();
    for (HttpTask* task : m_activeTasks) {
        task->disconnect();
        delete task;
    }
    m_activeTasks.clear();
    m_requests.clear();
    emit allTasksCompleted();
}

void WorkerPool::startNextBatch()
{
    if (!m_running) return;

    while (m_activeTasks.size() < m_concurrency && m_currentIndex < m_requests.size()) {
        HttpTask* task = new HttpTask(m_requests[m_currentIndex], this);
        connect(task, &HttpTask::requestFinished, this, &WorkerPool::onTaskFinished);
        m_activeTasks.append(task);
        m_threadPool.start(task);
        m_currentIndex++;
        emit taskStarted();
    }

    if (m_currentIndex >= m_requests.size() && m_activeTasks.isEmpty()) {
        m_running = false;
        emit allTasksCompleted();
    }
}

void WorkerPool::onTaskFinished(bool success, std::chrono::microseconds duration)
{
    Q_UNUSED(success);
    Q_UNUSED(duration);

    HttpTask* task = qobject_cast<HttpTask*>(sender());
    if (task) {
        m_activeTasks.removeOne(task);
        task->deleteLater();
    }

    emit taskFinished();

    // 延迟一点再启动下一批，避免瞬间大量创建任务
    QTimer::singleShot(10, this, &WorkerPool::startNextBatch);
}