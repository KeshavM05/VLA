# VLA-Mini: A Lightweight Vision-Language-Action Model for Robot Manipulation

A custom-built VLA model (~2-3B params) that takes natural language commands and controls a robot arm in real-time. 3x smaller than OpenVLA, runs on a consumer GPU. Trained on AWS, validated in NVIDIA Isaac Sim.

**Say "pick up the red block" → robot does it. In real-time. On your GPU.**

## Status: Phase 0 - Foundation

## What Is This?

A custom Vision-Language-Action model (VLA-Mini) built from scratch:
- **Custom architecture:** SigLIP/DINOv2 vision + Phi-3 Mini/Qwen2 language + diffusion action head
- **~2-3B params** — 3x smaller than OpenVLA (7B), real-time inference on RTX 2060
- Takes a **text instruction** + **camera images** → outputs **robot actions** in <100ms
- Validated in **NVIDIA Isaac Sim** with photorealistic rendering
- Benchmarked against OpenVLA on identical tasks
- Fully open-source: architecture, weights, training code, sim environments

## Documentation

All project decisions and design live in the `docs/` folder — the single source of truth:

| Document | Description |
|----------|-------------|
| [VISION.md](docs/VISION.md) | Project vision, goals, success metrics, and content strategy |
| [CONTEXT.md](docs/CONTEXT.md) | Background, resources, hardware/software/datasets available |
| [SCOPE.md](docs/SCOPE.md) | Phases, milestones, budget breakdown, what's in/out of scope |
| [ARCHITECTURE.md](docs/ARCHITECTURE.md) | System architecture, AWS infra, Docker setup, CI/CD |
| [DESIGN.md](docs/DESIGN.md) | Model architecture, training pipeline, data strategy, evaluation |

## Quick Start

> Coming soon — Phase 0 in progress.

## Project Structure

```
VLA/
  docs/               # Source of truth — all design & planning docs
  configs/            # Training and evaluation configs (coming)
  scripts/            # Training, eval, deployment scripts (coming)
  src/                # Core source code (coming)
  data/               # Local data scripts and processing (coming)
  demos/              # Demo videos and assets (coming)
  README.md
```

## Tech Stack

- **Model:** VLA-Mini (~2-3B, custom) + OpenVLA (7B, baseline)
- **Simulation:** NVIDIA Isaac Sim + Isaac Lab (Franka Panda)
- **Training:** PyTorch + FSDP on AWS p4d.24xlarge (8x A100)
- **Data:** Isaac Sim synthetic + BridgeData V2 + Open X-Embodiment
- **Robot (future):** SO-100 or Koch v1.1 (~$250 consumer arm)
- **Inference:** PyTorch + INT8 quantization, targeting <100ms/step on RTX 2060
- **Tracking:** Weights & Biases

## License

TBD — likely MIT or Apache 2.0 for maximum adoption.
