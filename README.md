# Thora Cattenis Dossier — Rust App (Windows `.exe` & Android `.apk`)

Built with **Rust + Tauri v2**, bundling the complete **Version 1.0.7** offline dossier (all 30 images/logos, both PDFs, WinUI 3 Light/Dark theme, Gallery filters, scoped lightboxes, inter-stage navigation, and native external link opening).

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
2. Open the **Actions** tab → **Build Windows EXE & Android APK** → **Run workflow**.
3. Download both compiled artefacts (`Thora-Dossier-Windows-1.0.7` and `Thora-Dossier-Android-1.0.7`) when the run completes.
