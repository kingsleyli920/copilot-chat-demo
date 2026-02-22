# Copilot Chat Demo（AI IM Demo）

基于 Flutter 的 AI 即时通讯 Demo：本地 Qwen 模型 + RAG（记忆 / 消息收藏 / 临时记忆）+ Copilot 建议回复与 Autopilot 自动回复。

Flutter-based AI chat demo: on-device Qwen model + RAG (Memory / Starred / Temp) + Copilot reply suggestions and Autopilot auto-reply.

---

## 功能概览 / Feature Overview

### 底部导航 / Bottom Navigation

| 入口 / Tab | 说明 / Description |
|------------|---------------------|
| **通讯录** Contacts | 静态联系人列表，支持搜索；点击进入对应聊天。Static contact list with search; tap to open chat. |
| **聊天** Chat | 与联系人（如「小丽」）对话，Copilot 建议回复、Autopilot 自动回复、RAG 命中展示。Chat with contacts (e.g. 小丽); Copilot suggestions, Autopilot, RAG hits. |
| **我的AI** My AI | 记忆 / 消息收藏 / 临时记忆管理，本地模型初始化，训练数据与冷存归档。Memory / Starred / Temp management, local model init, training data & cold archive. |
| **发现** Discover | 静态信息流，预置内容卡片。Static feed with preset cards. |
| **我的** Me | 个人与数据主权说明，数据资产（金币 / 银币 / 铜币）示意。Profile, data sovereignty, data assets (gold/silver/copper coins). |

### 聊天页 / Chat Screen

- **发送消息** (Send message)：文本输入 + 发送。Text input and send.
- **Copilot 建议回复** (Copilot suggestions)：根据当前对话与 RAG 检索生成多条候选回复，可点击选用、清空、收起。Multiple reply suggestions from RAG; tap to use, clear, or collapse.
- **Autopilot**：开关打开后倒计时自动发送一条回复，可取消 / 编辑 / 立即发送。When on, countdown then auto-sends one reply; cancel / edit / send now.
- **回复来源** (Reply source)：显示「回复来源: 本地模型」；RAG 命中区可展开查看命中的记忆、收藏、临时记忆及分数。Shows “Reply source: Local model”; expand RAG hits to see memory/starred/temp and scores.
- **消息红心** (Message star)：点亮后同步到「我的AI → 消息收藏」。Starred messages sync to My AI → Starred.

![聊天页 - Copilot 建议与 RAG 命中 / Chat - Copilot & RAG hits](docs/screenshots/01-chat-copilot-rag.png)

### 我的AI / My AI

- **记忆** (Memory)：长期偏好/事实，可添加、编辑、删除；供 RAG 检索与回复生成使用。Long-term preferences/facts; add, edit, delete; used by RAG and reply generation.
- **消息收藏** (Starred)：从聊天页红心同步而来，可编辑、删除；同样参与 RAG。Synced from chat stars; editable; used in RAG.
- **临时记忆** (Temp)：近期聊天形成的临时记忆，约保留一年。Recent chat context; kept for about one year.
- **训练数据** (Training data)：生成训练数据、训练并清理（流程入口）。Generate training data; train and clean (flow entry).
- **冷存归档** (Cold archive)：将超 1 年临时记忆归档为「云端 Stub」，并可在「冷存归档记录」中查看。Archive temp memory older than 1 year as cloud stub; view in Cold archive records.
- **本地模型** (Local model)：状态（如「已加载本地模型 (GPU优先）」）、模型路径、重新初始化、卸载模型；可选自动选择模型。Status (e.g. “Local model loaded (GPU)”), path, re-init, unload; optional auto model selection.

![我的AI - 记忆 / 消息收藏 / 临时记忆](docs/screenshots/02-my-ai-memory-starred.png)

![我的AI - 本地模型与 RAG 测试](docs/screenshots/05-my-ai-local-model.png)

![我的AI - 训练数据与冷存归档](docs/screenshots/04-my-ai-cold-archive.png)

![我的AI - 临时记忆列表](docs/screenshots/06-my-ai-temp-list.png)

![我的AI - 概览与入口](docs/screenshots/07-my-ai-overview.png)

![聊天页 - Autopilot 与 Copilot](docs/screenshots/08-chat-autopilot.png)

![我的AI - 统计卡片](docs/screenshots/09-my-ai-stats.png)

### 我的（数据与主权）/ Me (Data & Sovereignty)

- **数据资产** (Data assets)：金币 / 银币 / 铜币示意（Demo 展示用，便于后续收益机制扩展）。Gold / silver / copper coins (demo; for future revenue mechanics).
- **数据主权** (Data sovereignty)：数据归属权、使用权、收益权说明（本地持有、仅本地 Copilot/Autopilot 与 RAG，不外传）。Ownership, usage, and revenue rights; data held locally, used only for local Copilot/Autopilot and RAG.
- **最小授权** (Minimal authorization)：聊天数据、消息收藏、记忆条目的授权用途说明。Authorized use of chat data, starred messages, and memory entries.

![我的 - 数据资产与数据主权](docs/screenshots/03-my-profile-data.png)

---

## 测试方法 / Testing

### 1. 环境与模型 / Environment & Model

- **模型** (Model)：按 [docs/MODEL_SETUP.md](docs/MODEL_SETUP.md) 配置 Qwen2.5 GGUF（约 1GB）；可内置进 APK 或 adb 推到设备。Configure per MODEL_SETUP.md; can bundle in APK or push via adb.
- **依赖** (Deps)：`flutter pub get`；**设备** (Device)：`flutter devices` 可见。Run `flutter pub get`; ensure device appears in `flutter devices`.

### 2. 注入 Mock 数据（RAG / 记忆 / 收藏）/ Injecting Mock Data (RAG / Memory / Starred)

用于验证 Copilot、Autopilot 与 RAG 是否按预期使用记忆与收藏。  
Use to verify that Copilot, Autopilot, and RAG use memory and starred content as expected.

**方式 A：应用内「准备 RAG 测试」（需内部开关）**  
**Option A: In-app “Prepare RAG test” (requires internal flag)**

```bash
flutter run --dart-define=SHOW_INTERNAL_TOOLS=true
```

- 进入「我的AI」→ 点击「准备RAG测试（小丽+自动归档）」：自动注入小丽相关历史（含收藏、超 1 年临时记忆）并执行归档。  
  My AI → “Prepare RAG test (小丽 + auto archive)”: injects 小丽 history (starred, >1y temp), then runs archive.
- 在「记忆」中新增一条，例如：`I don't like Japanese cars.` 或「不喜欢日系车」。  
  Add a memory, e.g. “I don't like Japanese cars.” or “不喜欢日系车”.
- 进入与小丽的聊天，发送「recommend a car」或「推荐个家用车」，观察 Copilot/Autopilot 是否利用记忆（如避开日系车）和收藏。  
  In 小丽 chat, send “recommend a car” or “推荐个家用车”; check that suggestions avoid Japanese cars and use memory/starred.

**方式 B：手动 Mock / Option B: Manual mock**

- **记忆** (Memory)：在「我的AI → 记忆」中直接添加、编辑、删除条目。Add / edit / delete in My AI → Memory.
- **消息收藏** (Starred)：在聊天页对消息点红心，或（若实现）在「我的AI → 消息收藏」中编辑。Star messages in chat or edit in My AI → Starred.
- **临时记忆** (Temp)：通过正常与小丽对话产生；或依赖「准备 RAG 测试」注入的近期/历史对话。From normal chat or from “Prepare RAG test” injected history.
- **冷存归档** (Cold archive)：在「我的AI」执行「归档超1年临时记忆」，再在「冷存归档记录」中查看。Run “Archive temp memory >1y” in My AI; view in Cold archive records.

### 3. Memory 是否生效的推荐测法（推荐车 + 不选日本车）  
Recommended test: Memory in effect (car recommendation, no Japanese brands)

1. 与小丽聊天发：`recommend a car`（或「推荐个车」）→ 可先看到是否出现日系车推荐。  
   Send “recommend a car” (or “推荐个车”) and note if Japanese brands appear.
2. 在「我的AI → 记忆」添加：`I don't like Japanese cars.`（或「不喜欢日系车」）。  
   In My AI → Memory, add “I don't like Japanese cars.” (or “不喜欢日系车”).
3. 再次发：`recommend a car` → 检查小丽回复是否避开日系车，并可在「最近 RAG 命中」中看到 `[memory]` 命中。  
   Send “recommend a car” again; confirm replies avoid Japanese brands and “[memory]” appears in Recent RAG hits.

### 4. 验收清单 / Acceptance Checklist

详见 [docs/FINAL_ACCEPTANCE.md](docs/FINAL_ACCEPTANCE.md)，包含通讯录、聊天、我的AI、发现、我的、RAG 与 Memory 验收步骤。  
See FINAL_ACCEPTANCE.md for contacts, chat, My AI, Discover, Me, RAG and Memory acceptance steps.

---

## 截图说明 / Screenshots

README 中引用的截图位于 `docs/screenshots/`。  
Screenshots are under `docs/screenshots/`.

| 文件名 / File | 内容 / Content |
|---------------|----------------|
| `01-chat-copilot-rag.png` | 聊天页：Copilot 建议、RAG 命中、回复来源本地模型 / Chat: Copilot, RAG hits, local model |
| `02-my-ai-memory-starred.png` | 我的AI：记忆、消息收藏、临时记忆 / Memory, Starred, Temp |
| `03-my-profile-data.png` | 我的：数据资产、数据主权、最小授权 / Data assets, sovereignty, minimal auth |
| `04-my-ai-cold-archive.png` | 我的AI：训练数据、冷存归档记录 / Training data, cold archive |
| `05-my-ai-local-model.png` | 我的AI：本地模型、RAG 测试 / Local model, RAG test |
| `06-my-ai-temp-list.png` | 我的AI：临时记忆列表 / Temp list |
| `07-my-ai-overview.png` | 我的AI：统计、归档、添加记忆、训练入口 / Stats, archive, add memory, training |
| `08-chat-autopilot.png` | 聊天页：小丽、Autopilot、Copilot / Chat with 小丽, Autopilot, Copilot |
| `09-my-ai-stats.png` | 我的AI：记忆/消息/临时记忆数量 / Memory/starred/temp counts |

若替换为新截图，请按上表命名或同步修改上文中的图片路径。  
When replacing screenshots, use the names above or update the image paths in this README.

---

## 构建与发布 / Build & Release

- **开发运行** (Run): `flutter run`（可选 `-d <device_id>` / optional `-d <device_id>`).
- **带内置模型 Release APK** (APK with bundled model): `./scripts/build_apk_with_model.sh`（需先将 `model.gguf` 放入 `models_local/` 或传入路径 / put `model.gguf` in `models_local/` or pass path），产出约 1.15GB APK。
- **上传 Release** (Upload release): `./scripts/upload_release_apk.sh`（需 `gh` 登录对应 GitHub 账号 / requires `gh` logged in as the repo’s GitHub account）。

更多 / More: 模型配置 [docs/MODEL_SETUP.md](docs/MODEL_SETUP.md)，验收 [docs/FINAL_ACCEPTANCE.md](docs/FINAL_ACCEPTANCE.md).
