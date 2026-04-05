@echo off
setlocal enabledelayedexpansion

:: ============================================================
:: ComfyUI Launcher - venv with CUDA cu130
:: RTX 5090 optimized
:: ============================================================

set COMFY_DIR=%~dp0
set VENV_DIR=%COMFY_DIR%venv_cu130
set PIP=%VENV_DIR%\Scripts\python.exe -m pip
set PYTHON=%VENV_DIR%\Scripts\python.exe
set PYTHON_SRC=C:\Users\mikec\anaconda3\python.exe
set PYTORCH_INDEX=https://download.pytorch.org/whl/cu130

:: Fix OpenMP duplicate library conflict (Anaconda + torch)
set KMP_DUPLICATE_LIB_OK=TRUE

:: ============================================================
:: Nodes to SKIP (they pin incompatible torch/numpy versions)
:: ============================================================
set SKIP_NODES=comfyui_magicclothing ComfyUI-PhotoMaker-ZHO Lora-Training-in-Comfy

:: ============================================================
:: Step 1: Create venv if it doesn't exist
:: ============================================================
if not exist "%PYTHON%" (
    echo ============================================
    echo  Creating virtual environment...
    echo ============================================
    "%PYTHON_SRC%" -m venv "%VENV_DIR%"
    if %ERRORLEVEL% neq 0 (
        echo ERROR: Failed to create virtual environment.
        pause
        exit /b 1
    )
    echo Virtual environment created at %VENV_DIR%
    echo.

    :: Upgrade pip
    %PIP% install --upgrade pip

    :: ========================================================
    :: Step 2: Install PyTorch cu130
    :: ========================================================
    echo.
    echo ============================================
    echo  Installing PyTorch cu130 for RTX 5090...
    echo ============================================
    %PIP% install torch torchvision torchaudio --index-url %PYTORCH_INDEX%
    if %ERRORLEVEL% neq 0 (
        echo ERROR: Failed to install PyTorch cu130.
        pause
        exit /b 1
    )

    :: ========================================================
    :: Step 3: Install xformers (cu130 compatible)
    :: ========================================================
    echo.
    echo ============================================
    echo  Installing xformers...
    echo ============================================
    %PIP% install xformers --index-url %PYTORCH_INDEX%
    if %ERRORLEVEL% neq 0 (
        echo WARNING: xformers install failed, ComfyUI will use fallback attention.
    )

    :: ========================================================
    :: Step 4: Install ComfyUI requirements
    :: ========================================================
    echo.
    echo ============================================
    echo  Installing ComfyUI dependencies...
    echo ============================================
    %PIP% install -r "%COMFY_DIR%requirements.txt"
    if %ERRORLEVEL% neq 0 (
        echo ERROR: Failed to install ComfyUI requirements.
        pause
        exit /b 1
    )

    :: ========================================================
    :: Step 5: Install custom node deps (conflict-safe)
    :: ========================================================
    echo.
    echo ============================================
    echo  Installing custom node dependencies...
    echo  (handling conflicts safely)
    echo ============================================

    :: --- Fix wrong package names ---
    :: comfyui-ollama requires "dotenv" but the real package is python-dotenv
    :: awesome-comfyui also needs python-dotenv
    echo.
    echo [FIX] Installing python-dotenv (for awesome-comfyui + comfyui-ollama)...
    %PIP% install python-dotenv

    :: --- FIX: comfyui-reactor / ComfyUI-ReActor-NSFW ---
    :: Pins numpy==1.26.4 which would downgrade from 2.x
    :: Install without numpy pin
    echo.
    echo [FIX] comfyui-reactor - skipping numpy==1.26.4 pin
    %PIP% install albumentations insightface==0.7.3 onnx opencv-python segment_anything ultralytics

    :: --- FIX: bringing-old-photos-back-to-life ---
    :: dlib==19.24.1 may fail to build on Python 3.13
    echo.
    echo [FIX] bringing-old-photos-back-to-life - trying dlib install...
    %PIP% install cmake
    %PIP% install dlib easydict matplotlib opencv-python scikit-image scipy
    if %ERRORLEVEL% neq 0 (
        echo WARNING: dlib failed to install. bringing-old-photos-back-to-life may not work.
    )

    :: --- FIX: comfyui-ollama ---
    :: Requires "dotenv" which is wrong package, python-dotenv already installed above
    echo.
    echo [FIX] comfyui-ollama - installing ollama (python-dotenv already handled)
    %PIP% install ollama==0.6.0

    :: --- FIX: comfyui_instantid ---
    :: Wants both onnxruntime and onnxruntime-gpu (redundant)
    echo.
    echo [FIX] comfyui_instantid - installing onnxruntime-gpu only
    %PIP% install insightface onnxruntime-gpu

    :: --- Safe nodes: install their requirements directly ---
    echo.
    echo ============================================
    echo  Installing safe custom node requirements...
    echo ============================================

    :: Loop through all custom nodes, skip the conflicting ones
    for /d %%D in ("%COMFY_DIR%custom_nodes\*") do (
        if exist "%%D\requirements.txt" (
            set "SKIP=0"
            :: Check if this node is in the skip list
            if /i "%%~nxD"=="comfyui-reactor" set "SKIP=1"
            if /i "%%~nxD"=="ComfyUI-ReActor-NSFW" set "SKIP=1"
            if /i "%%~nxD"=="bringing-old-photos-back-to-life" set "SKIP=1"
            if /i "%%~nxD"=="comfyui-ollama" set "SKIP=1"
            if /i "%%~nxD"=="comfyui_instantid" set "SKIP=1"

            if "!SKIP!"=="0" (
                echo  - %%~nxD
                %PIP% install -r "%%D\requirements.txt" 2>nul
            ) else (
                echo  - %%~nxD [ALREADY HANDLED]
            )
        )
    )

    :: ========================================================
    :: Step 6: Lock torch version so nothing downgrades it
    :: ========================================================
    echo.
    echo ============================================
    echo  Verifying PyTorch wasn't downgraded...
    echo ============================================
    "%PYTHON%" -c "import torch; v=torch.__version__; print(f'PyTorch: {v}'); assert 'cu130' in v, f'ERROR: torch was downgraded to {v}!'"
    if %ERRORLEVEL% neq 0 (
        echo.
        echo ERROR: PyTorch was downgraded! Reinstalling cu130...
        %PIP% install --force-reinstall torch torchvision torchaudio --index-url %PYTORCH_INDEX%
        %PIP% install --force-reinstall xformers --index-url %PYTORCH_INDEX%
    )

    echo.
    echo ============================================
    echo  Setup complete!
    echo ============================================
) else (
    echo Using existing venv at %VENV_DIR%
)

:: ============================================================
:: Verify CUDA
:: ============================================================
echo.
echo Verifying PyTorch CUDA...
"%PYTHON%" -c "import torch; print(f'PyTorch {torch.__version__}'); print(f'CUDA {torch.version.cuda}'); print(f'GPU: {torch.cuda.get_device_name(0)}'); print(f'CUDA available: {torch.cuda.is_available()}')"
echo.

:: ============================================================
:: Launch ComfyUI
:: ============================================================
echo ============================================
echo  Starting ComfyUI...
echo ============================================
echo.
echo Web UI: http://127.0.0.1:8188
echo.

cd /d "%COMFY_DIR%"
:: RTX 5090 (Blackwell, compute cap 12.0) is too new for xformers attention kernels
:: Use PyTorch native scaled_dot_product_attention instead
"%PYTHON%" main.py --use-pytorch-cross-attention

if %ERRORLEVEL% neq 0 (
    echo.
    echo ComfyUI exited with an error. Check the output above.
    pause
)

endlocal
