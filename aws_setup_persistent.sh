#!/bin/bash
#
# VLA Project - AWS Setup (Persistent - installs to root EBS)
# Instance: g5.xlarge (A10G 24GB, 4 vCPU, 16GB RAM)
# Date: 2026-07-22
#
# IMPORTANT: This installs to /home/ubuntu (root EBS volume) so it
# survives instance stop/start. Previous script used ephemeral NVMe
# which got wiped.

set -e

echo "==================================="
echo "VLA Project - Setup (Persistent)"
echo "Installing to root EBS volume"
echo "==================================="
echo ""

# Check disk space
echo "[0/7] Checking disk space..."
FREE_GB=$(df -BG / | tail -1 | awk '{print $4}' | tr -d 'G')
echo "Free space on root: ${FREE_GB}GB"
if [ "$FREE_GB" -lt 50 ]; then
    echo "ERROR: Need at least 50GB free, have ${FREE_GB}GB"
    exit 1
fi

# Remove old broken symlink
rm -f ~/miniforge3

# Install Miniforge
echo "[1/7] Installing Miniforge..."
if [ ! -d "$HOME/miniforge3" ]; then
    cd ~
    wget -q https://github.com/conda-forge/miniforge/releases/latest/download/Miniforge3-Linux-x86_64.sh
    bash Miniforge3-Linux-x86_64.sh -b -p $HOME/miniforge3
    rm Miniforge3-Linux-x86_64.sh
    echo "Miniforge installed."
else
    echo "Miniforge already exists, skipping."
fi

# Init conda in bashrc
echo "[2/7] Configuring conda..."
$HOME/miniforge3/bin/conda init bash
source $HOME/miniforge3/etc/profile.d/conda.sh

# Create VLA environment
echo "[3/7] Creating conda environment (vla, Python 3.10)..."
if conda env list | grep -q "^vla "; then
    echo "Environment 'vla' already exists, skipping."
else
    conda create -n vla python=3.10 -y
fi
conda activate vla

# Install PyTorch
echo "[4/7] Installing PyTorch (CUDA 12.1)..."
pip install torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu121

# Verify GPU
echo "Verifying PyTorch + GPU..."
python -c "import torch; print(f'PyTorch {torch.__version__}, CUDA available: {torch.cuda.is_available()}, GPU: {torch.cuda.get_device_name(0)}')"

# Install ML packages
echo "[5/7] Installing ML packages..."
pip install transformers accelerate datasets wandb huggingface_hub safetensors einops

# Install Isaac Sim
echo "[6/7] Installing Isaac Sim 4.5..."
pip install isaacsim==4.5.0.0 \
    isaacsim-rl==4.5.0.0 \
    isaacsim-replicator==4.5.0.0 \
    isaacsim-extscache-physics==4.5.0.0 \
    isaacsim-extscache-kit==4.5.0.0 \
    isaacsim-extscache-kit-sdk==4.5.0.0

# Verify Isaac Sim
echo "[7/7] Verifying Isaac Sim..."
python -c "import isaacsim; print(f'Isaac Sim imported successfully')" 2>&1 || echo "WARNING: Isaac Sim import failed (may need full init)"

# Summary
echo ""
echo "===================================="
echo "Setup complete!"
echo "===================================="
echo "GPU: $(nvidia-smi --query-gpu=name,memory.total --format=csv,noheader)"
echo "Driver: $(nvidia-smi --query-gpu=driver_version --format=csv,noheader)"
echo ""
echo "Disk usage after install:"
df -h /
echo ""
echo "To use:"
echo "  conda activate vla"
echo "  python -c \"import torch; print(torch.cuda.is_available())\""
echo ""
echo "REMINDER: Create an AMI snapshot after verifying everything works!"
echo "  aws ec2 create-image --instance-id i-0d3fcc8ac6227b7e3 --name 'vla-ready-$(date +%Y%m%d)'"
