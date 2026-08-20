# AI Workbench & Memory Engineering

[![Validate](https://github.com/lj1099217671/ai-workbench-memory-engineering/actions/workflows/validate.yml/badge.svg)](https://github.com/lj1099217671/ai-workbench-memory-engineering/actions/workflows/validate.yml)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)

**Receipt-driven memory governance and workspace safety patterns for multi-tool AI workbenches on Windows.**

**面向 Windows 多 AI 工具工作台的可审阅、可回滚记忆治理与工作区安全范式。**

## English

AI Workbench & Memory Engineering is a vendor-neutral reference implementation for teams and individuals who use several AI coding or desktop tools against the same Windows machine.

It turns informal “session memory” into a reviewable pipeline:

```text
project memory / candidate
          │
          ▼
deterministic collector ──► review bundle ──► human decision
          │                                      │
          └────────────── receipts ◄────────────┘
                                                 │
                                                 ▼
                                      one controlled writer
                                      to shared memory
```

The project is intentionally conservative:

- project instructions remain the local source of truth;
- shared memory is read through a pinned Git commit;
- candidate submission and promotion are separate stages;
- collection never promotes content by itself;
- credentials, raw conversations, private business data, and runtime databases stay outside the repository;
- state-changing operations are guarded, bounded, and receipted.

This is a reference toolkit, not an AI model, hosted memory service, vendor integration, or guarantee that a local migration is safe without review.

## 中文

AI 工作台与记忆工程是一个与厂商无关的参考实现，面向在同一台 Windows 机器上并行使用多个 AI 编程/桌面工具的个人或团队。

它把随意的“会话记忆”整理为可审阅流水线：项目记忆或候选内容先进入确定性收集器，生成 review bundle，再由人工决定是否进入共享记忆；所有关键状态都有回执，只有一个受控写入者可以晋升共享内容。

本项目坚持以下边界：

- 项目规则优先，项目 SSOT 不被共享记忆覆盖；
- 共享记忆按固定 Git 提交读取，避免半更新视图；
- 候选投递、收集、人工融合、晋升严格分离；
- collector 不能自行写入权威库；
- 凭据、原始对话、业务数据、工具数据库和本机运行时不进仓库；
- 有状态操作必须有门禁、范围校验、回执和可逆路径。

## What is included

| Area | Contents |
| --- | --- |
| `Operations/` | Parameterized PowerShell scripts for context reads, candidate intake, deterministic review bundles, health checks, validation, and guarded migration experiments |
| `Launchers/` | A manifest-driven, project-gated launcher example |
| `examples/manifests/` | Sanitized, vendor-neutral contract examples; they contain no machine inventory or credentials |
| `Memory/` | The minimum governance policy and public/private data boundary |
| `docs/` | Architecture, implementation plan, maintainer guide, and research notes |
| `.github/` | CI, Dependabot, issue forms, pull-request template, and CODEOWNERS |

## Quick start

Requires Windows PowerShell 5.1 or PowerShell 7+, Git, and a local Git repository for the shared-memory root.

```powershell
git clone https://github.com/lj1099217671/ai-workbench-memory-engineering.git
Set-Location .\ai-workbench-memory-engineering

$env:AI_WORKBENCH_HOME = Join-Path $env:LOCALAPPDATA 'AI-Workbench'
$env:AI_SHARED_MEMORY_ROOT = Join-Path $env:AI_WORKBENCH_HOME 'Memory\Shared'
$env:AI_MEMORY_INBOX_ROOT = Join-Path $env:AI_WORKBENCH_HOME 'Memory\Inbox'
$env:AI_MEMORY_REVIEW_ROOT = Join-Path $env:AI_WORKBENCH_HOME 'Memory\Runtime\reviews'

pwsh -NoProfile -File .\Operations\Test-AIWorkbenchV3.ps1 `
  -RepositoryRoot (Get-Location).Path
```

The example manifests are documentation fixtures. Copy them into a private configuration area and replace placeholders with paths that you own before using the launcher or migration experiment. Do not commit the resulting private files.

## Design principles

1. **Project SSOT first.** Local project instructions and contracts are authoritative for that project.
2. **Separated delivery.** A tool may submit a candidate, but it cannot promote it.
3. **One writer.** Shared memory has one controlled promotion path.
4. **Pinned reads.** Readers use an explicit repository, commit, path, and validation boundary.
5. **Human approval.** A valid bundle is evidence for review, not authorization.
6. **Fail closed.** Ambiguous paths, unsafe names, reparse points, credential patterns, and missing gates stop the operation.
7. **Receipts over assertions.** State changes record what was planned, what happened, and how it was verified.
8. **Public by design.** The public repository contains contracts and synthetic examples, never private machine evidence.

## Safety boundary

The original local export may contain machine paths, user identifiers, disk identifiers, application state, business project names, or operational receipts. Those materials are deliberately not published here. See [the public data boundary](docs/public-data-boundary.md).

Do not paste API keys, access tokens, cookies, login state, raw chat logs, customer/store data, private URLs, or security findings into issues, pull requests, examples, or memory candidates.

## Project status

The first public release is a **reference baseline**. It captures the architecture and safe operating contracts; it is not a drop-in installer for every AI tool. Vendor-specific paths, login/session state, scheduled-task registration, and production migrations require a separate local project decision and verification.

## Further reading

- [Architecture](docs/architecture.md)
- [V3.0-lite public implementation plan](docs/AI工作台与记忆工程_落地执行案_V3.0-lite.md)
- [Maintainer guide](docs/ZCode-Fusion-Maintainer-Guide.md)
- [Contribution guide](CONTRIBUTING.md)
- [Security policy](SECURITY.md)
- [License](LICENSE)

## 致谢与依据

本项目的公开维护边界参考了 GitHub 社区健康文件、OpenSSF 安全基线，以及 Google Gemini CLI、OpenAI Codex、Anthropic Claude Code、Oracle template-repo、AWS SAM CLI 等公开项目的文档与仓库实践；研究记录见 [research notes](docs/RESEARCH_NOTES.md)。这些项目提供的是公开实践参考，本仓库不隶属于任何厂商，也不复制其私有代码或内部流程。
