# Vision

## One-Liner

A custom-built Vision-Language-Action model that takes natural language commands and controls a robot arm — designed from scratch, trained on AWS, validated in NVIDIA Isaac Sim. Smaller, faster, and more deployable than existing VLAs. Documented publicly for maximum impact.

## Why This Project

The robotics + AI intersection is the hottest space in tech right now:
- Physical Intelligence raised $400M (2024)
- Figure AI raised $675M (2024)
- Tesla Bot, Google DeepMind RT-2, OpenVLA — all racing to solve the same problem

Yet almost nobody is publishing real, reproducible results with consumer-grade hardware. The gap between "research lab with $10M in robots" and "what a single engineer can do" is massive — and that's exactly where we sit.

## The Thesis

**AI people can't do hardware. Hardware people can't do AI. We do both.**

A mechatronics engineer who can design a VLA architecture from scratch, train it on cloud GPUs, validate it in photorealistic simulation, AND deploy it on a physical robot is genuinely rare. This isn't a fine-tune — it's a ground-up build that proves deep understanding of both the ML and the robotics.

## Goals

### Primary Goals
1. **Design and build a custom VLA model** (~2-3B params) that translates natural language instructions into robot actions
2. **Beat OpenVLA on efficiency** — 3x smaller, real-time inference on consumer GPU, same or better task performance
3. **Validate in simulation** — demonstrate manipulation tasks in NVIDIA Isaac Sim with photorealistic rendering
4. **Path to real hardware** — sim-to-real transfer to a consumer arm (SO-100 or Koch v1.1) once model is proven
5. **Open-source everything** — architecture, model weights, training code, sim environments, deployment scripts

### Strategic Goals
6. **Build public credibility** — document the journey, post demos, write technical blog posts
7. **Create a portfolio piece** that is impossible to fake and immediately impressive — "I built this from scratch"
8. **Attract opportunities** — recruiting interest from top robotics companies, consulting offers, speaking invitations
9. **Publishable work** — a custom architecture with benchmark results is conference-worthy (CoRL, ICRA, RSS)

## What "Done" Looks Like

### Phase A — Sim Demo (MVP)
A 30-second video where:
1. A text instruction says "pick up the red block and place it on the blue plate"
2. A robot arm in Isaac Sim executes the task with photorealistic rendering
3. Clean camera angles, real-time inference
4. A link to the GitHub repo with full reproduction instructions

This alone is a strong portfolio piece. Sim demos from Isaac Sim look professional and credible.

### Phase B — Real Hardware (Stretch)
Same as above but on a physical robot arm at your desk. The sim-to-real transfer video is the ultimate flex — "I trained this in simulation, and it works on a real robot with zero additional training."

Either phase produces a video worth more than 100 blog posts.

## Success Metrics

| Metric | Target |
|--------|--------|
| Tasks the model can handle | 5-10 distinct manipulation tasks |
| Success rate on trained tasks | >70% (match or exceed OpenVLA on target tasks) |
| Model size | ~2-3B params (vs OpenVLA's 7B) |
| Inference latency | <100ms per action step (real-time capable on RTX 2060) |
| GitHub stars (6 months post-launch) | 500+ |
| Twitter/LinkedIn demo video views | 50K+ |
| AWS credits consumed | $15-20K (more room for architecture experiments) |

## Content & Clout Strategy

### Phase 1: Building in Public
- Tweet progress updates with short video clips
- "Week N of training a robot brain" format
- Share failures too — authenticity builds following

### Phase 2: The Demo Drop
- Polished 60-second demo video
- Accompanying blog post with technical deep-dive
- Reddit posts: r/MachineLearning, r/robotics, r/LocalLLaMA
- Hacker News submission

### Phase 3: Open-Source Release
- Full GitHub release with weights, code, docs
- Hugging Face model card
- Reproducibility guide so others can train their own

### Phase 4: Leverage
- Conference talks / workshop submissions (CoRL, RSS, ICRA)
- Consulting for robotics startups who need VLA expertise
- Potential SaaS: "robot brain as a service" for consumer arm manufacturers

## Non-Goals

- We are NOT trying to beat state-of-the-art on academic benchmarks
- We are NOT building a general-purpose humanoid robot
- We are NOT creating a product for end-users (yet)
- We are NOT spending all $25K — leave room for experimentation and pivots

## Risk Acknowledgment

| Risk | Mitigation |
|------|------------|
| Sim-to-real gap when transferring to physical robot | Isaac Sim domain randomization (textures, lighting, physics) + fine-tune on small real dataset later |
| $25K isn't enough for good results | Focus on fine-tuning existing VLA models, not training from scratch |
| Isaac Sim learning curve slows progress | Start with pre-built environments (Isaac Lab manipulation tasks), customize later |
| Nobody cares about a sim demo | Isaac Sim renders are photorealistic — indistinguishable from real footage at first glance. Add real hardware later for the knockout punch |
