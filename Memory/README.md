# Memory / 记忆目录

The public repository documents the contracts for a local memory system. Actual shared memory, inbox candidates, review bundles, runtime logs, and promotion receipts belong outside the repository.

公开仓库只描述本地记忆系统的合同；真实共享记忆、候选收件箱、review bundle、运行日志和晋升回执必须留在仓库外。

## Layers

- `Shared`: approved, stable, cross-project knowledge in a private Git repository.
- `Inbox`: candidate material awaiting deterministic collection and human review.
- `Runtime`: rebuildable bundles, logs, and receipts; never the authority.
- `Project memory`: facts and decisions owned by one project.

## Rule

Project instructions and project memory remain the local source of truth. Public examples use placeholders and synthetic content only.
