# Contributing to iOS Tweak Development Academy

Thank you for considering contributing to **iOS Tweak Development Academy**! This project aims to provide accurate, up-to-date, and well-structured educational material for iOS jailbreak tweak development across rootless and rootful environments.

## Ways to Contribute

- **Fix errors or outdated information**: Report or correct broken commands, deprecated APIs, or iOS version incompatibilities.
- **Improve tutorials & documentation**: Clarify explanations, add troubleshooting tips, or expand existing sections.
- **Add or test example tweaks**: Verify example projects on real devices/toolchains and document tested iOS versions, jailbreaks, and architectures.
- **Report broken links or formatting issues**: Keep Markdown, Mermaid diagrams, and relative links clean.

## Contribution Guidelines

1. **Accuracy first**: Do not claim compatibility with an iOS version, device, or jailbreak unless it has been verified or backed by official documentation. Clearly label untested code or platform-specific caveats.
2. **Rootless vs. Rootful clarity**: Always specify whether instructions, paths (`/var/jb/...` vs. `/...`), or `Makefile` variables (`THEOS_PACKAGE_SCHEME = rootless`) apply to rootless, rootful, or both.
3. **Authorized & educational scope**: All security, runtime inspection, and reverse-engineering material must remain strictly educational and focused on authorized research, compatibility, and debugging. Do not submit exploits, pirated software, DRM bypasses, or procedures for defeating third-party payment, authentication, or subscription systems.
4. **Follow tutorial structure**: New tutorials should follow the standard sections (`What You Will Learn`, `Prerequisites`, `Concept Explanation`, `Project Structure`, `Implementation`, `Code Explanation`, `Building`, `Installation`, `Expected Output`, `Troubleshooting`, `Further Reading`).
5. **Keep it modular**: Avoid duplicating content across `docs/`, `tutorials/`, and `examples/`. Link to canonical docs instead.

## Pull Request Process

1. Fork the repository and create a descriptive branch (e.g., `docs/update-ellekit-guide` or `fix/tutorial-04-makefile`).
2. Make your changes and verify all relative Markdown links and Mermaid diagrams.
3. If you modified example tweak code, test compilation with Theos if available and state in your PR which environment (`iOS version`, `jailbreak`, `THEOS_PACKAGE_SCHEME`, `host OS`) you tested on, or explicitly note that it was not compiled locally.
4. Open a pull request using the repository's PR template.
