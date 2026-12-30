# Security Policy

## Educational & Authorized Research Scope

This repository is an educational resource for iOS jailbreak tweak development, runtime instrumentation, and system internals. All examples, tutorials, and security discussions are intended strictly for:

- Learning how iOS, Mach-O binaries, Objective-C, and Swift runtimes work.
- Developing legitimate system customizations and debugging tools for devices you own.
- Conducting authorized security research and compatibility testing.
- Auditing StoreKit, entitlement, and TLS pinning implementations in your own applications or under explicit written authorization.

**Prohibited content:** This repository does not host or accept malware, unauthorized device exploits, piracy tools, or instructions for bypassing third-party authentication, payment, or subscription entitlement systems.

## License & Third-Party Notices

This repository's original documentation and educational code are licensed under the [MIT License](LICENSE) and provided "as is" without warranty or liability. Any third-party projects referenced for architectural analysis (such as `Satella` under AGPL-3.0) remain subject to their respective upstream licenses.

## Reporting Issues

If you discover:

- Unsafe code patterns or unintended security risks in example tweaks or scripts.
- Instructions that could cause bootloops, data loss, or system instability without adequate warnings.
- Content that violates the authorized research scope.

Please open a GitHub Issue with clear reproduction steps or contact the maintainers directly through GitHub. Do not publish sensitive vulnerability details for third-party software in public issues.
