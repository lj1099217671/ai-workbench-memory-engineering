# Architecture / 架构

## Purpose

This repository separates three things that are often mixed together:

1. **Project memory**: local notes and rules that belong to one project.
2. **Candidates**: distilled, reviewable lessons proposed for reuse elsewhere.
3. **Shared authority**: a Git repository containing only approved, stable, cross-project knowledge.

本项目把容易混在一起的三类内容分开：项目专属记忆、待审候选经验、以及只包含已批准跨项目知识的共享权威库。

## Pipeline

```text
┌────────────────┐     ┌────────────────────┐     ┌──────────────────┐
│ project memory │ ──► │ candidate inbox    │ ──► │ deterministic     │
│ and tool close │     │ one file per item  │     │ review collector  │
└────────────────┘     └────────────────────┘     └─────────┬────────┘
                                                            │
                                                            ▼
                                                    ┌───────────────┐
                                                    │ human review   │
                                                    │ value + dedupe │
                                                    └──────┬────────┘
                                                           │ approval
                                                           ▼
                                                    ┌───────────────┐
                                                    │ one promoter   │
                                                    │ + Git commit   │
                                                    └──────┬────────┘
                                                           ▼
                                                    ┌───────────────┐
                                                    │ pinned reader  │
                                                    │ and receipt    │
                                                    └───────────────┘
```

The collector can reject malformed or credential-bearing candidates, but it cannot decide that a candidate is valuable and cannot write the shared authority. A valid bundle is an input to judgment, not an approval receipt.

## State model

```text
LOCAL_NOTE
   │ distilled by a tool or maintainer
   ▼
CANDIDATE ──(schema/secret/path checks)──► REVIEW
   │                                         │
   │ rejected                                │ human approval + dedupe
   ▼                                         ▼
REJECTED                                PROMOTED
                                              │
                                              ▼
                                      SHARED_COMMIT
```

Every state-changing transition should record:

- the input identity or hash;
- the selected scope;
- the actor and authorization boundary;
- the before/after commit or snapshot;
- verification evidence;
- rollback or quarantine instructions when applicable.

## Reader consistency

A reader should pin all four of these values:

| Value | Meaning |
| --- | --- |
| repository | The one approved shared-memory repository |
| commit | The immutable commit used for this session |
| path | The single memory file being read |
| validation | Reachability, tracked-object, encoding, and schema checks |

Do not silently switch commits during one read session. If the commit is not reachable from the current authority, stop and report the boundary.

## Workspace safety

The launcher and migration example use the following safety rules:

- a concrete project directory is required;
- registered container roots are not accepted as projects;
- reparse points are rejected unless a separately reviewed contract allows them;
- source and target paths must be inside an explicit allowlist;
- the current working directory must not be inside a tree being moved;
- state-changing mode is opt-in and writes a receipt;
- a dry run is the default path in public examples.

## What this architecture does not prove

A passing validator proves only that the checked files satisfy the checked contract at that time. It does not prove that a vendor application has reloaded configuration, that a scheduled task is registered, that a production writer has exited, or that business data is complete. Those require separate, authorized, live-state verification.
