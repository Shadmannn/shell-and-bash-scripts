# Collection of useful shell/bash scripts for Linux systems

## Why This Repository?

I created this repository to share useful shell scripts that solve common Linux problems. Instead of searching for solutions every time, I keep all my scripts in one place.

---

## Table of Contents

| No. | Script | What it does | File |
|-----|--------|--------------|------|
| 1 | [keyboard-reset.sh](#1-keyboard-resetsh) | Fixes the laptop keyboard not working after sleep/wake | [Open](./keyboard-reset.sh) |
| 2 | [up.sh](#2-upsh) | Updates and cleans Debian-based systems | [Open](./up.sh) |
| 3 | [run.sh](#3-runsh) | Compiles and runs Java, C, C++ and Python files | [Open](./run.sh) |
| 4 | [bash-git-branch-indicator](#4-bash-git-branch-indicator) | Shows the active Git branch in your terminal prompt | [Open](./bash-git-branch-indicator.txt) |

---

## 1. keyboard-reset.sh

**Script link:** [keyboard-reset.sh](./keyboard-reset.sh)

**Works in every Linux distro!**

**Fixes built-in laptop keyboard not working after sleep/wake**

### The Problem

When you close your laptop lid or put it to sleep, the built-in keyboard sometimes stops working after waking up.

**Why this happens:**
- When the laptop goes to sleep, the system unloads the keyboard driver to save power
- When waking up, the driver (i8042) sometimes fails to reinitialize properly
- The keyboard remains unresponsive even though the system is awake

**Symptoms:**
- Built-in keyboard doesn't type anything
- External USB keyboard still works
- Touchpad still works
- Only the keyboard is affected

### How to Run It

**Step 1: Make the script executable (first time only)**

```bash
chmod +x keyboard-reset.sh
```

**Step 2: Run the script**

```bash
sudo ./keyboard-reset.sh
```

**You don't have to run this every time!** Just run it once and the problem should be gone. If not, run it again.

[Back to Table of Contents](#table-of-contents)

---

## 2. up.sh

**Script link:** [up.sh](./up.sh)

**Complete system update script for Debian-based systems**

**What it does:**
- Updates package lists
- Upgrades all installed packages
- Removes unnecessary packages
- Cleans the package cache

**Why use this?** Instead of typing 4 separate commands every time, just run one script!

### How to Run It

**Step 1: Make the script executable (first time only)**

```bash
chmod +x up.sh
```

**Step 2: Run the script**

```bash
./up.sh
```

[Back to Table of Contents](#table-of-contents)

---

## 3. run.sh

**Script link:** [run.sh](./run.sh)

**Interactive compile and run script for practice and competitive programming**

**Works on most Linux distros!**

**What it does:**
- Asks for the source directory, then the language (C, C++, Python or Java)
- Checks for the compiler or interpreter, and asks before installing it if missing
- Lists the matching source files so you can pick one by number
- Compiles and runs in a single step
- Offers to run the same file again the next time you start it from the same folder

**Why use this?** When you're solving problems, you shouldn't have to think about compile commands. Pick your file and run it.

**Note:** Meant for simple programs. For C and C++, it compiles only the selected file. Automatic installation supports `apt`, `dnf`, `yum`, `pacman`, `zypper`, `apk` and `xbps`.

> **AI assistance:** The idea and feature plan are mine. The code, including the first version, was written with AI. The current version was rewritten by Claude (Anthropic).

### How to copy directory paths from File Managers

- **Terminal:** Run `pwd` to print your current directory path, then copy it.
- **Nautilus (GNOME):** Press `Ctrl + L` to highlight the address bar, then `Ctrl + C` to copy the path.
- **Dolphin (KDE Plasma):** Press `Ctrl + L` and copy the path from the address bar, or right-click a folder and select **Copy Location** (`Ctrl + Alt + C`).

### How to Run It

**Step 1: Make the script executable (first time only)**

```bash
chmod +x run.sh
```

**Step 2: Run the script**

```bash
./run.sh
```

[Back to Table of Contents](#table-of-contents)

---

## 4. bash-git-branch-indicator

**Script link:** [bash-git-branch-indicator.txt](./bash-git-branch-indicator.txt)

**A Bash script snippet that displays your active Git branch in your terminal prompt.**

**It will work on distros where Bash is the default shell (Ubuntu, Kubuntu, Arch, Fedora, Debian, Linux Mint, Manjaro, openSUSE, etc.).**

**What it does:**
- Automatically detects if your directory is a Git repository
- Shows the current branch name in bold yellow text next to your path
- Colors your user/hostname (bold green) and path (bold blue)

**Why use this?** Instantly see which branch you are on without typing `git status`.

### How to Install

**Step 1: Copy the code from [bash-git-branch-indicator.txt](./bash-git-branch-indicator.txt)**

**Step 2: Edit bashrc**

```bash
nano ~/.bashrc
```

**Step 3: Paste the code that you copied**

1. Paste it at the end (press `Ctrl + Shift + V`)
2. Press `Ctrl + S`
3. Press `Ctrl + X`

**Step 4: Apply changes**

```bash
source ~/.bashrc
```

[Back to Table of Contents](#table-of-contents)
