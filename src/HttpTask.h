#ifndef HTTPTASK_H
#define HTTPTASK_H

#include <QObject>
#include <QRunnable>
#include <QNetworkRequest>
#include <chrono>

class HttpTask : public QObject, public QRunnable
{
    Q_OBJECT
public:
    explicit HttpTask(const QNetworkRequest &request, QObject *parent = nullptr);
    void run() override;

signals:
    void requestFinished(bool success, std::chrono::microseconds duration);

private:
    QNetworkRequest m_request;
};

#endif // HTTPTASK_H