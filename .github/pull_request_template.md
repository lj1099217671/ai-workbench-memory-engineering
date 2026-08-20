## Summary

<!-- What changed and why? / 改了什么，为什么？ -->

## Boundary review

- [ ] No credentials, tokens, cookies, or private URLs are included.
- [ ] No raw conversations, business data, private paths, or runtime databases are included.
- [ ] Examples remain synthetic or placeholder-based.
- [ ] State-changing behavior is bounded, guarded, and documented.
- [ ] Documentation and changelog were updated when the public contract changed.

## Validation

- [ ] `pwsh -NoProfile -File .\Operations\Test-AIWorkbenchV3.ps1 -RepositoryRoot (Get-Location).Path`
- [ ] I reviewed the staged diff and file list.

## Risk and rollback

<!-- Compatibility, security, migration, and rollback notes. -->
