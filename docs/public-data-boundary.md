# Public data boundary / 公开数据边界

The public repository is an intentionally curated export. A local implementation may contain more evidence than a public repository should expose.

## Publishable

- generic architecture and state diagrams;
- parameterized scripts with safe defaults;
- JSON schemas and synthetic examples;
- deterministic validation rules;
- documentation of approval, rollback, and ownership boundaries;
- sanitized test results that contain no local identifiers.

## Keep private

- usernames, home directories, disk serials, volume IDs, SIDs, junction targets, and machine inventory;
- real application paths, login/session state, cookies, databases, caches, or tool logs;
- raw review bundles and operational receipts that disclose the local environment;
- business names, store rosters, sales/review data, private APIs, field mappings, and internal reports;
- credentials, tokens, private keys, private URLs, and security findings;
- claims that cannot be independently verified by a public reader.

## Treatment of the local export

The local source package used to prepare this repository contained valuable design history, but it also contained environment-specific manifests and receipts. The public release therefore keeps the design patterns and replaces local evidence with placeholders and synthetic fixtures. This is a deliberate publication boundary, not a data-loss operation: the original local package remains outside this repository.

## Review checklist

Before publishing a change, scan for:

- absolute Windows paths and user names;
- email addresses and private URLs;
- API key, token, password, secret, credential, cookie, and authorization patterns;
- private business/project names;
- generated runtime files and databases;
- copied third-party material without provenance or license.

If a file is useful only because it proves what happened on one machine, keep it private and publish a redacted contract or synthetic example instead.
