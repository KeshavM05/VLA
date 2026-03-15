# Context

## Who We Are

- **Background:** Mechatronics Engineering student at Queen's University
- **Experience:** Worked on autonomous delivery robots, running AI startups (Qrush AI, EasyClips.io)
- **Edge:** Rare combination of mechanical/electrical/software engineering + ML/AI — can bridge the gap between model training and physical hardware deployment

## Resources Available

### Compute (AWS)
- **$25,000 in AWS credits** — expiration date TBD (check AWS Billing Dashboard)
- Target spend: $10-15K on training, $2-3K on inference/deployment, remainder as buffer

### Relevant AWS Services
| Service | Use Case | Estimated Spend |
|---------|----------|-----------------|
| EC2 p4d.24xlarge (8x A100) | Model training | $32/hr — primary training instance |
| EC2 g5.xlarge (1x A10G) | Inference, testing, dev | $1.00/hr — daily driver |
| EC2 g5.48xlarge (8x A10G) | Data preprocessing, medium training | $16/hr |
| S3 | Dataset storage, model checkpoints | ~$100-500 total |
| ECR | Docker images for training | Minimal |
| SageMaker | Managed training jobs (optional) | Pay-per-use |
| CloudWatch | Monitoring training runs | Minimal |
| Lambda | Lightweight API endpoints | Minimal |

### Hardware (To Acquire)
| Item | Estimated Cost | Purpose |
|------|---------------|---------|
| SO-100 robot arm (or Koch v1.1) | ~$250-400 | Primary demo hardware |
| USB camera (2x) | ~$50-100 | Wrist-mount + third-person view |
| Manipulation objects | ~$30-50 | Blocks, cups, plates for tasks |
| Desk clamp / mounting | ~$20-30 | Stable arm mounting |
| **Total hardware budget** | **~$350-600** | |

### Software / Frameworks (No Cost)
- **OpenVLA** — open-source VLA model (fine-tunable, based on Prismatic VLM + diffusion policy)
- **LeRobot (Hugging Face)** — robotics ML framework with data collection, training, and eval tools
- **PyTorch + FSDP/DeepSpeed** — distributed training
- **ROS2** (optional) — robot middleware if needed
- **Isaac Sim** (optional) — NVIDIA simulation for synthetic data

### Existing Datasets (Open Source)
- **Open X-Embodiment** — Google's massive multi-robot dataset
- **DROID** — large-scale robot manipulation dataset
- **BridgeData V2** — tabletop manipulation with diverse objects
- **RH20T** — real-world human-robot handover data

## Key Constraints

1. **Time:** This is a side project alongside school — need efficient use of compute (don't leave instances running idle)
2. **Budget discipline:** Don't burn all $25K on one failed training run. Start small, validate, scale up.
3. **Hardware lead time:** Robot arms may take weeks to ship — order early, start with sim or existing datasets
4. **Single person:** No team — must automate as much as possible (CI/CD for training, auto-shutdown scripts, etc.)

## Prior Art / Inspiration

| Project | What They Did | What We Can Learn |
|---------|--------------|-------------------|
| **OpenVLA (2024)** | 7B param VLA, fine-tuned from Prismatic VLM | Architecture reference, fine-tuning approach |
| **RT-2 (Google)** | VLM → robot actions via token prediction | Token-based action representation |
| **Octo (2024)** | Generalist robot policy, transformer-based | Multi-task training, data mixing |
| **LeRobot (HuggingFace)** | End-to-end framework for robot learning | Data collection, training pipeline |
| **pi0 (Physical Intelligence)** | Flow matching for robot actions | State-of-the-art action generation |
| **ALOHA / Mobile ALOHA** | Low-cost bimanual teleoperation | Data collection methodology |
