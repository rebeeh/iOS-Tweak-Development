# Modular Tweak Template

Starter template for multi-file tweaks with `src/` organization and header search paths (`-I./src`).

## Usage
1. Copy this directory to your workspace.
2. Rename `ModularTemplate` in `Makefile`, `control`, and `ModularTemplate.plist`.
3. Add modules under `src/Modules/` and utilities under `src/Utils/`, then list them in `Makefile` (`*_FILES`).
4. Build with `make clean package THEOS_PACKAGE_SCHEME=rootless`.
