# Scope

## Project Phases & Milestones

### Phase 0: Foundation (Week 1-2)
**Goal:** Set up infrastructure, order hardware, validate the approach works at small scale.

- [ ] Set up AWS account, verify credits, configure billing alerts
- [ ] Provision a g5.xlarge dev instance with PyTorch, CUDA, and dependencies
- [ ] Clone and run OpenVLA / LeRobot in inference mode with pretrained weights
- [ ] Order robot arm (SO-100 or Koch v1.1) and cameras
- [ ] Run a minimal fine-tuning experiment on a small subset of Open X-Embodiment data
- [ ] Set up S3 bucket structure for datasets and checkpoints
- [ ] Create Docker image for reproducible training environment

**Exit Criteria:** Can run inference with a pretrained VLA model. Fine-tuning pipeline works end-to-end on a toy dataset. Hardware ordered.

**Estimated AWS Spend:** ~$200-500

---

### Phase 1: Data & Small-Scale Training (Week 3-5)
**Goal:** Prepare dataset, run meaningful fine-tuning experiments, understand what works.

- [ ] Download and preprocess target datasets (BridgeData V2, Open X-Embodiment subset)
- [ ] Define task suite: 5-10 tabletop manipulation tasks (pick, place, stack, push, pour)
- [ ] Fine-tune OpenVLA on curated dataset using g5.48xlarge or p4d.24xlarge
- [ ] Run ablation experiments: data mix, learning rate, action representation
- [ ] Evaluate in simulation (if applicable) or on held-out data
- [ ] Set up experiment tracking (Weights & Biases or TensorBoard on S3)

**Exit Criteria:** Model shows clear learning on target tasks. Identified best hyperparameters and data mix. Have a fine-tuned checkpoint that outperforms base model on target tasks.

**Estimated AWS Spend:** ~$3,000-5,000

---

### Phase 2: Hardware Integration & Real-World Data (Week 6-8)
**Goal:** Get the model running on real hardware. Collect custom data if needed.

- [ ] Assemble and calibrate robot arm
- [ ] Set up camera pipeline (wrist cam + overhead cam)
- [ ] Build teleoperation setup for data collection (keyboard/gamepad or leader-follower)
- [ ] Collect 50-200 demonstrations of target tasks on real hardware
- [ ] Fine-tune model on mix of open-source + custom collected data
- [ ] Deploy model for real-time inference on robot
- [ ] Iterate: identify failure modes, collect more data, retrain

**Exit Criteria:** Robot successfully executes at least 3 tasks from natural language commands with >50% success rate.

**Estimated AWS Spend:** ~$3,000-5,000

---

### Phase 3: Polish & Scale (Week 9-11)
**Goal:** Improve success rate, expand task suite, optimize inference.

- [ ] Scale up training with more data and compute (p4d.24xlarge)
- [ ] Optimize model for faster inference (quantization, distillation, or smaller backbone)
- [ ] Expand to 5-10 tasks with >70% success rate
- [ ] Build clean inference pipeline: microphone → speech-to-text → VLA → robot
- [ ] Record demo videos of each task

**Exit Criteria:** Polished demo of 5+ tasks, sub-500ms inference, reliable enough to demo live.

**Estimated AWS Spend:** ~$2,000-4,000

---

### Phase 4: Release & Content (Week 12-14)
**Goal:** Open-source release, content creation, maximum visibility.

- [ ] Clean up codebase, write documentation
- [ ] Upload model weights to Hugging Face
- [ ] Write technical blog post
- [ ] Record and edit final demo video (60 seconds, polished)
- [ ] Post to Twitter, LinkedIn, Reddit (r/MachineLearning, r/robotics), Hacker News
- [ ] Deploy a Gradio/Streamlit demo on AWS (g5.xlarge) for interactive web demo
- [ ] Submit to relevant workshops/conferences if timing aligns

**Exit Criteria:** Public GitHub repo with stars. Demo video posted and getting traction. Model on Hugging Face.

**Estimated AWS Spend:** ~$500-1,000

---

## Budget Summary

| Phase | Estimated AWS Spend | Cumulative |
|-------|-------------------|------------|
| Phase 0: Foundation | $200-500 | $200-500 |
| Phase 1: Data & Training | $3,000-5,000 | $3,200-5,500 |
| Phase 2: Hardware Integration | $3,000-5,000 | $6,200-10,500 |
| Phase 3: Polish & Scale | $2,000-4,000 | $8,200-14,500 |
| Phase 4: Release & Content | $500-1,000 | $8,700-15,500 |
| **Buffer for iteration** | **$5,000-10,000** | **$13,700-25,000** |

## What's In Scope

- Fine-tuning an existing VLA architecture (OpenVLA, Octo, or similar)
- Single robot arm, tabletop manipulation tasks
- Natural language → action (text and/or voice input)
- RGB camera input (wrist + third-person)
- Open-source release of code, weights, and data
- Content creation (blog, video, social media)

## What's Out of Scope

- Training a VLA model from scratch (too expensive, not enough data)
- Multi-robot or humanoid systems
- Mobile manipulation (navigation + manipulation)
- Production-grade deployment or SaaS product
- Academic paper writing (nice-to-have, not required)
- Building custom robot hardware (use off-the-shelf)

## Key Decision Points

| Decision | When | Options |
|----------|------|---------|
| Which VLA model to fine-tune | Phase 0 | OpenVLA vs Octo vs custom |
| Which robot arm to buy | Phase 0 | SO-100 vs Koch v1.1 vs other |
| Action representation | Phase 1 | Joint positions vs end-effector delta vs tokenized |
| Data strategy | Phase 1 | Open-source only vs custom collection vs mix |
| Scaling strategy | Phase 3 | Bigger model vs more data vs better data |
