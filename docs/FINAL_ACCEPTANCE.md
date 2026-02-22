# AI IM Demo 最终验收指南

## 1. 启动前准备

1. **模型部署**：按 [MODEL_SETUP.md](MODEL_SETUP.md) 配置 Qwen2.5-1.5B 模型（约 1GB）。
   - 推荐：外部路径，`adb push` 到 `/data/local/tmp/model.gguf` 或 app 私有目录
   - 内置：将 `model.gguf` 放到 `assets/models/`（APK 会超过 1.3GB）
2. 拉取依赖：`flutter pub get`
3. 连接安卓真机或启动模拟器，确认 `flutter devices` 可见设备

## 2. 启动应用

开发模式：

```bash
flutter run
```

如需打开内部调试入口（默认关闭）：

```bash
flutter run --dart-define=SHOW_INTERNAL_TOOLS=true
```

## 3. 核心功能验收清单

### 通讯录

- 静态联系人列表，支持搜索
- 点击联系人进入对应聊天

### 聊天页

- 可以发送文本消息
- 对方消息可触发 Copilot 候选回复（3–5 条不同建议，语言匹配）
- 开启 Autopilot 后 5 秒倒计时自动回复，支持取消 / 编辑 / 立即发送
- 每条消息可点亮红心，红心状态与「我的AI → 消息收藏」同步
- RAG 命中区默认收起，点击「展开」可查看；回复来源显示「本地模型」

### 我的AI

- 记忆（Memory）支持新增 / 编辑 / 删除
- 消息收藏（Starred）支持编辑 / 删除，与聊天页红心联动
- 临时记忆（Temp）保留近一年聊天向量
- 可执行「归档超 1 年临时记忆（云端 Stub）」并查看归档记录
- 支持「生成训练数据」和「训练并清理」完整流程
- 本地模型：初始化 / 卸载，状态清晰可见

### 发现

- 静态 feed 流，若干预置内容卡片
- 展示点赞 / 评论数（示意）

### 我的

- 个人信息占位
- 数据资产（金币 / 银币 / 铜币）示意
- 数据主权、最小授权、加密说明

### RAG 能力测试（需 `SHOW_INTERNAL_TOOLS=true`）

1. 启动时加 `--dart-define=SHOW_INTERNAL_TOOLS=true`
2. 进入「我的AI」，点击「准备RAG测试（小丽+自动归档）」→ 自动清空、注入小丽生活化历史（含收藏、超1年）、归档超1年临时记忆
3. 在「记忆」中添加一条（如「不喜欢日系车」）
4. 进入与小丽的聊天，发「推荐个家用车」或「周末去哪玩」等，验证 Copilot/Autopilot 是否利用了记忆、收藏、近期聊天

### Memory 是否生效的推荐测法（推荐车 + 不选日本车）

用于验证：**记忆（Memory）是否被 RAG 命中并影响小丽回复**。

1. **先不加记忆，测“推荐车”**  
   - 进入与小丽的聊天，发：`recommend a car`（或「推荐个车」）。  
   - 小丽（Autopilot 或手动发）可能会提到一些日本车（如丰田、本田等），属正常。

2. **表达不选日本车 / 不喜欢日本车**  
   - 你回复例如：`we don't like Japanese cars` 或「我们不喜欢日本车」/「不选日本车」。  
   - 可选：在「我的AI → 记忆」里新增一条记忆，例如：**「不喜欢日系车」** 或 **「I don't like Japanese cars.」**（与上面表达一致或相近即可）。

3. **再次问推荐，看是否避开日本车**  
   - 再发一条：`recommend a car` 或「再推荐几款家用车」。  
   - **预期**：若 Memory 被 RAG 正确带入 prompt，小丽的回复应**避免推荐日系车**或会说明“你不喜欢日系，所以推荐别的”。

4. **一键准备验收数据时**  
   - 若使用「一键准备验收数据」，会自动写入一条记忆 `I don't like Japanese cars.`（若尚未存在）。可直接从步骤 3 开始测：先问推荐车，再问一次，看第二次是否避开日系。

## 4. 发布态检查点

- 未传 `SHOW_INTERNAL_TOOLS=true` 时，不显示内部测试入口（自动来消息、回声、一键准备验收数据等）
- `flutter analyze` 通过
- `flutter test` 通过
- `flutter build apk --debug` 通过（交付前自检）

## 5. 推荐交付命令

```bash
flutter analyze
flutter test
flutter build apk --debug
```

如需产出正式包：

```bash
flutter build apk --release
```
