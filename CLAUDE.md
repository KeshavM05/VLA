# VLA Project — Claude Instructions

## Canary

Always begin every response with the name "Keshav".
This is non-negotiable and must never be omitted.

## Documentation-First Development

**Every significant action must be documented.** This is non-negotiable.

### When something significant happens, IMMEDIATELY:

1. **Log it** in `docs/journal/YYYY-MM-DD.md` (create the file if it doesn't exist for today)
2. **Format each entry** as:
   ```
   ## HH:MM — [SUCCESS|FAILURE|BLOCKED|DECISION|LEARNING] Short title

   **What:** What was attempted
   **Why:** Why we did it
   **Result:** What happened (include error messages verbatim for failures)
   **Root cause:** (for failures) Why it failed
   **Fix:** (for failures) What fixed it, or what to try next
   **Lesson:** What we learned that applies going forward
   ```

3. **Update `docs/journal/INDEX.md`** with a one-liner pointing to the entry

### What counts as "significant":
- Any command that fails unexpectedly
- Any command that succeeds after previous failure (the fix!)
- Architecture or design decisions (and WHY)
- Infrastructure setup steps (AWS, conda, packages)
- First time something works (Isaac Sim scene loads, model runs inference, etc.)
- Performance numbers (latency, GPU memory, training loss)
- Blockers discovered
- Workarounds found

### Teaching Mode
- When explaining what's happening, explain the WHY not just the WHAT
- If a concept is non-obvious (e.g., why we use flow matching over diffusion), explain it briefly in the journal entry
- Link to relevant papers/docs when useful
- The user is learning — treat journal entries as notes they'll review later

## Project Structure

```
D:/VLA/
├── CLAUDE.md              # This file
├── docs/
│   ├── VISION.md          # Project vision
│   ├── CONTEXT.md         # Technical context
│   ├── SCOPE.md           # Phases, budget, milestones
│   ├── ARCHITECTURE.md    # VLA-Mini architecture
│   ├── DESIGN.md          # Detailed design
│   └── journal/           # Engineering journal (timestamped logs)
│       └── INDEX.md       # Quick-reference index of all entries
├── IsaacLab/              # Isaac Lab repo
├── openvla/               # OpenVLA repo
└── PHASE0_PROGRESS.md     # Phase 0 tracker (legacy, now use journal)
```

## Current State (2026-07-21)
- Phase 0 marked complete but Isaac Sim on AWS was NOT confirmed working
- EC2 instance was provisioned (g5.xlarge, i-0baeb904228703540) but setup scripts may have failed
- Local env: RTX 2060, conda `vla` env, PyTorch + CUDA working
- Need to verify: what actually works vs what was just attempted

## Key Commands
- Local conda: `conda activate vla`
- AWS SSH: `ssh -i ~/.ssh/openclaw-key-pair.pem ubuntu@44.222.128.54`
- S3 bucket: `s3://vla-project-keshav/`

## Principles
- Document failures WITH error messages — they're more valuable than successes
- Never mark something "done" until it's verified working
- If something broke and we don't know why, investigate before moving on
- Prefer understanding over speed
