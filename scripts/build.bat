@echo off
setlocal EnableDelayedExpansion

echo ==========================================
echo   Hermes Portable Builder for Windows
echo ==========================================

set "BUILD_DIR=%~dp0..\hermes-portable"
set "PYTHON_VERSION=3.12.8"
set "PYTHON_ZIP=python-%PYTHON_VERSION%-embed-amd64.zip"
set "PYTHON_URL=https://www.python.org/ftp/python/%PYTHON_VERSION%/%PYTHON_ZIP%"

:: Clean previous build
if exist "%BUILD_DIR%" (
    echo Cleaning previous build...
    rmdir /s /q "%BUILD_DIR%"
)
mkdir "%BUILD_DIR%"

echo.
echo [1/7] Downloading embedded Python %PYTHON_VERSION%...
curl -L -o "%BUILD_DIR%\%PYTHON_ZIP%" "%PYTHON_URL%"
if errorlevel 1 (
    echo Failed to download Python. Trying Tsinghua mirror...
    curl -L -o "%BUILD_DIR%\%PYTHON_ZIP%" "https://mirrors.tuna.tsinghua.edu.cn/python/%PYTHON_VERSION%/%PYTHON_ZIP%"
)

echo.
echo [2/7] Extracting Python...
mkdir "%BUILD_DIR%\python"
powershell -Command "Expand-Archive -Path '%BUILD_DIR%\%PYTHON_ZIP%' -DestinationPath '%BUILD_DIR%\python' -Force"
del "%BUILD_DIR%\%PYTHON_ZIP%"

echo.
echo [3/7] Enabling site-packages support...
powershell -Command "(Get-Content '%BUILD_DIR%\python\python312._pth') -replace '#import site','import site' | Set-Content '%BUILD_DIR%\python\python312._pth'"

echo.
echo [4/7] Installing pip...
curl -L -o "%BUILD_DIR%\get-pip.py" "https://bootstrap.pypa.io/get-pip.py"
"%BUILD_DIR%\python\python.exe" "%BUILD_DIR%\get-pip.py" --no-warn-script-location
del "%BUILD_DIR%\get-pip.py"

echo.
echo [5/7] Configuring domestic mirrors...
(
echo [global]
echo index-url = https://pypi.tuna.tsinghua.edu.cn/simple
echo trusted-host = pypi.tuna.tsinghua.edu.cn
echo timeout = 120
) > "%BUILD_DIR%\python\pip.ini"

echo.
echo [6/7] Installing Hermes Agent...
"%BUILD_DIR%\python\Scripts\pip.exe" install hermes-agent
if errorlevel 1 (
    echo pip install failed. Trying with --no-deps fallback...
    "%BUILD_DIR%\python\Scripts\pip.exe" install --no-deps hermes-agent
)

echo.
echo [7/7] Creating launcher scripts...

:: start.bat
echo @echo off > "%BUILD_DIR%\start.bat"
echo setlocal >> "%BUILD_DIR%\start.bat"
echo set "HERMES_HOME=%%~dp0" >> "%BUILD_DIR%\start.bat"
echo set "PYTHONPATH=%%HERMES_HOME%%python" >> "%BUILD_DIR%\start.bat"
echo set "PATH=%%PYTHONPATH%%;%%PYTHONPATH%%\Scripts;%%PATH%%" >> "%BUILD_DIR%\start.bat"
echo set "PIP_CONFIG_FILE=%%HERMES_HOME%%python\pip.ini" >> "%BUILD_DIR%\start.bat"
echo echo Starting Hermes Agent... >> "%BUILD_DIR%\start.bat"
echo hermes chat >> "%BUILD_DIR%\start.bat"
echo pause >> "%BUILD_DIR%\start.bat"

:: update.bat
echo @echo off > "%BUILD_DIR%\update.bat"
echo setlocal >> "%BUILD_DIR%\update.bat"
echo set "HERMES_HOME=%%~dp0" >> "%BUILD_DIR%\update.bat"
echo set "PYTHONPATH=%%HERMES_HOME%%python" >> "%BUILD_DIR%\update.bat"
echo set "PATH=%%PYTHONPATH%%;%%PYTHONPATH%%\Scripts;%%PATH%%" >> "%BUILD_DIR%\update.bat"
echo set "PIP_CONFIG_FILE=%%HERMES_HOME%%python\pip.ini" >> "%BUILD_DIR%\update.bat"
echo echo Updating Hermes Agent... >> "%BUILD_DIR%\update.bat"
echo "%%PYTHONPATH%%\Scripts\pip.exe" install --upgrade hermes-agent >> "%BUILD_DIR%\update.bat"
echo echo Done. >> "%BUILD_DIR%\update.bat"
echo pause >> "%BUILD_DIR%\update.bat"

:: configure-mirrors.bat
echo @echo off > "%BUILD_DIR%\configure-mirrors.bat"
echo echo Configuring domestic mirrors... >> "%BUILD_DIR%\configure-mirrors.bat"
echo set "HERMES_HOME=%%~dp0" >> "%BUILD_DIR%\configure-mirrors.bat"
echo ( >> "%BUILD_DIR%\configure-mirrors.bat"
echo echo [global] >> "%BUILD_DIR%\configure-mirrors.bat"
echo echo index-url = https://pypi.tuna.tsinghua.edu.cn/simple >> "%BUILD_DIR%\configure-mirrors.bat"
echo echo trusted-host = pypi.tuna.tsinghua.edu.cn >> "%BUILD_DIR%\configure-mirrors.bat"
echo echo timeout = 120 >> "%BUILD_DIR%\configure-mirrors.bat"
echo ) ^> "%%HERMES_HOME%%python\pip.ini" >> "%BUILD_DIR%\configure-mirrors.bat"
echo echo Mirror configuration complete. >> "%BUILD_DIR%\configure-mirrors.bat"
echo pause >> "%BUILD_DIR%\configure-mirrors.bat"

:: Copy README
copy "%~dp0..\README.md" "%BUILD_DIR%\README.md" > nul

echo.
echo ==========================================
echo   Build Complete!
echo ==========================================
echo Output: %BUILD_DIR%
echo.
echo To package for distribution:
echo   scripts\package.bat
echo.
pause
