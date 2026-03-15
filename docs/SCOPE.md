# Scope

## Project Phases & Milestones

### Phase 0: Foundation (Week 1-2)
**Goal:** Set up infrastructure, get Isaac Sim running, understand OpenVLA as baseline.

- [ ] Set up AWS account, verify credits, configure billing alerts ($500, $1K, $2.5K, $5K, $10K)
- [ ] Install Isaac Sim + Isaac Lab locally (RTX 2060)
- [ ] Get a basic manipulation scene running in Isaac Sim (Franka Panda + tabletop + objects)
- [ ] Provision a g5.xlarge dev instance with PyTorch, CUDA, and dependencies
- [ ] Clone and run OpenVLA in inference mode with pretrained weights — understand the architecture
- [ ] Read key papers: OpenVLA, RT-2, Octo, Diffusion Policy, pi0 (flow matching)
- [ ] Run a minimal OpenVLA fine-tuning experiment on a small dataset
- [ ] Set up S3 bucket structure for datasets and checkpoints
- [ ] Create Docker image for reproducible training environment

**Exit Criteria:** Isaac Sim running locally with a manipulation scene. OpenVLA inference working. Understand VLA landscape deeply enough to make architecture decisions for custom model.

**Estimated AWS Spend:** ~$200-500

---

### Phase 1: Baseline + Data Pipeline (Week 3-5)
**Goal:** Establish OpenVLA baseline in sim, build data generation pipeline, begin custom model design.

- [ ] Design 5-10 tabletop manipulation tasks in Isaac Sim (pick, place, stack, push, pour)
- [ ] Set up domain randomization (textures, lighting, object positions, camera angles)
- [ ] Generate synthetic demonstrations via scripted policies or Isaac Lab RL
- [ ] Download and preprocess open-source datasets (BridgeData V2, Open X-Embodiment subset)
- [ ] Fine-tune OpenVLA on sim data + open-source data → establish baseline performance numbers
- [ ] Evaluate OpenVLA in Isaac Sim closed-loop (model controls sim robot)
- [ ] Set up experiment tracking (Weights & Biases)
- [ ] **Begin custom model design:** finalize architecture decisions (vision encoder, LM backbone, action head)
- [ ] **Prototype action head:** implement and test diffusion policy / flow matching on toy data

**Exit Criteria:** OpenVLA baseline working in sim with performance numbers. Data pipeline proven. Custom model architecture finalized on paper. Action head prototype working.

**Estimated AWS Spend:** ~$2,000-4,000

---

### Phase 2: Custom Model Training (Week 6-9)
**Goal:** Build, train, and iterate on VLA-Mini. This is the core of the project.

- [ ] Implement full VLA-Mini architecture (vision encoder + LM + fusion + action head)
- [ ] Train VLA-Mini on sim data + open-source data (multiple runs, ablations)
- [ ] Ablation experiments: vision encoder choice, LM size, action head type, chunk size
- [ ] Compare VLA-Mini vs OpenVLA baseline on same tasks (the money chart)
- [ ] Optimize inference for RTX 2060: quantization (INT8/INT4), action chunking
- [ ] Target: <100ms inference, runs on consumer GPU
- [ ] Record first demo videos from Isaac Sim — VLA-Mini controlling Franka arm
- [ ] Start posting "building in public" content with sim clips

**Exit Criteria:** VLA-Mini matches or exceeds OpenVLA on target tasks while being 3x smaller. Real-time inference on RTX 2060. Demo videos recorded.

**Estimated AWS Spend:** ~$5,000-10,000 (most expensive phase — many training runs)

---

### Phase 3: Sim-to-Real Transfer (Week 10-12) [OPTIONAL — requires hardware purchase]
**Goal:** Buy a real robot arm, transfer VLA-Mini to physical hardware. The victory lap.

- [ ] Purchase SO-100 or Koch v1.1 arm (~$250-400) + cameras (~$50-100)
- [ ] Assemble and calibrate robot arm
- [ ] Deploy VLA-Mini on real robot — measure zero-shot sim-to-real transfer
- [ ] Collect 50-200 real demonstrations for fine-tuning (teleoperation)
- [ ] Fine-tune on mix of sim + real data (bridge the sim-to-real gap)
- [ ] Build full pipeline: microphone → Whisper → VLA-Mini → robot
- [ ] Record real-hardware demo videos

**Exit Criteria:** Real robot executes at least 3 tasks from language commands with >50% success rate.

**Estimated AWS Spend:** ~$2,000-4,000
**Hardware Spend:** ~$350-600

---

### Phase 4: Release & Content (Week 13-15)
**Goal:** Open-source release, content creation, maximum visibility.

- [ ] Clean up codebase, write documentation
- [ ] Upload VLA-Mini weights to Hugging Face
- [ ] Write technical blog post: "I built a VLA model 3x smaller than OpenVLA that runs in real-time"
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
| Phase 1: Baseline + Data Pipeline | $2,000-4,000 | $2,200-4,500 |
| Phase 2: Custom Model Training | $5,000-10,000 | $7,200-14,500 |
| Phase 3: Sim-to-Real (optional) | $2,000-4,000 | $9,200-18,500 |
| Phase 4: Release & Content | $500-1,000 | $9,700-19,500 |
| **Buffer for iteration** | **$5,000-15,000** | **$14,700-25,000** |

## What's In Scope

- Building a custom VLA architecture (VLA-Mini, ~2-3B params)
- Using OpenVLA as a baseline for comparison
- Single robot arm, tabletop manipulation tasks
- Natural language → action (text and/or voice input)
- RGB camera input (wrist + third-person)
- Open-source release of code, weights, and data
- Content creation (blog, video, social media)

## What's Out of Scope

- Training a VLA foundation model from scratch (we assemble pretrained components + train the glue)
- Multi-robot or humanoid systems
- Mobile manipulation (navigation + manipulation)
- Production-grade deployment or SaaS product
- Academic paper writing (nice-to-have, not required)
- Building custom robot hardware (use off-the-shelf when ready)
- Requiring physical hardware to show results (sim-first approach)

## Key Decision Points

| Decision | When | Options |
|----------|------|---------|
| Vision encoder for VLA-Mini | Phase 1 | SigLIP-SO400M vs DINOv2-Small |
| Language backbone for VLA-Mini | Phase 1 | Phi-3 Mini (3.8B) vs Qwen2 (1.5B) |
| Action head type | Phase 1 | Diffusion policy vs flow matching vs tokenized |
| Action chunk size | Phase 1 | 1 vs 4 vs 8 steps |
| Which robot arm to buy (if Phase 3) | Phase 2 | SO-100 vs Koch v1.1 vs other |
| Scaling strategy | Phase 2 | More data vs longer training vs architecture tweaks |
