#ifndef WORKERPOOL_H
#define WORKERPOOL_H

#include <QObject>
#include <QThreadPool>
#include <QList>
#include <QNetworkRequest>

class HttpTask;

class WorkerPool : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool isRunning READ isRunning NOTIFY runningChanged)
public:
    static WorkerPool* instance();

    Q_INVOKABLE void startTest(const QList<QNetworkRequest> &requests, int concurrency);
    Q_INVOKABLE void startTestUrls(const QStringList &urls, int concurrency);
    Q_INVOKABLE void stopTest();

    bool isRunning() const { return m_running; }

    ~WorkerPool();

signals:
    void taskStarted();
    void taskFinished();
    void allTasksCompleted();
    void runningChanged();

private:
    explicit WorkerPool(QObject *parent = nullptr);

    void startNextBatch();
    void onTaskFinished(bool success, std::chrono::microseconds duration);

    QThreadPool m_threadPool;
    QList<QNetworkRequest> m_requests;
    QList<HttpTask*> m_activeTasks;
    int m_concurrency = 1;
    int m_currentIndex = 0;
    bool m_running = false;
    static QScopedPointer<WorkerPool> s_instance;
};

#endif // WORKERPOOL_H