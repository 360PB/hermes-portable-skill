@echo off
setlocal

echo Packaging hermes-portable for distribution...

set "SOURCE=%~dp0..\hermes-portable"
set "OUTPUT=%~dp0..\hermes-portable.zip"

if not exist "%SOURCE%" (
    echo ERROR: %SOURCE% not found. Run build.bat first.
    pause
    exit /b 1
)

:: Clean old package
if exist "%OUTPUT%" del "%OUTPUT%"

:: Create ZIP excluding unnecessary files
echo Creating hermes-portable.zip...
powershell -Command "
    $exclude = @('*.pyc', '__pycache__', '.git', '.env', '*.log')
    Compress-Archive -Path '%SOURCE%\*' -DestinationPath '%OUTPUT%' -Force
    Write-Host 'Removing cached files from archive...'
    $temp = [System.IO.Path]::GetTempPath() + 'hermes_pkg_'
    Expand-Archive -Path '%OUTPUT%' -DestinationPath $temp -Force
    Get-ChildItem -Path $temp -Recurse -Include $exclude | Remove-Item -Recurse -Force
    Remove-Item '%OUTPUT%' -Force
    Compress-Archive -Path ($temp + '\*') -DestinationPath '%OUTPUT%' -Force
    Remove-Item $temp -Recurse -Force
"

echo.
echo ==========================================
echo   Package Created!
echo ==========================================
echo Output: %OUTPUT%
echo Size:
for %%I in ("%OUTPUT%") do echo   %%~zI bytes
echo.
pause
