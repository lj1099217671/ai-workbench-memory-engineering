# Memory policy / 记忆治理政策

## Authority

1. Project-local instructions and contracts are authoritative for that project.
2. Shared memory contains only stable, reviewed, cross-project knowledge.
3. The inbox contains candidates, not authority.
4. Runtime bundles and receipts are evidence, not memory content.

## Candidate rules

- Include a conclusion, WHY, scope, tags, and verification note.
- Do not include credentials, raw conversations, customer/store data, private APIs, or unverified claims.
- Use one candidate file per lesson and a stable unique ID.
- Candidate collection is deterministic and read-only with respect to shared authority.

## Promotion rules

- A human must approve promotion.
- One controlled writer performs the promotion.
- Deduplicate against the pinned shared commit before writing.
- Record the resulting commit and any deferred or rejected candidates.
- Never silently delete conflicting explanations; preserve them for review.

## Read rules

- Pin the repository, commit, path, and validation boundary.
- Do not repin in the middle of one read session.
- Stop if the commit is unreachable, the path is untracked, or the content fails the expected schema.

## Public boundary

The public repository contains generic rules and synthetic fixtures. It must not contain local memory, raw chat, credentials, runtime databases, business data, or machine inventory.
