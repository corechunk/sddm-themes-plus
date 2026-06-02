<div align="center">

# ❄️ corechunk / sddm-themes-plus
### *A High-Performance SDDM Theme Pack & Installer*

---

[![Version](https://img.shields.io/badge/version-1.0.0.0-blue?style=for-the-badge&logo=gitbook&logoColor=white)](https://github.com/corechunk/sddm-themes-plus)
[![Shell](https://img.shields.io/badge/shell-bash-4EAA25?style=for-the-badge&logo=gnu-bash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Linux](https://img.shields.io/badge/platform-linux-lightgrey?style=for-the-badge&logo=linux&logoColor=white)](https://www.kernel.org/)
[![SDDM](https://img.shields.io/badge/sddm-themes-A371F7?style=for-the-badge&logo=kde)](https://github.com/corechunk/sddm-themes-plus)
[![Quickshell](https://img.shields.io/badge/quickshell-supported-EC407A?style=for-the-badge&logo=qt&logoColor=white)](https://github.com/outfoxxed/quickshell)
[![License](https://img.shields.io/badge/license-MIT-red?style=for-the-badge)](https://github.com/corechunk/sddm-themes-plus)

[📦 Installation](#-installation) • [🚀 Usage](#-usage) • [🛠️ Features](#-features) • [🎨 Inventory](#-plus-theme-inventory) • [📂 Structure](#-project-structure)

---

</div>

## 📖 Overview

Welcome to the **sddm-themes-plus** repository. This is a modular collection of high-quality SDDM themes for your Linux system.

---

## 🎨 Plus Theme Inventory
| Theme Name | Size | Features | Notes |
| :--- | :--- | :--- | :--- |
| clockwork | 162K | Orbital/Tape Variants | Ultra-lightweight |
| dog-samurai | 16M | Video BG | Atmospheric |
| enfield | 20M | Video BG | Atmospheric |
| field | 1.8M | Static | Atmospheric |
| forest | 51M | Video BG | Atmospheric |
| Genshin | 50M | Time-based Video (4x) | Dynamic BG based on day time |
| Gently-Blur-SDDM-6 | 1.3M | Static | Blurred Aesthetic |
| girl-coffee | 1.4M | Static | Cozy Aesthetic |
| girl-pillow | 849K | Static | Cozy Aesthetic |
| last-of-us | 75M | Video BG | Atmospheric |
| man-bicycle | 5.2M | Animated | Atmospheric |
| minecraft | 245K | Pixel Art | Game Themed |
| nier-automata | 225K | Static | Game Themed |
| ninja_gaiden | 453K | Static | Game Themed |
| osu | 37M | Video BG | Game Themed |
| osumania | 37M | Video BG | Game Themed |
| pixel-coffee | 2.4M | Video BG | Pixel Art |
| pixel-cyberpunk | 8.9M | Video BG | Pixel Art |
| pixel-emerald | 15M | Video BG | Pixel Art |
| pixel-hollowknight | 39M | Video BG | Pixel Art |
| pixel-munchlax | 3.4M | Video BG | Pixel Art |
| pixel-rainyroom | 15M | Video BG | Pixel Art |
| pixel-sakura | 11M | Video BG | Pixel Art |
| pixel-skyscrapers | 21M | Video BG | Pixel Art |
| pixel-waterfall | 3.0M | Video BG | Pixel Art |
| R1999_1 | 21M | Video BG | Game Themed (Reverse: 1999) |
| R1999_2 | 6.2M | Video BG | Game Themed (Reverse: 1999) |
| SilentSDDM-1.4.2 | 24M | Static | Minimalist |
| star-rail | 12M | Video BG | Game Themed (Honkai) |
| sword | 42M | Video BG | Atmospheric |
| terraria | 565K | Pixel Art | Game Themed |
| windows_7 | 957K | Static | OS Themed |
| women-umbrella | 3.3M | Animated | Atmospheric |
| wuwa | 28M | Video BG | Game Themed |
| **TOTAL** | **~551M** | | |

---

## 🛠️ Features

- **🚀 Smart SDDM Installer**: A feature-rich bash script that automates the deployment of multiple SDDM themes at once.
- **📂 Selective Install**: Interactive theme choosing mechanism allows you to pick specific themes or install everything.
- **🎨 Active Theme Pointer**: Uses a symbolic link (`current-sddm-theme`) to switch SDDM themes instantly.
- **🔒 Lockscreen Integration**: Dedicated switcher for Quickshell lockscreen themes (`current-lockscreen-theme`).
- **⏭️ Skip Duplicate Logic**: Automatically detects if a theme already exists in your destination and skips it, preventing accidental overwrites.
- **🗑️ Matching Uninstall**: Easily remove themes from your system that match the ones provided in this repository.
- **🔄 Version Matching**: Intelligent version comparison to track updates across your theme collection.
- **🎨 Dynamic Colors**: Leverages terminal color schemes to ensure a consistent look and feel during the installation process.

---

## 📂 Project Structure

```bash
.
├── themes/                     # Directory containing individual SDDM theme folders
├── .version                    # Current version of the theme pack
├── installer_TsddmP_dots.sh    # The core SDDM theme management script
└── README.md                   # This documentation
```

---

## 📦 Installation

To get started, clone the repository and run the installer:

```bash
git clone https://github.com/corechunk/sddm-themes-plus.git
cd sddm-themes-plus
chmod +x installer_TsddmP_dots.sh
./installer_TsddmP_dots.sh
```

### 🔨 Interactive Menu
Running the script without arguments opens a comprehensive CLI menu:
- `1` - Install ALL themes (Rookie).
- `2` - Selective install (Surgical).
- `3` - Select SDDM Theme (Updates `current-sddm-theme` symlink).
- `4` - Select Lockscreen Theme (Updates `current-lockscreen-theme` symlink).
- `5` - Uninstall matching themes (Cleanup).
- `i` - System Info / Discovery.
- `x` - Exit.

---

## 🚀 Usage

For automation or silent deployments, the script supports several flags:

| Command | Description |
| :--- | :--- |
| `./installer_TsddmP_dots.sh rookie \| install-all` | Full silent installation (All themes). |
| `./installer_TsddmP_dots.sh force [themes...]` | Silent deployment of all or specific themes. |
| `./installer_TsddmP_dots.sh list` | Display discovery info (Dashboard Header). |
| `./installer_TsddmP_dots.sh list-raw` | Output theme names (Comma-delimited for Hub). |
| `./installer_TsddmP_dots.sh switcher-sddm` | Open SDDM theme switcher directly. |
| `./installer_TsddmP_dots.sh switcher-lock` | Open Lockscreen theme switcher directly. |
| `./installer_TsddmP_dots.sh uninstall` | Remove matching themes and .version from destination. |

---

## 📐 Versioning System

The installer uses a sophisticated left-to-right traversal algorithm to compare versions:

```bash
# Example Version: v1.0.0.0
# [Major].[Minor].[Patch].[Hotfix]
```

---

## 🎨 Credits: qylock Themes & Shifting
The high-quality themes in this collection are sourced from the **qylock** project. While they were originally designed for that environment, this repository enables their "real usage" by deploying them directly into SDDM.

The lockscreen functionality is achieved by shifting the qylock project's logic into a dedicated Quickshell module within my configuration. By utilizing a robust symbolic link mechanism, themes can be deployed and switched instantly across both SDDM and the lockscreen environment. This project acknowledges the foundational shimming and PAM authentication patterns pioneered by qylock.

---
**Original Project:** [https://github.com/Darkkal44/qylock](https://github.com/Darkkal44/qylock)

---

<div align="center">

### ❄️ Stay Chilly
Built with ❤️ by [netchunk](https://github.com/netchunk)

[Back to Top](#-corechunk--sddm-themes-plus)

</div>
