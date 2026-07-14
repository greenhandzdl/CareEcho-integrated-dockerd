// ============================================================
// CareEcho Docker 专用 — 在 npm build 前覆盖源文件
// WebSocket/HTTP URL 运行时解析：从 window.location 推导同源代理路径
// 这样浏览器无论从哪个 IP (127.0.0.1 / 192.168.x.x / 公网) 访问都能正确连接
// ============================================================

function isLocalhostUrl(url) {
  if (!url) return true
  return url.includes('127.0.0.1') || url.includes('localhost')
}

function resolveWsUrl(envUrl, proxyPath) {
  if (!isLocalhostUrl(envUrl)) return envUrl
  const wsProto = window.location.protocol === 'https:' ? 'wss:' : 'ws:'
  return wsProto + '//' + window.location.host + proxyPath
}

function resolveHttpUrl(envUrl, proxyPath) {
  if (!isLocalhostUrl(envUrl)) return envUrl
  return window.location.origin + proxyPath
}

const FAY_BASE_URL = resolveHttpUrl(
  import.meta.env.VITE_FAY_HTTP_URL,
  '/api/fay'
)
const FAY_WS_URL = resolveWsUrl(
  import.meta.env.VITE_FAY_WS_URL,
  '/ws/fay'
)

export function cleanMessage(text) {
  if (!text) return ''
  return String(text)
    .replace(/<prestart[^>]*>[\s\S]*?<\/prestart>/g, '')
    .replace(/ thinking[\s\S]*?<\/think>/g, '')
    .replace(/\*\*/g, '')
    .replace(/<br\s*\/?>/gi, '\n')
    .replace(/<\/?[a-z][a-z0-9]*[^<>]*>/gi, '')
    .replace(/\s+/g, ' ')
    .trim()
}

export async function chat(text, username = 'User') {
  const res = await fetch(`${FAY_BASE_URL}/v1/chat/completions`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ model: 'fay', messages: [{ role: 'user', content: text }], user: username })
  })
  if (!res.ok) throw new Error(`Fay HTTP ${res.status}`)
  const data = await res.json()
  return cleanMessage(data.choices?.[0]?.message?.content || '')
}

export class FayClient {
  constructor(username = 'User') {
    this.username = username
    this.ws = null
    this.handlers = { onText: null, onAudio: null, onAction: null, onOpen: null, onClose: null, onError: null }
  }
  on(event, callback) {
    this.handlers[event] = callback
    return this
  }
  connect() {
    return new Promise((resolve, reject) => {
      try {
        console.log('[DIGITAL_HUMAN] fay websocket connecting to ' + FAY_WS_URL)
        this.ws = new WebSocket(FAY_WS_URL)
        this.ws.onopen = () => {
          console.log('[DIGITAL_HUMAN] fay websocket open, readyState=' + this.ws.readyState)
          this.handlers.onOpen?.(); resolve()
        }
        this.ws.onmessage = (e) => {
          try {
            const data = JSON.parse(e.data)
            if (data.text) this.handlers.onText?.(cleanMessage(data.text))
            if (data.url?.endsWith('.wav')) this.handlers.onAudio?.(data.url)
            if (data.action) this.handlers.onAction?.(data.action)
          } catch {}
        }
        this.ws.onerror = (e) => {
          console.error('[DIGITAL_HUMAN] fay websocket ERROR, readyState=' + (this.ws?.readyState || 'N/A'))
          this.handlers.onError?.(e); reject(e)
        }
        this.ws.onclose = (e) => {
          console.log('[DIGITAL_HUMAN] fay websocket CLOSE, code=' + e?.code + ' reason=' + (e?.reason || 'N/A') + ' wasClean=' + e?.wasClean)
          this.handlers.onClose?.()
        }
      } catch (e) {
        console.error('[DIGITAL_HUMAN] fay websocket CONSTRUCT FAILED:', e?.name, e?.message)
        reject(e)
      }
    })
  }
  sendText(text) {
    if (this.ws?.readyState === WebSocket.OPEN) {
      this.ws.send(JSON.stringify({ username: this.username, type: 'text', content: text }))
    }
  }
  disconnect() {
    this.ws?.close()
    this.ws = null
  }
  isConnected() {
    return this.ws?.readyState === WebSocket.OPEN
  }
}