#!/bin/bash
# ============================================================
# ChinaGuide 一键分享脚本
# 启动本地静态服务器 + Cloudflare 快速隧道，生成公网链接
# 用法:  bash share.sh     (Ctrl+C 结束)
# 注意: 每次运行生成的链接不同；链接仅在脚本运行期间有效
# ============================================================
cd "$(dirname "$0")" || exit 1

# 1. 下载 cloudflared（首次运行时）
ARCH=$(uname -m)
case "$ARCH" in
  arm64) CF_ARCH="arm64" ;;
  x86_64) CF_ARCH="amd64" ;;
  *) echo "不支持的架构: $ARCH"; exit 1 ;;
esac
BIN="$HOME/.local/bin/cloudflared"
if [ ! -x "$BIN" ]; then
  mkdir -p "$HOME/.local/bin"
  echo "首次运行，正在下载 cloudflared ..."
  curl -sL --max-time 180 -o /tmp/cloudflared.tgz \
    "https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-darwin-${CF_ARCH}.tgz" || {
      echo "下载失败，请检查网络后重试"; exit 1; }
  tar -xzf /tmp/cloudflared.tgz -C "$HOME/.local/bin" && rm /tmp/cloudflared.tgz
fi

# 2. 本地服务器（已在运行则跳过）
if ! lsof -i :8000 >/dev/null 2>&1; then
  python3 -m http.server 8000 --bind 0.0.0.0 >/dev/null 2>&1 &
  echo "本地服务器已启动: http://localhost:8000"
else
  echo "本地服务器已在运行: http://localhost:8000"
fi

# 3. 公网隧道（Ctrl+C 结束）
echo "正在建立公网隧道，链接见下方 'Visit it at' 一行："
"$BIN" tunnel --url http://localhost:8000 --no-autoupdate
