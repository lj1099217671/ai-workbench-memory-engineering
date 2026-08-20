# Security policy / 安全政策

## Supported versions

The `main` branch and the latest tagged release receive security review. Older snapshots may be useful as historical references but are not promised to receive fixes.

## Reporting a vulnerability

Please use GitHub's **private vulnerability reporting** or a private security advisory for this repository. Do not open a public issue for an unpatched vulnerability.

Include only the minimum information needed to reproduce the issue:

- affected commit or release;
- operating system and PowerShell version;
- minimal reproduction steps;
- impact and realistic preconditions;
- sanitized logs or a proof of concept that contains no credentials or private data.

Remove API keys, access tokens, cookies, session databases, customer/store data, private source, and live URLs before submission. If private reporting is unavailable, contact the maintainer through the GitHub profile and do not publish exploit details.

## Scope

In scope: path traversal, unsafe reparse-point handling, credential leakage, unsafe serialization, accidental writes outside an approved root, and workflow or release configuration that exposes secrets.

Out of scope: vendor service outages, local configuration mistakes with no repository defect, and reports that require access to data the reporter is not authorized to inspect.

## Disclosure

The maintainer will acknowledge receipt when practical, validate the report, coordinate a fix, and publish a sanitized advisory when disclosure is safe. Do not assume a report is accepted until the maintainer confirms it.
