#include "PostmanParser.h"
#include <QFile>
#include <QJsonDocument>
#include <QJsonArray>
#include <QJsonObject>
#include <QDebug>

QList<QNetworkRequest> PostmanParser::parse(const QString &filePath)
{
    QList<QNetworkRequest> requests;

    QFile file(filePath);
    if (!file.open(QIODevice::ReadOnly)) {
        qWarning() << "Cannot open file:" << filePath;
        return requests;
    }

    QByteArray data = file.readAll();
    QJsonDocument doc = QJsonDocument::fromJson(data);
    if (doc.isNull()) {
        qWarning() << "Invalid JSON";
        return requests;
    }

    QJsonObject root = doc.object();
    if (!root.contains("item")) {
        qWarning() << "No 'item' field";
        return requests;
    }

    // 简化解析：只处理第一层item
    QJsonArray items = root["item"].toArray();
    for (const QJsonValue &item : items) {
        QJsonObject itemObj = item.toObject();
        if (itemObj.contains("request")) {
            QJsonObject requestObj = itemObj["request"].toObject();
            QJsonObject urlObj = requestObj["url"].toObject();
            QString urlStr;
            if (urlObj.contains("raw")) {
                urlStr = urlObj["raw"].toString();
            }
            QString method = requestObj["method"].toString("GET");
            if (!urlStr.isEmpty()) {
                QUrl url(urlStr);
                QNetworkRequest req(url);
                requests.append(req);
            }
        }
    }

    return requests;
}