# Security Policy

## Supported versions

Only the latest tagged release receives security fixes. The current release is
`v0.0.4`. Older releases are unsupported; update to the latest release before
reporting an issue whenever possible.

| Version | Security updates |
| --- | --- |
| Latest release (`v0.0.4`) | Supported |
| Older releases | Not supported |

## Reporting a vulnerability

**Do not report security vulnerabilities in public GitHub Issues or Discussions.**
Public posts can expose other players to risk before a fix is available.

GitHub Private Vulnerability Reporting is not enabled for this repository yet,
and no private security contact has been configured. The maintainers must set up
a private reporting channel before this project can accept sensitive reports.

> **Temporary setup required:** Configure GitHub Private Vulnerability Reporting
> in the repository's Security settings, or add a monitored private security
> contact here. Once enabled, report through the repository's **Security** tab
> using **Report a vulnerability**. Do not publish sensitive details while no
> private channel is available.

When a private channel is available, include:

- The affected release, platform, and Godot version.
- A concise description of the security impact and conditions required.
- Reproduction steps or a minimal proof of concept, if safe to provide.
- Relevant logs with personal information, credentials, and other secrets removed.

Please avoid accessing, changing, or deleting data that is not yours while
investigating or demonstrating a report. Do not include real player save files
or other private data.

## What to expect

There is currently no guaranteed acknowledgement or remediation timeframe.
Maintainers will review reports as availability allows and may ask for
clarification or a safe reproduction. If a report is accepted, the reporter and
maintainers can coordinate a fix and disclosure. If it is declined, maintainers
will provide an explanation when practical. Please do not disclose the issue
publicly until a fix or coordinated disclosure has been agreed.

## Scope

Reports are in scope when they demonstrate a security impact in this project,
including:

- The Godot project, GDScript, scenes, configuration, and Windows target.
- Handling of local save files, backups, and audio settings.
- Repository-provided build, export, and audio-generation tooling.
- A vulnerability that enables unintended code execution, access to data
  outside the game's own files, or another meaningful compromise of a player's
  system or data.

The project is designed as a local single-player game and does not currently
provide an online service or multiplayer backend. Local modification of a
player's own saves or configuration, gameplay exploits without a security
impact, and ordinary visual or narrative bugs are generally out of scope.
Vulnerabilities in Godot or other third-party software are out of scope unless
the project introduces a specific, demonstrable security impact.
