# 用 Git LFS 推送大模型文件

GitHub 单文件限制 100MB，`model.gguf` 约 1GB，需用 [Git LFS](https://git-lfs.github.com) 再 push。

## 1. 安装并初始化 Git LFS

```bash
# macOS
brew install git-lfs
git lfs install
```

## 2. 从最近一次提交里去掉大文件（历史里不再包含 1GB）

```bash
# 从暂存/提交中移除，不删本地文件
git rm --cached models_local/model.gguf 2>/dev/null || true
git commit --amend -m "Add project (model added via LFS in next commit)"
```

## 3. 用 LFS 重新添加并推送

`.gitattributes` 已配置 `*.gguf` 走 LFS，直接 add 即可：

```bash
git add .gitattributes
git add models_local/model.gguf
git commit -m "Add model.gguf via Git LFS"
git push -u origin main
```

若 push 时仍报大文件，说明大文件还在更早的提交里，需要整段历史用 LFS 迁移：

```bash
git lfs migrate import --include="*.gguf" --everything
git push -u origin main --force
```

（`--force` 会重写远端 main，确认只有你一人在用该分支时再用。）
