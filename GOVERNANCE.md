# Governance / 治理

## Roles

- **Maintainer**: owns the public contract, release decisions, security triage, and repository settings.
- **Contributor**: proposes focused changes with tests, documentation, and provenance.
- **Reviewer**: checks correctness, compatibility, public/private boundary, and rollback implications.

The current repository maintainer is the owner of the GitHub repository. A future maintainer should be recorded in a pull request and in the release notes.

## Decision policy

Routine documentation, tests, and bug fixes can be proposed by pull request. Contract changes, new state-changing operations, new external integrations, and license changes require explicit maintainer approval.

No script, collector, workflow, or manifest in this repository authorizes a production migration or promotion into a private shared-memory authority.

## Release policy

- Releases are tagged from `main` after CI passes and the staged diff is reviewed.
- Breaking contract changes require a changelog entry and migration notes.
- Security fixes may use an expedited review, but must retain a minimal audit trail.
- Generated private evidence is never a release artifact.

## 决策边界

公共仓库的 CI 通过不等于生产批准；私有工作区、登录状态、业务数据和真实回执仍由本机项目规则管理。
