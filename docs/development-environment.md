# Parrot Development Environment

## Purpose

This document defines the recommended development tools and installation procedure for the Parrot Android application.

Parrot will be developed as a native Android application using **Kotlin** in **Android Studio**. The initial development workstation target is **64-bit Ubuntu/Debian Linux**.

The objective is to keep the toolchain deliberately small. Android Studio already provides most of what is required, so separate installations of Java, Kotlin, Gradle, the Android SDK, or ADB should only be added when there is a specific need.

---

## Recommended stack

| Tool / component | Required | Purpose |
|---|---:|---|
| Git | Yes | Source control and access to `PaddyFrenchman/Parrot` |
| Android Studio | Yes | Main IDE, Android build/debug environment |
| Kotlin | Yes | Application language; support is bundled with Android Studio |
| Jetpack Compose | Recommended | Native declarative Android UI |
| Android SDK | Yes | Android APIs and build tools |
| Android SDK Platform-Tools | Yes | Includes `adb` for device communication and debugging |
| Android Emulator | Recommended | Virtual Android device for general testing |
| Physical Android phone | Strongly recommended | Essential for realistic microphone, TTS, speech recognition, Bluetooth and hands-free testing |
| GitHub CLI (`gh`) | Optional | Convenient repository/issue/PR work from the terminal |
| ktlint / detekt | Optional later | Kotlin formatting and static analysis |

---

# 1. Workstation requirements

Current Android Studio guidance for Linux recommends a modern 64-bit Linux workstation. Android Studio alone requires less, but for comfortable use with the emulator the practical target is:

- 64-bit Linux
- 32 GB RAM recommended
- SSD with at least 32 GB free space recommended
- CPU virtualization support enabled in BIOS/UEFI
- Intel VT-x or AMD-V
- 1920×1080 display or better recommended

Official requirements:

https://developer.android.com/studio/install

The current stable Android Studio release at the time this document was written is **Android Studio Quail 4 | 2026.1.4**. Always use the latest stable release unless the project later pins a specific version.

---

# 2. Install Git

Git is required to clone and manage the Parrot repository.

Official instructions:

https://git-scm.com/install/linux

On Ubuntu/Debian:

```bash
sudo apt update
sudo apt install -y git
```

Verify:

```bash
git --version
```

Configure your identity if this machine has not already been configured:

```bash
git config --global user.name "Patrick"
git config --global user.email "YOUR_GITHUB_EMAIL"
```

Clone Parrot:

```bash
git clone https://github.com/PaddyFrenchman/Parrot.git
cd Parrot
```

If SSH authentication is configured, this is preferable:

```bash
git clone git@github.com:PaddyFrenchman/Parrot.git
cd Parrot
```

---

# 3. Install Android Studio

Android Studio is the official Android development environment.

Download page:

https://developer.android.com/studio

Installation guide:

https://developer.android.com/studio/install

## Ubuntu/Debian prerequisite libraries

Google currently documents the following compatibility libraries for 64-bit Ubuntu systems:

```bash
sudo dpkg --add-architecture i386
sudo apt update
sudo apt install -y \
  libc6:i386 \
  libncurses5:i386 \
  libstdc++6:i386 \
  lib32z1 \
  libbz2-1.0:i386
```

If one of these package names is unavailable on a future Ubuntu release, consult the current Android Studio Linux installation page rather than forcing an obsolete package.

## Install the downloaded archive

Download the current Linux `.tar.gz` package from the official Android Studio page.

Assuming the downloaded archive is in `~/Downloads`:

```bash
cd ~/Downloads
sudo tar -xzf android-studio-*-linux.tar.gz -C /opt
```

Launch Android Studio:

```bash
/opt/android-studio/bin/studio
```

After startup, Android Studio can create a desktop launcher using:

**Tools → Create Desktop Entry**

Complete the Android Studio Setup Wizard and accept installation of the recommended Android SDK components.

---

# 4. Java / JDK

## Do not install a separate JDK initially

Android Studio ships with a compatible JetBrains Runtime/JDK. Parrot should use the JDK supplied by Android Studio unless there is a concrete build requirement to do otherwise.

This avoids one of the most common Android setup problems: Android Studio, Gradle and the shell accidentally using different Java versions.

Therefore, for the initial Parrot setup:

- do **not** install Oracle JDK just for Android development;
- do **not** configure `JAVA_HOME` manually unless required;
- use Android Studio's bundled JDK.

The active Gradle JDK can be inspected in Android Studio under the Gradle settings.

---

# 5. Kotlin

## No standalone Kotlin installation is required

Kotlin support is integrated into modern Android Studio installations and Android projects can be created directly with Kotlin.

Official Kotlin documentation:

https://kotlinlang.org/docs/getting-started.html

Android/Kotlin documentation:

https://developer.android.com/kotlin

When creating the Parrot project, select **Kotlin** as the language.

For learning Kotlin itself, the most useful initial topics for Parrot are:

1. variables and immutable `val` values;
2. functions;
3. nullable types;
4. data classes;
5. sealed classes / enums;
6. collections;
7. lambdas;
8. coroutines;
9. Flow / StateFlow;
10. classes, interfaces and dependency boundaries.

There is no need to master the whole Kotlin language before starting the application.

---

# 6. Jetpack Compose

Parrot should use **Jetpack Compose** for its Android UI unless a later technical reason dictates otherwise.

Compose is Android's modern declarative UI toolkit and fits Parrot particularly well because the visual interface is intentionally simple and most application behavior lives in state transitions, audio, speech recognition and lesson navigation.

Official Compose documentation:

https://developer.android.com/compose

No separate system installation is required. Compose dependencies are configured in the Android project by Gradle and Android Studio's project templates.

---

# 7. Android SDK

The Android SDK should be installed and managed through Android Studio.

Open:

**Tools → SDK Manager**

Install at minimum:

### SDK Platforms

- the latest stable Android SDK platform;
- later, any older platform specifically required for compatibility testing.

### SDK Tools

Install:

- Android SDK Build-Tools
- Android SDK Platform-Tools
- Android SDK Command-line Tools
- Android Emulator

`adb` is part of **Android SDK Platform-Tools**. A second standalone ADB installation is therefore unnecessary.

ADB documentation:

https://developer.android.com/tools/adb

SDK tools documentation:

https://developer.android.com/tools

---

# 8. Gradle

## Do not install Gradle globally

Android projects use the **Gradle Wrapper** (`gradlew`) committed to the repository. This ensures every developer and CI environment uses the project-defined Gradle version.

Typical commands from the project root will be:

```bash
./gradlew build
./gradlew test
./gradlew lint
```

The first execution downloads the required Gradle distribution automatically.

Official Gradle documentation:

https://docs.gradle.org/

A global `apt install gradle` is neither required nor recommended for Parrot.

---

# 9. Android Emulator

The Android Emulator is useful for:

- UI development;
- navigation testing;
- lifecycle testing;
- testing different screen dimensions and Android API levels.

Install it through:

**Tools → SDK Manager → SDK Tools → Android Emulator**

Then create a device using:

**Tools → Device Manager → Add/Create Device**

Choose a common Pixel profile and a recent stable Android system image.

## Linux acceleration

On Linux, accelerated Android emulation uses **KVM**.

Check CPU virtualization support:

```bash
egrep -c '(vmx|svm)' /proc/cpuinfo
```

A value greater than zero normally indicates hardware virtualization capability.

Check KVM:

```bash
ls -l /dev/kvm
```

If KVM support needs to be installed on Ubuntu/Debian:

```bash
sudo apt install -y qemu-kvm
sudo usermod -aG kvm "$USER"
```

Log out and back in after changing group membership.

Android Emulator documentation:

https://developer.android.com/studio/run/emulator

---

# 10. Configure a physical Android phone

A real device is **strongly recommended for Parrot**.

The emulator is useful, but it cannot replace physical testing of the app's defining features:

- microphone input;
- speech recognition;
- text-to-speech;
- Bluetooth headsets;
- car Bluetooth/audio;
- background operation;
- screen-off operation;
- interruptions and audio focus;
- use while walking/running.

Android physical-device guide:

https://developer.android.com/studio/run/device

## On the Android device

Enable Developer Options:

1. Open **Settings**.
2. Open **About phone**.
3. Tap **Build number** repeatedly until Developer Options are enabled.
4. Open **Developer options**.
5. Enable **USB debugging**.

## Ubuntu device permissions

Add your account to the `plugdev` group:

```bash
sudo usermod -aG plugdev "$USER"
```

Install Android USB `udev` rules:

```bash
sudo apt update
sudo apt install -y android-sdk-platform-tools-common
```

Log out and back in after changing group membership.

Connect the phone by USB and accept the debugging authorization prompt on the phone.

Verify:

```bash
adb devices
```

A successfully connected device should appear in the list with the state `device`.

---

# 11. ADB command-line access

Android Studio installs ADB under the Android SDK `platform-tools` directory.

Typical SDK location on Linux:

```text
$HOME/Android/Sdk
```

Optional shell configuration:

```bash
export ANDROID_HOME="$HOME/Android/Sdk"
export PATH="$PATH:$ANDROID_HOME/platform-tools"
```

Add these lines to `~/.bashrc` if command-line ADB use is desired:

```bash
cat >> ~/.bashrc <<'EOF'
export ANDROID_HOME="$HOME/Android/Sdk"
export PATH="$PATH:$ANDROID_HOME/platform-tools"
EOF

source ~/.bashrc
```

Verify:

```bash
adb version
```

The precise SDK path can be confirmed in Android Studio's SDK Manager.

---

# 12. GitHub CLI - optional

The GitHub CLI is not required to build Parrot, but it is useful for repository work from the terminal.

Official installation instructions:

https://cli.github.com/

https://github.com/cli/cli/blob/trunk/docs/install_linux.md

After installation:

```bash
gh auth login
```

Then verify repository access:

```bash
gh repo view PaddyFrenchman/Parrot
```

---

# 13. Tools not required for the initial project

Do **not** install these unless Parrot develops a concrete requirement for them:

- standalone Kotlin compiler;
- standalone Java/JDK;
- global Gradle;
- Android NDK;
- CMake;
- Flutter;
- React Native;
- Node.js/npm;
- Docker;
- Kubernetes.

The Android NDK and CMake are primarily required when an Android application contains native C/C++ code. Parrot has no such requirement at present.

Keeping these out of the workstation initially reduces configuration drift and removes unnecessary moving parts.

---

# 14. Optional Kotlin quality tools

These should be considered after the initial application skeleton exists.

## ktlint

Kotlin formatter/linter:

https://pinterest.github.io/ktlint/

Useful for maintaining consistent Kotlin formatting automatically.

## detekt

Static analysis for Kotlin:

https://detekt.dev/

Useful for identifying code smells, complexity and maintainability issues.

These should preferably be integrated through Gradle so local development and CI use the same rules.

---

# 15. Recommended Parrot project choices

Initial technical baseline:

```text
Platform:          Android
IDE:               Android Studio
Language:          Kotlin
UI:                Jetpack Compose
Build system:      Gradle Wrapper
Source control:    Git / GitHub
Repository:        PaddyFrenchman/Parrot
Minimum tooling:   Android SDK + Platform-Tools
Primary testing:   Physical Android device
Secondary testing: Android Emulator
```

Parrot's audio-first design means **physical-device testing must be treated as part of normal development, not merely final QA**.

---

# 16. Installation checklist

After setup, all of the following should be true:

- [ ] `git --version` works.
- [ ] `PaddyFrenchman/Parrot` can be cloned.
- [ ] Android Studio launches normally.
- [ ] Android Studio is using its bundled JDK.
- [ ] Kotlin support is available.
- [ ] Android SDK is installed.
- [ ] Android SDK Build-Tools are installed.
- [ ] Android SDK Platform-Tools are installed.
- [ ] Android Emulator is installed.
- [ ] At least one Android Virtual Device can boot.
- [ ] `adb version` works if Platform-Tools were added to `PATH`.
- [ ] A physical Android phone is visible through `adb devices`.
- [ ] A basic Kotlin/Compose application can build and run on the phone.

Once this checklist passes, the workstation is ready for Parrot development.

---

# Official references

- Android Studio download: https://developer.android.com/studio
- Android Studio installation: https://developer.android.com/studio/install
- Kotlin on Android: https://developer.android.com/kotlin
- Kotlin documentation: https://kotlinlang.org/docs/getting-started.html
- Jetpack Compose: https://developer.android.com/compose
- Android developer tools: https://developer.android.com/tools
- ADB: https://developer.android.com/tools/adb
- Run on a physical device: https://developer.android.com/studio/run/device
- Android Emulator: https://developer.android.com/studio/run/emulator
- Git Linux installation: https://git-scm.com/install/linux
- GitHub CLI: https://cli.github.com/
- Gradle documentation: https://docs.gradle.org/
