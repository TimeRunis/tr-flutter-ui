# TR Flutter UI

本目录是独立 Flutter package。接入和改动前阅读 [AI Agent 组件接入指南](example/assets/agent.md)。文档站 #/agent 直接加载这份 Markdown，更新接入说明时修改同一个文件。

- 公共入口为 [lib/tr_flutter_ui.dart](lib/tr_flutter_ui.dart)。保持运行时代码独立于 tr-chat-client、示例站和业务服务。
- [example/lib/catalog.dart](example/lib/catalog.dart) 包含示例元数据。[example/lib/demos](example/lib/demos) 中的 Dart 文件同时用于预览和复制。修改公开参数时同步维护示例、参数说明与测试。
- 公开 API、组件行为、平台支持、依赖接入方式或发布版本有变化并影响接入方时，同一改动中更新 [example/assets/agent.md](example/assets/agent.md)。文档站 `#/agent` 直接加载它，不要维护第二份副本。
- 使用 .fvmrc 固定的 SDK。依赖、检查、Web 构建和许可见 [README](README.md)。
