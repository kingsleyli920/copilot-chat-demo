#!/usr/bin/env bash
# 把模型打进 APK：从 models_local 或指定路径复制 model.gguf 到 assets，再执行 release 构建。
# 用法:
#   ./scripts/build_apk_with_model.sh
#   ./scripts/build_apk_with_model.sh /path/to/your/model.gguf

set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
ASSETS_MODELS="${PROJECT_ROOT}/assets/models"
TARGET="${ASSETS_MODELS}/model.gguf"

mkdir -p "$ASSETS_MODELS"

if [ -n "$1" ]; then
  SRC="$1"
else
  SRC="${PROJECT_ROOT}/models_local/model.gguf"
fi

if [ ! -f "$SRC" ]; then
  echo "错误: 未找到模型文件: $SRC"
  echo "请先下载 GGUF 到该路径，或执行: $0 /path/to/model.gguf"
  echo "推荐: https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/resolve/main/qwen2.5-1.5b-instruct-q4_k_m.gguf"
  exit 1
fi

echo "复制模型到 assets: $SRC -> $TARGET"
cp "$SRC" "$TARGET"

echo "构建 Release APK（体积约 1GB+）..."
cd "$PROJECT_ROOT"
flutter build apk --release

echo "完成: build/app/outputs/flutter-apk/app-release.apk"
