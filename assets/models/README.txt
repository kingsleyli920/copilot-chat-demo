模型放置方式（二选一）：

方式一：内置进 APK（用户安装即可用，无需自己放文件）
  1. 将 model.gguf 放到本目录（assets/models/model.gguf）
  2. 在项目根目录执行: ./scripts/build_apk_with_model.sh
     或手动: cp /path/to/model.gguf assets/models/ && flutter build apk --release
  注意：1.5B 约 1GB，APK 约 1.3GB；模拟器可能 INSTALL_FAILED_INSUFFICIENT_STORAGE

方式二：外部路径（APK 小约 54MB，需用户/开发者 adb push 或放到 SD 卡）
  1. 安装 APK 后，用 adb 推送模型：
     adb push <本地 model.gguf 路径> /data/local/tmp/model.gguf
  2. 复制到 app 私有目录：
     adb shell "run-as com.example.ai_im_demo mkdir -p /data/data/com.example.ai_im_demo/app_flutter/models"
     adb shell "cat /data/local/tmp/model.gguf | run-as com.example.ai_im_demo sh -c 'cat > /data/data/com.example.ai_im_demo/app_flutter/models/model.gguf'"
  3. 或使用 /data/local/tmp/model.gguf 直接加载（app 会优先检测此路径）

推荐模型：Qwen2.5-1.5B-Instruct-GGUF Q4_K_M（约 1GB）
  下载：https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF
