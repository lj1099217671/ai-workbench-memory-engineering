<div align="center">
  <h1>AI 工作台记忆工程</h1>
  <p><strong>面向多 AI 工作台的隐私优先、可审阅记忆治理层。</strong></p>
  <p>A privacy-first, receipt-driven memory layer for multi-agent workbenches.</p>

  <p>
    <a href="https://github.com/lj1099217671/ai-workbench-memory-engineering/actions/workflows/validate.yml"><img src="https://github.com/lj1099217671/ai-workbench-memory-engineering/actions/workflows/validate.yml/badge.svg" alt="验证"></a>
    <a href="https://github.com/lj1099217671/ai-workbench-memory-engineering/releases/latest"><img src="https://img.shields.io/github/v/release/lj1099217671/ai-workbench-memory-engineering?display_name=tag&sort=semver" alt="最新版本"></a>
    <a href="LICENSE"><img src="https://img.shields.io/github/license/lj1099217671/ai-workbench-memory-engineering" alt="Apache-2.0 许可证"></a>
  </p>

  <p><a href="README.md">English</a> · <a href="docs/architecture.md">架构</a> · <a href="CONTRIBUTING.md">贡献</a> · <a href="SECURITY.md">安全</a></p>
</div>

---

## 这是什么

AI 工作台记忆工程是一个面向 Windows 本机多 AI 编程/桌面工具的本地优先参考工具包。它把随意的会话记忆整理为一层小而明确的工作机制：有合同、有人工审批、有固定提交读取边界，也有可核验的执行回执。

核心原则是：

> 候选记忆可以自动收集，但权威内容必须经过明确决策才能晋升。

本项目与厂商无关，主要由项目规则、共享记忆 Git 仓库、PowerShell 操作脚本、合成样例和治理文档组成。公开仓库只发布可复用合同与合成样例，不发布任何人的本机私有导出。

## 它解决什么问题

多工具工作台如果没有边界，通常会出现三类风险：

- **权威漂移：** 临时会话笔记悄悄覆盖项目规则。
- **自动化越权：** 收集器直接写入共享记忆，或移动正在使用的工作区。
- **隐私泄露：** 路径、凭据、原始对话或业务数据进入可复用导出包。

本工具通过分离投递、固定提交读取、单一受控写入者、失败即停止检查和执行回执来降低这些风险。

## 工作流

```text
项目记忆 / 候选内容
          │
          ▼
确定性投递 ──► review bundle ──► 人工决策
          │                            │
          └──────────── 回执 ◄─────────┘
                                       │
                                       ▼
                            单一受控写入者
                            写入固定提交边界
```

collector 不会自行晋升内容。bundle 达到 `READY_FOR_HUMAN_REVIEW` 只表示“可以审阅”，不表示“已经批准”。

## 30 秒开始

先验证公开包本身，不需要连接真实记忆根目录：

```powershell
git clone https://github.com/lj1099217671/ai-workbench-memory-engineering.git
Set-Location .\ai-workbench-memory-engineering

pwsh -NoProfile -File .\Operations\Test-AIWorkbenchV3.ps1 `
  -RepositoryRoot (Get-Location).Path
```

只有 Windows PowerShell 5.1 时：

```powershell
.\Operations\Test-AIWorkbenchV3.ps1 -RepositoryRoot (Get-Location).Path
```

只查看脱敏启动器清单，不启动任何工具：

```powershell
.\Launchers\Invoke-AITool.ps1 -ListTools
```

仓库内的 manifest 只是文档样例。真正使用有状态操作前，应把样例复制到仓库外的私有配置目录，替换所有占位符，并先运行 `-WhatIf` 或计划模式。不要把生成后的私有配置提交到 Git。

## 仓库内容

| 目录 | 用途 |
| --- | --- |
| `Operations/` | 固定提交读取、候选投递、review bundle、健康检查、合同验证和受控迁移示例 |
| `Launchers/` | 带项目门禁和安全默认值的 manifest 启动器 |
| `examples/manifests/` | 仅含合成值的厂商无关合同样例 |
| `Memory/` | 记忆治理政策、晋升规则和公开/私有边界 |
| `docs/` | 架构、落地方案、维护者指南、项目元数据和研究依据 |
| `.github/` | CI、Dependabot、Issue 表单、PR 模板和 CODEOWNERS |

## 公开边界

可以公开：schema、合同、参数化脚本、合成样例、验证规则和通用文档。

必须留在私有环境：API key、token、cookie、登录/会话数据库、原始对话、客户/门店数据、私有 URL、本机清单和未脱敏回执。

发布前请阅读[公开数据边界](docs/public-data-boundary.md)。促成本项目的原始本地导出没有进入本仓库。

## 设计原则

1. **项目 SSOT 优先：** 项目规则和项目合同对该项目保持最高权威。
2. **投递与晋升分离：** 提交、收集、审阅和晋升是不同阶段。
3. **单一写入者：** 共享记忆只有一条受控晋升路径。
4. **固定提交读取：** 读取时明确仓库、提交、路径和验证边界。
5. **人工批准：** bundle 可以“待审阅”，但不能因此视为“已批准”。
6. **失败即停止：** 路径含糊、重解析点、不安全名称、凭据特征或缺少门禁时停止。
7. **回执优于口头断言：** 状态变化记录计划、结果和验证证据。
8. **公开设计：** 可复用合同公开，本机私有证据不公开。

## 它不是什么

- 不是 AI 模型、托管记忆 SaaS、向量数据库或厂商 SDK。
- 不是会静默改写权威库的自动“记忆同步器”。
- 不是可直接用于生产迁移的安装器，也不保证任何本机路径天然安全。
- 不是 Google、OpenAI、Anthropic、Oracle、Amazon、GitHub 或 Linux.do 的官方项目。

## 文档导航

- **先读：** [架构](docs/architecture.md) · [公开数据边界](docs/public-data-boundary.md)
- **运行：** [记忆政策](Memory/POLICY.md) · [维护者指南](docs/ZCode-Fusion-Maintainer-Guide.md)
- **规划：** [V3.0-lite 落地方案](docs/AI工作台与记忆工程_落地执行案_V3.0-lite.md) · [项目元数据](docs/PROJECT_METADATA.md)
- **安全参与：** [贡献指南](CONTRIBUTING.md) · [治理](GOVERNANCE.md) · [安全政策](SECURITY.md) · [支持](SUPPORT.md)
- **设计依据：** [研究记录](docs/RESEARCH_NOTES.md)

## 状态与兼容性

`v0.1.0` 是首个公开参考基线。它已通过仓库合同验证和 GitHub Actions 中的 PowerShell 静态分析，目标环境为 Windows PowerShell 5.1 或 PowerShell 7+，并假定共享记忆位于普通 Git 仓库中。

厂商安装、登录/会话状态、计划任务注册和生产迁移仍属于本地决策，必须单独获得批准并完成验证。

## 参与、报告安全问题与许可证

欢迎提交保持公开/私有边界、合同清晰度和可验证性的聚焦改进。提交 Issue 或 PR 前请阅读[贡献指南](CONTRIBUTING.md)；安全问题请按[安全政策](SECURITY.md)私下报告。

本项目采用 [Apache License 2.0](LICENSE)。
