#!/usr/bin/env bash
# Tela Studio one-click install & start (Linux / macOS)
#
# Unofficial community packaging for the upstream projects:
#   UI:     Tela-H3-Studio  https://github.com/panxxpan/Tela-H3-Studio
#   Engine: tela            https://github.com/sfumato-ai/tela
# The engine binary is NOT bundled; it is downloaded from the upstream
# GitHub Releases (latest version, checked at runtime) on first run.
# Models default to ./models inside this package folder; an existing
# ComfyUI models folder can be pointed to via TELA_MODELS.
set -u
cd "$(dirname "$0")"
ROOT="$(pwd)"
PORT="${TELA_PORT:-17860}"

OS="$(uname -s)"
ARCH="$(uname -m)"
echo "============================================================"
echo "  Tela Studio 一键安装并启动 ($OS/$ARCH)"
echo "============================================================"

if [ "$OS" = "Darwin" ]; then
  echo "提醒：tela 引擎目前只支持 NVIDIA 显卡（Linux/Windows），macOS 上界面可打开但无法本地渲染。"
fi

# --- resolve latest upstream engine version (no hardcoded version) ---
ENGINE_VERSION=""
if command -v curl >/dev/null 2>&1; then
  ENGINE_VERSION="$(curl -fsSL --max-time 15 https://api.github.com/repos/sfumato-ai/tela/releases/latest 2>/dev/null \
    | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)"
fi
if [ -n "$ENGINE_VERSION" ]; then
  echo "上游 tela 引擎最新版：$ENGINE_VERSION"
else
  echo "无法查询上游最新版（网络问题），跳过引擎自动下载。"
fi

# --- download engine if missing (Linux x86_64) ---
if [ "$OS" = "Linux" ] && [ ! -x "$ROOT/bin/tela" ] && [ -n "$ENGINE_VERSION" ]; then
  CUDA_BUILD="cu128"
  if command -v nvidia-smi >/dev/null 2>&1; then
    MAJOR="$(nvidia-smi 2>/dev/null | sed -n 's/.*CUDA Version:[[:space:]]*\([0-9]*\)\..*/\1/p' | head -1)"
    [ "${MAJOR:-0}" -ge 13 ] 2>/dev/null && CUDA_BUILD="cu134"
  fi
  PKG="tela-linux-x86_64-$CUDA_BUILD.tar.gz"
  URL="https://github.com/sfumato-ai/tela/releases/download/$ENGINE_VERSION/$PKG"
  echo "正在下载 tela 引擎 $ENGINE_VERSION ($CUDA_BUILD)..."
  TMP="$(mktemp -d)"
  if curl -fL --progress-bar "$URL" -o "$TMP/$PKG" && tar -xzf "$TMP/$PKG" -C "$TMP"; then
    SRC="$(dirname "$(find "$TMP" -type f -name tela -path '*/bin/*' | head -1)")/.."
    cp -R "$SRC"/. "$ROOT"/
    echo "$ENGINE_VERSION" > "$ROOT/bin/.tela-version" 2>/dev/null || true
    echo "引擎已就绪：bin/tela"
  else
    echo "引擎下载失败，请手动从 https://github.com/sfumato-ai/tela/releases 下载后解压到本文件夹。"
  fi
  rm -rf "$TMP"
fi

# --- models dir: package-local default ---
MODELS_DIR="${TELA_MODELS:-$ROOT/models}"
mkdir -p "$MODELS_DIR"/diffusion_models "$MODELS_DIR"/text_encoders "$MODELS_DIR"/vae "$MODELS_DIR"/loras "$MODELS_DIR"/upscale_models "$MODELS_DIR"/refmods
echo "模型目录：$MODELS_DIR"
export TELA_MODELS="$MODELS_DIR" COMFYUI_MODELS="$MODELS_DIR"
export PYTHONPATH="$ROOT" TELA_ROOT_DIR="$ROOT" TELA_PORT="$PORT"
export PYTHONUTF8=1 PYTHONIOENCODING=utf-8

# --- python + deps ---
PY="$(command -v python3 || command -v python || true)"
if [ -z "$PY" ]; then
  echo "找不到 Python 3，请先安装 Python 3.10+ 后重试。"
  exit 1
fi
"$PY" -m pip install -q -r "$ROOT/requirements.txt" 2>/dev/null || \
  "$PY" -m pip install -q --user -r "$ROOT/requirements.txt" || true

echo "正在启动 Tela Studio，浏览器打开 http://127.0.0.1:$PORT/"
exec "$PY" "$ROOT/run_tela.py"
