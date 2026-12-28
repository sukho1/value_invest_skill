Goal: start the pre-written batch analysis and leave it running; report evidence it started.

Worktree already contains:
- knowledge/valuesider_holdings_gt3_2026-12-28.csv: 197 US stocks held by more than 3 superinvestors (valuesider.com snapshot 2026-12-28).
- tools/valuesider_analyze/run.sh: resume-safe batch runner. For each stock it calls claude -p with the value-investing skill parts 1-2 (monopoly analysis + long-term analysis, each with a self-challenge subagent), 8 concurrent, validates every output, then merges summary.md and report.md.
- tools/valuesider_analyze/prompt.md.tmpl.

P0: from the worktree root run exactly:
mkdir -p knowledge/valuesider-2026-12-28
setsid nohup bash tools/valuesider_analyze/run.sh > knowledge/valuesider-2026-12-28/run.log 2>&1 &
Then in ONE shell call wait 90 seconds and print: pgrep -af valuesider_analyze ; tail -n 30 knowledge/valuesider-2026-12-28/run.log

P1: Confirm the log contains queue=197 and record the PID.

Guardrails:
- Do NOT edit the CSV, run.sh or prompt.md.tmpl.
- Do NOT run the per-stock analysis yourself and do NOT wait for completion; it takes 1-3 hours and the coordinator monitors it.
- Do NOT change magpie/provider/model config and do NOT pass --model.
- Do NOT git commit, rebase or push.
- If claude -p is unavailable, report the exact error and stop; do not install anything.

Validation: log line queue=197 conc=8 and a live process.
Deliverable: report PID and log tail. Do not stop after a plan; end the turn only after the process is confirmed running.
