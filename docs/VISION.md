# Vision

## One-Liner

An open-source Vision-Language-Action model that takes natural language commands and controls a real robot arm — trained on AWS, deployed on a $250 consumer arm, and documented publicly for maximum impact.

## Why This Project

The robotics + AI intersection is the hottest space in tech right now:
- Physical Intelligence raised $400M (2024)
- Figure AI raised $675M (2024)
- Tesla Bot, Google DeepMind RT-2, OpenVLA — all racing to solve the same problem

Yet almost nobody is publishing real, reproducible results with consumer-grade hardware. The gap between "research lab with $10M in robots" and "what a single engineer can do" is massive — and that's exactly where we sit.

## The Thesis

**AI people can't do hardware. Hardware people can't do AI. We do both.**

A mechatronics engineer who can train a VLA model AND make a physical robot execute those actions is genuinely rare. This project proves that capability publicly.

## Goals

### Primary Goals
1. **Train a VLA model** that translates natural language instructions into robot actions (joint positions / end-effector trajectories)
2. **Demonstrate on real hardware** — a consumer robot arm (SO-100 or Koch v1.1) performing manipulation tasks from voice/text commands
3. **Open-source everything** — model weights, training code, dataset, deployment scripts

### Strategic Goals
4. **Build public credibility** — document the journey, post demos, write technical blog posts
5. **Create a portfolio piece** that is impossible to fake and immediately impressive
6. **Attract opportunities** — recruiting interest from top robotics companies, consulting offers, speaking invitations

## What "Done" Looks Like

A 30-second video where:
1. A person says "pick up the red block and place it on the blue plate"
2. A robot arm on a desk executes the task in real-time
3. The model runs inference on a single GPU (or even CPU for the brave)
4. A link to the GitHub repo with full reproduction instructions

That single video is worth more than 100 blog posts.

## Success Metrics

| Metric | Target |
|--------|--------|
| Tasks the model can handle | 5-10 distinct manipulation tasks |
| Success rate on trained tasks | >70% |
| Inference latency | <500ms per action step |
| GitHub stars (6 months post-launch) | 500+ |
| Twitter/LinkedIn demo video views | 50K+ |
| AWS credits consumed | $10-15K (leave buffer for iteration) |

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
| Model doesn't transfer to real hardware (sim-to-real gap) | Start with real-world data collection early, don't over-invest in sim |
| $25K isn't enough for good results | Focus on fine-tuning existing VLA models, not training from scratch |
| Hardware arrives late or breaks | Order early, have backup plan with sim-only demos |
| Nobody cares about the demo | Make the video undeniably impressive — real robot, real task, no cuts |
