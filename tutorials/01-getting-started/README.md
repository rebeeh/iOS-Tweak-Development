# Tutorial 01: Getting Started with Theos & Your Environment

## What You Will Learn

- How to verify your host operating system prerequisites (macOS, Linux, or WSL2).
- How to install Theos and `$THEOS/sdks`.
- How to verify your environment by generating a test project with `nic.pl`.
- How rootless (`/var/jb`) and rootful (`/`) targets affect your setup.

## Prerequisites

- A computer running macOS (with Xcode installed), Linux (Ubuntu/Debian/Fedora), or Windows WSL2.
- Basic familiarity with the terminal (`bash`/`zsh`).
- (Optional for deployment) A jailbroken iOS device running Dopamine or palera1n (rootless) or a legacy rootful jailbreak.

## Concept Explanation

Before writing any tweak code, you need a cross-compilation toolchain that can compile Objective-C, C, and Swift into **ARM64 / ARM64e Mach-O dynamic libraries (`.dylib`)** linked against Apple's iOS frameworks. **Theos** automates this entire pipeline using GNU Make, `logos.pl`, `clang`, `ldid`, and `dpkg-deb`.

For a deeper overview, see [Development Environment Setup](../../docs/development-environment.md) and [Rootful vs. Rootless](../../docs/rootful-vs-rootless.md).

## Project Structure

After installing Theos, your `$THEOS` directory should look like this:

```text
~/theos/
├── bin/          # nic.pl, logos.pl, update-theos
├── include/      # substrate.h, rootless.h, HBLog.h
├── lib/          # libsubstrate.tbd, rootless libs
├── makefiles/    # common.mk, tweak.mk, bundle.mk
├── sdks/         # iPhoneOS*.sdk
└── templates/    # NIC project templates
```

## Implementation

### Step 1: Set `$THEOS` and Install Prerequisites

On **Linux (Ubuntu/Debian)**:
```bash
sudo apt-get update
sudo apt-get install -y bash curl build-essential fakeroot git perl coreutils dpkg-dev xz-utils
echo 'export THEOS=~/theos' >> ~/.bashrc
source ~/.bashrc
```

On **macOS**: Ensure Xcode is installed from the App Store and run:
```bash
sudo xcodebuild -license accept
echo 'export THEOS=~/theos' >> ~/.zshrc
source ~/.zshrc
```

### Step 2: Run the Official Theos Installer

Run as a **normal user** (never `root`):
```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/theos/theos/master/bin/install-theos)"
```

### Step 3: Install iOS SDKs

```bash
git clone https://github.com/theos/sdks.git $THEOS/sdks
```

### Step 4: Test Project Generation with NIC

```bash
mkdir -p ~/tweak-sandbox && cd ~/tweak-sandbox
$THEOS/bin/nic.pl
```

Choose `iphone/tweak` (or `iphone/tweak_swift` for Swift) and follow the prompts.

## Code Explanation

- `export THEOS=~/theos` tells Theos Makefiles where to find `common.mk`, `tweak.mk`, and `sdks/`.
- `install-theos` clones Theos, initializes submodules (including Logos and headers), and downloads the Linux toolchain if you are on Linux.
- `nic.pl` (New Instance Creator) scaffolds a working `Makefile`, `control`, `Tweak.x`, and filter `.plist`.

## Building

Inside the generated project folder, test a rootless build:
```bash
make package THEOS_PACKAGE_SCHEME=rootless
```
*(Note: Compilation commands in this tutorial require a working Theos + iOS SDK installation and were not executed in the repository's authoring environment.)*

## Installation

You do not need to install this test project yet. Proceed to [Tutorial 02: Your First Tweak](../02-first-tweak/README.md) to write and deploy your first real hook.

## Expected Output

- `$THEOS/sdks` lists one or more `iPhoneOS*.sdk` directories.
- `make package THEOS_PACKAGE_SCHEME=rootless` produces a `.deb` inside `./packages/` with `iphoneos-arm64` in its filename.

## Troubleshooting

- **`THEOS is not set`**: Ensure `export THEOS=~/theos` is in your active shell profile (`~/.bashrc` or `~/.zshrc`) and run `source` on it.
- **No SDKs found**: Verify `ls $THEOS/sdks` is non-empty and contains `.sdk` folders, not just a nested directory.
- **Running as root**: Never run `install-theos` with `sudo`; it causes permission errors during `make`.

## Further Reading

- [Development Environment Setup](../../docs/development-environment.md)
- [Theos Architecture](../../docs/theos-architecture.md)
- [Tutorial 02: Your First Tweak](../02-first-tweak/README.md)
