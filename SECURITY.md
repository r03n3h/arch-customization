# Security Policy

## Supported Versions

This project is provided as-is. Only the latest version on the default branch is supported.

## Reporting a Vulnerability

If you believe you found a security issue, please report it responsibly:

- Open a GitHub Security Advisory (preferred), or
- Create a private report via email if available on the maintainer profile

Please include:
- A clear description of the issue
- Steps to reproduce
- Expected vs actual behavior
- Any logs or relevant configuration (redact secrets)

## Scope

This project modifies system hostname and `/etc/hosts`. Potential security impacts may include:
- Identity confusion in SSH known_hosts
- Log/monitoring attribution changes
- Service behavior changes on systems that rely on hostname stability

Use at your own risk, especially on servers and clustered systems.
