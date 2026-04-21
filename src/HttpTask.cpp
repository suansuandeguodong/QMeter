#include "HttpTask.h"
#include "MetricsCollector.h"
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QElapsedTimer>
#include <QEventLoop>
#include <QDebug>

HttpTask::HttpTask(const QNetworkRequest &request, QObject *parent)
    : QObject(parent)
    , m_request(request)
{
    setAutoDelete(false);
}

void HttpTask::run()
{
    QNetworkAccessManager nam;
    QElapsedTimer timer;
    timer.start();

    QNetworkReply *reply = nam.get(m_request);
    
    QEventLoop loop;
    QObject::connect(reply, &QNetworkReply::finished, &loop, &QEventLoop::quit);
    loop.exec();

    qint64 elapsed = timer.elapsed();
    bool success = (reply->error() == QNetworkReply::NoError);
    
    MetricsCollector::instance()->recordRequest(success, std::chrono::microseconds(elapsed * 1000));

    emit requestFinished(success, std::chrono::microseconds(elapsed * 1000));

    reply->deleteLater();
}