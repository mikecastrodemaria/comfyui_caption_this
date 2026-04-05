@echo off
setlocal

:: Set the path to Anaconda Python
set PYTHON_PATH=C:\Users\mikec\anaconda3\python.exe

:: Check if Python is available
if not exist "%PYTHON_PATH%" (
    echo Error: Python not found at %PYTHON_PATH%
    pause
    exit /b 1
)

echo Installing missing dependencies for custom nodes...
echo.

:: Install missing packages
"%PYTHON_PATH%" -m pip install --upgrade pip
"%PYTHON_PATH%" -m pip install easydict diffusers gguf onnxruntime piexif insightface ollama attrdict

echo.
echo Missing dependencies installed!
echo Some custom nodes may require additional manual setup.
echo.

endlocal
pause