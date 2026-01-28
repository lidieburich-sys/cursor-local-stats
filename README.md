# Cursor Local Stats 📊

> 完全基于本地数据的 Cursor 使用量监控工具，无需调用任何 API

![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)
![Platform](https://img.shields.io/badge/platform-macOS-lightgrey.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

## 为什么需要这个工具？

Cursor 官方插件（如 Cursor Stats）需要通过 API 认证来获取使用数据。但如果你的账号存在以下情况，官方插件可能无法正常工作：

- 🚫 账号认证状态异常
- 🚫 无法正常登录 Cursor 官网
- 🚫 API 返回 401/403 错误

**Cursor Local Stats** 完全基于本地数据库和日志文件，**不需要任何网络请求**，所以：

- ✅ **无需 API 认证** - 账号受限也能用
- ✅ **完全离线运行** - 隐私安全
- ✅ **即装即用** - 无需复杂配置

## 功能特性

- 📂 **会话统计** - 查看历史和指定时间段的会话数、消息数
- 📈 **每日明细** - 按日期分组的使用详情
- 🤖 **模型分布** - 各模型的调用次数统计
- 💰 **费用估算** - 基于模型调用的粗略费用估算
- 🎨 **美观输出** - 彩色终端 + 进度条可视化

## 截图演示

```
╔═══════════════════════════════════════════════════════════════════╗
║   ██████╗██╗   ██╗██████╗ ███████╗ ██████╗ ██████╗               ║
║  ██║     ██║   ██║██████╔╝███████╗██║   ██║██████╔╝              ║
║          📊 Local Stats v1.0.0                                    ║
╚═══════════════════════════════════════════════════════════════════╝

📂 会话统计
  历史总计
  ├── 会话数: 36
  └── 消息数: 1819

📈 使用详情 (自 2026-01-28)
  日期           会话    消息
  ───────────────────────────────────
  2026-01-28       8      218  ████████████████████

🤖 模型使用分布
  🟣 claude-4.5-opus-high-thinking    █████████████████  292 次
  🔵 claude-4.5-sonnet-thinking       ██                  24 次

💰 费用估算
  预估总费用: $44.52 USD
```

## 安装

### 方法一：直接下载

```bash
# 下载脚本
curl -o ~/cursor_usage.sh https://raw.githubusercontent.com/lidieburich-sys/cursor-local-stats/main/cursor_usage.sh

# 添加执行权限
chmod +x ~/cursor_usage.sh
```

### 方法二：克隆仓库

```bash
git clone https://github.com/lidieburich-sys/cursor-local-stats.git
cd cursor-local-stats
chmod +x cursor_usage.sh
```

## 使用方法

### 基本用法

```bash
# 统计本月数据
~/cursor_usage.sh

# 统计从指定日期起的数据
~/cursor_usage.sh 2026-01-01

# 快速模式（跳过模型统计，更快）
~/cursor_usage.sh -q

# 查看帮助
~/cursor_usage.sh --help
```

### 命令参数

| 参数 | 说明 |
|------|------|
| `-h, --help` | 显示帮助信息 |
| `-v, --version` | 显示版本号 |
| `-q, --quick` | 快速模式，跳过模型统计 |
| `YYYY-MM-DD` | 指定统计起始日期 |

## 数据来源

本工具读取以下本地文件：

| 数据 | 来源 |
|------|------|
| 会话/消息统计 | `~/Library/Application Support/Cursor/User/globalStorage/state.vscdb` |
| 模型调用记录 | `~/Library/Application Support/Cursor/logs/*/cursor.hooks.log` |
| 账号信息 | `state.vscdb` 数据库 |

## 支持的模型

费用估算支持以下模型（价格为估算值）：

| 模型 | 估算价格/次 |
|------|------------|
| Claude Opus | $0.15 |
| Claude Sonnet | $0.03 |
| Claude Haiku | $0.005 |
| GPT-4o | $0.08 |
| GPT-4 Turbo | $0.10 |
| GPT-3.5 | $0.002 |
| o1-preview | $0.15 |
| o1-mini | $0.05 |
| Gemini | $0.02 |

> ⚠️ 费用仅供参考，实际费用以 Cursor 账单为准

## 系统要求

- **操作系统**: macOS（暂不支持 Windows/Linux）
- **依赖**: `sqlite3`, `python3`（macOS 自带）
- **Cursor**: 需要安装并至少使用过一次

## 与官方插件对比

| 特性 | 官方插件 | Local Stats |
|------|---------|-------------|
| 需要 API 认证 | ✅ 需要 | ❌ 不需要 |
| 精确 Token 数 | ✅ 有 | ❌ 无 |
| 精确费用 | ✅ 有 | ⚠️ 估算 |
| 账号受限可用 | ❌ 不可 | ✅ 可以 |
| 离线运行 | ❌ 不可 | ✅ 可以 |
| 隐私安全 | ⚠️ 需联网 | ✅ 完全本地 |

## 常见问题

### Q: 为什么模型统计显示"暂无数据"？

A: 模型调用记录存储在 `cursor.hooks.log` 文件中。如果你最近才开始使用 Cursor，或者 Cursor 版本更新后日志格式有变化，可能会出现这种情况。会话和消息统计不受影响。

### Q: 费用估算准确吗？

A: 不准确。这只是基于模型调用次数的粗略估算，实际费用取决于 Token 消耗量。请以 Cursor 官方账单为准。

### Q: 支持 Windows 吗？

A: 目前只支持 macOS。Windows 版本的数据库路径不同，欢迎 PR 适配。

## 贡献

欢迎提交 Issue 和 Pull Request！

- 🐛 Bug 报告
- 💡 功能建议
- 🌍 多平台适配
- 📝 文档改进

## 许可证

MIT License - 详见 [LICENSE](LICENSE)

## 致谢

- 感谢 Cursor 提供的优秀 AI 编程工具
- 灵感来源于 [cursor-stats](https://github.com/Dwtexe/cursor-stats) 插件

---

如果这个工具对你有帮助，欢迎给个 ⭐ Star！
