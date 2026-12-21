---
name: remove-ai-slops
description: "Removes AI-smell code (slop) from the current branch's diff or an explicit list of files. Locks behavior with regression tests BEFORE removing anything, then does a categorized cleanup, then verifies with quality gates. Covers 10 slop categories including obvious comments, overly defensive code, excessive complexity, needless abstraction, dead code, duplication, equivalent performance optimizations, and oversized modules. Use when the user asks to 'remove slop', 'clean up AI code', 'deslop', 'clean up AI-generated patterns', 'remove ai slop', 'clean ai code', 'strip slop'."
allowed-tools: Read, Grep, Glob, Edit, Bash, Task, TodoWrite
---
 
# Remove AI Slops
 
## Scope
 
- **Default**: current branch's diff vs `merge-base main` (no argument needed)
- **Optional**: explicit list of files passed by the user
## What this skill does
 
Cleans up AI-generated slop in a bounded set of changed files, strictly
preserving behavior. Locks behavior with regression tests first, then runs a
categorized cleanup across multiple passes, then verifies with quality gates
and a final critical review. Reverts and edits directly when verification
fails.
 
**Core safety invariant**: behavior is locked by passing tests before any
line is removed. A checklist alone is not safety; a passing regression test
is.
 
---
 
## Categories (what counts as slop)
 
### Stylistic
1. **Obvious comments** — comments that restate the code, trivial docstrings,
   section dividers, commented-out code, vague TODOs.
   - KEEP: comments that explain WHY (business logic, edge cases,
     workarounds), ticket links, regex/algorithm explanations, BDD markers
     (`# given`, `# when`, `# then`).
2. **Overly defensive code** — null checks for guaranteed values,
   try/except around code that can't throw, isinstance checks for
   statically typed parameters, overly broad exception catching
   (`except Exception`, empty `catch {}`, `catch (e) { console.error(e) }`
   with no narrowing).
   - KEEP: validation at system boundaries (user input, external APIs),
     I/O error handling, nullable database fields. A boundary catch-all
     (CLI `main()`, HTTP handler) with explicit logging + re-throw is
     acceptable.
   - PROOF REQUIRED: before removing any validation at a trust boundary,
     write an adversarial regression test (malformed/hostile input) that
     fails if the protection is removed. Without that test, the protection stays.
3. **Excessive complexity** — deep nesting (>3 levels), nested ternaries,
   complex boolean expressions (4+ combined predicates), long parameter
   lists (>5 args with no struct/dataclass/object), giant functions
   (>50 lines doing too many things), `if/elif/else` chains to discriminate
   a type/enum (should be `match/case`), `object` used as a type annotation
   (should be `Protocol`, `TypeVar`, or an explicit union).
   - KEEP: complexity patterns already established in the project, hot
     paths that intentionally use a complex idiom.
### Structural
4. **Needless abstraction** — wrappers that just forward the call,
   single-use helpers, speculative indirection ("we might need this
   later"), interfaces with a single implementer that gain nothing in
   testability.
   - KEEP: abstractions that provide a real benefit (testability, multiple
     implementers, a boundary required by the framework).
5. **Boundary violation** — import from the wrong layer (UI importing a
   database driver), leaking responsibility (a handler doing business logic
   that should live in a service), hidden coupling (module A reads module
   B's private state).
   - KEEP: pragmatic shortcuts already established as a pattern in the
     project. If in doubt, flag it for human judgment instead of deciding
     on your own.
6. **Dead code** — unused imports, unused private functions/methods,
   unreachable branches, obsolete feature flags, leftover debug code
   (`console.log`, `print(...)`, `dbg!`).
   - KEEP: code referenced via reflection, dynamic dispatch, or string
     lookup. Code intentionally kept as a feature-flag rollback (confirm
     with the user).
### Hidden cost
7. **Duplication** — copy-pasted branches with trivial differences,
   redundant helpers that do the same thing in two places.
   - KEEP: incidental duplication (two similar snippets that serve
     different intents and may diverge). Prefer leaving them separate over
     forcing a premature shared abstraction.
8. **Performance equivalences** — provably behavior-equivalent but cheaper
   changes: O(n²) → O(n) when correctness is preserved, repeated
   computation inside a loop → hoisted out, unnecessary intermediate
   collections, string concatenation in a loop → join, redundant DB/API
   calls in a loop → batched.
   - **Hard rule**: only apply when behavior equivalence is obvious. Never
     change algorithms with subtle correctness implications. If in doubt, SKIP.
### Behavior coverage
9. **Missing tests** — behavior present in the changed file with no
   regression test covering it. The fix isn't to remove code, it's to ADD
   the narrowest test that locks current behavior. Exception: a PROSE file
   (prompt, SKILL.md, rule, markdown) has no behavioral seam — don't add a
   word/sentence-count test for it.
### Structural
10. **Oversized modules** — any source file exceeding **250 pure lines**
    (not counting blank lines/comments). This is an architectural defect,
    not a style preference.
    **When you find one, don't just flag it — carry out a full modular
    refactor:**
    1. List every violation in scope.
    2. For each oversized file, identify its distinct responsibilities.
    3. Plan the split: name each new file after the concept it represents
       (never `utils.py`, `helpers.py`, `common.py`).
    4. Present the split plan to the user before executing.
    5. Extract into clean modules with explicit re-exports (no extra logic
       in index/barrel files).
    6. Verify: rerun tests, typecheck, and lint.
    **Forbidden excuses**: counting blank/comment lines against the budget;
    splitting by token count (`foo_1.py`, `foo_2.py`) instead of by
    responsibility; generic dumping-ground files (`utils.py`); "230 lines,
    almost there" — if it's about to grow, it's already over the limit.
    KEEP: scripts that are genuinely self-contained and single-responsibility.
---
 
## Quality gates
 
A pass is complete only when every applicable gate is green. Skip gates that
are genuinely not applicable (e.g. no security scanner configured) and say
`N/A` explicitly — never skip silently.
 
| Gate | Tool | Passing condition |
|---|---|---|
| Regression tests | project's test runner | all green |
| Lint | project's linter | zero new errors |
| Typecheck | project's type-checker | zero new errors in changed files |
| Unit/integration tests | project's test runner | all green (pre-existing failures noted, not introduced) |
| Security scan | project's scanner | zero new findings, or `N/A` |
 
---
 
## Process
 
### Phase 0: Plan with TodoWrite
Create a todo for each phase below. Mark `in_progress` one at a time.
 
### Phase 1: Determine scope
If file paths were passed, that's the scope. Otherwise:
```bash
git diff $(git merge-base main HEAD)..HEAD --name-only
```
Filter out: deleted files, binaries, generated/vendored files
(`node_modules/`, `dist/`, lockfiles).
 
### Phase 2: Lock behavior with regression tests (non-negotiable)
For each file in scope:
1. Identify the public/observable behavior the file exposes.
2. Check whether existing tests already cover that behavior.
3. **If the behavior isn't covered or is weakly covered, write the
   narrowest regression test that locks current behavior BEFORE editing the
   file.** A PROSE file (prompt/SKILL.md/rule) is exempt.
4. Run the test suite (at least the relevant parts). It must be **green**
   before any cleanup begins.
If you can't establish a green baseline (e.g. broken test runner), STOP and
report. Don't proceed on unverified ground.
 
### Phase 3: Cleanup plan — existence first, then smells
The biggest and safest removal is code that shouldn't exist at all. Before
categorizing smells, run this decision ladder on every changed unit:
 
- **Delete entirely** — the behavior isn't needed (speculative, dead on arrival).
- **Reuse** — an existing helper or pattern in the repo already does this.
- **Platform/stdlib/native/dependency** — the language, runtime, or an
  already-installed dependency already does this (a custom date picker →
  `<input type="date">`, a custom query parser → `URLSearchParams`).
- **Simplify in place** — it needs to exist; make it smaller.
Only code that falls into "simplify in place" proceeds to the smell
categories. Write an explicit plan before starting cleanup:
 
```
File: src/foo.py
  Ladder: 2 units simplify-in-place; 1 unit delete (native input replaces custom picker)
  Categories: dead code, excessive complexity, performance
  Order: dead code → complexity → performance
  Risk: medium (touches the cache layer)
```
 
**Intentional shortcuts**: if the plan deliberately keeps a limited
simplification (an acceptable naive scan up to N lines, a global lock), mark
it in the code with a `debt: ...` comment naming the ceiling and the upgrade
trigger, and list it under "Remaining risks" in the final report.
 
General order (safest → riskiest): comments → dead code → defensive code →
duplication → complexity → abstraction/boundary → performance → tests →
oversized modules.
 
If the plan touches more than ~5 files or looks architectural, it's worth
using `metis` (our plan-critique subagent) to review it before proceeding —
same logic already used in the normal planning workflow.
 
### Phase 4: Delegated parallel cleanup
For each file in scope, delegate the cleanup to a subagent via Task, one
file per call. Process in batches of up to 5 files at a time — fire all
calls in a batch in the same message (Claude Code already runs these in
parallel) and wait for the whole batch to finish before starting the next.
If the scope has 5 or fewer files, fire them all at once.
 
Each delegation must instruct the subagent to: run the Phase 3 decision
ladder on that file; evaluate all 10 categories above applying the KEEP
rules; apply changes in safe-to-risky order; never change a public API
signature; never remove typing; report each change with before/after and
justification.
 
### Phase 5: Verify with quality gates + critical review
Run the five quality gates. Then go through the checklist:
 
**Safety**: no functional logic removed by accident · error handling
preserved (especially I/O, network, external APIs) · types intact · valid
imports · no breaking changes to public APIs.
 
**Behavior**: return values unchanged (verified by the Phase 2 tests) ·
side effects unchanged · exception behavior unchanged.
 
**Quality**: what was removed is genuine slop, not an intentional pattern ·
remaining code follows project conventions · no orphaned code · performance
changes are obviously equivalent · no new abstraction introduced.
 
For an independent look before finalizing, consider asking `pythia` for a
second opinion on the final diff.
 
### Phase 6: Fix issues
If any gate fails or a checklist item doesn't hold up:
1. Identify the specific change that caused the failure.
2. `git checkout` the affected file, or revert just the problematic hunk.
3. If genuine slop remains after reverting, edit directly applying only
   what you can prove is safe.
4. Rerun the gate and repeat the checklist.
5. If it fails three times on the same file, STOP and escalate to the
   user: the file, what you tried, what failed, your hypothesis.
---
 
## Output format
 
```
AI SLOP REMOVAL REPORT
================================
 
Scope: [current branch diff vs merge-base main / explicit list]
Files: [N files]
 
Behavior lock:
  - Existing coverage: [N files already covered]
  - Tests added: [M new regression tests]
  - Baseline status: GREEN
 
Cleanup plan:
  - file1: [ladder] → [categories, in order]
 
Per-file results (each cut shows what replaces it):
  file1
    - Ladder/delete: X (Y lines) → Z (native), dependency W removed
    - Dead code: N removed → nothing (unreachable)
    - Complexity: N simplified
    - Performance: N (O(n²)→O(n), identical behavior)
    - Skipped (preserved): N (reason)
 
Quality gates:
  - Regression tests: PASS/FAIL (N tests, M failed)
  - Lint: PASS/FAIL
  - Typecheck: PASS/FAIL
  - Unit/integration tests: PASS/FAIL
  - Security scan: PASS/FAIL/N/A
 
Critical review: Safety PASS/FAIL · Behavior PASS/FAIL · Quality PASS/FAIL
 
Net impact: LOC removed/added, dependencies removed, files deleted
 
Remaining risks / deferred:
  - [None] or [description — debt: markers kept in this pass]
 
Final status: CLEAN | ISSUES FIXED | NEEDS ATTENTION
```
 
---
 
## Anti-patterns (never do this)
 
- **Skipping Phase 2.** Removing code on unverified ground is a
  behavior-change time bomb, no matter how careful the agent is.
- **Bundling unrelated refactors.** A single "cleanup" commit with dead
  code removal + abstraction removal + a performance change is impossible
  to review. Stay restricted to slop.
- **Algorithm change disguised as a performance optimization.** If the
  equivalence requires proof, it's not slop — it's a refactor and belongs
  in a different change.
- **Silent skips.** If a gate is N/A, say why. Never claim PASS without evidence.
- **Removing comments that explain WHY.** "It's obvious from the code" is
  rarely true for the next reader.
- **Touching files outside scope.** If it wasn't in the diff/list, don't
  edit it, even if you notice slop in passing — report it under "Remaining
  risks."
---
 
## Quality assurance
 
- NEVER remove code that serves a functional purpose.
- ALWAYS verify changes compile/parse and pass type-check.
- ALWAYS preserve test coverage; add tests instead of removing them.
- If uncertain about a change, err on the side of keeping the original
  code. When in doubt, SKIP — don't GUESS.
