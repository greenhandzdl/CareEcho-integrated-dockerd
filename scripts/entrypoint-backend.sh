#!/bin/bash
# Entrypoint for CareEcho Backend: create runtime dirs, wait for MySQL, start Flask
set -e

# 确保运行时目录存在
mkdir -p /app/storage/uploads /app/storage/exports /app/storage/logs /app/storage/temp

echo "[Backend] Waiting for MySQL at ${DB_HOST:-mysql}:${DB_PORT:-3306}..."

# 等待 MySQL 端口可用（最多 60 秒）
for i in $(seq 1 60); do
    if nc -z "${DB_HOST:-mysql}" "${DB_PORT:-3306}" 2>/dev/null; then
        echo "[Backend] MySQL is ready after ${i}s"
        break
    fi
    sleep 1
done

# 再额外等 3 秒确保 MySQL 完全就绪
sleep 3

echo "[Backend] Starting Flask on 0.0.0.0:5001..."
exec python app.py