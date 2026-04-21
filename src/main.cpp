#include <QApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QtQuickControls2/QQuickStyle>
#include <QDebug>
#include <QDir>
#include <QFile>
#include "WorkerPool.h"
#include "MetricsCollector.h"
#include "RequestEngine.h"

int main(int argc, char *argv[]) {
    // 🔴 断点1: 程序入口
    QApplication app(argc, argv);

    // 设置应用程序属性
    app.setOrganizationName("QMeter");
    app.setApplicationName("QMeter");
    app.setApplicationVersion("1.0.0");

    // 使用默认样式
    QQuickStyle::setStyle("Default");

    // 🔴 断点2: 注册QML单例之前
    // 注册单例类型到 QML
    qmlRegisterSingletonInstance<WorkerPool>("QMeter.Core", 1, 0, "WorkerPool", WorkerPool::instance());
    qmlRegisterSingletonInstance<MetricsCollector>("QMeter.Core", 1, 0, "MetricsCollector", MetricsCollector::instance());
    qmlRegisterSingletonInstance<RequestEngine>("QMeter.Core", 1, 0, "RequestEngine", RequestEngine::instance());

    QQmlApplicationEngine engine;
    
    // 添加QML导入路径
    engine.addImportPath(QDir::currentPath() + "/QMeter");
    engine.addImportPath(QDir::currentPath());
    
    // 添加Qt安装目录的QML路径
    // QString qtQmlPath = "F:/QT/6.7.3/msvc2022_64/qml";
    // engine.addImportPath(qtQmlPath);
    // qDebug() << "Added Qt QML path:" << qtQmlPath;
    
    // 🔴 断点3: 调试信息输出前
    // 调试信息
    qDebug() << "Current directory:" << QDir::currentPath();
    qDebug() << "Import paths:" << engine.importPathList();
    
    // 加载QML
    const QUrl url(QStringLiteral("qrc:/QMeter/qml/Main.qml"));
    qDebug() << "Loading QML from:" << url;
    
    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreated,
        &app,
        [url](QObject *obj, const QUrl &objUrl) {
            if (!obj && url == objUrl) {
                qCritical() << "Failed to load QML:" << url;
                QCoreApplication::exit(-1);
            } else if (obj) {
                qDebug() << "QML loaded successfully!";
            }
        },
        Qt::QueuedConnection
    );
    
    // 🔴 断点4: 加载QML之前
    engine.load(url);

    // 🔴 断点5: 进入事件循环之前
    return app.exec();
}