<div align="center">
  <h1>AI Workbench Memory Engineering</h1>
  <p><strong>A privacy-first, receipt-driven memory layer for multi-agent workbenches.</strong></p>
  <p>面向多 AI 工作台的隐私优先、可审阅记忆治理层。</p>

  <p>
    <a href="https://github.com/lj1099217671/ai-workbench-memory-engineering/actions/workflows/validate.yml"><img src="https://github.com/lj1099217671/ai-workbench-memory-engineering/actions/workflows/validate.yml/badge.svg" alt="Validate"></a>
    <a href="https://github.com/lj1099217671/ai-workbench-memory-engineering/releases/latest"><img src="https://img.shields.io/github/v/release/lj1099217671/ai-workbench-memory-engineering?display_name=tag&sort=semver" alt="Latest release"></a>
    <a href="https://github.com/lj1099217671/ai-workbench-memory-engineering/stargazers"><img src="https://img.shields.io/github/stars/lj1099217671/ai-workbench-memory-engineering?style=flat" alt="GitHub stars"></a>
    <a href="LICENSE"><img src="https://img.shields.io/github/license/lj1099217671/ai-workbench-memory-engineering" alt="Apache-2.0 license"></a>
    <img src="https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell&logoColor=white" alt="PowerShell 5.1 or newer">
  </p>

  <p><a href="README.zh-CN.md">简体中文</a> · <a href="docs/architecture.md">Architecture</a> · <a href="CONTRIBUTING.md">Contributing</a> · <a href="SECURITY.md">Security</a></p>
</div>

---

## What this is

AI Workbench Memory Engineering is a local-first reference toolkit for people who run multiple coding or desktop agents on the same Windows machine. It turns informal session memory into a small, reviewable operating layer with explicit contracts, human approval, and auditable receipts.

The project is designed around one idea:

> A memory candidate can be collected automatically, but authority must be promoted deliberately.

It is vendor-neutral and works with project instructions, shared-memory repositories, PowerShell operations, and ordinary Git workflows. The public repository contains reusable contracts and synthetic fixtures—not a copy of anyone's private machine.

## Why it exists

Without a boundary, multi-agent workbenches tend to accumulate three risks:

- **Authority drift:** a convenient session note silently overrides project instructions.
- **Unsafe automation:** a collector writes directly to shared memory or moves a live workspace.
- **Privacy leakage:** paths, credentials, raw conversations, or business data enter a reusable export.

This toolkit addresses those risks with separated delivery, pinned reads, a single controlled writer, fail-closed checks, and receipts that record what was planned and verified.

## How it works

```text
project memory / candidate
          │
          ▼
deterministic intake ──► review bundle ──► human decision
          │                                      │
          └──────────────── receipts ◄──────────┘
                                                 │
                                                 ▼
                                      one controlled writer
                                      to shared memory
                                      at a pinned commit
```

The collector never promotes content by itself. A valid bundle is evidence for review, not authorization.

## 30-second quick start

The public package is safe to inspect without connecting a real memory root. Run the contract validator first:

```powershell
git clone https://github.com/lj1099217671/ai-workbench-memory-engineering.git
Set-Location .\ai-workbench-memory-engineering

pwsh -NoProfile -File .\Operations\Test-AIWorkbenchV3.ps1 `
  -RepositoryRoot (Get-Location).Path
```

On a machine with only Windows PowerShell 5.1, run the same script directly:

```powershell
.\Operations\Test-AIWorkbenchV3.ps1 -RepositoryRoot (Get-Location).Path
```

List the sanitized launcher manifest without launching a tool:

```powershell
.\Launchers\Invoke-AITool.ps1 -ListTools
```

The checked-in manifests are examples only. Before using a state-changing operation, copy a fixture to a private configuration area, replace every placeholder with a path you own, and keep that private file outside Git. Use `-WhatIf` or plan mode first.

## What is included

| Area | Purpose |
| --- | --- |
| `Operations/` | Parameterized PowerShell for pinned context reads, candidate intake, deterministic review bundles, health checks, validation, and a guarded migration example |
| `Launchers/` | Manifest-driven launcher with project gates and safe defaults |
| `examples/manifests/` | Vendor-neutral contract fixtures with synthetic values only |
| `Memory/` | Governance policy, promotion rules, and the public/private data boundary |
| `docs/` | Architecture, implementation plan, maintainer guide, metadata, and research notes |
| `.github/` | CI, Dependabot, issue forms, pull-request template, and CODEOWNERS |

## Safety model

| Public repository | Keep private |
| --- | --- |
| Schemas, contracts, parameterized scripts, synthetic examples, validation rules, and generic documentation | API keys, tokens, cookies, login/session databases, raw conversations, customer/store data, private URLs, live machine inventory, and unredacted receipts |

Read the [public data boundary](docs/public-data-boundary.md) before exporting anything. The original local export that motivated this project is intentionally not part of this repository.

## Design principles

1. **Project source of truth first.** Local project instructions and contracts remain authoritative for that project.
2. **Separate delivery from promotion.** Submission, collection, review, and promotion are distinct stages.
3. **One writer.** Shared memory has one controlled promotion path.
4. **Pinned reads.** Readers identify the repository, commit, path, and validation boundary.
5. **Human approval.** A bundle can be ready for review without being approved.
6. **Fail closed.** Ambiguous paths, reparse points, unsafe names, credential patterns, and missing gates stop the operation.
7. **Receipts over assertions.** State changes record the plan, result, and verification evidence.
8. **Public by design.** Reusable contracts are public; private machine evidence is not.

## What this is not

- Not an AI model, hosted memory SaaS, vector database, or vendor SDK.
- Not an automatic “memory sync” that can silently rewrite an authoritative store.
- Not a turnkey production migration or a guarantee that a local path is safe.
- Not an official Google, OpenAI, Anthropic, Oracle, Amazon, GitHub, or Linux.do project.

## Documentation map

- **Start here:** [Architecture](docs/architecture.md) · [Public data boundary](docs/public-data-boundary.md)
- **Operate:** [Memory policy](Memory/POLICY.md) · [Maintainer guide](docs/ZCode-Fusion-Maintainer-Guide.md)
- **Plan:** [V3.0-lite public implementation plan](docs/AI工作台与记忆工程_落地执行案_V3.0-lite.md) · [Project metadata](docs/PROJECT_METADATA.md)
- **Contribute safely:** [Contributing](CONTRIBUTING.md) · [Governance](GOVERNANCE.md) · [Security](SECURITY.md) · [Support](SUPPORT.md)
- **Why these choices:** [Research notes](docs/RESEARCH_NOTES.md)

## Status and compatibility

The `v0.1.0` release is a **public reference baseline**. It has passed the repository contract validator and PowerShell static analysis in GitHub Actions. It targets Windows PowerShell 5.1 or PowerShell 7+ and ordinary Git repositories.

Vendor-specific installation, login/session state, scheduled-task registration, and production migration remain local decisions that require their own approval and verification.

## Contributing, security, and license

Small, focused improvements are welcome when they preserve the public/private boundary. Read [CONTRIBUTING.md](CONTRIBUTING.md) before opening an issue or pull request. Report vulnerabilities privately according to [SECURITY.md](SECURITY.md).

Licensed under the [Apache License 2.0](LICENSE).

## Research basis

The repository structure and maintenance surface were informed by public practices from GitHub community-health files, OpenSSF, Google Gemini CLI, OpenAI Codex, Anthropic Claude Code, Oracle's template repository, and AWS SAM CLI. See [the research notes](docs/RESEARCH_NOTES.md) for links and the boundary between inspiration and affiliation.
