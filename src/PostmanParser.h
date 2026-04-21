#ifndef POSTMANPARSER_H
#define POSTMANPARSER_H

#include <QList>
#include <QNetworkRequest>

class PostmanParser
{
public:
    static QList<QNetworkRequest> parse(const QString &filePath);
};

#endif // POSTMANPARSER_H