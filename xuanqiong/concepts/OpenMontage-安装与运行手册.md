---
type: runbook
category: tooling
created: 2026-09-03
company: xuanqiong
status: verified-working
tags: [openmontage, video-pipeline, runbook]
---

# OpenMontage 端到端验证记录

> **2026-09-03 在本机完成首次端到端零成本路径渲染，零 API key 出片。**

## 一次性安装清单（本机实测）

按顺序执行，缺一个就 fail：

1. **FFmpeg**：`winget install -e --id Gyan.FFmpeg`（v9.0.1）
   - 实际落点：`~/AppData/Local/Microsoft/WinGet/Packages/Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe/ffmpeg-9.0.1-full_build/bin/`
   - winget 装完不自动刷 PATH，需手动 PowerShell 写用户 PATH
2. **GNU Make**：`winget install -e --id ezwinports.make`（v4.4.1）
   - 本机 git-bash 不自带 make
3. **Git 代理**（重要，否则 github.com 443 超时）：
   - `git config --global http.proxy http://127.0.0.1:7897`
   - `git config --global https.proxy http://127.0.0.1:7897`
   - `npm config set proxy http://127.0.0.1:7897`
   - `npm config set https-proxy http://127.0.0.1:7897`
4. **克隆**：`git clone --depth 1 https://github.com/calesthio/OpenMontage.git C:\Users\Administrator\OpenMontage`
5. **初始化**：`cd OpenMontage && make setup`
   - 自动建 `.venv`（用 uv）+ 装 `requirements.txt` + 装 `remotion-composer/node_modules` + 装 Piper TTS + 预热 HyperFrames npx 缓存 + 复制 `.env.example` 为 `.env`

## 跑 demo

```bash
cd C:\Users\Administrator\OpenMontage
.venv\Scripts\python.exe render_demo.py --list            # 看 3 个 demo
.venv\Scripts\python.exe render_demo.py world-in-numbers  # 跑选定的
```

输出：`projects/demos/renders/<demo-name>.mp4`

## 首次 vs 后续耗时

- **首次**：~18 min（其中 10 min 在下 Chrome Headless Shell 113 MB 到 `%TEMP%`，永久缓存）
- **后续**：~1-3 min（Chrome 复用）

## 实测出片（world-in-numbers）

| 字段 | 值 |
|---|---|
| 路径 | `projects/demos/renders/world-in-numbers.mp4` |
| 大小 | 4.3 MB |
| 时长 | 23.000 s |
| 分辨率 | 1920×1080 |
| 帧率 | 30 fps |
| 编码 | H.264 High@4.0, yuvj420p, ~1.17 Mbps |
| 帧数 | 690（= 23s × 30fps） |
| SHA256 | `560504dd6c86eca35fcce99d7bb5fe7bf9583fdf9cb52489f1770df9964035cf` |
| MD5 | `886936d9e64b62c724b647cccc799a41` |

## 当前未装的可选项（不影响核心渲染）

- ✗ Chrome Headless Shell — **首次跑 demo 时自动装，永久缓存**
- ✗ whisper-cpp（本地转录）
- ✗ Kokoro TTS（本地语音备胎）
- ✗ MusicGen BGM（本地音乐备胎）
- ✗ Docker

要装直接说 "装 whisper-cpp" 之类即可。

## 当前 path 状态（已永久写入用户 PATH）

- `~/AppData/Local/Microsoft/WinGet/Packages/ezwinports.make_Microsoft.Winget.Source_8wekyb3d8bbwe/bin/` — make
- `~/AppData/Local/Microsoft/WinGet/Packages/Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe/ffmpeg-9.0.1-full_build/bin/` — ffmpeg + ffprobe

## 故障排查备忘

- **make: command not found** → ezwinports.make 没装，或 PATH 没刷
- **github.com 443 timeout** → git 代理没配
- **doctor 报 `runtime_available: None`** → 字段嵌套在 `data.runtime_check.runtime_available` 里，**别只看顶层**（我栽过一次）
- **render 卡在 Downloading Chrome Headless Shell** → storage.googleapis.com 走代理慢，等 10 min 缓存
- **每跑一次 demo 都重新下 Chrome** → 不会，缓存在 `%TEMP%\chrome-headless-shell-*`

## 下次想做什么

- 加 API key 解锁云端 AI（编辑 `.env`）
- 跑另两个 demo（`focusflow-pitch` / `code-to-screen`）
- 改 `world-in-numbers.json` 跑文案变体
- 用自然语言下指令做新片（agent 读 `AGENT_GUIDE.md` + `pipeline_defs/` 调工具链）
