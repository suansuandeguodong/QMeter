#include "RequestEngine.h"

QScopedPointer<RequestEngine> RequestEngine::s_instance;

RequestEngine::RequestEngine(QObject* parent) : QObject(parent)
{
    m_manager.reset(new QNetworkAccessManager(this));
}

RequestEngine::~RequestEngine()
{
}

RequestEngine* RequestEngine::instance()
{
    if (s_instance.isNull()) {
        s_instance.reset(new RequestEngine());
    }
    return s_instance.data();
}

QNetworkAccessManager* RequestEngine::manager()
{
    return m_manager.data();
}