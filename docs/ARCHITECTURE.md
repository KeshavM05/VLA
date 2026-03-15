# Architecture

## System Overview

```
                         +------------------+
                         |   User Input     |
                         | (text or voice)  |
                         +--------+---------+
                                  |
                         +--------v---------+
                         | Speech-to-Text   |
                         | (Whisper, local)  |
                         +--------+---------+
                                  |
                    +-------------v--------------+
                    |        VLA Model            |
                    |  (Vision-Language-Action)    |
                    |                             |
                    |  Inputs:                    |
                    |   - Language instruction     |
                    |   - Camera image(s)          |
                    |                             |
                    |  Output:                    |
                    |   - Action (joint deltas     |
                    |     or end-effector pose)    |
                    +-------------+--------------+
                                  |
                         +--------v---------+
                         |  Action Executor  |
                         |  (Robot Control)  |
                         +--------+---------+
                                  |
                         +--------v---------+
                         |   Robot Arm       |
                         |  (SO-100/Koch)    |
                         +------------------+
```

## Component Breakdown

### 1. Input Pipeline
- **Microphone** → Whisper (local, runs on CPU) → text instruction
- **Cameras** → 2x USB cameras (wrist + overhead), 640x480 @ 10-30 Hz
- Images preprocessed: resize, normalize, crop to model input size

### 2. VLA Model (Core)
- See [DESIGN.md](DESIGN.md) for model architecture details
- Runs on GPU (inference): g5.xlarge (A10G) or local GPU if available
- Input: language tokens + image tokens → fused transformer → action tokens
- Output: predicted action (varies by action representation choice)

### 3. Action Executor
- Translates model output → robot command
- Handles safety: joint limits, velocity limits, collision avoidance (basic)
- Control loop: 10-50 Hz depending on model inference speed
- Communication: USB serial to robot arm controller

### 4. Robot Hardware
- Consumer arm: SO-100 (6-DOF + gripper) or Koch v1.1
- Workspace: 30cm x 30cm tabletop
- Payload: ~200-500g (sufficient for blocks, cups, small objects)

---

## AWS Infrastructure

### Training Environment

```
+--------------------------------------------------+
|                    AWS Cloud                       |
|                                                    |
|  +-------------------+    +--------------------+  |
|  |  EC2 p4d.24xlarge |    |    S3 Bucket       |  |
|  |  (8x A100, 80GB)  |    |                    |  |
|  |                    |    |  /datasets/        |  |
|  |  - PyTorch FSDP    |<-->|  /checkpoints/     |  |
|  |  - Training script |    |  /logs/            |  |
|  |  - DeepSpeed       |    |  /configs/         |  |
|  +-------------------+    +--------------------+  |
|           |                        ^               |
|           v                        |               |
|  +-------------------+    +--------------------+  |
|  |  CloudWatch       |    |  ECR               |  |
|  |  - GPU utilization |    |  - Training image  |  |
|  |  - Cost alerts     |    |  - Inference image |  |
|  +-------------------+    +--------------------+  |
|                                                    |
+--------------------------------------------------+
```

### Instance Strategy

| Purpose | Instance | GPU | When to Use | Auto-Shutdown |
|---------|----------|-----|-------------|---------------|
| **Dev / Debug** | g5.xlarge | 1x A10G (24GB) | Daily coding, small tests | After 2hr idle |
| **Medium Training** | g5.48xlarge | 8x A10G (24GB ea) | Ablations, hyperparameter search | After job completes |
| **Full Training** | p4d.24xlarge | 8x A100 (80GB ea) | Final training runs | After job completes |
| **Inference API** | g5.xlarge | 1x A10G (24GB) | Serving model for demo | Manual |

### Cost Protection

Critical — a single forgotten p4d instance costs $768/day.

1. **Billing alerts:** Set at $500, $1000, $2500, $5000, $10000
2. **Auto-shutdown scripts:** CloudWatch alarm → Lambda → stop instance when GPU utilization < 5% for 30 min
3. **Spot instances:** Use for training where possible (60-70% cheaper, but can be interrupted)
4. **Instance scheduler:** Tag-based scheduling — dev instances auto-stop at midnight

### S3 Bucket Structure

```
s3://vla-project/
  datasets/
    bridge_v2/           # BridgeData V2
    open_x_embodiment/   # Selected subsets
    custom/              # Our own collected data
  checkpoints/
    openvla-base/        # Base pretrained model
    finetune-v1/         # Fine-tuning checkpoints
    finetune-v2/
  logs/
    wandb/               # W&B artifacts (if using S3 backend)
    tensorboard/
  configs/
    training/            # Training config YAMLs
    eval/                # Evaluation configs
```

### Docker Setup

Single Docker image for reproducibility:

```
Base: nvidia/cuda:12.1-devel-ubuntu22.04
  + Python 3.10
  + PyTorch 2.2+
  + transformers, accelerate, deepspeed
  + OpenVLA / LeRobot dependencies
  + Weights & Biases
  + Custom training scripts
```

Push to ECR, pull on any instance — identical environment every time.

---

## Local Setup (Robot Deployment)

```
Local Machine (with GPU, or CPU for demo)
  +------------------+
  |  Inference Server |  (FastAPI / gRPC)
  |  - Load model     |
  |  - Process camera |
  |  - Return actions |
  +--------+---------+
           |
  +--------v---------+     +------------------+
  |  Robot Controller |<--->|  USB Cameras (2x)|
  |  - Serial comms   |     +------------------+
  |  - Safety limits   |
  |  - Control loop    |
  +--------+---------+
           |
  +--------v---------+
  |  Robot Arm (USB)  |
  +------------------+
```

If no local GPU: run inference on AWS g5.xlarge via API, accept ~100-200ms network latency.

---

## CI/CD & Automation

### Training Job Launcher
```
Local: python launch_training.py --config configs/finetune_v2.yaml
  → Spins up EC2 instance (or SageMaker job)
  → Pulls Docker image from ECR
  → Downloads data from S3
  → Runs training
  → Uploads checkpoints to S3
  → Shuts down instance
  → Sends Slack/Discord notification on completion
```

### Experiment Tracking
- **Weights & Biases** for loss curves, hyperparams, model comparison
- All configs version-controlled in this repo
- Checkpoints saved to S3 with config snapshot

---

## Network & Security

- All EC2 instances in a VPC with private subnets
- SSH access via Session Manager (no open ports)
- S3 bucket: private, IAM-only access
- No secrets in code — use AWS Secrets Manager or environment variables
- Training instances: no internet access except S3, ECR, CloudWatch, W&B
