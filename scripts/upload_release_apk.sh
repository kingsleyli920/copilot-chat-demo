#!/usr/bin/env bash
# 把本机已打好的带模型 APK 上传到 GitHub Release（需 gh 已登录 kingsleyli920）
set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
APK="${PROJECT_ROOT}/build/app/outputs/flutter-apk/app-release.apk"

if [ ! -f "$APK" ]; then
  echo "错误: 未找到 APK，请先运行 ./scripts/build_apk_with_model.sh"
  exit 1
fi

SIZE_MB=$(($(stat -f%z "$APK" 2>/dev/null || stat -c%s "$APK") / 1024 / 1024))
echo "上传 APK (约 ${SIZE_MB} MB) 到 Release v1.0.0 ..."
cd "$PROJECT_ROOT"
if gh release view v1.0.0 &>/dev/null; then
  gh release upload v1.0.0 "$APK"
else
  gh release create v1.0.0 "$APK" --title "v1.0.0" --notes "内置 Qwen 模型，安装即用（约 1.15GB）"
fi
echo "完成"
open "https://github.com/kingsleyli920/copilot-chat-demo/releases" 2>/dev/null || true
