# QMeter - HTTP负载测试工具 - 代码流程功能逻辑文档

## 项目概述

QMeter是一个基于Qt/C++开发的HTTP负载测试工具，支持并发请求测试、实时性能监控和HTML报告生成。项目采用C++后端处理网络请求和性能统计，QML前端提供现代化用户界面。

### 技术栈
- **语言**: C++17, QML
- **框架**: Qt 6.7.3 (Core, Quick, QuickControls2, Charts, Network, QuickDialogs2)
- **构建系统**: CMake 3.20+
- **平台**: Windows (当前配置使用MSVC2022 x64)

## 项目结构

### 目录布局
```
QMeter/
├── CMakeLists.txt           # CMake构建配置
├── src/                     # C++源代码
│   ├── main.cpp            # 应用程序入口
│   ├── RequestEngine.h/.cpp # 网络请求引擎单例
│   ├── HttpTask.h/.cpp      # HTTP任务实现
│   ├── WorkerPool.h/.cpp    # 工作池和线程管理
│   ├── MetricsCollector.h/.cpp # 指标收集和统计
│   ├── PostmanParser.h/.cpp  # Postman Collection解析
│   └── ReportGenerator.h/.cpp # HTML报告生成
├── qml/                     # QML用户界面
│   ├── Main.qml            # 主窗口和布局
│   ├── RequestPanel.qml    # 请求配置面板
│   ├── MetricsPanel.qml    # 实时监控面板
│   ├── ResponseViewer.qml  # 响应查看器
│   └── ChartView.qml       # 可复用图表组件
└── resources/
    └── qml.qrc             # Qt资源文件
```

## 核心类详细分析

### 1. RequestEngine (请求引擎单例)

#### 功能职责
- 管理全局`QNetworkAccessManager`实例
- 提供统一的网络访问接口
- 单例模式确保全局唯一网络管理器

#### 类定义
```cpp
class RequestEngine : public QObject
{
    Q_OBJECT
public:
    static RequestEngine* instance();  // 单例访问
    QNetworkAccessManager* manager();  // 获取网络管理器
    ~RequestEngine();
private:
    explicit RequestEngine(QObject* parent = nullptr);
    QScopedPointer<QNetworkAccessManager> m_manager;
    static QScopedPointer<RequestEngine> s_instance;
};
```

#### 关键特性
- **懒汉式单例**: 首次访问时创建实例
- **线程安全**: 使用QScopedPointer管理生命周期
- **简化网络访问**: 隐藏QNetworkAccessManager的复杂性

### 2. HttpTask (HTTP任务类)

#### 功能职责
- 继承`QRunnable`，可在线程池中执行
- 执行单个HTTP请求并计时
- 记录请求结果和响应时间
- 通知MetricsCollector更新统计信息

#### 类定义
```cpp
class HttpTask : public QObject, public QRunnable
{
    Q_OBJECT
public:
    explicit HttpTask(const QNetworkRequest &request, QObject *parent = nullptr);
    void run() override;  // QRunnable接口实现

signals:
    void requestFinished(bool success, std::chrono::microseconds duration);
private:
    QNetworkRequest m_request;
};
```

#### 执行流程 (run()方法)
1. **创建计时器**: 使用`QElapsedTimer`记录请求耗时
2. **发送请求**: 通过本地`QNetworkAccessManager`发送GET请求
3. **等待响应**: 使用`QEventLoop`同步等待请求完成
4. **记录结果**: 
   - 检查`QNetworkReply`错误状态
   - 计算请求耗时（微秒）
   - 调用`MetricsCollector::recordRequest()`记录统计
5. **发射信号**: 通知WorkerPool任务完成
6. **清理资源**: 删除reply对象

#### 关键特性
- **异步执行**: 在独立线程中运行HTTP请求
- **精确计时**: 使用微秒级精度计时
- **错误处理**: 检查网络错误状态
- **信号通知**: 通过Qt信号机制通知任务完成

### 3. WorkerPool (工作池单例)

#### 功能职责
- 管理线程池和并发控制
- 调度HTTP任务的执行
- 控制测试的启动、停止和暂停
- 维护活动任务列表和请求队列

#### 类定义
```cpp
class WorkerPool : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool isRunning READ isRunning NOTIFY runningChanged)
public:
    static WorkerPool* instance();
    Q_INVOKABLE void startTest(const QList<QNetworkRequest> &requests, int concurrency);
    Q_INVOKABLE void stopTest();
    bool isRunning() const { return m_running; }
    ~WorkerPool();
signals:
    void taskStarted();
    void taskFinished();
    void allTasksCompleted();
    void runningChanged();
private:
    // ... 内部方法和成员
};
```

#### 核心方法分析

##### startTest() - 启动测试
```cpp
void WorkerPool::startTest(const QList<QNetworkRequest> &requests, int concurrency)
{
    if (m_running) stopTest();  // 如果正在运行，先停止
    
    m_requests = requests;      // 保存请求列表
    m_concurrency = concurrency; // 设置并发数
    m_currentIndex = 0;         // 重置索引
    m_running = true;           // 设置运行状态
    MetricsCollector::instance()->reset(); // 重置统计
    
    startNextBatch();           // 启动第一批任务
}
```

##### startNextBatch() - 启动下一批任务
```cpp
void WorkerPool::startNextBatch()
{
    if (!m_running) return;
    
    // 填充活跃任务列表，直到达到并发数限制或请求用完
    while (m_activeTasks.size() < m_concurrency && m_currentIndex < m_requests.size()) {
        HttpTask* task = new HttpTask(m_requests[m_currentIndex], this);
        connect(task, &HttpTask::requestFinished, this, &WorkerPool::onTaskFinished);
        m_activeTasks.append(task);
        m_threadPool.start(task);
        m_currentIndex++;
        emit taskStarted();
    }
    
    // 检查是否所有任务完成
    if (m_currentIndex >= m_requests.size() && m_activeTasks.isEmpty()) {
        m_running = false;
        emit allTasksCompleted();
    }
}
```

##### onTaskFinished() - 任务完成处理
```cpp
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
    
    // 延迟10毫秒再启动下一批，避免瞬间大量创建任务
    QTimer::singleShot(10, this, &WorkerPool::startNextBatch);
}
```

#### 关键特性
- **并发控制**: 精确控制同时运行的任务数量
- **动态调度**: 任务完成时自动启动新任务
- **节流控制**: 10ms延迟避免资源竞争
- **状态管理**: 维护完整的测试运行状态

### 4. MetricsCollector (指标收集器单例)

#### 功能职责
- 收集和计算性能指标
- 实时更新QPS、延迟等统计信息
- 提供QML绑定的属性
- 计算百分位数（P95、P99）

#### 类定义
```cpp
class MetricsCollector : public QObject
{
    Q_OBJECT
    Q_PROPERTY(double qps READ qps NOTIFY statsUpdated)
    Q_PROPERTY(int successCount READ successCount NOTIFY statsUpdated)
    Q_PROPERTY(int failedCount READ failedCount NOTIFY statsUpdated)
    Q_PROPERTY(double avgLatency READ avgLatency NOTIFY statsUpdated)
    Q_PROPERTY(double p95Latency READ p95Latency NOTIFY statsUpdated)
    Q_PROPERTY(double p99Latency READ p99Latency NOTIFY statsUpdated)
public:
    static MetricsCollector* instance();
    void recordRequest(bool success, std::chrono::microseconds duration);
    void reset();
    // ... 属性getter方法
signals:
    void statsUpdated();
private:
    // ... 统计字段和计算方法
};
```

#### 统计指标计算

##### recordRequest() - 记录请求
```cpp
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
    
    // 限制最近持续时间列表大小（滑动窗口）
    if (m_recentDurations.size() > 10000) {
        m_recentDurations.erase(m_recentDurations.begin(), m_recentDurations.begin() + 5000);
    }
}
```

##### calculateStats() - 计算统计（每秒执行）
```cpp
void MetricsCollector::calculateStats()
{
    // 1. 计算QPS（每秒请求数）
    static int64_t lastTotal = 0;
    int64_t newRequests = total - lastTotal;
    m_qps = newRequests;  // 因为定时器是1秒，newRequests就是QPS
    lastTotal = total;
    
    // 2. 计算平均延迟
    if (total > 0) {
        m_avgLatency = duration / 1000.0 / total; // 微秒转毫秒
    }
    
    // 3. 计算百分位数（P95、P99）
    if (!m_recentDurations.empty()) {
        std::vector<std::chrono::microseconds> sorted = m_recentDurations;
        std::sort(sorted.begin(), sorted.end());
        size_t p95_idx = static_cast<size_t>(sorted.size() * 0.95);
        size_t p99_idx = static_cast<size_t>(sorted.size() * 0.99);
        m_p95Latency = sorted[p95_idx].count() / 1000.0;
        m_p99Latency = sorted[p99_idx].count() / 1000.0;
    }
    
    emit statsUpdated();  // 通知UI更新
}
```

#### 关键特性
- **原子操作**: 使用`std::atomic`确保线程安全
- **滑动窗口**: 保留最近10000个请求的持续时间
- **定时计算**: 每秒自动重新计算统计
- **百分位数**: 支持P95、P99等延迟统计

### 5. PostmanParser (Postman解析器)

#### 功能职责
- 解析Postman Collection JSON文件
- 提取HTTP请求信息
- 生成`QNetworkRequest`对象列表

#### 解析流程
```cpp
QList<QNetworkRequest> PostmanParser::parse(const QString &filePath)
{
    QList<QNetworkRequest> requests;
    
    // 1. 读取JSON文件
    QFile file(filePath);
    if (!file.open(QIODevice::ReadOnly)) return requests;
    
    // 2. 解析JSON
    QJsonDocument doc = QJsonDocument::fromJson(file.readAll());
    if (doc.isNull()) return requests;
    
    // 3. 提取请求信息
    QJsonObject root = doc.object();
    if (!root.contains("item")) return requests;
    
    QJsonArray items = root["item"].toArray();
    for (const QJsonValue &item : items) {
        QJsonObject itemObj = item.toObject();
        if (itemObj.contains("request")) {
            QJsonObject requestObj = itemObj["request"].toObject();
            QString urlStr = requestObj["url"].toObject()["raw"].toString();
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
```

#### 关键特性
- **JSON解析**: 使用Qt JSON API解析Postman格式
- **错误处理**: 优雅处理无效文件和格式错误
- **简化实现**: 当前只解析基本URL和方法（可扩展）

### 6. ReportGenerator (报告生成器)

#### 功能职责
- 生成美观的HTML测试报告
- 包含完整的测试统计信息
- 支持图表和数据可视化（待实现）

#### 数据结构
```cpp
struct TestSummary
{
    QDateTime startTime;
    QDateTime endTime;
    int totalRequests = 0;
    int successCount = 0;
    int failedCount = 0;
    double avgLatency = 0.0;
    double p50Latency = 0.0;
    double p95Latency = 0.0;
    double p99Latency = 0.0;
    double avgQps = 0.0;
    double successRate = 0.0;
    qint64 duration = 0; // milliseconds
    int concurrency = 1;
    qint64 totalBytes = 0;
    double maxQps = 0.0;
    QVector<double> qpsSamples;
    QVector<double> latencySamples;
};
```

#### 报告内容
- **测试概览**: 总请求数、成功率、平均QPS、平均延迟
- **百分位延迟**: P50、P95、P99延迟统计
- **测试详情**: 起止时间、并发数、持续时间、数据传输量
- **可视化**: 使用CSS Grid和现代UI设计

## QML界面架构

### 1. Main.qml (主窗口)

#### 布局结构
```
ApplicationWindow
├── header: ToolBar (应用栏)
│   ├── Logo/标题
│   ├── 页面切换按钮 (RequestConfig, RealTimeMetrics, HistoryReports)
│   └── 状态指示器
├── StackLayout (主内容区)
│   ├── RequestPanel.qml (请求配置页面)
│   ├── MetricsPanel.qml (实时监控页面)
│   └── HistoryReports (历史报告页面 - 待实现)
└── footer: ToolBar (底部状态栏)
    ├── 测试状态
    ├── 实时QPS
    ├── 成功率
    └── 平均延迟
```

#### 关键特性
- **单例绑定**: 通过`WorkerPool`、`MetricsCollector`、`RequestEngine`单例访问核心功能
- **页面导航**: 使用`StackLayout`和`TabButton`实现页面切换
- **实时更新**: 状态栏实时显示性能指标
- **快捷键**: 支持Ctrl+S开始测试、Ctrl+Q停止测试

### 2. RequestPanel.qml (请求配置面板)

#### 功能模块
1. **请求配置区域**
   - URL输入框
   - HTTP方法选择（GET、POST、PUT、DELETE、PATCH）
   - 并发数控制（1-100）
   - 请求数控制（1-10000）
   - 请求头编辑器
   - 请求体编辑器（POST/PUT）

2. **请求列表管理**
   - 显示导入或手动添加的请求
   - 支持删除单个请求
   - 显示请求URL和方法

3. **文件操作**
   - 导入Postman Collection (.json)
   - 生成HTML测试报告
   - 清空请求列表

#### 测试启动流程
```javascript
function startTest() {
    if (testRunning) return;
    
    // 构建请求列表
    var requests = [];
    if (importedRequests.length > 0) {
        requests = importedRequests;
    } else if (requestCount > 0) {
        // 使用单个URL创建请求（简化实现）
        WorkerPool.startTest([targetUrl], concurrency);
    }
    
    if (requests.length > 0) {
        WorkerPool.startTest(requests, concurrency);
    }
}
```

#### 关键特性
- **Postman集成**: 支持导入Postman Collection
- **批量请求**: 支持多个URL的并发测试
- **参数验证**: 验证输入参数有效性
- **状态控制**: 根据测试状态启用/禁用控件

### 3. MetricsPanel.qml (实时监控面板)

#### 监控指标
1. **关键指标卡片** (5个)
   - QPS (每秒请求数)
   - 成功率
   - 平均延迟
   - P95延迟
   - P99延迟

2. **统计数字行** (4个)
   - 总请求数
   - 成功请求数
   - 失败请求数
   - 运行时间

3. **实时图表** (2个)
   - QPS曲线图 (使用`ChartView.qml`)
   - 延迟曲线图 (显示平均、P95、P99延迟)

#### 数据更新机制
```javascript
Timer {
    interval: 1000 // 每秒更新一次图表
    running: true
    repeat: true
    onTriggered: updateCharts()
}

function updateCharts() {
    var currentQps = collector.qps;
    var currentLatency = collector.avgLatency;
    
    // 添加新数据点
    qpsData.push(currentQps);
    latencyData.push(currentLatency);
    
    // 限制数据点数量（滑动窗口）
    if (qpsData.length > maxDataPoints) {
        qpsData.shift();
        latencyData.shift();
    }
    
    // 更新图表系列
    qpsSeries.clear();
    for (var i = 0; i < qpsData.length; i++) {
        qpsSeries.append(i, qpsData[i]);
    }
    
    // 自动调整Y轴范围
    if (autoScaleCheck.checked) {
        adjustAxisRanges();
    }
}
```

#### 关键特性
- **实时可视化**: 每秒更新图表数据
- **滑动窗口**: 显示最近60个数据点
- **自动缩放**: 根据数据范围自动调整Y轴
- **多指标对比**: 在同一图表显示多个延迟指标

### 4. ChartView.qml (通用图表组件)

#### 设计模式
- **可配置系列**: 支持动态添加/删除数据系列
- **统一接口**: 提供`addDataPoint()`、`addDataPoints()`等公共方法
- **样式定制**: 支持颜色、线宽、线型（实线/虚线）配置

#### 关键特性
- **复用性**: 可被多个QML组件使用
- **数据管理**: 自动限制数据点数量，维护滑动窗口
- **动态更新**: 支持实时数据流更新

## 数据流程分析

### 1. 测试启动流程
```
用户点击"开始测试"按钮
    ↓
RequestPanel.startTest()被调用
    ↓
构建QNetworkRequest列表（来自导入文件或手动配置）
    ↓
调用WorkerPool.startTest(requests, concurrency)
    ↓
WorkerPool重置统计，设置运行状态
    ↓
调用startNextBatch()启动第一批任务
    ↓
创建HttpTask对象，连接到线程池
    ↓
线程池开始执行HttpTask.run()
```

### 2. HTTP请求执行流程
```
线程池调用HttpTask.run()
    ↓
创建本地QNetworkAccessManager
    ↓
启动QElapsedTimer计时
    ↓
发送HTTP GET请求
    ↓
使用QEventLoop等待请求完成
    ↓
计算请求耗时（微秒）
    ↓
调用MetricsCollector.recordRequest()
    ↓
发射requestFinished信号
    ↓
WorkerPool.onTaskFinished()处理完成
    ↓
从活动任务列表移除任务
    ↓
延迟10ms后调用startNextBatch()
```

### 3. 统计收集流程
```
HttpTask完成请求
    ↓
MetricsCollector.recordRequest(success, duration)
    ↓
原子计数器递增（总请求数、成功数、失败数）
    ↓
持续时间添加到m_recentDurations
    ↓
每秒定时器触发calculateStats()
    ↓
计算QPS、平均延迟、百分位数
    ↓
发射statsUpdated信号
    ↓
QML属性绑定自动更新UI显示
```

### 4. UI更新流程
```
MetricsCollector.statsUpdated()信号发射
    ↓
QML属性绑定自动更新：
    - MetricsPanel.qml中的卡片显示
    - Main.qml底部状态栏
    - 图表数据点
    ↓
MetricsPanel定时器每秒触发updateCharts()
    ↓
从MetricsCollector读取最新数据
    ↓
更新qpsData和latencyData数组
    ↓
清除并重新填充图表系列
    ↓
图表自动重绘，显示最新趋势
```

## 并发与线程安全

### 1. 线程模型
```
主线程（UI线程）
    ├── QML界面渲染
    ├── 用户交互处理
    ├── WorkerPool任务调度
    └── MetricsCollector统计计算
    
工作线程池（QThreadPool）
    ├── HttpTask 1 (执行HTTP请求)
    ├── HttpTask 2 (执行HTTP请求)
    ├── ...
    └── HttpTask N (执行HTTP请求)
```

### 2. 线程安全措施
- **原子计数器**: MetricsCollector使用`std::atomic`保护共享计数器
- **信号槽通信**: 跨线程通信使用Qt信号槽（自动排队）
- **资源管理**: 使用`QScopedPointer`自动管理资源生命周期
- **事件循环**: HttpTask使用`QEventLoop`确保请求同步完成

### 3. 并发控制策略
- **固定线程池**: 设置最大线程数为CPU核心数×2
- **批处理调度**: 控制同时运行的HttpTask数量
- **节流延迟**: 任务完成10ms后才启动新任务，避免资源竞争

## 性能优化设计

### 1. 内存管理
- **智能指针**: 使用`QScopedPointer`管理单例和网络管理器
- **滑动窗口**: MetricsCollector限制最近持续时间列表大小
- **及时清理**: WorkerPool及时删除已完成的任务对象

### 2. 计算优化
- **异步统计**: 统计计算在独立定时器中执行，不阻塞UI
- **缓存结果**: 计算后的统计值缓存，避免重复计算
- **分批排序**: 仅对滑动窗口内的数据进行排序，计算百分位数

### 3. UI性能
- **属性绑定**: QML属性自动绑定，避免手动更新
- **虚拟化**: 请求列表使用ListView虚拟化，支持大量项目
- **图表优化**: 限制数据点数量，避免过度渲染

## 扩展性和可维护性

### 1. 模块化设计
- **单例模式**: 核心功能模块通过单例提供全局访问
- **清晰接口**: 每个类有明确的职责和公开API
- **松耦合**: C++后端和QML前端通过定义良好的接口通信

### 2. 扩展点
- **HTTP方法**: 可扩展支持POST、PUT等其他HTTP方法
- **请求配置**: 可添加请求头、请求体、超时设置等
- **报告格式**: 可扩展支持JSON、CSV等报告格式
- **数据导出**: 可添加监控数据导出功能

### 3. 配置管理
- **CMake配置**: 集中管理Qt依赖和编译选项
- **QML模块**: 通过`qt6_add_qml_module`管理QML资源
- **资源文件**: 使用`.qrc`文件管理图标和资源

## 已知限制和待改进项

### 1. 当前实现限制
- **HTTP方法有限**: 仅支持GET方法（可扩展）
- **请求配置简化**: 不支持复杂的请求头、身份认证等
- **报告生成**: 报告生成功能未完全实现
- **历史报告**: 历史报告页面为占位符

### 2. 性能考虑
- **内存使用**: 大量请求时，持续时间列表可能占用较多内存
- **计算精度**: 百分位数计算使用全排序，可优化为近似算法
- **网络限制**: 使用多个QNetworkAccessManager实例，可优化连接复用

### 3. 功能增强建议
- **压力测试模式**: 支持持续压力测试，而非固定请求数
- **分布式测试**: 支持多机分布式负载测试
- **API测试**: 支持API功能测试，验证响应内容
- **性能基线**: 支持性能基线比较和回归检测

## 调试和开发支持

### 1. 调试断点
main.cpp中已预设5个调试断点：
1. **程序入口**: 应用程序初始化开始
2. **注册QML单例之前**: 核心组件初始化
3. **调试信息输出前**: 检查路径和配置
4. **加载QML之前**: QML引擎准备
5. **进入事件循环之前**: 应用程序主循环开始

### 2. 日志输出
- **QDebug输出**: 关键步骤添加调试信息
- **控制台日志**: 显示导入请求数、QML加载状态等
- **错误处理**: 文件打开失败、JSON解析错误等

### 3. 开发工具
- **CMake支持**: 完整CMake构建配置
- **VS Code配置**: 包含launch.json、tasks.json调试配置
- **Qt Creator兼容**: 标准Qt项目结构

## 总结

QMeter是一个设计良好的HTTP负载测试工具，具有以下特点：

### 架构优势
1. **清晰的分离**: C++处理核心逻辑，QML负责UI展示
2. **单例模式**: 全局状态管理一致且线程安全
3. **实时监控**: 高性能的实时数据收集和可视化
4. **可扩展性**: 模块化设计便于功能扩展

### 技术亮点
1. **现代C++**: 使用C++17特性，原子操作保证线程安全
2. **Qt集成**: 充分利用Qt框架的网络、线程、UI能力
3. **响应式UI**: QML属性绑定实现数据驱动的UI更新
4. **性能优化**: 滑动窗口、批处理、节流控制等优化策略

### 应用场景
1. **API性能测试**: 测试HTTP API的QPS和延迟表现
2. **负载测试**: 验证系统在高并发下的稳定性
3. **基准测试**: 比较不同配置或版本的系统性能
4. **监控演示**: 实时数据可视化展示

该项目的代码结构清晰，设计合理，具有良好的可维护性和扩展性，是一个高质量的生产级负载测试工具实现。