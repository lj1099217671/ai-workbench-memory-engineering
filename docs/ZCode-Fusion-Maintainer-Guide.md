# Fusion Maintainer Guide / 融合维护者指南

This guide describes the public operating model for the shared-memory maintainer. It does not grant access to any private workbench or authorize production changes.

本文描述公开参考项目中的共享记忆维护流程，不授予任何私有工作台访问权，也不构成生产变更授权。

## 1. Start with the project boundary

Confirm the exact project root, read its local instructions, and identify whether the request is read-only, a candidate submission, a review, or an authorized state change. If the boundary is unclear, stop before reading private material.

## 2. Check the candidate inbox

Use a private inbox configured by environment variables:

```powershell
$env:AI_MEMORY_INBOX_ROOT
$env:AI_MEMORY_REVIEW_ROOT
pwsh .\Operations\New-AIMemoryReviewBundle.ps1
```

The collector checks names, frontmatter, timestamps, duplicate IDs, size, and credential patterns. It reports `REVIEW` or `REJECT`; it never promotes content.

## 3. Judge each candidate

For every candidate, answer:

| Question | Decision rule |
| --- | --- |
| Value | Is the lesson stable and reusable across projects or tools? |
| Deduplication | Is it materially different from existing shared knowledge? |
| Ownership | Does it belong in shared memory, project memory, or nowhere? |
| Evidence | Can the claim be explained without publishing private evidence? |

Keep business-specific facts, customer data, local paths, and unverified assumptions in the private project boundary.

## 4. Promote only after approval

Approval is an explicit user decision. A clean bundle, a `PUBLISHED` marker, a zero error count, or a successful test does not replace approval. The promoter should be the only writer to the shared authority and should create one auditable Git commit.

## 5. Report the result

Report the count reviewed, the decision for each candidate, the resulting commit, and any rejected or deferred items. Separate proven facts from unknowns. Do not claim that a reader has reloaded a new commit unless that live state was checked.

## 6. Recovery

If promotion fails, keep the candidate and review bundle intact. Do not delete competing explanations or silently merge them. Quarantine only with an explicit reason and a receipt. Restore from Git or a verified backup after confirming the exact target and scope.

## 7. Public-project rule

The public repository contains the procedure and synthetic fixtures, not the private inbox, raw bundle, operational receipts, login state, or machine inventory.
