# Security policy

## Supported versions

Only the [latest release](https://github.com/nihat1nci/how-to-live-again/releases/latest) receives security fixes.

| Version | Security updates |
| --- | --- |
| v0.0.9 · Forgotten Memories | Supported |
| v0.0.8 preview and earlier versions | Unsupported |

Before upgrading, close the game and back up your local saves. See [save behavior](docs/PROJECT_ARCHITECTURE.md#save-behavior) for file names and recovery details. Save compatibility does not extend security support to older versions.

## Reporting a vulnerability

**Keep sensitive details out of public issues, discussions and pull requests.** This repository currently has no private reporting channel. To request one, open a [public issue](https://github.com/nihat1nci/how-to-live-again/issues/new) with only the title “Private security contact requested”. Leave the description empty. Do not name the affected component, attach files or describe the vulnerability.

Check the [Security tab](https://github.com/nihat1nci/how-to-live-again/security) for **Report a vulnerability**. If it becomes available, use that private form to share the affected release, platform, Godot version, impact and minimal steps to reproduce. Omit credentials, personal paths, real saves and unredacted logs. Only test with your own data.

There is no guaranteed response or fix time. Please coordinate public disclosure with the maintainer.

## Scope

The project is a local single-player Godot game. Security reports should describe a risk to a player's system or data, such as unintended access to unrelated files or code execution through the project. Relevant components include the game scripts and scenes, local saves and backups, settings, and repository tools.

Use [GitHub Issues](https://github.com/nihat1nci/how-to-live-again/issues) for ordinary gameplay bugs, visual problems, dialogue errors and progression blockers without a security impact. Include the game version and the last objective you saw. Report engine-only issues directly to the Godot maintainers.
