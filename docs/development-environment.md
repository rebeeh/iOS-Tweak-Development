[Home](../README.md) › [Docs](README.md) › **Development Environment**

# Development Environment Setup

> [!NOTE]
> *Research and ecosystem verification date: December 2026.*

You can build iOS tweaks on macOS, Linux, Windows (WSL2), or directly on a jailbroken iOS device. macOS with Xcode supports Swift and the iOS SDK natively, while Linux and WSL2 use a cross-compilation toolchain managed by [Theos](theos-architecture.md).

## Host Platform Comparison

| Host OS | Compiler / Toolchain | Swift Support | On-Device Deploy | Notes |
| :--- | :--- | :--- | :--- | :--- |
| **macOS** | Xcode (`clang`, `swiftc`, `ld`) | Full native support | `make package install` over SSH or USB (`iproxy`) | Xcode app required (Command Line Tools alone is insufficient) |
| **Linux (Debian/Ubuntu/Fedora)** | Theos iOS Linux toolchain (`clang`, `ld64`, `ldid`) | Supported via Theos toolchain | `make package install` over SSH/`iproxy` | Requires `curl`, `git`, `perl`, `fakeroot`, `dpkg` |
| **Windows (WSL2)** | Same as Linux | Same as Linux | SSH / `iproxy` | Must clone Theos inside the Linux filesystem (`~/theos`), not `/mnt/c` |
| **Jailbroken iOS** | Procursus `clang`, `ldid`, `make`, `dpkg` | Limited / heavier | Direct `dpkg -i` | Good for quick edits; slower for large projects |

> [!WARNING]
> On **Windows (WSL2)**, cloning Theos into `/mnt/c/...` breaks Unix file permissions and slows GNU Make dramatically. Always install into your native WSL2 Linux home directory (`~/theos`).

## 1. Installing Theos

Install and run Theos as a normal user (never `root`).

### macOS
1. Install **Xcode** from the App Store or Apple Developer Portal and accept the license (`sudo xcodebuild -license accept`).
2. Install Homebrew if not already installed, then run the official Theos installer:
   ```bash
   bash -c "$(curl -fsSL https://raw.githubusercontent.com/theos/theos/master/bin/install-theos)"
   ```

### Linux (Ubuntu / Debian)
1. Install prerequisites:
   ```bash
   sudo apt-get update
   sudo apt-get install -y bash curl build-essential fakeroot git perl coreutils dpkg-dev xz-utils
   ```
2. Set `THEOS` in `~/.bashrc` or `~/.profile`:
   ```bash
   echo 'export THEOS=~/theos' >> ~/.bashrc
   source ~/.bashrc
   ```
3. Run the official installer (which downloads Theos, submodules, and the Linux iOS toolchain):
   ```bash
   bash -c "$(curl -fsSL https://raw.githubusercontent.com/theos/theos/master/bin/install-theos)"
   ```

### Jailbroken iOS Device (Procursus)
1. Ensure you have [Procursus](jailbreak-architecture.md#bootstrap-architecture-procursus) repositories configured in Sileo or Zebra.
2. Install prerequisites as root:
   ```bash
   apt-get update && apt-get install bash curl sudo coreutils xz-utils
   ```
3. Run the installer as a normal user (e.g., `mobile`):
   ```bash
   bash -c "$(curl -fsSL https://raw.githubusercontent.com/theos/theos/master/bin/install-theos)"
   ```

## 2. Installing iOS SDKs

Theos requires patched iOS SDKs containing public and private headers. The maintained community collection is [`theos/sdks`](https://github.com/theos/sdks).

```bash
git clone https://github.com/theos/sdks.git $THEOS/sdks
```

Verify available SDKs:
```bash
ls $THEOS/sdks
```

## 3. Packaging & Signing Tools

- **`ldid` (Link Identity Editor)**: Applies ad-hoc code signatures and XML entitlements to [Mach-O](ios-architecture.md) binaries. Theos bundles or downloads `ldid` during setup.
- **`dpkg-deb`**: Builds `.deb` Debian packages from the staged layout ([Packaging](packaging.md)). On macOS, installed via Homebrew (`brew install dpkg`) or bundled by Theos setup.
- **`iproxy` (`libusbmuxd`)**: Forwards device SSH port `22` to localhost `2222` over USB for fast, reliable `make install` without Wi-Fi drops:
  ```bash
  iproxy 2222 22
  ```
  Then set `THEOS_DEVICE_IP = localhost` and `THEOS_DEVICE_PORT = 2222` in your shell or `Makefile`.

> [!TIP]
> Running `iproxy 2222 22` in a background terminal lets you use both `make do` and `lldb` + `debugserver` reliably over USB even when device Wi-Fi sleeps.

## 4. Compatibility Matrix

| Tool / Component | Minimum / Recommended | Supported Environments | Reference |
| :--- | :--- | :--- | :--- |
| **Theos** | `master` branch | macOS, Linux, WSL2, iOS | [theos.dev](https://theos.dev/) |
| **iOS SDK** | iPhoneOS 14.5 – 16.5+ SDKs | `$THEOS/sdks` | [github.com/theos/sdks](https://github.com/theos/sdks) |
| **Clang / LLVM** | Apple Clang (Xcode) or Theos LLVM toolchain | macOS / Linux | Included with Xcode / Theos |
| **dpkg** | `dpkg-deb` (Procursus on device) | Host & Device | Procursus / Homebrew / apt |
| **Frida** | `16.1.5+` (`17.x` verified) for native `/var/jb` rootless | Rootless & Rootful iOS | [frida.re](https://frida.re/) |
| **LLDB** | Xcode LLDB + entitled `debugserver` | macOS host → iOS device | [Debugging Guide](debugging.md) |

## Setup Readiness Checklist

- [ ] `$THEOS` is exported in your shell profile (`~/.zshrc` or `~/.bashrc`).
- [ ] At least one patched iOS SDK exists under `$THEOS/sdks/` (for example, `iPhoneOS16.5.sdk`).
- [ ] `ldid` and `dpkg-deb` resolve on `$PATH` (or inside `$THEOS/toolchain`).
- [ ] Device SSH access works over Wi-Fi or USB (`iproxy 2222 22`) for `make package install`.

<details>
<summary>Quick shell check for host toolchain variables</summary>

```bash
echo "THEOS=$THEOS"
ls -1 "$THEOS/sdks"
command -v ldid dpkg-deb iproxy
```

</details>

## Further Reading

- [Tutorial 01: Getting Started](../tutorials/01-getting-started/README.md): walk through your first tweak build and install.
- [Theos Architecture](theos-architecture.md): understand `$THEOS/makefiles`, SDKs, and stub libraries.
- [Rootful vs. Rootless](rootful-vs-rootless.md): configure `THEOS_PACKAGE_SCHEME = rootless` for iOS 15+.
- [Development Tools Reference](../resources/development-tools.md): installable utilities for static and runtime analysis.
- [Troubleshooting Guide](troubleshooting.md): resolve SSH timeouts, missing SDKs, and signing errors.

---

← Previous: [Rootful vs. Rootless](rootful-vs-rootless.md) · [Docs Hub](README.md) · Next: [Theos Architecture](theos-architecture.md) →
