# Research notes / 研究依据

Reviewed for the public landing-page refresh on 2026-08-20. The goal was to borrow observable maintenance patterns—not copy wording, code, branding, or private process.

This project uses public practices as design inputs, not as a claim of affiliation or certification. No private repository content, vendor credential, or community post is copied into this project.

## Official and high-signal references

| Source | Public practice used here |
| --- | --- |
| [GitHub community health files](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file) | Make contribution, conduct, security, and support expectations visible in the repository |
| [GitHub issue and pull-request templates](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/about-issue-and-pull-request-templates) | Standardize the minimum context required for actionable reports and reviews |
| [OpenSSF Scorecard](https://github.com/ossf/scorecard) and [OSPS Baseline](https://openssf.org/) | Treat branch/release/dependency/security hygiene as repository contracts, not afterthoughts |
| [Google Gemini CLI](https://github.com/google-gemini/gemini-cli/blob/main/CONTRIBUTING.md) | Require preflight checks, focused changes, documentation updates, and human review of AI-assisted work |
| [Google Gemini CLI README](https://github.com/google-gemini/gemini-cli/blob/main/README.md) | Put the product promise, badges, quick install, feature map, documentation, security, and contribution path on the landing page |
| [OpenAI Codex README](https://github.com/openai/codex/blob/main/README.md) | Lead with a short identity statement, provide platform-specific quick starts, and link directly to documentation, contributing, building, and license files |
| [Anthropic Claude Code README](https://github.com/anthropics/claude-code/blob/main/README.md) and [Anthropic CLI](https://github.com/anthropics/anthropic-cli) | Treat security and data-use expectations as part of the product introduction, not as hidden operational detail |
| [GitHub Spec Kit README](https://github.com/github/spec-kit/blob/main/README.md) | Use centered identity, badges, a language switch, a table of contents, a quick start, explicit boundaries, and a documentation map |
| [Oracle template-repo](https://github.com/oracle/template-repo) | Require a complete README, license, contribution, security, and conduct surface for public repositories |
| [AWS SAM CLI](https://github.com/aws/aws-sam-cli) and its [contribution guide](https://github.com/aws/aws-sam-cli/blob/develop/CONTRIBUTING.md) | Separate CI test tiers, publish security-reporting guidance, and hold AI-assisted contributions to the same review standard |
| [GitHub CLI](https://github.com/cli/cli) | Keep cross-platform CLI behavior, release notes, and repository health visible for a tool-oriented project |

## Community signal

Linux.do and similar practitioner communities are useful for discovering real-world friction, terminology, and user expectations. They are treated as qualitative signals rather than normative security or legal authorities. This project does not copy posts, user data, or private discussion content; any community-derived idea must be independently verified and rewritten as a generic contract before publication.

## Design outcome

The result is intentionally less “automatic” than a hosted memory product: it prefers explicit gates, deterministic checks, human approval, pinned reads, and reversible operations. Those choices are appropriate for a local workbench where the cost of leaking credentials or silently changing a production path is higher than the cost of an extra review step.
