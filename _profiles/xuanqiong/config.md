---
type: profile-snapshot
section: config
company: xuanqiong
created: 2026-12-27T23:01:11
source_path: "C:\Users\Administrator\AppData\Local\hermes\profiles\xuanqiong\config.yaml"
tags: [meta, profile, config]
---

# xuanqiong · config.yaml(脱敏)

> 从 `C:\Users\Administrator\AppData\Local\hermes\profiles\xuanqiong\config.yaml` 复制。含 key/token/secret 的字段值已隐藏为 `***`。

```yaml
hooks:
  pre_llm_call:
    - id: ai-profile
      type: command
      command: C:/Users/Administrator/AppData/Local/hermes/agent-hooks/inject-ai-profile.py
      timeout: 20
model:
  default: MiniMax-M3
  provider: minimax-cn
  base_url: https://api.minimaxi.com/anthropic
database:
  journal_mode: wal
runtime:
  nofile_soft_limit: 4096
agent:
  workdir: D:/Program Files/obsidian/db/obsidian/xuanqiong
  profile_name: xuanqiong
  system_prompt: 始终使用简体中文回复：正文、总结、进度更新一律使用中文；用户的提问、命令、代码、标识符、文件路径和引用原文保持原样，不翻译。
  reasoning_effort: high
terminal:
  backend: local
  cwd: .
  timeout: 180
  home_mode: auto
  container_cpu: 1
  container_memory: 5120
  container_disk: 51200
  container_persistent: true
  docker_mount_cwd_to_workspace: false
  lifetime_seconds: 300
browser:
  inactivity_timeout: 120
tool_loop_guardrails:
  warnings_enabled: true
  hard_stop_enabled: false
  warn_after:
    exact_failure: 2
    same_tool_failure: 3
    idempotent_no_progress: 2
  hard_stop_after:
    exact_failure: 5
    same_tool_failure: 8
    idempotent_no_progress: 5
compression:
  enabled: true
  checkpoint_required: false
  progress_notices: false
  threshold: 0.5
  target_ratio: 0.2
  protect_last_n: 20
  min_tail_user_messages: 1
  max_attempts: 3
  proactive_prune_tokens: ***
  proactive_prune_min_result_chars: 8000
  proactive_prune_min_reclaim_tokens: ***
  protect_first_n: 3
  codex_gpt55_autoraise: true
  codex_app_server_auto: native
  codex_responses_native: false
  codex_responses_compact_threshold: 200000
  idle_compact_after_seconds: 0
prompt_caching:
  cache_ttl: 5m
display:
  compact: false
  busy_input_mode: interrupt
  bell_on_complete: false
  show_reasoning: false
  background_process_notifications: concise
  streaming: true
  skin: default
  interim_assistant_messages: true
  tool_progress: all
  cleanup_progress: false
  long_running_notifications: true
  busy_ack_detail: true
  language: zh
stt:
  enabled: true
  language: zh
  local:
    model: base
    device: cpu
    compute_type: int8
  openai:
    model: whisper-1
    language: ''
memory:
  provider: omh
  memory_enabled: true
  user_profile_enabled: true
  memory_char_limit: 2200
  user_char_limit: 1375
  nudge_interval: 10
delegation:
  max_iterations: 250
  provider: minimax-cn
  model: MiniMax-M4
skills:
  external_dirs:
    - C:/Users/Administrator/.omh/skills
  creation_nudge_interval: 15
command_allowlist:
  - access to Hermes secrets (Windows path)
  - cloud metadata endpoint access (instance credentials)
  - cua:click:foreground
  - cua:focus_app:background
  - cua:key:background
  - cua:key:foreground
  - cua:scroll:foreground
  - cua:set_value:background
  - cua:type:foreground
  - delete in root path
  - execute_code
  - force kill processes (taskkill /F)
  - overwrite system file via tee
  - pipe remote content to shell
  - recursive delete
  - reverse shell via /dev/tcp or /dev/udp redirect
  - script execution via -e/-c flag
  - script execution via heredoc
  - stop/restart system service
  - sudo with privilege flag (stdin/askpass/shell/list)
plugins:
  enabled:
    - omh
  entries:
    omh:
      settings:
        omh_home: 'C:/Users/Administrator/.omh'
kanban:
  review_dispatch: true
code_execution:
  timeout: 300
  max_tool_calls: 50
streaming:
  enabled: false
onboarding:
  seen:
    tool_progress_prompt: true
    busy_input_prompt: true
telemetry:
  shared_metrics:
    enabled: false
    send: false
    offer_version: 2
updates:
  pre_update_backup: false
  backup_keep: 5
  non_interactive_local_changes: stash
computer_use:
  backend: cua
_config_version: 54
session_reset:
  mode: none
  idle_minutes: 1440
  at_hour: 4
group_sessions_per_user: true
platform_toolsets:
  cli:
    - browser
    - clarify
    - code_execution
    - computer_use
    - connections
    - cronjob
    - delegation
    - file
    - image_gen
    - memory
    - session_search
    - skills
    - terminal
    - todo
    - tts
    - vision
    - web
  telegram:
    - hermes-telegram
  discord:
    - hermes-discord
  whatsapp:
    - hermes-whatsapp
  slack:
    - hermes-slack
  signal:
    - hermes-signal
  homeassistant:
    - hermes-homeassistant
  qqbot:
    - hermes-qqbot
  yuanbao:
    - hermes-yuanbao
  teams:
    - hermes-teams
  google_chat:
    - hermes-google_chat
known_plugin_toolsets:
  cli:
    - a2a
    - spotify
known_builtin_toolsets:
  cli:
    - browser
    - clarify
    - code_execution
    - computer_use
    - connections
    - context_engine
    - cronjob
    - delegation
    - discord
    - discord_admin
    - file
    - homeassistant
    - image_gen
    - memory
    - session_search
    - skills
    - spotify
    - stt
    - terminal
    - todo
    - tts
    - video
    - video_gen
    - vision
    - web
    - x_search

# ── Security ──────────────────────────────────────────────────────────
# Secret redaction is ON by default — strings that look like API keys,
# tokens, and passwords are masked in tool output, logs, and chat
# responses before the model or user ever sees them. Set redact_secrets
# to false to disable (e.g. when developing the redactor itself).
# tirith pre-exec scanning is enabled by default when the tirith binary
# is available. Configure via security.tirith_* keys or env vars
# (TIRITH_ENABLED, TIRITH_BIN, TIRITH_TIMEOUT, TIRITH_FAIL_OPEN).
#
# security:
#   redact_secrets: true
#   tirith_enabled: true
#   tirith_path: "tirith"
#   tirith_timeout: 5
#   tirith_fail_open: true

# ── Fallback Model ────────────────────────────────────────────────────
# Automatic provider failover when primary is unavailable.
# Uncomment and configure to enable. Triggers on rate limits (429),
# overload (529), service errors (503), or connection failures.
#
# Supported providers:
#   openrouter   (OPENROUTER_API_KEY)  — routes to any model
#   openai-codex (OAuth — hermes auth) — OpenAI Codex
#   nous         (OAuth — hermes auth) — Nous Portal
#   zai          (ZAI_API_KEY)         — Z.AI / GLM
#   kimi-coding  (KIMI_API_KEY)        — Kimi / Moonshot
#   kimi-coding-cn (KIMI_CN_API_KEY)   — Kimi / Moonshot (China)
#   minimax      (MINIMAX_API_KEY)     — MiniMax
#   minimax-cn   (MINIMAX_CN_API_KEY)  — MiniMax (China)
#   bedrock      (AWS IAM / boto3)     — AWS Bedrock (Converse API)
#
# For custom OpenAI-compatible endpoints, add base_url and key_env.
#
# fallback_model:
#   provider: openrouter
#   model: anthropic/claude-sonnet-4
    - yuanbao
sessions:
  auto_prune: true

# ── Named custom provider: local FreeLLMAPI (unified key, Anthropic Messages) ──
providers:
  freellmapi:
    base_url: http://127.0.0.1:31415
    key_env: ***
    api_mode: anthropic_messages
    default_model: sensenova-6.8-flash-lite

# ── Fallback chain (cross-provider) ──
fallback_providers:
  - provider: custom:freellmapi
    model: sensenova-6.8-flash-lite
    base_url: http://127.0.0.1:31415
    key_env: ***
    api_mode: anthropic_messages
  - provider: custom:freellmapi
    model: glm-5.2
    base_url: http://127.0.0.1:31415
    key_env: ***
    api_mode: anthropic_messages

# MiniMax CN 双订阅轮换: 优先 MINIMAX_CN_API_KEY (priority 0), 429 时自动切 MINIMAX_CN_API_KEY_2
credential_pool_strategies:
  minimax-cn: fill_first
tts:
  edge:
    voice: zh-CN-XiaoxiaoNeural
  streaming:
    min_len: 6
```
