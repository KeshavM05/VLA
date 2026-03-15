# VLA: Vision-Language-Action Model for Robot Manipulation

An open-source VLA model that takes natural language commands and controls a robot arm. Trained on AWS with $25K in credits, validated in NVIDIA Isaac Sim, with a path to real hardware.

**Say "pick up the red block" → robot does it.**

## Status: Phase 0 - Foundation

## What Is This?

A fine-tuned Vision-Language-Action model (based on OpenVLA) that:
- Takes a **text instruction** ("stack the blocks") + **camera images** as input
- Outputs **robot actions** (joint movements) in real-time
- Validated in **NVIDIA Isaac Sim** with photorealistic rendering
- Path to **real hardware** deployment (SO-100 or Koch v1.1) via sim-to-real transfer
- Fully open-source: weights, training code, sim environments, deployment scripts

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

- **Model:** OpenVLA (7B) — fine-tuned
- **Simulation:** NVIDIA Isaac Sim + Isaac Lab (Franka Panda)
- **Training:** PyTorch + FSDP on AWS p4d.24xlarge (8x A100)
- **Data:** Isaac Sim synthetic + BridgeData V2 + Open X-Embodiment
- **Robot (future):** SO-100 or Koch v1.1 (~$250 consumer arm)
- **Inference:** PyTorch + quantization, targeting >5 Hz control
- **Tracking:** Weights & Biases

## License

TBD — likely MIT or Apache 2.0 for maximum adoption.
