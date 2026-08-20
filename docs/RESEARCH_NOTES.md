# Research notes / 研究依据

This project uses public practices as design inputs, not as a claim of affiliation or certification. No private repository content, vendor credential, or community post is copied into this project.

## Official and high-signal references

| Source | Public practice used here |
| --- | --- |
| [GitHub community health files](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/creating-a-default-community-health-file) | Make contribution, conduct, security, and support expectations visible in the repository |
| [GitHub issue and pull-request templates](https://docs.github.com/en/communities/using-templates-to-encourage-useful-issues-and-pull-requests/about-issue-and-pull-request-templates) | Standardize the minimum context required for actionable reports and reviews |
| [OpenSSF Scorecard](https://github.com/ossf/scorecard) and [OSPS Baseline](https://openssf.org/) | Treat branch/release/dependency/security hygiene as repository contracts, not afterthoughts |
| [Google Gemini CLI](https://github.com/google-gemini/gemini-cli/blob/main/CONTRIBUTING.md) | Require preflight checks, focused changes, documentation updates, and human review of AI-assisted work |
| [OpenAI Codex](https://github.com/openai/codex) | Keep repository-local instructions explicit and preserve a clear boundary between repository data and execution authority |
| [Anthropic Claude Code](https://github.com/anthropics/claude-code) and [Anthropic CLI](https://github.com/anthropics/anthropic-cli) | Treat security review as complementary to tests and code review; keep sensitive findings and credentials out of public artifacts |
| [Oracle template-repo](https://github.com/oracle/template-repo) | Require a complete README, license, contribution, security, and conduct surface for public repositories |
| [AWS SAM CLI](https://github.com/aws/aws-sam-cli) and its [contribution guide](https://github.com/aws/aws-sam-cli/blob/develop/CONTRIBUTING.md) | Separate CI test tiers, publish security-reporting guidance, and hold AI-assisted contributions to the same review standard |
| [GitHub CLI](https://github.com/cli/cli) | Keep cross-platform CLI behavior, release notes, and repository health visible for a tool-oriented project |

## Community signal

Linux.do and similar practitioner communities are useful for discovering real-world friction, terminology, and user expectations. They are treated as qualitative signals rather than normative security or legal authorities. This project does not copy posts, user data, or private discussion content; any community-derived idea must be independently verified and rewritten as a generic contract before publication.

## Design outcome

The result is intentionally less “automatic” than a hosted memory product: it prefers explicit gates, deterministic checks, human approval, pinned reads, and reversible operations. Those choices are appropriate for a local workbench where the cost of leaking credentials or silently changing a production path is higher than the cost of an extra review step.
