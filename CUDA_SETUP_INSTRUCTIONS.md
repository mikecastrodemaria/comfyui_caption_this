# ComfyUI CUDA Setup Instructions

This guide explains how to set up ComfyUI with CUDA support, especially for Python 3.13 environments.

## Method 1: Automatic Setup (Recommended)

The `start.bat` script now automatically:
1. Installs the latest PyTorch with CUDA 12.8 support
2. Verifies CUDA availability
3. Installs the required frontend package
4. Launches ComfyUI

Simply double-click `start.bat` and it will handle everything.

## Method 2: Manual Setup

If you need more control or want to use the ComfyUI Manager blacklist approach:

### Step 1: Install PyTorch with CUDA
```bash
pip install --upgrade --pre torch torchvision torchaudio --index-url https://download.pytorch.org/whl/nightly/cu128
```

### Step 2: Install Frontend Package
```bash
pip install comfyui-frontend-package==1.10.17
```

### Step 3: Configure ComfyUI Manager Blacklist

Add problematic custom nodes to the ComfyUI Manager blacklist to prevent them from downgrading PyTorch:

1. Open ComfyUI Manager settings
2. Go to the "Paths" tab
3. Add nodes that cause issues to the blacklist
4. Reference: https://github.com/ltdrdata/ComfyUI-Manager#paths

## Troubleshooting

### If CUDA is not available:
- The script will automatically fall back to CPU mode
- ComfyUI will still work but with reduced performance
- Check your NVIDIA drivers and CUDA toolkit installation

### If custom nodes downgrade PyTorch:
1. Press Ctrl+C to stop ComfyUI
2. Run the PyTorch installation command again
3. Restart ComfyUI

### Common Issues:
- **OpenMP conflicts**: Handled automatically by setting `KMP_DUPLICATE_LIB_OK=TRUE`
- **Missing dependencies**: Some custom nodes require additional packages
- **Python 3.13 compatibility**: Some packages may not be fully compatible yet

## Verification

To check if CUDA is working:
```bash
python -c "import torch; print(f'CUDA available: {torch.cuda.is_available()}')"
```

If it returns `True`, CUDA is working properly!

## Common Issues

### Port Already in Use
If you get an error about port 8188 being in use:
1. Close any existing ComfyUI instances
2. Wait a few minutes for the port to be released
3. Or start ComfyUI on a different port:
```bash
python main.py --port 8189
```

### Custom Node Errors
Many custom nodes show import errors - this is normal! These nodes often require additional dependencies. The core ComfyUI functionality works perfectly even with these errors.

### Performance Tips
- Use `--dont-upcast-attention` for better performance with some models
- Use `--preview-method none` for faster startup
- Monitor GPU usage with `nvidia-smi` in another terminal