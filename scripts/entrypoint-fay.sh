#!/bin/bash
# Entrypoint for CareEcho Fay: 容器启动时初始化配置与目录
set -e

echo "[Fay] Initializing Docker runtime..."

# 禁用 MCP SSE（Docker 环境无 uvicorn 依赖）
sed -i 's/mcp_sse_enabled = True/mcp_sse_enabled = False/' /app/fay_booter.py

# 确保运行时目录存在
mkdir -p /app/samples /app/memory /app/logs

# ── system.conf 配置注入 ──
CONF="/app/system.conf"
SRC="/app/system.conf.docker"
cp "$SRC" "$CONF"

sed -i "s|__FAY_ASR_MODE__|${FAY_ASR_MODE:-funasr}|g"           "$CONF"
sed -i "s|__FAY_ASR_HOST__|${FAY_ASR_HOST:-funasr}|g"           "$CONF"
sed -i "s|__FAY_ASR_PORT__|${FAY_ASR_PORT:-10095}|g"            "$CONF"
sed -i "s|__FAY_TTS_MODULE__|${FAY_TTS_MODULE:-edge}|g"         "$CONF"
sed -i "s|__OLLAMA_BASE_URL__|${OLLAMA_BASE_URL:-http://host.docker.internal:11434/v1}|g" "$CONF"
sed -i "s|__FAY_CHAT_MODEL__|${FAY_CHAT_MODEL:-qwen2.5:1.5b}|g" "$CONF"
sed -i "s|__FAY_EMBEDDING_MODEL__|${FAY_EMBEDDING_MODEL:-qwen3-embedding:0.6b}|g" "$CONF"
sed -i "s|__FAY_INTERNAL_URL__|${FAY_INTERNAL_URL:-http://fay:5000}|g" "$CONF"
echo "[Fay] Configuration injected from system.conf.docker"

# ── 运行时覆盖源码硬编码 URL ──
_fay_internal="${FAY_INTERNAL_URL:-http://fay:5000}"
_sm_server="/app/mcp_servers/schedule_manager/server.py"
if [ -f "$_sm_server" ]; then
    sed -i "s|FAY_API_URL = \"http://127.0.0.1:5000/v1/chat/completions\"|FAY_API_URL = \"${_fay_internal}/v1/chat/completions\"|" "$_sm_server"
    sed -i "s|FAY_NOTIFY_URL = \"http://127.0.0.1:5000/api/schedule/notify\"|FAY_NOTIFY_URL = \"${_fay_internal}/api/schedule/notify\"|" "$_sm_server"
    echo "[Fay] Patched schedule_manager URLs → ${_fay_internal}"
fi

# 运行时覆盖 funasr_client_api.py 的硬编码端口
_funasr_client="/app/asr/funasr/funasr_client_api.py"
if [ -f "$_funasr_client" ]; then
    sed -i "s|port=\"10197\"|port=\"${FAY_ASR_PORT:-10095}\"|g" "$_funasr_client"
    echo "[Fay] Patched funasr_client_api port → ${FAY_ASR_PORT:-10095}"
fi

echo "[Fay] Starting Fay in web mode..."
exec python main.py start