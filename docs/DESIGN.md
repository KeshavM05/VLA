# Design

## Model Architecture Decision

### Option A: Fine-tune OpenVLA (Recommended Starting Point)

**OpenVLA** is a 7B parameter Vision-Language-Action model built on:
- **Prismatic VLM** (vision-language backbone): SigLIP + DinoV2 vision encoders + Llama 2 7B language model
- **Action head**: Predicts discretized (tokenized) robot actions via next-token prediction

Why start here:
- Pretrained on Open X-Embodiment (970K+ robot episodes)
- Already understands language-conditioned manipulation
- Fine-tuning on custom tasks is well-documented
- 7B params fits on a single A100 (80GB) for inference, 8x A100s for training

### Option B: Octo

**Octo** is a smaller (93M param) generalist robot policy:
- Transformer-based, diffusion action head
- Faster inference, easier to fine-tune
- Less language understanding than OpenVLA
- Good fallback if OpenVLA is too expensive to fine-tune

### Option C: Custom (Stretch Goal)

Build a lighter VLA using:
- Smaller VLM backbone (Qwen2-VL 2B or PaliGemma)
- Diffusion policy or flow matching action head
- Potentially faster inference, more deployable

**Decision: Start with OpenVLA (Option A). Fall back to Octo (B) if compute is insufficient. Explore custom (C) in Phase 3 if time allows.**

---

## Action Representation

How robot actions are encoded is a critical design choice.

### Option 1: Tokenized Actions (OpenVLA default)
- Discretize each action dimension into 256 bins
- Actions become tokens, predicted autoregressively like language
- Pros: Leverages language model's token prediction capability
- Cons: Discretization error, sequential decoding is slower

### Option 2: Continuous Actions via Diffusion
- Diffusion policy: predict continuous action trajectory
- Pros: Smooth, multi-modal action distributions
- Cons: More complex, slower inference, harder to integrate with VLM

### Option 3: End-Effector Delta
- Predict (dx, dy, dz, droll, dpitch, dyaw, gripper)
- 7-dimensional action space
- Pros: Robot-agnostic, intuitive
- Cons: Requires inverse kinematics on the robot side

**Decision: Use tokenized actions (Option 1) for OpenVLA compatibility. Action space = 7D end-effector delta (6-DOF + gripper), discretized to 256 bins per dimension.**

---

## Training Pipeline

### Data Preparation

```
Raw Dataset (RLDS/HDF5 format)
  |
  v
Preprocessing:
  - Filter for relevant embodiments (single-arm, tabletop)
  - Normalize actions to [-1, 1] per dimension
  - Resize images to 224x224
  - Tokenize language instructions
  - Convert to training format (PyTorch Dataset)
  |
  v
S3: s3://vla-project/datasets/processed/
```

### Data Mix Strategy

| Dataset | Episodes | Purpose | Weight |
|---------|----------|---------|--------|
| Isaac Sim synthetic (domain randomized) | 10K-50K | Target robot + tasks, photorealistic | 40% |
| BridgeData V2 | ~60K | Diverse real-world tabletop manipulation | 30% |
| Open X-Embodiment (filtered) | ~100K | Multi-task generalization | 20% |
| Real demonstrations (Phase 3, if applicable) | 50-200 | Sim-to-real fine-tuning | 10% |

Rationale: Heavy weight on Isaac Sim synthetic data ensures model works in our target environment. Domain randomization bridges the visual gap. Open-source real data provides grounding. Real demos added later only if doing sim-to-real transfer.

### Synthetic Data Generation (Isaac Sim)

```
Isaac Sim Scene
  - Franka Panda arm
  - Randomized tabletop (textures, colors)
  - Randomized objects (position, scale, color)
  - Randomized lighting (direction, intensity, color temp)
  - Randomized camera pose (small jitter)
  |
  v
Scripted Policy or RL Policy
  - Executes task (pick, place, stack, etc.)
  - Records: images, joint states, end-effector poses, gripper state
  |
  v
Dataset (LeRobot-compatible format)
  - Paired with language annotations
  - Uploaded to S3
```

Target: 1K-5K episodes per task, 5-10 tasks = 5K-50K total episodes.

### Training Configuration

```yaml
# Fine-tuning OpenVLA
model:
  base: openvla-7b
  freeze_vision_encoder: true  # Save compute, vision features are good
  freeze_llm_layers: 0-20     # Freeze early LLM layers
  trainable: llm_layers_21-31, action_head, projectors

training:
  optimizer: AdamW
  learning_rate: 2e-5
  lr_schedule: cosine with warmup (5% steps)
  batch_size: 32 (per GPU) x 8 GPUs = 256 effective
  gradient_accumulation: 2 (if needed for memory)
  max_steps: 50,000-100,000
  mixed_precision: bf16
  distributed: FSDP (Full Sharded Data Parallel)

data:
  image_size: 224x224
  action_dim: 7
  action_bins: 256
  chunk_size: 1  # predict 1 action at a time (can explore chunking later)

hardware:
  instance: p4d.24xlarge (8x A100 80GB)
  estimated_time: 12-36 hours
  estimated_cost: $384-1,152
```

### Training Loop

```
For each batch:
  1. Load (image, language, action) from dataloader
  2. Encode image through frozen vision encoder → image tokens
  3. Concatenate [language_tokens, image_tokens, action_tokens_so_far]
  4. Predict next action token (autoregressive)
  5. Compute cross-entropy loss on action tokens only
  6. Backward pass, gradient sync across GPUs (FSDP)
  7. Optimizer step

Every 1000 steps:
  - Save checkpoint to S3
  - Log metrics to W&B
  - Run eval on held-out episodes (optional)
```

---

## Inference Pipeline

### Real-Time Control Loop

```
while task_not_done:
  1. Capture images from cameras (wrist + overhead)
  2. Preprocess images (resize, normalize)
  3. Run VLA inference:
     Input: (instruction_text, wrist_image, overhead_image)
     Output: 7D action (dx, dy, dz, droll, dpitch, dyaw, gripper)
  4. Safety check: clip action to limits, check workspace bounds
  5. Send action to robot controller
  6. Wait for execution (control frequency dependent)
  7. Check termination: success detection or max steps
```

Target: 5-10 Hz control frequency (100-200ms per step)

### Inference Optimization

| Technique | Speedup | Effort |
|-----------|---------|--------|
| FP16/BF16 inference | ~1.5x | Trivial |
| KV-cache for language tokens | ~2x | Moderate |
| Static image encoding (reuse across steps) | ~1.5x | Moderate |
| INT8 quantization (bitsandbytes) | ~2x | Low |
| INT4 quantization (GPTQ/AWQ) | ~3x | Moderate |
| Smaller model (Octo or custom) | ~5-10x | High |

Plan: Start with BF16 + KV-cache. Add quantization if inference is too slow.

---

## Data Collection

### Primary: Isaac Sim Synthetic Data
- **Scripted policies:** Hand-coded pick-and-place, stacking, pouring policies in Isaac Lab
- **RL-trained policies:** Train task-specific policies with Isaac Lab RL, then use as "expert" demonstrators
- **Domain randomization** handles augmentation automatically (textures, lighting, positions)
- Language annotations: template-based ("pick up the {color} {object} and place it on the {target}")
- Save in LeRobot-compatible format → upload to S3

### Secondary: Real-World Data (Phase 3, optional)
- **Teleoperation:** Leader-follower arm, gamepad, or keyboard
- Record: images (both cameras), joint positions, end-effector pose, gripper state
- 20-50 demonstrations per task
- Used for sim-to-real fine-tuning only

### Data Augmentation (on top of domain randomization)
- Language paraphrasing (robustness to instruction phrasing) — can use Claude API via Bedrock
- Action noise injection (optional, for exploration)
- Image augmentation less needed since Isaac Sim domain randomization covers this

---

## Evaluation

### Metrics
| Metric | Description | Target |
|--------|-------------|--------|
| Success Rate | % of episodes where task completed | >70% |
| Partial Success | % where object grasped but not placed | Track for debugging |
| Inference Latency | Time per action prediction | <200ms |
| Control Frequency | Actions per second | >5 Hz |
| Generalization | Success on unseen object colors/positions | >40% |

### Evaluation Protocol
- 20 trials per task
- Randomize object positions within workspace
- Record video of every trial
- Compute success rate + failure mode breakdown
- Compare: base model vs fine-tuned vs fine-tuned + custom data

---

## Tech Stack Summary

| Layer | Technology |
|-------|-----------|
| VLA Model | OpenVLA (7B) → fine-tuned |
| Simulation | NVIDIA Isaac Sim + Isaac Lab |
| Sim Robot | Franka Emika Panda (7-DOF) |
| Training Framework | PyTorch + FSDP + Accelerate |
| Data Format | LeRobot / RLDS compatible |
| Synthetic Data | Isaac Sim scripted/RL policies + domain randomization |
| Experiment Tracking | Weights & Biases |
| Inference | PyTorch + BF16 (+ quantization if needed) |
| Robot Framework (real) | LeRobot or custom Python (Phase 3) |
| Speech-to-Text | Whisper (local, Phase 3) |
| Serving (web demo) | Gradio + FastAPI |
| Cloud | AWS (EC2, S3, ECR, CloudWatch) |
