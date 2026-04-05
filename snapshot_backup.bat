@echo off
setlocal enabledelayedexpansion

:: ComfyUI Snapshot Backup Script
:: Creates a lightweight backup of your configuration, custom nodes, and workflows
:: Does NOT copy large model files (saves space)

set TIMESTAMP=%date:~6,4%%date:~3,2%%date:~0,2%_%time:~0,2%%time:~3,2%
set TIMESTAMP=%TIMESTAMP: =0%
set BACKUP_DIR=E:\ComfyUI_Snapshots\snapshot_%TIMESTAMP%

echo ============================================
echo   ComfyUI Snapshot Backup
echo   Target: %BACKUP_DIR%
echo ============================================
echo.

:: Create backup directory
mkdir "%BACKUP_DIR%" 2>nul
mkdir "%BACKUP_DIR%\configs" 2>nul
mkdir "%BACKUP_DIR%\custom_nodes_backup" 2>nul
mkdir "%BACKUP_DIR%\styles" 2>nul
mkdir "%BACKUP_DIR%\user" 2>nul
mkdir "%BACKUP_DIR%\workflows" 2>nul
mkdir "%BACKUP_DIR%\lists" 2>nul

:: 1. Backup config files
echo [1/8] Backing up config files...
if exist "E:\ComfyUI\extra_model_paths.yaml" copy "E:\ComfyUI\extra_model_paths.yaml" "%BACKUP_DIR%\configs\" >nul
if exist "E:\ComfyUI\start_venv_cu130.bat" copy "E:\ComfyUI\start_venv_cu130.bat" "%BACKUP_DIR%\configs\" >nul
if exist "E:\ComfyUI\start.bat" copy "E:\ComfyUI\start.bat" "%BACKUP_DIR%\configs\" >nul
if exist "E:\ComfyUI\requirements.txt" copy "E:\ComfyUI\requirements.txt" "%BACKUP_DIR%\configs\" >nul

:: 2. Backup Manager config
echo [2/8] Backing up Manager settings...
if exist "E:\ComfyUI\user\__manager" xcopy "E:\ComfyUI\user\__manager" "%BACKUP_DIR%\user\__manager\" /E /I /Q >nul

:: 3. Backup user settings & workflows
echo [3/8] Backing up user data...
if exist "E:\ComfyUI\user\default" xcopy "E:\ComfyUI\user\default" "%BACKUP_DIR%\user\default\" /E /I /Q >nul

:: 4. Backup styles
echo [4/8] Backing up styles...
if exist "E:\ComfyUI\styles" xcopy "E:\ComfyUI\styles" "%BACKUP_DIR%\styles\" /E /I /Q >nul

:: 5. Backup input folder (reference images)
echo [5/8] Backing up input folder...
if exist "E:\ComfyUI\input" xcopy "E:\ComfyUI\input" "%BACKUP_DIR%\input\" /E /I /Q >nul

:: 6. List all custom nodes (git repos)
echo [6/8] Listing custom nodes...
(
    echo === Custom Nodes Installed ===
    echo Snapshot Date: %date% %time%
    echo.
) > "%BACKUP_DIR%\lists\custom_nodes_list.txt"
for /d %%D in ("E:\ComfyUI\custom_nodes\*") do (
    echo %%~nxD >> "%BACKUP_DIR%\lists\custom_nodes_list.txt"
    if exist "%%D\.git\config" (
        for /f "tokens=2 delims== " %%U in ('findstr "url" "%%D\.git\config"') do (
            echo   URL: %%U >> "%BACKUP_DIR%\lists\custom_nodes_list.txt"
        )
    )
)

:: 7. List all installed pip packages
echo [7/8] Listing pip packages...
"E:\ComfyUI\venv_cu130\Scripts\pip.exe" freeze > "%BACKUP_DIR%\lists\pip_packages.txt" 2>nul

:: 8. List all models (paths only, no copy)
echo [8/8] Listing models (paths only)...
(
    echo === Models Inventory ===
    echo Snapshot Date: %date% %time%
    echo NOTE: Models are NOT copied - this is a reference list only
    echo.
) > "%BACKUP_DIR%\lists\models_list.txt"

for /d %%D in ("E:\ComfyUI\models\*") do (
    echo. >> "%BACKUP_DIR%\lists\models_list.txt"
    echo === %%~nxD === >> "%BACKUP_DIR%\lists\models_list.txt"
    for /r "%%D" %%F in (*.safetensors *.ckpt *.pt *.pth *.bin *.onnx *.gguf) do (
        echo   %%~nxF [%%~zF bytes] >> "%BACKUP_DIR%\lists\models_list.txt"
    )
)

:: 9. Backup custom node folders (code only, skip heavy files)
echo [BONUS] Backing up custom node code...
for /d %%D in ("E:\ComfyUI\custom_nodes\*") do (
    if exist "%%D\__init__.py" (
        mkdir "%BACKUP_DIR%\custom_nodes_backup\%%~nxD" 2>nul
        if exist "%%D\requirements.txt" copy "%%D\requirements.txt" "%BACKUP_DIR%\custom_nodes_backup\%%~nxD\" >nul 2>nul
        if exist "%%D\.git\config" copy "%%D\.git\config" "%BACKUP_DIR%\custom_nodes_backup\%%~nxD\git_config.txt" >nul 2>nul
    )
)

:: Summary
echo.
echo ============================================
echo   Snapshot Complete!
echo   Location: %BACKUP_DIR%
echo ============================================
echo.
echo   Contents:
echo   - configs/          Config files
echo   - user/             Manager settings + user workflows
echo   - styles/           Style presets CSV
echo   - input/            Reference images
echo   - lists/            Inventory lists:
echo       custom_nodes_list.txt   All nodes + git URLs
echo       pip_packages.txt        All pip packages
echo       models_list.txt         All model files (paths only)
echo   - custom_nodes_backup/     Git URLs + requirements per node
echo.
echo   To restore custom nodes, use the git URLs in custom_nodes_list.txt
echo   To restore pip packages: pip install -r pip_packages.txt
echo.
pause
