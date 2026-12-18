### Trace forensics

**You own the diagnosis from the artifact.**

Distinct from **Runtime forensics**, which instruments the live process. Here the capture already exists. The artifact is a fixed dataset, read it, don't re-run it. Keep tooling generic: a DevTools or trace parser for cpuprofile and `.json.gz`, a text editor for a spindump, your heap tooling for a heapsnapshot.

1. Identify the format and load it with the right tool. Parse large artifacts in a subagent (the **principle-guard-the-context-window** skill) and keep the reduced finding in the main thread. Pick each subagent's reasoning level for the job, per `docs/subagents.md`.
2. Preserve the capture. Check its time units, sampling interval, build, dropped events and coverage of the symptom. Use a native viewer or query a reduced copy.
3. Narrow to the cause. Query for the frames that hold the most time and walk the call tree to the hot path. For a leak, follow the retainer chain from the leaked object to a GC root. For a spindump, find the thread stuck on-CPU or blocked and its wait reason.
4. Attribute to source. Map the hot frame to file, symbol, and line via the artifact's own symbols. A frame with no source mapping is not yet a diagnosis. Resolve the symbols, or say plainly the artifact does not carry them.
5. Compare only matching workloads and capture windows. A correlated change is a hypothesis until a distinguishing check rules out other causes.
6. Hand back a cited diagnosis, no fix unless asked. Route to Bug fix or Perf issue (**full-stop** or **full-send**) once the cause is known.

**Reply:** the artifact and format, the reduced finding, the source location, the artifact paths, and what would confirm or refute it.
