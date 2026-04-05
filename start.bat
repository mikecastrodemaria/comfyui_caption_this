@echo off
setlocal

:: Set the path to Anaconda Python which has pip
set PYTHON_PATH=C:\Users\mikec\anaconda3\python.exe

:: Check if Python is available
if not exist "%PYTHON_PATH%" (
    echo Error: Python not found at %PYTHON_PATH%
    pause
    exit /b 1
)

:: Set environment variable to handle OpenMP runtime conflict
set KMP_DUPLICATE_LIB_OK=TRUE

:: Check if all required packages are installed
"%PYTHON_PATH%" check_packages.py

if %ERRORLEVEL% neq 0 (
    echo Installing required packages...
    "%PYTHON_PATH%" -m pip install --upgrade pip
    "%PYTHON_PATH%" -m pip install -r requirements.txt
)

:: Try to install PyTorch with CUDA support (Method 1)
echo Attempting to install PyTorch with CUDA 12.8 support...
"%PYTHON_PATH%" -m pip install --upgrade --pre torch torchvision torchaudio --index-url https://download.pytorch.org/whl/nightly/cu128

:: Verify CUDA installation
"%PYTHON_PATH%" verify_cuda.py || (
    echo PyTorch with CUDA installed but verification failed. Continuing anyway...
)

:: Ensure frontend package is installed
"%PYTHON_PATH%" -m pip install comfyui-frontend-package

:: Launch ComfyUI
cd /d "%~dp0"
echo Starting ComfyUI...
echo.
echo If you get a "port already in use" error, try:
echo 1. Close any existing ComfyUI instances
echo 2. Use a different port: python main.py --port 8189
echo 3. Or wait a few minutes for the port to be released
echo.
"%PYTHON_PATH%" main.py

if %ERRORLEVEL% equ 10048 (
    echo.
    echo ============================================
    echo PORT CONFLICT: Port 8188 is already in use!
    echo ============================================
    echo.
    echo Trying to start ComfyUI on port 8189 instead...
    echo.
    "%PYTHON_PATH%" main.py --port 8189
)

endlocal