#!/bin/bash
set -e

echo "=========================================="
echo "   Hermes Portable Builder"
echo "=========================================="

BUILD_DIR="$(cd "$(dirname "$0")/.." && pwd)/hermes-portable"
PYTHON_VERSION="3.12.8"
PYTHON_ZIP="python-${PYTHON_VERSION}-embed-amd64.zip"
PYTHON_URL="https://www.python.org/ftp/python/${PYTHON_VERSION}/${PYTHON_ZIP}"

# Clean previous build
if [ -d "$BUILD_DIR" ]; then
    echo "Cleaning previous build..."
    rm -rf "$BUILD_DIR"
fi
mkdir -p "$BUILD_DIR"

echo ""
echo "[1/7] Downloading embedded Python ${PYTHON_VERSION}..."
curl -L -o "$BUILD_DIR/$PYTHON_ZIP" "$PYTHON_URL" || \
    curl -L -o "$BUILD_DIR/$PYTHON_ZIP" "https://mirrors.tuna.tsinghua.edu.cn/python/${PYTHON_VERSION}/${PYTHON_ZIP}"

echo ""
echo "[2/7] Extracting Python..."
mkdir -p "$BUILD_DIR/python"
unzip -q "$BUILD_DIR/$PYTHON_ZIP" -d "$BUILD_DIR/python"
rm "$BUILD_DIR/$PYTHON_ZIP"

echo ""
echo "[3/7] Enabling site-packages support..."
sed -i 's/#import site/import site/' "$BUILD_DIR/python/python312._pth"

echo ""
echo "[4/7] Installing pip..."
curl -L -o "$BUILD_DIR/get-pip.py" "https://bootstrap.pypa.io/get-pip.py"
"$BUILD_DIR/python/python.exe" "$BUILD_DIR/get-pip.py" --no-warn-script-location
rm "$BUILD_DIR/get-pip.py"

echo ""
echo "[5/7] Configuring domestic mirrors..."
cat > "$BUILD_DIR/python/pip.ini" <<'EOF'
[global]
index-url = https://pypi.tuna.tsinghua.edu.cn/simple
trusted-host = pypi.tuna.tsinghua.edu.cn
timeout = 120
EOF

echo ""
echo "[6/7] Installing Hermes Agent..."
"$BUILD_DIR/python/Scripts/pip.exe" install hermes-agent || \
    "$BUILD_DIR/python/Scripts/pip.exe" install --no-deps hermes-agent

echo ""
echo "[7/7] Creating launcher scripts..."

# start.bat
cat > "$BUILD_DIR/start.bat" <<'EOF'
@echo off
setlocal
set "HERMES_HOME=%~dp0"
set "PYTHONPATH=%HERMES_HOME%python"
set "PATH=%PYTHONPATH%;%PYTHONPATH%\Scripts;%PATH%"
set "PIP_CONFIG_FILE=%HERMES_HOME%python\pip.ini"
echo Starting Hermes Agent...
hermes chat
pause
EOF

# update.bat
cat > "$BUILD_DIR/update.bat" <<'EOF'
@echo off
setlocal
set "HERMES_HOME=%~dp0"
set "PYTHONPATH=%HERMES_HOME%python"
set "PATH=%PYTHONPATH%;%PYTHONPATH%\Scripts;%PATH%"
set "PIP_CONFIG_FILE=%HERMES_HOME%python\pip.ini"
echo Updating Hermes Agent...
"%PYTHONPATH%\Scripts\pip.exe" install --upgrade hermes-agent
echo Done.
pause
EOF

# configure-mirrors.bat
cat > "$BUILD_DIR/configure-mirrors.bat" <<'EOF'
@echo off
echo Configuring domestic mirrors...
set "HERMES_HOME=%~dp0"
(
echo [global]
echo index-url = https://pypi.tuna.tsinghua.edu.cn/simple
echo trusted-host = pypi.tuna.tsinghua.edu.cn
echo timeout = 120
) > "%HERMES_HOME%python\pip.ini"
echo Mirror configuration complete.
pause
EOF

# start.sh (for WSL/MinGW)
cat > "$BUILD_DIR/start.sh" <<'EOF'
#!/bin/bash
HERMES_HOME="$(cd "$(dirname "$0")" && pwd)"
export PYTHONPATH="$HERMES_HOME/python"
export PATH="$PYTHONPATH:$PYTHONPATH/Scripts:$PATH"
export PIP_CONFIG_FILE="$HERMES_HOME/python/pip.ini"
hermes chat
EOF
chmod +x "$BUILD_DIR/start.sh"

# update.sh
cat > "$BUILD_DIR/update.sh" <<'EOF'
#!/bin/bash
HERMES_HOME="$(cd "$(dirname "$0")" && pwd)"
export PYTHONPATH="$HERMES_HOME/python"
export PATH="$PYTHONPATH:$PYTHONPATH/Scripts:$PATH"
export PIP_CONFIG_FILE="$HERMES_HOME/python/pip.ini"
echo "Updating Hermes Agent..."
pip install --upgrade hermes-agent
echo "Done."
EOF
chmod +x "$BUILD_DIR/update.sh"

# Copy README
cp "$(dirname "$0")/../README.md" "$BUILD_DIR/README.md"

echo ""
echo "=========================================="
echo "   Build Complete!"
echo "=========================================="
echo "Output: $BUILD_DIR"
echo ""
echo "To package for distribution:"
echo "   scripts/package.sh"
echo ""
