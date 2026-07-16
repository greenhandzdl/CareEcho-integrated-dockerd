# CareEcho Docker Compose 部署方案

基于 [CareEcho-integrated-v2.2](../CareEcho-integrated-v2.2/) 的容器化部署方案，适用于 Linux / macOS 环境。

**设计原则：**
- Ollama 不容器化，沿用宿主机已有实例，容器通过 `host.docker.internal` 访问
- v2.2 源码只做只读挂载或 COPY 到镜像内，绝不修改原始项目文件
- 通过 Docker Compose profile 实现分层启动
- 前端所有 WebSocket/HTTP 走 Nginx 同源反向代理，不论浏览器从哪个 IP 访问都能正确连接

## 目录结构

```
CareEcho-integrated-Dockerd/
├── README.md
├── docker-compose.yml                  # 主编排文件（5 服务 + 3 volume + 1 network）
├── .env                                # 环境变量（按需修改）
├── .env.example                        # 环境变量模板（带注释，cp 后即用）
├── dockerfiles/
│   ├── Dockerfile.backend              # Flask 业务后端（3 层）
│   ├── Dockerfile.frontend             # Vue3 前端（多阶段：node build → nginx runtime）
│   ├── Dockerfile.fay                  # Fay 数字人框架（4 层）
│   └── Dockerfile.funasr              # FunASR 语音识别（2 层）
├── config/
│   ├── nginx-default.conf              # Nginx 主配置（HTTP 80 + HTTPS 443）
│   ├── nginx-shared.inc                # 共享代理配置（include 复用，改一处即同步）
│   ├── fay-system.conf.docker          # Fay Docker 模板（启动时 env 注入占位符）
│   ├── fay.docker.js                   # Fay 前端 SDK（运行时 window.location 推导 URL）
│   ├── funasr.docker.js               # FunASR 前端 SDK（同上）
│   └── certs/
│       ├── nginx.crt                   # 自签 HTTPS 证书（SAN: 127.0.0.1 + 局域网 IP）
│       └── nginx.key                   # 证书私钥
├── mysql/
│   └── init/
│       └── 01-init.sql                 # 数据库初始化（聚合全部 schema + 8 版 migration）
└── scripts/
    ├── entrypoint-backend.sh           # Backend 等待 MySQL → 启动 Flask
    └── entrypoint-fay.sh               # Fay 注入 env → patching 源码硬编码 → 启动
```

## 服务架构

```
宿主机:
  Ollama (:11434) ← 所有容器通过 host.docker.internal 访问

容器化服务 (careecho-net):
  ┌──────────────────────────────────────────────────┐
  │                                                  │
  │  MySQL (内部 3306, 对外 23306)                    │
  │    ↑                                             │
  │  Backend (内部 5001, 对外 25001)                  │
  │    │  volumes:                                   │
  │    │    storage-data → /app/storage (rw)          │
  │    │    ../v2.2/data/knowledge → /app/data/knowledge (ro)
  │    │    ../v2.2/ai_core → /app/ai_core (ro)       │
  │    ↑                                             │
  │  Frontend (内部 443→25173 HTTPS + 80→25174 HTTP 重定向)   │
  │    │  Nginx 反向代理:                              │
  │    ├─ /api          → backend:5001                │
  │    ├─ /api/fay/     → fay:5000                    │
  │    ├─ /ws/fay       → fay:10002 (WebSocket)       │
  │    ├─ /ws/funasr    → funasr:10095 (WebSocket)    │
  │    └─ /uploads      → backend:5001                │
  │                                                  │
  │  [profile: fay]                                  │
  │  Fay (内部 5000→25000 + WS 10002→20002)           │
  │    └─ LLM → host.docker.internal:11434            │
  │                                                  │
  │  [profile: funasr]                               │
  │  FunASR (内部 WS 10095→20095)                     │
  │    └─ volume: funasr-cache → /root/.cache/modelscope
  └──────────────────────────────────────────────────┘
```

## 前端连接策略

Vite 构建时将 `VITE_FAY_WS_URL=ws://127.0.0.1:20002` 硬化进 JS bundle，但 `fay.docker.js` / `funasr.docker.js` 在浏览器端运行时检测 URL 是否为 `127.0.0.1` / `localhost`，若是则动态推导：

```
resolveWsUrl("ws://127.0.0.1:20002", "/ws/fay")
  → wss://当前host/ws/fay     // HTTPS 访问
  → ws://当前host/ws/fay      // HTTP 访问
```

这样浏览器无论从 `127.0.0.1`、`192.168.x.x` 还是公网 IP 访问，WebSocket 都走同源地址，无需手动改 `.env`。

## LLM 调用链路

```
用户输入 → Backend → CareEchoAgent 规则引擎 → 结构化结论
                            ↓
  [AI_ANSWER_MODE=llm_polish]
    优选: Fay(5000)/v1/chat/completions → host.docker.internal:11434
    降级: 直连 host.docker.internal:11434/v1/chat/completions
```

## 快速开始

### 前置要求

- Docker 24+ + Docker Compose v2+
- 宿主机已安装 **Ollama** 并至少拉取聊天模型：
  ```bash
  ollama pull qwen2.5:1.5b
  ```
- （可选）Fay 向量记忆：`ollama pull qwen3-embedding:0.6b`

### 1. 配置环境变量

```bash
cd CareEcho-integrated-Dockerd
cp .env.example .env
vim .env   # 至少改数据库密码 + TOKEN_SECRET + Xmov 密钥
```

### 2. 分层启动

```bash
# 最小部署（mysql + backend + frontend）— 仅规则引擎
docker compose up -d

# + 数字人（最常用，需宿主机 Ollama）
docker compose --profile fay up -d

# + 语音识别（首次下载模型 ~1GB，较慢）
docker compose --profile funasr up -d

# 全部
docker compose --profile full up -d
```

### 3. 访问

| 地址 | 场景 |
|------|------|
| `https://127.0.0.1:25173` | 本地 / 局域网 HTTPS（主端口，麦克风需要安全上下文） |
| `http://127.0.0.1:25174` | 本地 HTTP（自动 301 重定向到 HTTPS） |
| `https://192.168.x.x:25173` | 局域网其他设备访问 |

> 自签证书浏览器会提示「不安全」，点击 **Advanced → Proceed** 即可。

### 4. 常用命令

```bash
docker compose ps                    # 查看所有容器状态
docker compose logs -f backend       # 后端日志
docker compose logs -f fay           # Fay/数字人日志
docker compose logs -f funasr        # FunASR 语音识别日志
docker compose down                  # 停止并移除容器
docker compose down -v               # 同时删除数据卷（重置数据库！）
docker compose restart frontend      # 单个服务重启
```

## Profile 说明

| Profile | 服务组合 | 适用场景 |
|---------|----------|----------|
| 默认（无 profile） | mysql + backend + frontend | 纯规则引擎 |
| `fay` | + fay | 数字人交互 + LLM 润色 |
| `funasr` | + funasr | 浏览器语音识别 |
| `full` | 全部 5 服务 | 演示 / 开发全功能 |

## 全量环境变量

见 `.env.example`（带完整注释），所有变量一览：

| 类别 | 变量 | 默认值 | 说明 |
|------|------|--------|------|
| **全局** | `COMPOSE_PROFILES` | (空) | 预设 profile：fay / funasr / full |
| | `BUILD_USE_MIRROR` | `false` | 构建镜像时 pip/npm 走国内源 |
| **MySQL** | `MYSQL_ROOT_PASSWORD` | `careecho_root_change_me` | **生产务必修改** |
| | `MYSQL_DATABASE` | `careecho_medical` | 数据库名 |
| | `MYSQL_USER` | `careecho_user` | 业务用户 |
| | `MYSQL_PASSWORD` | `careecho_pass_change_me` | 业务用户密码 |
| | `MYSQL_HOST_PORT` | `23306` | 宿主机暴露端口 |
| **Backend** | `BACKEND_HOST_PORT` | `25001` | 宿主机暴露端口 |
| | `BACKEND_DEBUG` | `true` | Flask debug 模式 |
| | `TOKEN_SECRET` | `careecho_local_secret_change_me` | JWT 密钥，**生产务必修改** |
| | `TOKEN_EXPIRE_SECONDS` | `28800` | Token 过期（8 小时） |
| | `AI_ANSWER_MODE` | `llm_polish` | rules=纯规则 / llm_polish=+LLM 润色 |
| | `LLM_TIMEOUT_SECONDS` | `8` | LLM 调用超时 |
| | `CORS_ORIGINS` | `https://127.0.0.1:25173,http://127.0.0.1:25174` | 多个用逗号分隔 |
| **Ollama** | `OLLAMA_HOST_PORT` | `11434` | 宿主机 Ollama 端口 |
| | `OLLAMA_CHAT_MODEL` | `qwen2.5:1.5b` | 聊天模型（与 `ollama list` 一致） |
| **Fay** | `FAY_HTTP_HOST_PORT` | `25000` | Fay HTTP 宿主机端口 |
| | `FAY_WS_HOST_PORT` | `20002` | Fay WebSocket 宿主机端口 |
| | `FAY_CHAT_MODEL` | `qwen2.5:1.5b` | Fay 内部聊天模型 |
| | `FAY_EMBEDDING_MODEL` | `qwen3-embedding:0.6b` | Fay 向量模型 |
| | `FAY_ASR_MODE` | `funasr` | ASR 模式 |
| | `FAY_ASR_HOST` | `funasr` | ASR 服务名（Docker service name） |
| | `FAY_TTS_MODULE` | `edge` | TTS 引擎：edge / ms / ali / volcano |
| | `OLLAMA_BASE_URL` | `http://host.docker.internal:11434/v1` | Fay 容器内访问 Ollama 的完整 URL |
| | `FAY_INTERNAL_URL` | `http://fay:5000` | Fay 容器内部服务 URL |
| **FunASR** | `FUNASR_WS_HOST_PORT` | `20095` | FunASR WebSocket 宿主机端口 |
| | `FUNASR_MODEL` | `paraformer-zh` | 语音识别模型 |
| | `FUNASR_PORT` | `10095` | 容器内监听端口（Fay 的 ASR 复用此值） |
| **Frontend** | `FRONTEND_HTTPS_PORT` | `25173` | HTTPS 主端口（麦克风需要安全上下文），→ 容器内 443 |
| | `FRONTEND_HOST_PORT` | `25174` | HTTP 辅助端口（自动 301 重定向到 HTTPS），→ 容器内 80 |
| | `VITE_BACKEND_BASE_URL` | `/api` | 同源代理路径（不再填绝对 URL） |
| | `VITE_FAY_HTTP_URL` | `http://127.0.0.1:25000` | 构建默认值，浏览器运行时动态推导 |
| | `VITE_FAY_WS_URL` | `ws://127.0.0.1:20002` | 构建默认值，浏览器运行时动态推导 |
| | `VITE_FUNASR_WS_URL` | `ws://127.0.0.1:20095` | 构建默认值，浏览器运行时动态推导 |
| | `VITE_XMOV_APP_ID` | (空) | Xmov 数字人 SDK 密钥（商业授权） |
| | `VITE_XMOV_APP_SECRET` | (空) | Xmov 数字人 SDK 密钥 |
| | `VITE_XMOV_GATEWAY` | `https://nebula-agent.xingyun3d.com/...` | Xmov 网关地址 |

> **环境变量模板文件说明**：
> - `CareEcho-integrated-Dockerd/.env.example` → **Docker 部署使用**（当前有效）
> - `v2.2/.env.example` / `v2.2/backend/.env.example` / `v2.2/frontend/.env.example` → 原生开发环境参考（已过时）

## 端口映射速查

| 服务 | 容器内 | 宿主机 | 协议 |
|------|--------|--------|------|
| frontend | 443 | 25173 | HTTPS |
| frontend | 80 | 25174 | HTTP（301→HTTPS） |
| backend | 5001 | 25001 | HTTP |
| mysql | 3306 | 23306 | MySQL |
| fay | 5000 | 25000 | HTTP |
| fay | 10002 | 20002 | WebSocket |
| funasr | 10095 | 20095 | WebSocket |

## 数据持久化

| Named Volume | 挂载点 | 内容 |
|------|----------|------|
| `careecho-mysql-data` | `/var/lib/mysql` | 数据库文件 |
| `careecho-storage-data` | `/app/storage` | 上传、导出、日志、临时文件 |
| `careecho-funasr-cache` | `/root/.cache/modelscope` | FunASR 模型缓存 (~1GB) |

## 数据库初始化

首次启动 MySQL 容器时自动执行 `mysql/init/01-init.sql`：

1. 建库 `careecho_medical`
2. schema/init_mysql.sql（全表 + 种子数据）
3. V2_0 补丁（演示日期动态化、分诊/急症/FAQ 表）
4. V2_2 知识库扩充（分诊规则、急症关键词、FAQ、院内路线）
5. V2_3 预约状态 ENUM 修复
6. V2_4 报告-预约业务闭环
7. V2_6 超级管理员权限体系
8. V2_7 药品辅助检索目录

清空数据：
```bash
docker compose down -v && docker compose up -d
```

## 演示账号

| 账号 | 密码 | 角色 |
|------|------|------|
| `13800000000` | `123456` | 普通用户 |
| `user` | `123456` | 普通用户 |
| `admin` | `123456` | 系统管理员（超级管理员） |
| `doctor001` | `123456` | 医护管理员 |
| `manager001` | `123456` | 运营管理员 |

## HTTPS 证书

`config/certs/` 中的自签证书 SAN 包含 `IP:127.0.0.1, IP:192.168.31.2, DNS:localhost`，有效期 10 年。

**更换证书**（生产环境 / 更换 IP）：
```bash
cd config/certs
openssl req -x509 -newkey rsa:4096 \
  -keyout nginx.key -out nginx.crt -days 365 -nodes \
  -subj "/CN=<你的IP或域名>" \
  -addext "subjectAltName=IP:<你的IP>,DNS:localhost"
docker compose up -d --build frontend
```

**改用正式证书**（有域名 + CA 签发）：
直接将 `fullchain.pem` → `nginx.crt`、`privkey.pem` → `nginx.key` 替换后 rebuild frontend。

## 安全提示

1. **生产环境必须改**：`.env` 中 `MYSQL_ROOT_PASSWORD`、`MYSQL_PASSWORD`、`TOKEN_SECRET`
2. `.env` 已加入 `.gitignore`，勿提交 `VITE_XMOV_APP_SECRET` 等敏感值
3. MySQL 端口可改为仅容器内网访问：删除 docker-compose.yml 中 `ports` 映射
4. Fay 的 MCP SSE 在 entrypoint 中已自动禁用（容器无 uvicorn 依赖）

## 常见问题

**Q: 浏览器无法使用麦克风？**
A: `getUserMedia` 需要 HTTPS 安全上下文。局域网访问用 `https://<IP>:25173`，点击 Advanced → Proceed 跳过自签证书警告。localhost 访问 `https://127.0.0.1:25173` 正常使用，`http://127.0.0.1:25174` 会自动 301 重定向到 HTTPS。

**Q: 数字人（Xmov）不显示？**
A: 确认 `.env` 中 `VITE_XMOV_APP_ID` / `VITE_XMOV_APP_SECRET` 已填入真实密钥，且改后执行 `docker compose up -d --build frontend` 重新构建。密钥在 `npm build` 时注入 JS bundle，仅改 `.env` 不重建无效。

**Q: Fay 启动报 pyaudio 错误？**
A: 镜像已预装 `portaudio19-dev` + `pyaudio`。Fay web 模式不实际使用音频设备，但 pyaudio 是硬导入依赖。

**Q: 数字人无 LLM 润色效果？**
A: `ollama list` 确认模型已拉取，`.env` 中 `OLLAMA_CHAT_MODEL` 名称与之一致。

**Q: FunASR 启动慢？**
A: 首次从 modelscope 下载模型 (~1GB)，看日志：`docker compose logs -f funasr`。模型缓存在 `careecho-funasr-cache` volume，后续启动秒级。

**Q: 构建太慢？**
A: `.env` 设 `BUILD_USE_MIRROR=true`，pip 走清华源、npm 走 npmmirror、apt 走清华源。

**Q: 如何彻底重置（清空所有数据）？**
```bash
docker compose down -v
docker compose --profile full up -d
```