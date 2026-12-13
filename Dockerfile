# Tela Studio one-click Docker image (unofficial community packaging)
# Upstream UI:     https://github.com/panxxpan/Tela-H3-Studio
# Upstream engine: https://github.com/sfumato-ai/tela
# Engine binary is downloaded from upstream GitHub Releases at build time
# (latest version unless TELA_VERSION is pinned). Requires NVIDIA GPU +
# NVIDIA Container Toolkit at runtime: docker compose up (see compose file).
FROM nvidia/cuda:12.8.1-runtime-ubuntu22.04

ARG TELA_VERSION=""
ARG CUDA_BUILD="cu128"

RUN apt-get update && apt-get install -y --no-install-recommends \
      python3 python3-pip ffmpeg curl ca-certificates tar \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt /app/requirements.txt
RUN pip3 install --no-cache-dir -r /app/requirements.txt

# Download latest upstream tela engine (Linux x86_64)
RUN set -eu; \
    VER="$TELA_VERSION"; \
    if [ -z "$VER" ]; then \
      VER="$(curl -fsSL https://api.github.com/repos/sfumato-ai/tela/releases/latest \
        | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)"; \
    fi; \
    echo "tela engine: $VER ($CUDA_BUILD)"; \
    curl -fL "https://github.com/sfumato-ai/tela/releases/download/$VER/tela-linux-x86_64-$CUDA_BUILD.tar.gz" -o /tmp/tela.tar.gz; \
    mkdir -p /tmp/tela && tar -xzf /tmp/tela.tar.gz -C /tmp/tela; \
    SRC="$(dirname "$(find /tmp/tela -type f -name tela -path '*/bin/*' | head -1)")/.."; \
    cp -R "$SRC"/. /app/; \
    echo "$VER" > /app/bin/.tela-version; \
    rm -rf /tmp/tela /tmp/tela.tar.gz

COPY . /app/
RUN mkdir -p /app/models /app/outputs

ENV TELA_MODELS=/app/models \
    COMFYUI_MODELS=/app/models \
    TELA_ROOT_DIR=/app \
    TELA_PORT=17860 \
    PYTHONPATH=/app \
    PYTHONUTF8=1

EXPOSE 17860
VOLUME ["/app/models", "/app/outputs"]
CMD ["python3", "/app/run_tela.py"]
