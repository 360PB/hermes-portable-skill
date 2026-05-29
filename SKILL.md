---
name: hermes-portable-skill
description: Create a fully self-contained portable Hermes Agent package with embedded Python, pre-installed dependencies, and domestic mirror acceleration. Use this skill when the user wants to build, package, or distribute Hermes Agent as a portable bundle that works without system Python installation. Also triggers when the user mentions portable hermes, offline hermes, hermes bundle, or hermes on a USB drive.
---

# Hermes Portable Skill

Build a zero-dependency, copy-and-run Hermes Agent package for Windows. The resulting folder contains embedded Python, pre-installed hermes-agent, pip mirror config, and one-click start/update scripts.

## When to Use

Trigger this skill when:
- User wants a portable Hermes that runs without installing Python
- User needs Hermes on a machine without admin rights
- User wants to distribute Hermes on a USB drive
- User mentions "hermes 便携版", "offline hermes", "hermes bundle"
- User wants to create a hermes package for another computer

## Build Workflow

### Step 1: Prepare Directory

Create `hermes-portable/` as the root package folder.

### Step 2: Download Embedded Python

Download Windows embeddable Python (e.g., `python-3.12.8-embed-amd64.zip`) from:
- Primary: https://www.python.org/ftp/python/
- Mirror: https://mirrors.tuna.tsinghua.edu.cn/python/

Extract into `hermes-portable/python/`.

### Step 3: Enable site-packages Support

Edit `python/python312._pth` (or matching version):
- Uncomment the line `import site`

This allows pip to install packages into `Lib/site-packages/`.

### Step 4: Install pip

Download `get-pip.py` and run:
```bash
python/python.exe get-pip.py --no-warn-script-location
```

### Step 5: Configure Domestic Mirrors

Create `python/pip.ini` with Tsinghua mirror:
```ini
[global]
index-url = https://pypi.tuna.tsinghua.edu.cn/simple
trusted-host = pypi.tuna.tsinghua.edu.cn
timeout = 120
```

### Step 6: Install Hermes Agent

Option A — from PyPI (preferred for stability):
```bash
python/Scripts/pip.exe install hermes-agent
```

Option B — from source (for latest/dev):
```bash
git clone https://github.com/NousResearch/hermes-agent.git
python/Scripts/pip.exe install -e hermes-agent/
```

If network is slow, suggest `gitclone.com` proxy:
```bash
git clone https://gitclone.com/github.com/NousResearch/hermes-agent.git
```

### Step 7: Create Start Script

**Windows — `start.bat`:**
```batch
@echo off
setlocal
set "HERMES_HOME=%~dp0"
set "PYTHONPATH=%HERMES_HOME%python"
set "PATH=%PYTHONPATH%;%PYTHONPATH%\Scripts;%PATH%"

:: Configure mirrors for current session
set "PIP_CONFIG_FILE=%HERMES_HOME%python\pip.ini"
set "npm_config_registry=https://registry.npmmirror.com"

:: Launch hermes
hermes chat
pause
```

**Linux/macOS — `start.sh`:**
```bash
#!/bin/bash
HERMES_HOME="$(cd "$(dirname "$0")" && pwd)"
export PYTHONPATH="$HERMES_HOME/python"
export PATH="$PYTHONPATH:$PYTHONPATH/Scripts:$PATH"
export PIP_CONFIG_FILE="$HERMES_HOME/python/pip.ini"
hermes chat
```

### Step 8: Create Update Script

**Windows — `update.bat`:**
```batch
@echo off
setlocal
set "HERMES_HOME=%~dp0"
set "PYTHONPATH=%HERMES_HOME%python"
set "PATH=%PYTHONPATH%;%PYTHONPATH%\Scripts;%PATH%"
set "PIP_CONFIG_FILE=%HERMES_HOME%python\pip.ini"

echo Updating Hermes Agent...
python\Scripts\pip.exe install --upgrade hermes-agent
echo Done.
pause
```

**Linux/macOS — `update.sh`:**
```bash
#!/bin/bash
HERMES_HOME="$(cd "$(dirname "$0")" && pwd)"
export PYTHONPATH="$HERMES_HOME/python"
export PATH="$PYTHONPATH:$PYTHONPATH/Scripts:$PATH"
export PIP_CONFIG_FILE="$HERMES_HOME/python/pip.ini"

echo "Updating Hermes Agent..."
pip install --upgrade hermes-agent
echo "Done."
```

### Step 9: Create Mirror Config Script

**`configure-mirrors.bat`:**
```batch
@echo off
echo Configuring domestic mirrors...
set "HERMES_HOME=%~dp0"

:: Configure pip mirror
mkdir "%HERMES_HOME%python\Lib\site-packages\pip" 2>nul
echo [global] > "%HERMES_HOME%python\pip.ini"
echo index-url = https://pypi.tuna.tsinghua.edu.cn/simple >> "%HERMES_HOME%python\pip.ini"
echo trusted-host = pypi.tuna.tsinghua.edu.cn >> "%HERMES_HOME%python\pip.ini"

:: Configure npm mirror (if node exists)
if exist "%HERMES_HOME%node\npm.cmd" (
    call "%HERMES_HOME%node\npm.cmd" config set registry https://registry.npmmirror.com
)

echo Mirror configuration complete.
pause
```

### Step 10: Package for Distribution

Create a ZIP archive of `hermes-portable/` excluding:
- `.git/` directory
- `__pycache__/` folders
- `*.pyc` files
- `.env` files (contain API keys)

## Package Structure

```
hermes-portable/
├── python/                    # Embedded Python 3.12
│   ├── python.exe
│   ├── python312.dll
│   ├── python312.zip          # Stdlib
│   ├── Lib/site-packages/     # pip-installed packages
│   ├── Scripts/               # pip, hermes entry points
│   └── pip.ini                # Domestic mirror config
├── hermes-agent/              # Source (if installed from git)
├── start.bat / start.sh       # One-click launch
├── update.bat / update.sh     # One-click upgrade
├── configure-mirrors.bat      # Re-apply mirror config
└── README.md                  # User instructions
```

## Usage Instructions

After distributing the ZIP:
1. Extract to any folder (e.g., `D:\tools\hermes-portable`)
2. Double-click `start.bat` (Windows) or run `./start.sh` (Linux/macOS)
3. No Python installation, no admin rights needed

To update Hermes later, run `update.bat`.

## Error Handling

- If hermes fails to start: check `python/Scripts/hermes.exe` or `python/Scripts/hermes` exists
- If pip install fails: verify network and mirror accessibility
- If embedded Python is missing DLLs: ensure Visual C++ Redistributable is installed on target machine
