#!/usr/bin/env bash
# ==============================================================================
# Antigravity Chinese CDP - Install & Daemon Launcher (macOS / Linux)
# ==============================================================================

set -e

DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd || echo "")"
fi
INSTALL_DIR="$HOME/.antigravity-zh-cdp"
BIN_SRC=""
if [ -n "$DIR" ] && [ -f "$DIR/bin/antigravity-zh-patch.js" ]; then
  BIN_SRC="$DIR/bin/antigravity-zh-patch.js"
fi
BIN_DST="$INSTALL_DIR/bin/antigravity-zh-patch.js"

IS_AGENT=0
RUN_ONCE=0
WITH_RULES=0

for arg in "$@"; do
  case "$arg" in
    --agent|--quiet|-q)
      IS_AGENT=1
      ;;
    --once)
      RUN_ONCE=1
      ;;
    --with-rules)
      WITH_RULES=1
      ;;
  esac
done

# 1. Check Node.js runtime
if ! command -v node >/dev/null 2>&1; then
  if [ "$IS_AGENT" -eq 1 ]; then
    echo '{"status":"error","message":"Node.js is not installed or not in PATH."}'
  else
    echo "[错误] 未检测到 Node.js，请先安装 Node.js (>= 16.x) 后重试。"
  fi
  exit 1
fi

# 2. Deploy binary files (Local copy or Remote raw download for clone-free usage)
mkdir -p "$INSTALL_DIR/bin"

if [ -n "$BIN_SRC" ] && [ -f "$BIN_SRC" ]; then
  cp "$BIN_SRC" "$BIN_DST"
else
  if [ "$IS_AGENT" -eq 0 ]; then
    echo "[信息] 本地未找到补丁文件，正在从 GitHub 获取最新补丁..."
  fi
  REMOTE_URL="${ANTIGRAVITY_ZH_RAW_URL:-https://raw.githubusercontent.com/ZHUOLIN0928/antigravity-chinese-cdp/main/bin/antigravity-zh-patch.js}"
  if ! curl -fsSL "$REMOTE_URL" -o "$BIN_DST"; then
    if [ "$IS_AGENT" -eq 1 ]; then
      echo '{"status":"error","message":"Failed to download antigravity-zh-patch.js from GitHub."}'
    else
      echo "[错误] 从 GitHub 下载补丁失败，请检查网络连接。"
    fi
    exit 1
  fi
fi

chmod +x "$BIN_DST"

# 3. Optional Ecosystem Integration: Write Chinese agent interaction rules
RULES_WRITTEN=0
if [ "$WITH_RULES" -eq 1 ]; then
  RULES_DIR="$HOME/.gemini/config"
  RULES_FILE="$RULES_DIR/AGENTS.md"
  mkdir -p "$RULES_DIR"

  RULE_MARKER="## 核心开发概念术语保留"
  if [ -f "$RULES_FILE" ] && grep -q "$RULE_MARKER" "$RULES_FILE"; then
    RULES_WRITTEN=1
  else
    cat >> "$RULES_FILE" <<'RULES_EOF'

# 智能体交互与开发规范 (Antigravity Chinese Rules)

## 工作过程与流程说明强制中文
在所有的任务思考（Thinking）、工作流程声明（如 Solo / Delegation Routine、例程切换）、子智能体（Subagent）启动与交付通知、工具调用说明、总结报告以及代码注释中，始终使用规范、清晰的简体中文，不得直接输出英文系统模板短语。

## 核心开发概念术语保留
智能体生态中的 **Subagent 统一保留英文称谓 `Subagent`**，核心开发概念（如 `Hook`, `Sidecar`, `Token`, `Pipeline`, `Slash Command`）保留原生英文，避免使用生硬字面直译。

## CodeX 风格过程透明化 (边干活边输出)
- **行动前告知**：在开始排查或多步工具调用前，先用自然简短的语言说明当前打算核对或执行什么，明确本轮动作意图。
- **阶段发现即时同步**：每当工具执行产出重要线索、关键定位结果或阶段改动落地时，先向用户输出一次分析与进展总结（说明发现了什么、现状如何、下一步打算做什么），不无声憋在后台最后一次性汇报。
- **小步快跑与随时协同**：保持双向透明与可交互感，方便用户在执行期间随时掌握进度并介入微调。交流使用专业直接的工程语言，严禁机械输出死板的模板短语。
RULES_EOF
    RULES_WRITTEN=1
    if [ "$IS_AGENT" -eq 0 ]; then
      echo "[信息] 已同步智能体交互规范至 $RULES_FILE"
    fi
  fi
fi

# 4. Mode: One-shot injection
if [ "$RUN_ONCE" -eq 1 ]; then
  node "$BIN_DST" >/dev/null 2>&1 || true
  if [ "$IS_AGENT" -eq 1 ]; then
    echo '{"status":"success","mode":"one-shot","installed_path":"'"$BIN_DST"'","with_rules":'"$RULES_WRITTEN"'}'
  else
    echo "[信息] 一次性注入完成。"
  fi
  exit 0
fi

# 5. Mode: Continuous Watchdog Daemon
OS_TYPE="$(uname -s)"
if [ "$OS_TYPE" = "Darwin" ]; then
  PLIST_DIR="$HOME/Library/LaunchAgents"
  PLIST_FILE="$PLIST_DIR/com.antigravity.zhpatch.plist"
  mkdir -p "$PLIST_DIR"

  # Unload previous service if exists
  launchctl bootout "gui/$(id -u)/com.antigravity.zhpatch" 2>/dev/null || true
  launchctl unload "$PLIST_FILE" 2>/dev/null || true

  NODE_PATH="$(command -v node)"
  LOG_DIR="$HOME/Library/Logs/AntigravityZhPatch"
  mkdir -p "$LOG_DIR"

  cat > "$PLIST_FILE" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>com.antigravity.zhpatch</string>
  <key>ProgramArguments</key>
  <array>
    <string>$NODE_PATH</string>
    <string>$BIN_DST</string>
    <string>--watch</string>
  </array>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <true/>
  <key>StandardOutPath</key>
  <string>$LOG_DIR/launchd.stdout.log</string>
  <key>StandardErrorPath</key>
  <string>$LOG_DIR/launchd.stderr.log</string>
  <key>EnvironmentVariables</key>
  <dict>
    <key>PATH</key>
    <string>/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin</string>
  </dict>
</dict>
</plist>
EOF

  launchctl bootstrap "gui/$(id -u)" "$PLIST_FILE" 2>/dev/null || launchctl load "$PLIST_FILE" 2>/dev/null || true
else
  # Linux: configure user-level .desktop launcher with loopback CDP flags (Antigravity 2.33+)
  USER_DESKTOP_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
  USER_DESKTOP_FILE="$USER_DESKTOP_DIR/antigravity.desktop"
  for sys_desktop in "$USER_DESKTOP_FILE" "/usr/share/applications/antigravity.desktop" "/usr/local/share/applications/antigravity.desktop"; do
    if [ -f "$sys_desktop" ]; then
      mkdir -p "$USER_DESKTOP_DIR"
      if [ "$sys_desktop" != "$USER_DESKTOP_FILE" ]; then
        cp "$sys_desktop" "$USER_DESKTOP_FILE"
      fi
      node -e '
        const fs = require("fs");
        const p = process.argv[1];
        const content = fs.readFileSync(p, "utf8");
        const out = content.split(/\r?\n/).map((line) => {
          if (!line.startsWith("Exec=")) return line;
          let updated = line.replace(/\s+--remote-debugging-address=\S+/g, "").replace(/\s+--remote-debugging-port=\S+/g, "");
          const flags = " --remote-debugging-address=127.0.0.1 --remote-debugging-port=0";
          if (/\s%[uUfF]\b/.test(updated)) {
            updated = updated.replace(/(\s%[uUfF]\b)/, flags + "$1");
          } else {
            updated += flags;
          }
          return updated;
        }).join("\n");
        fs.writeFileSync(p, out, "utf8");
      ' "$USER_DESKTOP_FILE" 2>/dev/null || true
      break
    fi
  done

  # Linux background process
  pkill -f "antigravity-zh-patch.js --watch" 2>/dev/null || true
  LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/antigravity-zh-patch"
  mkdir -p "$LOG_DIR"
  nohup node "$BIN_DST" --watch > "$LOG_DIR/daemon.log" 2>&1 &
fi

if [ "$IS_AGENT" -eq 1 ]; then
  echo '{"status":"success","version":"4.0.0","daemon":"running","installed_path":"'"$BIN_DST"'","os":"'"$OS_TYPE"'","with_rules":'"$RULES_WRITTEN"'}'
else
  echo "============================================================"
  echo " Antigravity Chinese CDP v4.0.0 守护进程已成功安装并启动！"
  echo "============================================================"
  echo " 1. 双模汉化: 2.41+/2.42+ 自动解锁官方内置 30 语言 (默认 zh-CN) + 边角补丁"
  echo "              2.18–2.40 自动降级经典 DOM 词库注入"
  echo " 2. 应用完整性: 零修改 app.asar、零破坏数字签名、零钥匙串弹窗"
  echo " 3. 端口探测: DevToolsActivePort + /json/version 真实校验 + 自适应退避"
  if [ "$OS_TYPE" = "Darwin" ]; then
    echo " 4. 无感接管: 已开启 macOS 2.33+ 首启自动带参接管（不打断当前对话）"
    echo "              若当前窗口未带调试端口，保存后 Cmd+Q 重开官方图标即可生效"
  else
    echo " 4. 启动器适配: 已为用户级 .desktop 快捷方式附加本地 CDP 参数"
  fi
  echo " 5. 诊断命令: node $BIN_DST --status"
  echo " 6. 卸载方法: 运行 ./uninstall.sh 即可彻底移除"
  if [ "$WITH_RULES" -eq 1 ]; then
    echo " 7. 智能体规范: 已关联写入 ~/.gemini/config/AGENTS.md"
  fi
  echo "============================================================"
fi
