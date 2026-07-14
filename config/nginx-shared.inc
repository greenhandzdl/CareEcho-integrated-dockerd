# ============================================================
# CareEcho Nginx 共享代理配置 — HTTP 和 HTTPS server block 共用
# 由 nginx-default.conf 中 include 引用，修改一处即同步两端
# ============================================================

# 前端静态文件
root   /usr/share/nginx/html;
index  index.html;

# API 反向代理 → Backend（同源，无需 CORS）
location /api {
    proxy_pass http://backend:5001;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_read_timeout 60s;
    proxy_connect_timeout 5s;
}

# Fay 数字人 WebSocket 代理（浏览器 → Nginx → fay:10002）
location /ws/fay {
    proxy_pass http://fay:10002;
    proxy_http_version 1.1;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_read_timeout 86400s;
    proxy_connect_timeout 10s;
}

# FunASR 语音识别 WebSocket 代理（浏览器 → Nginx → funasr:10095）
location /ws/funasr {
    proxy_pass http://funasr:10095;
    proxy_http_version 1.1;
    proxy_set_header Upgrade $http_upgrade;
    proxy_set_header Connection "upgrade";
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_read_timeout 86400s;
    proxy_connect_timeout 10s;
}

# Fay HTTP API 代理（浏览器 → Nginx → fay:5000）
location /api/fay/ {
    proxy_pass http://fay:5000/;
    proxy_set_header Host $host;
    proxy_set_header X-Real-IP $remote_addr;
    proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto $scheme;
    proxy_read_timeout 120s;
    proxy_connect_timeout 5s;
}

# 素材文件代理 → Backend
location /uploads {
    proxy_pass http://backend:5001;
    proxy_set_header Host $host;
}

# SPA 路由：所有非文件请求回退到 index.html
location / {
    try_files $uri $uri/ /index.html;
}

# 静态资源缓存
location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot)$ {
    expires 1y;
    add_header Cache-Control "public, immutable";
}

# 安全头
add_header X-Frame-Options "SAMEORIGIN" always;
add_header X-Content-Type-Options "nosniff" always;