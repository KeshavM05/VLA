# Architecture

## System Overview

### Sim Pipeline (Primary — Phase 0-2)

```
                         +------------------+
                         | Language Command  |
                         | (text instruction)|
                         +--------+---------+
                                  |
                    +-------------v--------------+
                    |        VLA Model            |
                    |  (Vision-Language-Action)    |
                    |                             |
                    |  Inputs:                    |
                    |   - Language instruction     |
                    |   - Camera image(s) from sim |
                    |                             |
                    |  Output:                    |
                    |   - Action (joint deltas     |
                    |     or end-effector pose)    |
                    +-------------+--------------+
                                  |
                    +-------------v--------------+
                    |      Isaac Sim              |
                    |  - Franka Panda arm          |
                    |  - Tabletop environment      |
                    |  - Simulated cameras         |
                    |  - Physics + rendering       |
                    +-----------------------------+
```

### Real Hardware Pipeline (Phase 3 — optional, after sim works)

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
                    +-------------+--------------+
                                  |
                         +--------v---------+
                         |  Action Executor  |
                         |  (Safety + IK)    |
                         +--------+---------+
                                  |
                         +--------v---------+
                         |   Robot Arm       |
                         |  (SO-100/Koch)    |
                         +------------------+
```

## Component Breakdown

### 1. Input Pipeline
**In Sim (Primary):**
- **Language** → text instruction (typed or from dataset)
- **Cameras** → Isaac Sim virtual cameras (wrist + overhead), configurable resolution
- Images preprocessed: resize, normalize, crop to model input size
- Domain randomization: textures, lighting, object color/position, camera jitter

**On Real Hardware (Future):**
- **Microphone** → Whisper (local, runs on CPU) → text instruction
- **Cameras** → 2x USB cameras (wrist + overhead), 640x480 @ 10-30 Hz

### 2. VLA Model (Core)
- See [DESIGN.md](DESIGN.md) for full architecture details
- **VLA-Mini (custom, ~2-3B):** Primary model. Vision encoder + language model + diffusion action head
- **OpenVLA (7B):** Baseline for comparison only
- Inference: VLA-Mini runs on local RTX 2060 (<100ms/step). OpenVLA needs A100.
- Input: language + camera images → fused representation → action prediction
- Output: action chunk (4-8 steps of 7D end-effector deltas)

### 3. Action Executor
- Translates model output → robot command
- Handles safety: joint limits, velocity limits, collision avoidance (basic)
- Control loop: 10-50 Hz depending on model inference speed
- Communication: USB serial to robot arm controller

### 4. Robot (Sim)
- **Isaac Sim:** Franka Emika Panda (7-DOF + gripper) — industry standard sim robot
- Pre-built URDF/USD models available in Isaac Sim asset library
- Workspace: configurable tabletop scene with randomized objects
- Isaac Lab provides pre-built manipulation task environments

### 5. Robot (Real — Future)
- Consumer arm: SO-100 (6-DOF + gripper) or Koch v1.1
- Workspace: 30cm x 30cm tabletop
- Payload: ~200-500g (sufficient for blocks, cups, small objects)

---

## Isaac Sim Setup

### Local Development (RTX 2060, 16GB RAM)
- Isaac Sim 4.x via NVIDIA Omniverse Launcher
- Isaac Lab for RL environments and task definitions
- Use **RTX Real-Time** renderer (not path tracing) — faster on 2060
- Develop scenes, write task scripts, test control loops
- Acceptable for iteration; not for final renders

### AWS Rendering (g5.xlarge, A10G)
- Same Isaac Sim setup but with ray tracing enabled
- Generate photorealistic training data with domain randomization
- Render final demo videos with path tracing for maximum visual quality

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

## Local Setup (Development)

```
Local Machine (RTX 2060, 16GB RAM, Windows 11)
  +------------------+
  |  Isaac Sim        |  (Omniverse)
  |  - Scene editing  |
  |  - Task scripting |
  |  - Quick tests    |
  +--------+---------+
           |
  +--------v---------+
  |  VLA Inference    |  (small model or quantized)
  |  - Test control   |
  |  - Debug actions  |
  +------------------+
```

For training and heavy rendering: use AWS instances.
For real hardware (future): add inference server + robot controller + cameras.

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
