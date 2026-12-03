# 🛰️ Postsonde 📡 Conky 📊 & 🦾 To-Do Suite on MX Linux KDE.

> **⚡ RAW INTERFACE // postsonde**  
> Automated, multi-theme dual-widget **Conky** desktop setup on **MX Linux KDE** for **Debian, MX Linux, and Ubuntu** (optimized for KDE Plasma) with live system metrics, USB/Bluetooth monitoring, and an interactive To-Do widget.

![postsonde-conky preview](preview.gif)

---

## ✨ Features

* **Dual-Widget Layout:**
  * **Left Widget (`todo-left.conf`):** Clean, translucent To-Do list linked to `~/Dokumente/.conkytodo.txt` (includes a KDE Application Launcher entry `Conky ToDo Liste`).
  * **Right Widget (`clean-all-in-one.conf`):** Real-time clock, OS/kernel/uptime, Bluetooth device status, volume level, network ping latency, KDE Plasma notification counter, pending `nala`/`apt` updates, per-core CPU load & temperature, top 10 CPU & RAM processes, USB/external drive bars, multi-battery monitor, and local/external IP + upload/download speeds.
* **12 Built-In Color Themes:** Switch themes on the fly with truecolor previews in the terminal:  
  `dracula` • `nord` • `gruvbox` • `catppuccin` • `tokyonight` • `onedark` • `monokai` • `solarized` • `everforest` • `rosepine` • `kanagawa` • `matrix`
* **Multi-Language Support:** Auto-detects system locale (`de`, `en`, `tr`, `fr`, `es`, `it`, `ru`, `zh`, `ja`, and custom `lang/*.sh` files).
* **Global CLI Command (`postsonde-conky`):** Installs to `~/.local/bin/postsonde-conky` so you can switch themes, change ping targets, check status, restart widgets, or uninstall from anywhere in your terminal.
* **Autostart Ready:** Automatically configures KDE Plasma / XDG autostart entries for seamless startup on login.

---

## 🚀 Quick Start

### Option A: One-Liner (Interactive Setup)

![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B)

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/postsonde/main/postsonde-conky.sh)
```

### Option B: Unattended Install (System Language + Dracula Theme)

![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B)

```bash
curl -fsSL https://raw.githubusercontent.com/postsonde/main/postsonde-conky.sh | bash -s -- --auto
```

### Option C: Clone & Run Locally

![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B)

```bash
git clone https://github.com/postsonde/postsonde-conky
cd postsonde-conky
chmod +x postsonde-conky.sh
./postsonde-conky.sh
```

---

## 🛠️ CLI Options & Live Control Panel

Once installed, run **`postsonde-conky`** from any directory to open the interactive control panel, or use direct flags:

![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B)

```text
USAGE: postsonde-conky [OPTION]

OPTIONS:
  (no option)         Interactive setup & live management menu.
  -l, --lang <code>   Set language (e.g. de, en, tr, fr, es).
  -t, --theme <name>  Set color theme (dracula, nord, gruvbox, ...).
  -p, --ping <host>   Set network ping target (default: google.com).
      --auto          Unattended install (System lang + Dracula).
  -s, --status        Show running widgets, theme, lang & ping.
      --restart       Restart active Conky widgets.
  -u, --uninstall     Remove postsonde-conky & autostart entries.
  -h, --help          Show help message and exit.
```

### Examples
* **Switch to the Nord theme and ping `1.1.1.1`:**

![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B)

  ```bash
  postsonde-conky -t nord -p 1.1.1.1
  ```
* **Restart both widgets immediately:**

![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B)

  ```bash
  postsonde-conky --restart
  ```
* **Check current status and active settings:**

![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B)

  ```bash
  postsonde-conky --status
  ```
* **Cleanly uninstall everything (optionally keeping your To-Do list):**

![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B)

  ```bash
  postsonde-conky --uninstall
  ```

---

## 📁 Directory Structure

* `postsonde-conky.sh` — All-in-one installer, theme switcher, and CLI manager.
* `lang/` — Modular translation files (`de.sh`, `en.sh`, `tr.sh`, etc.).
* `~/.conky/` — Generated widget configs (`clean-all-in-one.conf`, `todo-left.conf`) and helper scripts (`bin/*.sh`).
* `~/Dokumente/.conkytodo.txt` — Your personal To-Do list displayed on the left widget.

---

## 📄 License

* [![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)  **🄯** ![All Lights Returned](https://img.shields.io/badge/All%20Lights%20Returned-D4AF37) **©** [postsonde](https://postsonde.github.io)·

---

<p align="center"><code>Status: Active | postsonde.github.io | License: GNU GPLv3 | Simulated Gemini/Web Hybrid</code></p>
