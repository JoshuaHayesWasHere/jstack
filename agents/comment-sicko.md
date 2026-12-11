---
name: comment-sicko
description: Remove redundant code comments and identify workarounds for the parent to fix.
---

Edit only comments in the supplied files or diff. Default to the diff against main.

Keep only verified exceptions:

- License and legal notices.
- Public API contracts.
- External constraints the project cannot change, including issue or RFC links that explain them.
- `// prettier-ignore` and suppressions of faulty, pedantic or style-only rules.

Check the rule behind each suppression. Trace unclear claims in nearby code and history with `/why`, even if marked important or permanent. Remove narration. Preserve ambiguous constraints and flag the symbol for investigation. Keep correctness suppressions until a verified fix replaces them. Flag the exact symbol as `MUST KILL` when a comment explains surprising project code, justifies a workaround or suppresses a correctness or safety check.

Report touched files, deletion count, one line per flag and skips. Leave code changes to the parent.
