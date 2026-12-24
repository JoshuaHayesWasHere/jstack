---
name: swarm
description: "Fan out N parallel workers, drain them, and return one report. Use for /swarm, 'swarm this', or parallel coverage, races, gauntlets, and exploration."
disable-model-invocation: true
metadata:
  group: Hypothesize
  group-order: "5"
---

For Cursor tools or paths, read the `~/repos/jstack/docs/harness/README.md` once per session.

# Swarm

## Phase A: Frame

1. State the done predicate and the artifact or report the swarm must return.
2. Choose the shape. Partition into slices, race N workers on identical briefs, or mix both. For a race or mixed shape, declare `first pass`, `rank all`, or `best-of` before spawning.
3. Pick the worker model from the `swarm workers` line in `~/repos/jstack/docs/models.md`. If the line is missing, use `antigravity/gemini-4-neon xhigh`. Run each seat as "Running a seat" in that file says. For a model race, name each arm's model up front. Pick each subagent's reasoning level for the job, per `~/repos/jstack/docs/subagents.md`.
4. Give each worker its own writable output when it writes. When workers verify or measure commits, each brief names the exact SHAs. A measurement brief also names the method (sample count, what one sample is, order). The worker records both in its result. Workers may read code and look for performance wins in parallel, but only one measures at a time on a machine, and the machine must be quiet. Assign who measures.

## Phase B: Fan out

Use the active harness adapter for concurrency, isolation and the requested base. Keep writable outputs separate.

Every brief stands alone. Include the goal, scope, exact slice or race arm, how to verify, and what to report. Reports use `PASS`, `ISSUES`, or `BLOCKED` with evidence. A worker that can prove a defect reports `ISSUES` and lists every issue it can prove, not only the first.

If a worker drops out, continue independent slices. Confirm it stopped and reconcile partial writes before reassigning its scope.

## Phase C: Aggregate

Read the terminal results. Drop a result that does not record the SHAs and method its brief names, and respawn that worker once. After a second miss, record a gap. A gap does not count as a pass. For coverage, every required slice needs a result. For a race, verify the winning artifact against the agreed check before accepting it. Account for outstanding workers and their writes before handoff. Use first pass, rank all, or best-of. Do not paste raw worker dumps.

## Phase D: Report

Return one consolidated in-chat report with a result table, issue one-liners, gaps or dropouts, and the race rule when used.
