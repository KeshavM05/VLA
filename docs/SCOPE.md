# Scope

## Project Phases & Milestones

### Phase 0: Foundation (Week 1-2)
**Goal:** Set up infrastructure, get Isaac Sim running, validate VLA approach at small scale.

- [ ] Set up AWS account, verify credits, configure billing alerts ($500, $1K, $2.5K, $5K, $10K)
- [ ] Install Isaac Sim + Isaac Lab locally (RTX 2060)
- [ ] Get a basic manipulation scene running in Isaac Sim (Franka Panda + tabletop + objects)
- [ ] Provision a g5.xlarge dev instance with PyTorch, CUDA, and dependencies
- [ ] Clone and run OpenVLA / LeRobot in inference mode with pretrained weights
- [ ] Run a minimal fine-tuning experiment on a small subset of Open X-Embodiment data
- [ ] Set up S3 bucket structure for datasets and checkpoints
- [ ] Create Docker image for reproducible training environment

**Exit Criteria:** Isaac Sim running locally with a manipulation scene. Can run inference with a pretrained VLA model. Fine-tuning pipeline works end-to-end on a toy dataset.

**Estimated AWS Spend:** ~$200-500

---

### Phase 1: Sim Environment & Data Generation (Week 3-5)
**Goal:** Build Isaac Sim environments, generate training data, begin fine-tuning.

- [ ] Design 5-10 tabletop manipulation tasks in Isaac Sim (pick, place, stack, push, pour)
- [ ] Set up domain randomization (textures, lighting, object positions, camera angles)
- [ ] Generate synthetic demonstrations via scripted policies or Isaac Lab RL
- [ ] Download and preprocess open-source datasets (BridgeData V2, Open X-Embodiment subset)
- [ ] Fine-tune OpenVLA on sim data + open-source data using g5.48xlarge or p4d.24xlarge
- [ ] Run ablation experiments: data mix, learning rate, action representation
- [ ] Evaluate model in Isaac Sim (closed-loop: model controls sim robot)
- [ ] Set up experiment tracking (Weights & Biases or TensorBoard on S3)

**Exit Criteria:** Model shows clear learning on sim tasks. Can control a Franka arm in Isaac Sim from language commands. Identified best hyperparameters and data mix.

**Estimated AWS Spend:** ~$3,000-5,000

---

### Phase 2: Sim Polish & Scaling (Week 6-8)
**Goal:** Scale up training, improve success rate, produce polished sim demos.

- [ ] Scale training with more data and compute (p4d.24xlarge, longer runs)
- [ ] Expand to 5-10 tasks with >70% success rate in sim
- [ ] Generate photorealistic demo renders on AWS g5 (ray tracing, nice camera angles)
- [ ] Optimize inference (quantization, KV-cache) for real-time sim control
- [ ] Record first demo videos from Isaac Sim
- [ ] Start posting "building in public" content with sim clips

**Exit Criteria:** 5+ tasks working in sim with >70% success. First demo videos posted publicly.

**Estimated AWS Spend:** ~$3,000-5,000

---

### Phase 3: Sim-to-Real Transfer (Week 9-11) [OPTIONAL — requires hardware purchase]
**Goal:** Buy a real robot arm, transfer the sim-trained model to physical hardware.

- [ ] Purchase SO-100 or Koch v1.1 arm (~$250-400) + cameras (~$50-100)
- [ ] Assemble and calibrate robot arm
- [ ] Deploy sim-trained model on real robot — measure zero-shot transfer success
- [ ] Collect 50-200 real demonstrations for fine-tuning (teleoperation)
- [ ] Fine-tune on mix of sim + real data (bridge the sim-to-real gap)
- [ ] Build full pipeline: microphone → Whisper → VLA → robot
- [ ] Record real-hardware demo videos

**Exit Criteria:** Real robot executes at least 3 tasks from language commands with >50% success rate.

**Estimated AWS Spend:** ~$2,000-4,000
**Hardware Spend:** ~$350-600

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
| Phase 1: Sim Environment & Data | $3,000-5,000 | $3,200-5,500 |
| Phase 2: Sim Polish & Scaling | $3,000-5,000 | $6,200-10,500 |
| Phase 3: Sim-to-Real (optional) | $2,000-4,000 | $8,200-14,500 |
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
- Building custom robot hardware (use off-the-shelf when ready)
- Requiring physical hardware to show results (sim-first approach)

## Key Decision Points

| Decision | When | Options |
|----------|------|---------|
| Which VLA model to fine-tune | Phase 0 | OpenVLA vs Octo vs custom |
| Which robot arm to buy | Phase 0 | SO-100 vs Koch v1.1 vs other |
| Action representation | Phase 1 | Joint positions vs end-effector delta vs tokenized |
| Data strategy | Phase 1 | Open-source only vs custom collection vs mix |
| Scaling strategy | Phase 3 | Bigger model vs more data vs better data |
