// ============================================================
// CareEcho Docker 专用 — 在 npm build 前覆盖源文件
// 同 fay.docker.js 策略：localhost 默认值 → 运行时从 window.location 推导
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

const FUNASR_WS_URL = resolveWsUrl(
  import.meta.env.VITE_FUNASR_WS_URL,
  '/ws/funasr'
)

export class FunASRClient {
  constructor() {
    this.ws = null
    this.isConnected = false
    this.isRecording = false
    this.onResult = null
    this.onError = null
    this.audioContext = null
    this.stream = null
    this.processor = null
    this.bufferSize = 4096
  }
  connect() {
    return new Promise((resolve, reject) => {
      try {
        console.log('[DIGITAL_HUMAN] funasr websocket connecting to ' + FUNASR_WS_URL)
        this.ws = new WebSocket(FUNASR_WS_URL)
        this.ws.binaryType = 'arraybuffer'
        this.ws.onopen = () => {
          console.log('[DIGITAL_HUMAN] funasr websocket open, readyState=' + this.ws.readyState)
          this.isConnected = true; resolve()
        }
        this.ws.onmessage = (e) => {
          try {
            const data = JSON.parse(e.data)
            if (data.text && this.onResult) this.onResult(data.text, data.is_final || false)
          } catch {}
        }
        this.ws.onerror = (e) => {
          console.error('[DIGITAL_HUMAN] funasr websocket ERROR, readyState=' + (this.ws?.readyState || 'N/A'))
          this.onError?.(e); reject(e)
        }
        this.ws.onclose = (e) => {
          console.log('[DIGITAL_HUMAN] funasr websocket CLOSE, code=' + e?.code + ' reason=' + (e?.reason || 'N/A') + ' wasClean=' + e?.wasClean)
          this.isConnected = false
        }
      } catch (e) {
        console.error('[DIGITAL_HUMAN] funasr websocket CONSTRUCT FAILED:', e?.name, e?.message)
        reject(e)
      }
    })
  }
  async startRecording(onResult, onError) {
    this.onResult = onResult
    this.onError = onError
    try {
      console.log('[DIGITAL_HUMAN] requesting microphone permission...')
      this.stream = await navigator.mediaDevices.getUserMedia({ audio: { sampleRate: 16000, channelCount: 1, echoCancellation: true, noiseSuppression: true } })
      console.log('[DIGITAL_HUMAN] microphone permission granted')
    } catch (e) {
      console.error('[DIGITAL_HUMAN] microphone permission DENIED or error:', e?.name, e?.message)
      throw e
    }
    this.audioContext = new AudioContext({ sampleRate: 16000 })
    const source = this.audioContext.createMediaStreamSource(this.stream)
    this.processor = this.audioContext.createScriptProcessor(this.bufferSize, 1, 1)
    source.connect(this.processor)
    this.processor.connect(this.audioContext.destination)
    this.processor.onaudioprocess = (e) => {
      if (!this.isConnected || !this.isRecording) return
      const input = e.inputBuffer.getChannelData(0)
      const pcm = new Int16Array(input.length)
      for (let i = 0; i < input.length; i++) pcm[i] = Math.max(-32768, Math.min(32767, Math.round(input[i] * 32767)))
      if (this.ws?.readyState === WebSocket.OPEN) this.ws.send(pcm.buffer)
    }
    this.isRecording = true
  }
  stopRecording() {
    this.isRecording = false
    this.processor?.disconnect()
    this.processor = null
    this.audioContext?.close()
    this.audioContext = null
    this.stream?.getTracks().forEach(track => track.stop())
    this.stream = null
  }
  disconnect() {
    this.stopRecording()
    this.ws?.close()
    this.ws = null
    this.isConnected = false
  }
  isReady() {
    return this.isConnected && this.ws?.readyState === WebSocket.OPEN
  }
}