#ifndef REQUESTENGINE_H
#define REQUESTENGINE_H

#include <QObject>
#include <QNetworkAccessManager>
#include <QScopedPointer>

class RequestEngine : public QObject
{
    Q_OBJECT
public:
    static RequestEngine* instance();

    QNetworkAccessManager* manager();

    ~RequestEngine();

private:
    explicit RequestEngine(QObject* parent = nullptr);

    QScopedPointer<QNetworkAccessManager> m_manager;

    static QScopedPointer<RequestEngine> s_instance;
};

#endif // REQUESTENGINE_H