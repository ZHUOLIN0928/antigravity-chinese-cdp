#!/usr/bin/env bash
# ==============================================================================
# Antigravity Chinese CDP - Uninstall & Cleanup (macOS / Linux)
# ==============================================================================

set -e

INSTALL_DIR="$HOME/.antigravity-zh-cdp"
PLIST_FILE="$HOME/Library/LaunchAgents/com.antigravity.zhpatch.plist"

IS_AGENT=0
for arg in "$@"; do
  if [ "$arg" = "--agent" ] || [ "$arg" = "--quiet" ] || [ "$arg" = "-q" ]; then
    IS_AGENT=1
  fi
done

# 1. Stop launchd on macOS
if [ -f "$PLIST_FILE" ]; then
  launchctl bootout "gui/$(id -u)/com.antigravity.zhpatch" 2>/dev/null || true
  launchctl unload "$PLIST_FILE" 2>/dev/null || true
  rm -f "$PLIST_FILE"
fi

# 2. Kill any running patch processes
pkill -f "antigravity-zh-patch.js" 2>/dev/null || true

# 3. Clean up injected CDP flags in Linux user-level .desktop launcher
USER_DESKTOP_FILE="${XDG_DATA_HOME:-$HOME/.local/share}/applications/antigravity.desktop"
if [ -f "$USER_DESKTOP_FILE" ] && command -v node >/dev/null 2>&1; then
  node -e '
    const fs = require("fs");
    const p = process.argv[1];
    const content = fs.readFileSync(p, "utf8");
    const out = content.split(/\r?\n/).map((line) => {
      if (!line.startsWith("Exec=")) return line;
      return line
        .replace(/\s+--remote-debugging-address=127\.0\.0\.1\b/g, "")
        .replace(/\s+--remote-debugging-port=\d+\b/g, "");
    }).join("\n");
    fs.writeFileSync(p, out, "utf8");
  ' "$USER_DESKTOP_FILE" 2>/dev/null || true
fi

# 4. Remove files
rm -rf "$INSTALL_DIR"

if [ "$IS_AGENT" -eq 1 ]; then
  echo '{"status":"success","action":"uninstalled"}'
else
  echo "[信息] Antigravity Chinese CDP 守护进程已停止，相关配置已清理完成。"
fi
