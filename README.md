# Antigravity Chinese CDP v4.0 (antigravity-chinese-cdp)

基于 Chrome DevTools Protocol (CDP) 的 Google Antigravity 零改包双模中文本地化与自愈守护套件。

> **v4.0.0 核心升级**：适配 Antigravity 2.33+（默认关闭 CDP 端口）与 2.41+/2.42+（内置 30 种官方语言包 / 7,311 条简体中文）。无需修改 `app.asar`，无破坏签名，无钥匙串弹窗。

---

## 机制特点

1. **双模汉化引擎（Hybrid Native i18n + DOM Fallback）**：
   - **Antigravity 2.41+ / 2.42+ 优先模式**：通过 CDP `Fetch` 在内存中解锁官方内置的 `enable-i18n` 开关并将默认回退语言设为 `zh-CN`（可由 `ANTIGRAVITY_ZH_LOCALE` 覆盖），直接启用官方内置 30 种语言包与「设置 → 外观 → 语言」原生选择器；不覆写用户已保存的语言偏好，用户切到非中文时补丁层自动休眠不干预。
   - **边角补丁与旧版兼容（2.18–2.40）**：对官方未覆盖的边角文案、右键菜单及旧版客户端，自动无缝降级回精简 DOM 补丁引擎。
2. **适配 2.33+ 跨平台零侵入 CDP 端口接管**：
   - **macOS**：`LaunchAgent` 守护进程内置 5 重安全锁的“首启自动带参接管”（仅在启动 1–15 秒内、无 CDP 端口、同 PID 未处理且冷却通过时优雅重启并附加 `--remote-debugging-address=127.0.0.1 --remote-debugging-port=0`），绝不打断正在使用中的会话。可通过 `ANTIGRAVITY_ZH_NO_TAKEOVER=1` 关闭。
   - **Linux / Windows**：安装脚本自动为用户级 `.desktop` / `Antigravity.lnk` 快捷方式幂等附加本地回环 CDP 参数，卸载时同步清理。
3. **零文件修改与完整签名保留**：
   - 不修改或替换客户端的 `app.asar` 文件。
   - 保留 Google 官方二进制数字签名，在 macOS 下不会因代码签名变动而触发钥匙串（Safe Storage）访问授权弹窗。
4. **Chromium 原生 DevToolsActivePort 探测与 `/json/version` 真实校验**：
   - 优先通过 Chromium 原生 `DevToolsActivePort` 规范读取调试端口，零子进程开销，彻底解决跨平台兼容难题。
   - Fallback（`tasklist` / `netstat` / `ps` / `lsof`）扫描出的候选端口均必须通过 `/json/version` 校验为真实 CDP 端点，根治误抓内部非 CDP 端口导致静默空转的问题；同时自动跳过 `data:` / `about:blank` 闪屏页。
5. **功耗敏感型自适应退避守护**：
   - 注入成功且页面处于稳定健康状态时，自动将检测周期从 2 秒拉长至 12 秒，极大降低笔记本电池与 CPU 开销；
   - 捕获端口文件变动、新窗口开启或客户端重启时，毫秒级恢复高频探测并重新自愈挂载。
6. **面向现代 AI 架构的开发者术语保留**：
   - 深度审校并规范开发者原生概念：完备保留 **Subagent**、**Hook**、**Sidecar**、**Slash Command**、**Token** 等术语，消除歧义与不准确的生硬字面直译。
7. **富文本输入框与模型区域隔离**：
   - 包含针对 Lexical 富文本编辑器、活动光标焦点（`document.activeElement`）、代码块及 AI 响应正文的物理隔离规则，防止打字中断或误翻正文。
   - 独立隔离模型选择器组件，模型技术标识与思考状态保持原生展示。
8. **自动化构建与转义工具链**：
   - 提供 `tools/build.js`，直接维护 `dict/zh-CN.json`，一键编译、压缩转义并生成独立的 `bin/antigravity-zh-patch.js`，Patch 版本号自动递增。

---

## 安装方法

### 方式一：macOS / Linux 一键安装（单行指令，无需提前克隆）

打开终端并直接运行：

```bash
curl -fsSL https://raw.githubusercontent.com/ZHUOLIN0928/antigravity-chinese-cdp/main/install.sh | bash
```

> **提示**：若希望一键同步中文智能体交互规范（强制中文，保留 Subagent、Hook、Sidecar 原生术语至 `~/.gemini/config/AGENTS.md`），可追加 `--with-rules          # 可选：同步写入中文交互、术语保留及 CodeX 风格流式输出规则
> ```bash
> curl -fsSL https://raw.githubusercontent.com/ZHUOLIN0928/antigravity-chinese-cdp/main/install.sh | bash -s -- --with-rules          # 可选：同步写入中文交互、术语保留及 CodeX 风格流式输出规则
> ```

安装脚本将自动执行以下操作：
* 将守护脚本部署至 `~/.antigravity-zh-cdp/bin/`；
* 在 macOS 上注册 `LaunchAgent`（`com.antigravity.zhpatch.plist`），实现开机自启与后台常驻；
* 如果当前 Antigravity 正在运行，脚本会立即完成注入，界面即时显示中文。

### 方式二：Windows 一键安装

在命令提示符或 PowerShell 中运行：

```bat
install.bat --with-rules          # 可选：同步写入中文交互、术语保留及 CodeX 风格流式输出规则
```

### 方式三：面向 AI 智能体（Agent）自动化安装

本项目原生支持 AI 编程助手（如 Cursor、Claude Code、Codex、Antigravity 等）执行无交互静默部署。详细调用约定请参见 [AGENTS.md](AGENTS.md)。

```bash
# 智能体专用无交互指令（输出标准化 JSON）
curl -fsSL https://raw.githubusercontent.com/ZHUOLIN0928/antigravity-chinese-cdp/main/install.sh | bash -s -- --agent --with-rules          # 可选：同步写入中文交互、术语保留及 CodeX 风格流式输出规则
```

---

## 开发与构建

本项目提供完善的工程化自动化工具链：

```bash
# 运行自动化测试套件（术语校验、DevToolsActivePort 机制、自适应退避与语法）
npm test

# 从 dict/zh-CN.json 自动构建编译独立补丁脚本（版本号自动递增）
npm run build
```

---

## 卸载方法

如需彻底移除汉化守护并恢复原生英文：

### macOS / Linux

```bash
curl -fsSL https://raw.githubusercontent.com/ZHUOLIN0928/antigravity-chinese-cdp/main/uninstall.sh | bash
```

### Windows

```bat
uninstall.bat
```

---

## 诊断与高级参数

```bash
# 查看当前进程、DevToolsActivePort、有效 CDP 端口与各窗口双模状态（JSON）
node ~/.antigravity-zh-cdp/bin/antigravity-zh-patch.js --status

# macOS 显式手动带参重启并等待注入（仅在你希望立即切换当前窗口时运行）
node ~/.antigravity-zh-cdp/bin/antigravity-zh-patch.js --relaunch
```

可用环境变量：

| 变量 | 默认值 | 说明 |
| --- | --- | --- |
| `ANTIGRAVITY_ZH_NO_TAKEOVER` | 未设置 | 设为 `1` 时关闭 macOS 首启自动带参接管 |
| `ANTIGRAVITY_ZH_CDP_PORT` | `0`（系统随机空闲端口） | 指定回环 CDP 调试端口（`1–65535`） |
| `ANTIGRAVITY_ZH_LOCALE` | `zh-CN` | 2.41+/2.42+ 解锁官方内置 i18n 时的默认回退语言 |

---

## 词库与覆盖范围

* **官方内置语言包（2.41+ / 2.42+）**：通过 CDP 内存解锁直用官方 30 种语言包（含 7,311 条官方简体中文）与原生语言选择器。
* **兜底精确词条**：6,112 条（完整覆盖 Antigravity v2.18.0–v2.34.0 设置面板、界面布局、终端沙箱与权限预设、编排器设置、听写语言、内置浏览器、语音模式、自动化任务、SSH 远程主机、GitHub PR 连接器、Swarm 面板、快捷键系统、旁路提问及扩展市场）。
* **动态正则规则**：410 组（覆盖思考时间、工作耗时、相对时间戳、多步骤工具合并摘要、查找匹配计数、模型下线通知等）。
* **适配版本**：Google Antigravity v2.42.0 / v2.41.x（双模优先）及 v2.18.0–v2.40.x（经典 DOM 注入）。

所有词条与规则已在 [`dict/zh-CN.json`](dict/zh-CN.json) 中完整开放。

---

## 致谢与开源溯源

本项目的底层定位为 **Chrome DevTools Protocol (CDP) 运行期内存注入方案**，旨在解决 macOS/Windows 下直接修改 `app.asar` 带来的代码签名破坏与钥匙串弹窗问题。本项目的词库与架构演进充分尊重并吸收了开源社区现有项目的成果，特此做出完整来源声明与致谢：

* **社区贡献者**：
  - 特别致谢 **[@ichika000](https://github.com/ichika000)**，提交 PR #2 与 PR #4，完成了 Chromium 原生 `DevToolsActivePort` 端口发现、自适应退避降载机制、Antigravity v2.29.0 全量快捷键与自动化模块适配，并推动了 Agent / Subagent 现代开发者术语规范的落地；v4.0.0 进一步完成了 2.33+ 跨平台接管与 2.41+/2.42+ 原生内置 i18n 双模架构升级。
* **[tobemaster56/antigravity-zh](https://github.com/tobemaster56/antigravity-zh)**：
  - 感谢其探索并验证了通过 CDP `Fetch` 在内存中解锁 Antigravity 2.41+/2.42+ 官方内置 `zh-CN` 语言包的方案，v4.0.0 原生解锁模块受其启发实现。
* **[antigravity-chinese/antigravity-chinese-Zero-Touch](https://github.com/antigravity-chinese/antigravity-chinese-Zero-Touch)**：
  - 感谢其提出的 Antigravity 2.33+ macOS 首启自动带参接管与多锁安全状态机思路，v4.0.0 接管策略受其启发实现。
* **[yiheng8023/antigravity-chinese](https://github.com/yiheng8023/antigravity-chinese)**：
  - 感谢其持续追踪官方版本并开源维护的 Antigravity v2.29.0 设置面板、内置浏览器及语音模式增量词库；
  - 本项目融合并吸收了其对设置项及部分动态正则规则的翻译成果。
* **[qqxpee/antigravity2-cn](https://github.com/qqxpee/antigravity2-cn)**：
  - 感谢其基础词库沉淀与社区共建；
  - 本项目融合了其 v2.29.0 补丁词条（`page_v229_patch.json`）；
  - 本项目作者此前曾向其贡献 1,454 条 v2.18.1 简繁双语词条、Lexical 输入焦点保护及步骤耗时正则（详见 PR #34 及 commit `175cce6`）。
* **[kdczyz/antigravity-chinese](https://github.com/kdczyz/antigravity-chinese)**：
  - 感谢其早期通过 CDP 调试端口从外部进行页面探测与注入的原型探索。

---

## 许可证

本项目采用 [MIT License](LICENSE) 开源。
