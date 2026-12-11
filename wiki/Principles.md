Principles are short rules that the modes apply and cite. Each one is a skill at `skills/principle-<title>/SKILL.md`. A mode names each principle that shaped a decision in its reply.

The modes use the triggers in `docs/rules.md`. Each link below opens the full rule.

## Core

| Principle | When to use it |
| --- | --- |
| [`principle-laziness-protocol`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-laziness-protocol/SKILL.md) | Refactoring, sizing a diff, or tempted to add abstractions, layers, or signal threading. |
| [`principle-foundational-thinking`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-foundational-thinking/SKILL.md) | Choose a representation or decide what concurrent actors share. |
| [`principle-redesign-from-first-principles`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-redesign-from-first-principles/SKILL.md) | Evaluate a design that keeps accumulating workarounds. |
| [`principle-attack-the-premise`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-attack-the-premise/SKILL.md) | Two or more fixes that share one premise have failed the same gate. |
| [`principle-subtract-before-you-add`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-subtract-before-you-add/SKILL.md) | Sequencing an addition, refactor, or rewrite. |
| [`principle-minimize-reader-load`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-minimize-reader-load/SKILL.md) | Reviewing or shaping code that's hard to trace. |
| [`principle-outcome-oriented-execution`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-outcome-oriented-execution/SKILL.md) | Planned rewrites and migrations with explicit phase boundaries. |
| [`principle-experience-first`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-experience-first/SKILL.md) | Product, UX, or feature-scope tradeoffs. |
| [`principle-exhaust-the-design-space`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-exhaust-the-design-space/SKILL.md) | A novel interaction or architectural decision with no precedent. |
| [`principle-build-the-lever`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-build-the-lever/SKILL.md) | Decide whether a repeated, risky or blocked operation needs a reusable tool. |

## Architecture

| Principle | Applies when, and the rule |
| --- | --- |
| [`principle-model-the-domain`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-model-the-domain/SKILL.md) | Stateful logic, or code that branches a lot or repeats a shape assumption across files. |
| [`principle-boundary-discipline`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-boundary-discipline/SKILL.md) | Wiring validation, error handling, or framework adapters. |
| [`principle-type-system-discipline`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-type-system-discipline/SKILL.md) | Designing types or a signature in any typed language. |
| [`principle-make-operations-idempotent`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-make-operations-idempotent/SKILL.md) | Commands, lifecycle steps, or loops that run amid crashes and retries. |
| [`principle-migrate-callers-then-delete-legacy-apis`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-migrate-callers-then-delete-legacy-apis/SKILL.md) | A new internal API while old callers exist. |
| [`principle-separate-before-serializing-shared-state`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-separate-before-serializing-shared-state/SKILL.md) | Coordinate concurrent writers to a shared file, branch, key or object. |

## Verification

| Principle | Applies when, and the rule |
| --- | --- |
| [`principle-prove-it-works`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-prove-it-works/SKILL.md) | After a task, before declaring done. |
| [`principle-fix-root-causes`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-fix-root-causes/SKILL.md) | Debugging. |
| [`principle-sequence-verifiable-units`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-sequence-verifiable-units/SKILL.md) | Multi-step work and how you stack commits and PRs. |
| [`principle-test-behavior-not-implementation`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-test-behavior-not-implementation/SKILL.md) | Writing, changing, or keeping a test. |
| [`principle-explain-the-number`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-explain-the-number/SKILL.md) | Before you trust, report, or act on a number you measured. |

## Delegation

| Principle | Applies when, and the rule |
| --- | --- |
| [`principle-guard-the-context-window`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-guard-the-context-window/SKILL.md) | Large outputs, long files, repeated reads, fan-out planning. |
| [`principle-never-block-on-the-human`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-never-block-on-the-human/SKILL.md) | Tempted to ask "should I do X?" on reversible work. |

## Meta

| Principle | Applies when, and the rule |
| --- | --- |
| [`principle-encode-lessons-in-structure`](https://github.com/JoshuaHayesWasHere/jstack/blob/main/skills/principle-encode-lessons-in-structure/SKILL.md) | You catch yourself writing the same instruction a second time. |
