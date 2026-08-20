# Contributing / 参与贡献

Thank you for helping improve AI Workbench & Memory Engineering. Contributions are welcome when they improve the public, vendor-neutral contract without exposing private machine state.

感谢你改进 AI 工作台与记忆工程。只接受能够改善公开、与厂商无关合同，同时不暴露本机私有状态的贡献。

## Before opening an issue or pull request

- Search existing issues and pull requests first.
- Do not include credentials, raw conversations, private URLs, customer/store data, login state, or unredacted logs.
- For security vulnerabilities, follow [SECURITY.md](SECURITY.md); do not use a public issue.
- Keep a change focused and describe the user-visible reason.

## Local checks

Run the following from the repository root:

```powershell
pwsh -NoProfile -File .\Operations\Test-AIWorkbenchV3.ps1 `
  -RepositoryRoot (Get-Location).Path
```

If PowerShell 7 is unavailable, Windows PowerShell 5.1 is supported for the scripts that do not require PowerShell 7-only features. State which shell and Windows version you used.

## Pull requests

1. Create a feature branch from `main`.
2. Make the smallest complete change.
3. Update documentation and synthetic examples when a contract changes.
4. Run the validator and review the staged diff.
5. Explain security, privacy, rollback, and compatibility effects.

The maintainer may request a public/private boundary review even when automated checks pass. CI is evidence, not approval for a production migration.

## Commit messages

Use a short imperative subject, for example:

```text
docs: clarify candidate promotion gate
fix: reject reparse-point runtime roots
test: validate placeholder manifest schema
```

## AI-assisted contributions

AI-assisted work is allowed. The contributor remains responsible for understanding, testing, licensing, provenance, and security of the submitted change. Do not paste private repository content into a public model prompt or public issue.
