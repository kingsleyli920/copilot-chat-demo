# 模型部署说明（真机 / 模拟器）

## 推荐模型

### 标准档（1.5B，~1.04GB）

**Qwen2.5-1.5B-Instruct Q4_K_M**

- 中英文指令遵循良好
- 适配 4GB+ 内存
- 下载：<https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/main/qwen2.5-1.5b-instruct-q4_k_m.gguf>

### 升级档（3B，~2GB，推荐）

**Qwen2.5-3B-Instruct Q4_K_M**

- 指令遵循与上下文理解更优
- 适配 6GB+ 内存（模拟器可扩容）
- 下载：<https://huggingface.co/Qwen/Qwen2.5-3B-Instruct-GGUF/resolve/main/qwen2.5-3b-instruct-q4_k_m.gguf>

## 方式一：外部路径（推荐）

APK 不含模型，体积约 178MB。模型单独推送。

### 模拟器

```bash
# 1. 安装 APK
flutter run -d emulator-5554

# 2. 另开终端，推送模型到 /data/local/tmp（不会被 app 卸载清除）
adb push /path/to/qwen2.5-1.5b-instruct-q4_k_m.gguf /data/local/tmp/model.gguf

# 3. 复制到 app 私有目录（每次 flutter run 重装后需重新执行）
adb shell "run-as com.example.ai_im_demo mkdir -p /data/data/com.example.ai_im_demo/app_flutter/models"
adb shell "cat /data/local/tmp/model.gguf | run-as com.example.ai_im_demo sh -c 'cat > /data/data/com.example.ai_im_demo/app_flutter/models/model.gguf'"
```

或直接用 `/data/local/tmp/model.gguf`：app 会按顺序检测以下路径，任一生效即可：

- `app_flutter/models/model.gguf`（app 私有目录）
- `/data/local/tmp/model.gguf`
- `/sdcard/ai_im_demo/models/model.gguf`
- `/sdcard/Download/model.gguf`

当前实现会优先用 app 私有目录；若不存在则尝试外部路径。若你希望优先用 `/data/local/tmp`，需在 `prepareBuiltinModel` 中调整检测顺序。

### 真机

真机一般无法用 `run-as` 配合 `cat` 直接写入 app 私有目录，可按以下方式：

1. **通过应用内下载**（需实现）：从 HTTP 下载到 `getApplicationDocumentsDirectory()/models/model.gguf`
2. **预置到 SD 卡**：用户手动将 `model.gguf` 放到 `/sdcard/Download/` 或 `/sdcard/ai_im_demo/models/`，app 会检测并加载
3. **调试阶段 adb**：若已 root 或使用 debuggable 包，可尝试 `adb push` + `run-as`（与模拟器相同）

## 方式二：内置资源

将 `model.gguf` 放到 `assets/models/model.gguf`，并在 `pubspec.yaml` 的 `flutter.assets` 中声明。

- 优点：安装即可用，无需额外操作
- 缺点：APK 约 1.3GB，模拟器存储不足时可能 `INSTALL_FAILED_INSUFFICIENT_STORAGE`

## 验证

1. 进入「我的AI」
2. 点击「初始化模型」
3. 状态显示「已加载本地模型（GPU优先）」或类似文案即表示成功
