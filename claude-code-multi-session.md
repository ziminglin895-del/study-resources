# Claude Code 多会话协作机制速查

> Claude Code 的多会话协作工具选型指南——**按场景选机制，不强行套用一种**。
> 信息截至 2026-08。Claude Code 版本迭代快，用前确认当前文档。

---

## 一、Cross-session messaging（跨会话消息）

Claude Code 内置的跨会话能力：让 Claude 通过内置工具给其他会话发消息。

- **平台限制**：官方明确 **Windows 原生不支持**，仅 macOS / Linux（含 WSL 2）。Windows 用户需要 WSL 2 才能用。
- **不是 slash command**：用自然语言让 Claude 代发，底层是两个内置工具（ListAgents + SendMessage）。
- **配套命令**：`/list-agents`（`/peers` 别名）、`/rename`、`/status`。
- **入站限制**：入站消息不能代批权限、不能改配置。
- **配置**：`settings.json` 里的 `crossSessionInbound`（`accept` / `hold` / `refuse`）、`isolatePeerMachines`。

## 二、Windows 原生可用的替代

| 需求 | 用 |
|---|---|
| 后台长任务跑完自动汇报 | 后台会话（Bash run_in_background / Monitor 完成通知） |
| 多项目并行协调、监视多个会话 | `claude agents` CLI（agent view） |
| 手机 / 跨设备操控 | Remote Control |
| Claude 孵化一组协作会话 | Agent teams |
| 延续对话上下文 | `/resume`、`/fork`、`--continue` |

## 三、场景选择逻辑（决策树）

```
单会话单任务
  └─ 不套用，直接做

后台长任务完成要汇报
  └─ 后台会话 / Monitor

多项目并行协调、监视多个会话
  ├─ Windows 原生 → agent view（claude agents CLI）
  └─ macOS / Linux / WSL2 → cross-session messaging

手机 / 跨设备操控
  └─ Remote Control

Claude 孵化一组协作会话
  └─ Agent teams

延续对话上下文
  └─ /resume / /fork / --continue
```

## 四、已知坑

- Agent team 的 teammate **不在** `/list-agents` 列表里
- 拒绝 `SendMessage` 权限会同时禁用对 subagent / teammate 的投递
- 平台限制常被忽略 → 选错机制白折腾：**先确认你的平台支持什么，再选机制**

## 文档

官方：`code.claude.com/docs/en/cross-session-messaging.md`
