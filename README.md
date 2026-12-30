*Read this in other languages: [English](README.md), [한국어](README.ko.md), [Polski](README.pl.md)*

# ⚡ SwiftDeck: Office Shortcut & Prompt Automation Suite

**[📘 One-page guide](#one-page-guide)** · **[🎬 41-second demo](#see-it-in-action)** · **[⬇️ Download the manual (PPT)](https://raw.githubusercontent.com/KwangBeomPark/02_SwiftDeck/main/docs/manual/SwiftDeck_Manual.en.pptx)**

<p align="center">
  <img src="./assets/swiftdeck_infographic.svg" width="950" alt="SwiftDeck Technical Architecture and Key Performance Pipeline">
</p>

> **Key Remapping · Frequent Prompts & SQL Snippets · Reporting Workflow Support**

**SwiftDeck** is a practical Windows desktop productivity tool designed to help team members handle routine operational tasks more efficiently.

In daily office administration and reporting, workers repeatedly navigate deep network folder paths, run recurring SQL/ERP queries, and paste standard text prompts. SwiftDeck puts these repetitive actions behind hotkeys, so users can jump to frequently used folders and insert standard report text without repetitive clicks. `F1` opens the folder menu and `Shift + Win + Space` opens the prompt menu.

## One-Page Guide

<p align="center">
  <a href="https://raw.githubusercontent.com/KwangBeomPark/02_SwiftDeck/main/docs/manual/SwiftDeck_Manual.en.pptx"><img src="./docs/manual/SwiftDeck_Manual.en.png" width="926" alt="SwiftDeck one-page guide: F1 folder menu, Win+Num 1 for saved prompts, v.v for symbols, remapping a key, three first-time steps, and what to do when something is in the way"></a>
</p>

*Click the picture to download the three-slide PowerPoint manual with the demo and the first-time setup (about 1.4 MB). The recordings play in the slide show (F5). Other languages:* [한국어](https://raw.githubusercontent.com/KwangBeomPark/02_SwiftDeck/main/docs/manual/SwiftDeck_Manual.ko.pptx) · [Polski](https://raw.githubusercontent.com/KwangBeomPark/02_SwiftDeck/main/docs/manual/SwiftDeck_Manual.pl.pptx)

## See It in Action

<p align="center">
  <img src="./assets/swiftdeck-demo.en.gif" width="926" alt="SwiftDeck demo with subtitles: opening a folder from the F1 menu, pasting saved prompts, typing symbols, and using remapped keys">
</p>

*41 seconds, recorded in Notepad with sample data; waiting times are cut. The Caps Lock and F8 remaps are examples: no key changes until you set it up yourself. To add your own folders and prompts, see [Add Your First Folder and Prompt](#add-your-first-folder-and-prompt).*

## Core Features

- **📂 1-Click Folder Navigation**: Open frequently used folders, ERP download paths, monthly evidence folders, and shared network drives from a hotkey menu. Supports subfolder browsing up to 2 levels deep with an intelligent cache. A slow or disconnected network drive does not hold up the menu.
- **⌨️ Prompt & SQL Text Automation**: Run long text blocks, SQL queries, AI prompts, or control-key sequences such as `{Enter}`, `{Tab}`, `{Wait:500}`, and `{Ctrl+S}`. `{Clipboard}`, `{Date}`, and `{Time}` become the copied text, today's date, and the current time when the prompt runs.
- **📋 Quick Prompt Popup Menu**: Press `Shift + Win + Space` to instantly display all registered prompts in a popup menu at your mouse cursor position — no need to remember individual slot numbers. Slots can also be named.
- **✏️ Hotstrings**: Expand short abbreviations into full email templates, reporting phrases, symbols, or standard messages instantly after a space or Enter key. An abbreviation can also be set to expand right after other letters.
- **🔀 Key Remapping**: Remap rarely used keys such as CapsLock into practical shortcuts, mouse clicks, or workflow-specific actions.
- **📚 Settings Catalogs**: Export your prompts and hotstrings as a single `.swiftdeck` file. The person who receives it can look through it, then add only the items they want or switch to the whole set.

---

## 🚀 Download & Installation (One-Click Installer)

**SwiftDeck** is distributed as a **standard per-user Windows installer (`App02_SwiftDeck_Setup_vX.Y.Z.exe`)**, which requires NO administrator privileges (UAC elevation) and installs cleanly on corporate PCs.

### 📥 One-Click Installation Guide

1. Go to the **[Releases](https://github.com/KwangBeomPark/02_SwiftDeck/releases)** tab on GitHub.
2. Download the latest installer **`App02_SwiftDeck_Setup_vX.Y.Z.exe`**.
3. Run the installer. It will automatically install to `%LOCALAPPDATA%\Programs\SwiftDeck` without requiring UAC approval.
4. Legacy shortcuts and Run registry keys will be cleanly removed, while your custom settings (the `UserSetting` folder) are strictly preserved across updates and uninstallation.
5. Launch SwiftDeck from the Start Menu, Desktop shortcut, or system tray.

### 🛡️ What Windows Will Say

**From v1.4.0, SwiftDeck releases are code-signed.** The executables carry an Authenticode signature from a Certum open-source developer certificate issued to the author, SHA-256 and timestamped, so Windows can tell you who published the file and confirm the bytes have not been altered since.

That changes what you should expect:

| Protection | What happens |
| --- | --- |
| **Smart App Control** | The app **runs**. Measured on a machine with Smart App Control in enforcing mode: the signed v1.4.0 build started normally, where the unsigned build of the same app had been blocked outright. |
| **SmartScreen** | May still show "Windows protected your PC" on early downloads. The certificate is new, and SmartScreen reputation is earned per certificate over downloads. Click **More info**, check that the publisher reads **Open Source Developer KWANG BEOM PARK**, then **Run anyway**. |
| **Antivirus or company policy** | Can still quarantine or block by its own rules. Ask your IT team to allow it. |

**Verify the publisher before you run it.** Right-click the `.exe` → **Properties** → **Digital Signatures**. The **Name of signer** column should read `Open Source Developer KWANG BEOM PARK`. Select the signature → **Details** → **View Certificate**, and the **General** tab should show:

```text
Issued to:  Open Source Developer KWANG BEOM PARK
Issued by:  Certum Code Signing 2021 CA
```

If the **Digital Signatures** tab is missing, or the name differs, the file is not the one published here — delete it.

**If your machine still blocks it**, the signature is what makes this fixable: ask your IT team to allow SwiftDeck by publisher. They can confirm exactly who signed it from the certificate above, which is not something they could do for an unsigned download.

Running from source also works in many environments — install [AutoHotkey v2](https://www.autohotkey.com/) and run `src/SwiftDeck.ahk`. Be aware of what that does and does not buy you: AutoHotkey ships its interpreter **unsigned**, so this route works where Windows already trusts that widely-used binary, but it will not get you past a strict WDAC or AppLocker publisher allowlist — under those rules an unsigned interpreter is exactly what gets blocked, and the signed SwiftDeck executable is the better thing to ask for.

Either way, do not turn Smart App Control off to work around a block: that removes the protection from the whole PC, not just for this app. Recently updated Windows 11 can turn it back on in Windows Security, but older builds need a PC reset or a Windows reinstall ([Microsoft FAQ](https://support.microsoft.com/en-us/windows/security/threat-malware-protection/smart-app-control-frequently-asked-questions)).

### 🔍 Verifying Your Download

The installer signature and SHA-256 digest are separate checks. Each new release includes `SHA256SUMS.txt` and `build-manifest.json`:

```powershell
Get-FileHash .\App02_SwiftDeck_Setup_v1.5.2.exe -Algorithm SHA256
```

The printed hash must match the line for that filename in `SHA256SUMS.txt`. If it does not, delete the file and download it again.

### 🔄 Automatic Updates

SwiftDeck looks for a new version once a day when it starts. To check right away, choose **Check for Updates** in the tray menu.

Before updating, it checks the product, version, installer name, size, and SHA-256 in `build-manifest.json`, and launches the installer only when the file has a valid timestamped signature from the same publisher certificate as the running app. Your settings in `UserSetting` stay as they are.

Download the installer from [Releases](https://github.com/KwangBeomPark/02_SwiftDeck/releases) and run it yourself when:

- you are upgrading for the first time from version 1.4.1 or earlier
- you run from source, or the app is in a read-only location
- the publisher certificate has changed, or company policy blocks the signature check

### 🛠️ For Power Users & Developers (Custom Build)

1. Install [AutoHotkey v2](https://www.autohotkey.com/).
2. Clone this repository.
3. Customize `src/SwiftDeck.ahk` as needed.
4. Run `scripts/build.ps1` to compile, package, and write the update manifest.

To produce a signed build, import your code-signing certificate into your personal
certificate store and pass its thumbprint:

```powershell
.\scripts\build.ps1 -CertificateThumbprint <thumbprint>
```

Signing runs before the SHA-256 is written into `build-manifest.json`, so a signed
build stays verifiable by the updater. Without the parameter the build is unsigned.

The steps for this repository's official releases are in the [release procedure](RELEASE_CHECKLIST.md) (Korean).

### Repository Layout

```text
src/      Source entry point and AutoHotkey library files
tests/    Test suites; scripts/build.ps1 runs every tests/*Tests.ahk and fails the build on any failure
scripts/  Build, packaging, signing, and optional release publishing
installer/ Installer definition (Inno Setup)
docs/     Developer and settings backup guides; past reviews are in docs/history/
assets/   Public images, icons, and README media
dist/     Local build output, excluded from Git
release/  One signed App02 installer, SHA256SUMS.txt and build-manifest.json; excluded from Git
```

Release binaries should be uploaded to GitHub Releases, not committed to the repository body.

---

## 💼 Practical FinOps & Business Use Cases

- **Month-end closing folder access**: Press `F1` to open a menu of monthly closing folders, ERP downloads, evidence files, and shared drives — all within one click.
- **SQL / AI prompt execution**: Press a registered shortcut or open the Quick Prompt Menu (`Shift + Win + Space`) to type any stored AI prompt or SQL query automatically.
- **Standard email templates**: Register a short hotstring such as `;t1`, and typing it expands into a full report message, budget request, or daily cash update.
- **Quick Prompt Popup**: Browse and launch all prompts slot-by-slot from a popup menu at your mouse cursor — ideal for users managing multiple AI prompt libraries.
- **Fatigue reduction**: Remap repetitive keyboard or mouse operations to reduce wrist strain during long Excel, ERP, or copy-paste work sessions.
- **Team standardization**: One person shares their prompts and hotstrings as a catalog file, and colleagues add the items they need while keeping their own settings.

---

## 📖 User Manual

### Add Your First Folder and Prompt

1. **Folder**: Open the folder in File Explorer, press `Ctrl + F1`, check the name, and press **OK**. It is now in your `F1` menu.
2. **Prompt**: Press `F1` → **App Settings** → **Prompts** tab → **New**, type a title and the text, then click **Add Prompt**. A new install already has sample prompts in slots 1 to 3, so choose the empty slot 4 under **Slot**; `Win + Numpad 4` then pastes your prompt right away. The recording below uses an empty slot 1.

<p align="center">
  <img src="./assets/swiftdeck-setup.en.gif" width="926" alt="32-second guide with subtitles: adding a folder with Ctrl+F1 in File Explorer, then adding a prompt in the settings window and pasting it with Win+Num 1">
</p>

### What Each Settings Tab Does

✔ **Folders**: Manage and quick-jump to frequently used folder paths. Subfolders are browsable up to 2 levels deep. A network folder in the `F1` menu first shows **Load subfolders (network)…**; choose it to list the subfolders. If they change later, choose **Refresh subfolders**.  
✔ **Prompts**: Execute repetitive text strings and control-key macros such as `{Wait:500}` (wait half a second), `{Enter}`, and `{Tab}`. Supports `{Ctrl+S}`, `{Alt+Tab}`, and other shortcut combos, and `{Clipboard}`, `{Date}`, and `{Time}` for values that change.  
✔ **Hotstrings**: Register text abbreviations for instant auto-completion triggered by a space or Enter key.  
✔ **Key Remap**: Map physical keys to more useful shortcuts or mouse clicks.  
✔ **📚 Catalog**: The button at the top of the settings window. Export prompts and hotstrings to a file, or pick items from a file you received.  
✔ **General**: Manage hotkeys, Windows startup, the settings folder, saved-setting backups, restore, and factory reset.<br>
✔ Changes in **Folders**, **Prompts**, **Hotstrings**, and **Key Remap** are saved and applied immediately after each confirmed action. Hotkeys in **General** are edited as a set, so save them with **Save & Apply Hotkeys (Restarts)**; SwiftDeck restarts to apply them. Closing or exiting with pending General changes offers **Save All**, **Discard**, or **Keep Editing**.

> Open **App Settings → Manual** for the built-in guide. Its shortcut summary is generated from the settings currently active on your PC, and the last selected manual language is restored the next time you open it.

---

## ⌨️ Essential Shortcuts & Controls

| Shortcut | Function |
|---------|----------|
| `F1` (Default) | Open the Favorite Folders popup menu from anywhere |
| `Win + Numpad (0~9)` (Default) | Run a prompt from that slot. Press the number again while holding `Win` to step to the next prompt in the slot; let go of `Win` to run it, or press `Esc` to cancel. |
| `Shift + Win + Space` | Open the **Quick Prompt Popup Menu** at mouse position |
| `Ctrl + Win + Space` (Default) | Open the emoji and symbol picker |
| `Ctrl + F1` (Default) | Add the current Explorer folder to Favorites. If the Favorites hotkey changes, SwiftDeck derives and displays a non-conflicting related shortcut. |
| Abbreviation, then `Space`, e.g. `_br` | Expand a hotstring into its text, here `Best regards,`. Your own can hold long text or an email template |
| `Ctrl + Win + Esc` (Default) | Exit SwiftDeck |
| `System Tray Menu` | Open App Settings and related management menus |

---

## ⚙️ Settings File & Team Deployment

SwiftDeck stores active settings in `UserSetting` beside the executable or source entry point: `config.ini` for general shortcuts and four feature INI files. Existing Roaming settings are copied once with verification; destination settings win and originals remain. Legacy registry values are copied only when missing.

You can open the settings folder from:

```text
System Tray Menu → Open Settings Folder
```

The same actions are available in **App Settings → General → Data, Startup & Recovery**:

- **Open Folder** opens the local settings directory.
- **Backup Saved** backs up the five configuration INI files currently stored on disk. Imported catalogs are not included. If General shows pending changes, apply them first.
- **Restore** confirms before replacing the current configuration and then reloads SwiftDeck. Older four-file backups also restore their general shortcuts into config.ini.
- **Factory Reset** preserves backups but replaces active settings with defaults after confirmation.

**If Restore is not enough.** SwiftDeck refreshes `Backups\<file>.bak` every time it starts, so if a problem is only noticed after a restart, that copy already reflects the problem. Before overwriting it, the previous `.bak` is kept as `Backups\<file>.bak.YYYYMMDD`, one per day and five days in total. **Restore** only uses the plain `.bak`; to go further back, open the settings folder, copy the dated file you want over the matching `.ini` with SwiftDeck closed, and start it again.

### Sharing with Your Team

**Share prompts and hotstrings as a catalog.** In the settings window, open `📚 Catalog` and use `📤 Export mine` to create a `.swiftdeck` file. The person who receives it uses `📥 Import`, then chooses one of these:

- `➕ Add checked to mine` adds only the checked items to their own settings.
- `🔄 Switch to this catalog` replaces all of their prompts, slot names, and hotstrings. The settings from just before the switch are saved as a catalog, so it can be undone.

Catalogs do not contain favorite folders, key remaps, or general settings. To give everyone the same folder paths, share that `.ini` file: they close SwiftDeck and put it in `UserSetting`, which **overwrites whatever that file held before**.

---

## 🔐 Security & Privacy

- SwiftDeck runs locally on Windows. Settings are stored on the user's machine and are not synced by the app.
- When you click **Translate** in the prompt editor, the whole text in the content box is sent to Google's public translation endpoint. Nothing is sent for translation until you click it.
- If bundled support images are missing, the app may download public UI assets such as the Buy Me a Coffee button or GitHub favicon.
- The app asks GitHub once a day whether a new version exists, and downloads the installer from GitHub when you choose to update. Your settings and prompts are not sent.
- Folder paths, prompts, hotstrings, and key remap settings are stored in local `.ini` files only. Catalogs are also kept on your PC, in `UserSetting\Catalog`, and leave it only when you send the file yourself.
- **Folder paths are validated before they are opened**: SwiftDeck checks that the target exists and is a directory, and passes it as a quoted argument. It does not go through a command shell, so characters such as `&`, `|`, `>` and `<` in a folder name cannot chain commands — which is also why a normal folder like `Sales & Marketing` opens correctly rather than being refused.
- **Releases are code-signed** from v1.4.0 with a Certum open-source developer certificate, and each one publishes a `SHA256SUMS.txt` so you can verify a download. See [What Windows Will Say](#%EF%B8%8F-what-windows-will-say).
- Avoid storing passwords, API keys, personal credentials, or highly confidential information in Prompt or Hotstring settings.
- Review shared catalogs and `.ini` files carefully before distributing them to other users.

---

## 👨‍💼 Project Background

I am **not a professional software developer, but a finance manager who wanted to cut my team's repetitive work myself.**

Watching daily repetitive tasks such as complex ERP inquiries, scattered month-end folder searches, and routine email drafting consume valuable team hours, I started this project with a practical question: **How can we remove inefficient workflows and help the whole team focus on higher-value work?**

By analyzing real operational pain points and bottlenecks, **SwiftDeck** evolved from a personal macro script into a practical, enterprise-grade office automation suite for standardizing workflows and elevating team productivity.

---

## 💻 Environment & License

- **Environment**: Windows 10 / 11, AutoHotkey v2 runtime, or compiled standalone executable
- **License**: MIT License. SwiftDeck is open-source and free to modify and distribute.

---

## 📚 Documentation

These documents are in Korean.

- [Changelog](CHANGELOG.md)
- [Backing up and restoring settings](docs/USER_DATA.md): how to use the [management script](scripts/Manage-UserData.ps1) that saves all of `UserSetting` to a ZIP and restores it to a new folder
- [Code map](docs/CODE_MAP.md) and [guide to adding features](docs/ADDING_FEATURES.md)
- [Release procedure](RELEASE_CHECKLIST.md): from bumping the version through tests, the GitHub check, signing, and publishing
- [Standards shared by the six apps](docs/SUITE_STANDARDIZATION.md) and [past reviews](docs/history/)
