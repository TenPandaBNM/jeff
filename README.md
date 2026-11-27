# Thora Cattenis Dossier — Rust App (Linux, Windows & Android)

Built with **Rust + Tauri v2**, bundling the complete **Version 1.0.7** offline dossier (all 30 images/logos, both PDFs, WinUI 3 Light/Dark theme, Gallery filters, scoped lightboxes, inter-stage navigation, and native external link opening).

## Build Linux Packages (x86_64)

Linux packages are built on Ubuntu 22.04, a suitable older baseline for broad distribution compatibility. On Ubuntu 22.04 or Debian 12, install the build dependencies and Tauri CLI:
```bash
sudo apt update
sudo apt install build-essential curl file libssl-dev libwebkit2gtk-4.1-dev \
  libayatana-appindicator3-dev librsvg2-dev libxdo-dev patchelf libfuse2 rpm
cargo install tauri-cli --version "^2" --locked
```

From the project root, build all three package formats:
```bash
cargo tauri build --bundles appimage,deb,rpm
```

Outputs:
- Broadly portable AppImage: `src-tauri/target/release/bundle/appimage/Thora Dossier_1.0.7_amd64.AppImage`
- Debian/Ubuntu package: `src-tauri/target/release/bundle/deb/Thora Dossier_1.0.7_amd64.deb`
- Fedora/RHEL/openSUSE package: `src-tauri/target/release/bundle/rpm/Thora Dossier-1.0.7-1.x86_64.rpm`

The AppImage bundles GTK and WebKitGTK, but still requires glibc 2.34 or newer. The DEB and RPM packages rely on the target distro providing GTK 3 and WebKitGTK 4.1. These builds are x86_64; older systems and ARM devices need a separately targeted build, so no single build can cover every distro release and architecture.

### Flatpak

The Flatpak uses the GNOME 51 runtime for its GTK and WebKitGTK dependencies. Build the Linux executable first, then install Flatpak tooling and the runtime:
```bash
sudo apt install flatpak flatpak-builder
flatpak remote-add --user --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
flatpak install --user flathub org.gnome.Platform//51 org.gnome.Sdk//51
```

Build the bundle from the project root:
```bash
flatpak-builder --user --force-clean \
  --repo=src-tauri/target/flatpak-repo \
  src-tauri/target/flatpak-build \
  src-tauri/flatpak/com.tenpandabnm.thoradossier.yml
flatpak build-bundle src-tauri/target/flatpak-repo \
  src-tauri/target/bundle/Thora-Dossier.flatpak \
  com.tenpandabnm.thoradossier stable \
  --runtime-repo=https://dl.flathub.org/repo/flathub.flatpakrepo
```

The resulting `.flatpak` installs the app; Flatpak downloads the GNOME runtime separately from Flathub. This manifest currently targets x86_64.

## Option A: Build Locally on Windows

### 1. Prerequisites
- Install Rust: https://rustup.rs/
- Install Visual Studio Build Tools (**Desktop development with C++** workload)
- Install Tauri CLI v2:
  ```powershell
  cargo install tauri-cli --version "^2" --locked
  ```

### 2. Build the Windows `.exe`
From the extracted project root:
```powershell
cargo tauri build
```
Outputs:
- Standalone portable binary: `src-tauri/target/release/thora-dossier.exe`
- Windows installer: `src-tauri/target/release/bundle/nsis/Thora Dossier_1.0.7_x64-setup.exe`

### 3. Build the Android `.apk`
Requires JDK 17 + Android Studio (SDK + NDK with `JAVA_HOME`, `ANDROID_HOME`, and `NDK_HOME` set):
```powershell
rustup target add aarch64-linux-android armv7-linux-androideabi
cargo tauri android init
cargo tauri icon src-tauri/icons/icon.png
cargo tauri android build --apk --debug
```
Output APK (ready to sideload onto Galaxy S26 Ultra or any Android device):
- `src-tauri/gen/android/app/build/outputs/apk/universal/debug/app-universal-debug.apk`

*(For a signed release APK, add a keystore in `src-tauri/gen/android/keystore.properties` and run `cargo tauri android build --apk`.)*

---

## Option B: Zero-Install Cloud Build (GitHub Actions)
Don't want to install Android Studio / NDK locally?
1. Push this extracted folder to a private GitHub repository.
2. Open the **Actions** tab → **Build & Sign Windows EXE and Android APK** → **Run workflow**.
3. Download both compiled artefacts (`Thora-Dossier-Windows-1.0.7-Signed` or `-Unsigned`, and `Thora-Dossier-Android-1.0.7-Signed` or `-Debug`) when the run completes.

## Release Signing

Run the Windows helper once from the project root:

```powershell
.\scripts\setup-signing-keys.ps1
```

This creates `signing-export/windows-cert.pfx`, `signing-export/windows-cert.cer`, `signing-export/WINDOWS_CERTIFICATE.b64.txt`, `signing-export/android-release.jks`, and `signing-export/ANDROID_KEYSTORE_BASE64.b64.txt`. The directory is excluded from Git.

In GitHub, open **Settings → Secrets and variables → Actions** and add these repository secrets:

| Secret | Value |
| --- | --- |
| `WINDOWS_CERTIFICATE` | Full contents of `WINDOWS_CERTIFICATE.b64.txt` |
| `WINDOWS_CERTIFICATE_PASSWORD` | Password used for `windows-cert.pfx` |
| `ANDROID_KEYSTORE_BASE64` | Full contents of `ANDROID_KEYSTORE_BASE64.b64.txt` |
| `ANDROID_KEYSTORE_PASSWORD` | Android keystore password |
| `ANDROID_KEY_ALIAS` | Default: `thora-release` |
| `ANDROID_KEY_PASSWORD` | Android key password |

If signing secrets are absent, the workflow succeeds with an unsigned Windows build and a sideloadable debug Android APK. Before replacing or trusting a certificate, back up `signing-export/` offline.
