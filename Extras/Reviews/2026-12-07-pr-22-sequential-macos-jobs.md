# Review: PR 22, Sequential macOS Jobs

- Pull request: elegantchaos/SwiftWorkflowBuilder#22, `feature/sequential-macos-jobs`
- Reviewed commit: `f6df6f52293948da98bd03e8c861bac11a98ba16`, against `origin/main` at `163d91d`
- Mode: diff review
- Date: 2026-12-07

## Summary

The change makes generated workflows chain every macOS-backed caller job (all Apple platforms, across Swift versions) with `needs:` and `if: ${{ !cancelled() }}`, on by default, with a `sequentialMacOSJobs` setting and `--sequential-macos-jobs` / `--parallel-macos-jobs` overrides. The EndToEnd fixture and its refresh script are updated to exercise the chain behind the freshness gate. Skills read: every `baseline` skill (standards, review, git, records, tools, summaries, refresh) and every `swift` skill (language, testing, concurrency, validation, swiftui, swiftdata, swiftui-trace), with all references. Verdict: **ready after fixes**. The code is sound and needs no changes. The blocker is that CI never ran on this commit, so the new job chain has never executed on GitHub Actions.

## Findings

### 1. Blocking: no CI evidence for the head commit

Both PR runs for `f6df6f5` (EndToEndTests run 47138662922, Tests run 47138664069) were cancelled at 15:41:58, fifteen minutes after they were queued. No job recorded a single step, so none ever got a runner. Runners were available that day: `feature/macos-runner-variable` passed EndToEndTests at 16:24.

This matters more than usual for this PR. The behaviour it adds is Actions scheduling semantics: `needs` and `if` on reusable-workflow caller jobs, and the freshness-gate condition `needs.generated-workflows-current.result == 'success'`. Unit tests check the generated text. Only the EndToEnd workflow shows that GitHub schedules it as intended. The PR description records a full local validation pass for `f6df6f5`, which covers the Swift tests and fixture regeneration but cannot cover this.

**Action:** re-run both workflows (the push of this report starts them). Merge once EndToEndTests passes and its run shows macOS waiting for iOS, tvOS for macOS, and watchOS for tvOS, with every Apple job gated on the freshness check.

### 2. Suggestion: one loop in `Generator.workflow(for:)`

`Generator.swift:74-84` has two paths: the sequential path calls `Platform.callerJob(repo:compiler:after:)` directly, and the parallel path calls `Platform.yaml(repo:compilers:)`, which exists only to loop over `callerJob`. Nothing else calls `Platform.yaml` (`grep -rn '\.yaml(repo' Sources Tests`). To make that sequential path possible, `callerJob` was widened from `fileprivate` to internal.

**Action:** iterate platforms and compilers once in the generator, passing `after: previousMacOSJob` only when sequencing applies, and remove `Platform.yaml(repo:compilers:)`. One path, and no public method left serving a single caller.

### 3. Suggestion: give "runs on a Mac" one owner

The generator decides which jobs are macOS-backed with `platform.id != .linux` (`Generator.swift:76`). `Platform` already makes the same decision twice: `runner(for:)` (`id == .linux`) and `swiftSetupMode(for:)` (`id != .linux`). Three copies of one fact.

**Action:** add a documented `Platform` property, for example `usesMacRunner`, and use it in all three places. A future non-Linux, non-Apple platform would then be classified in one place.

### 4. Suggestion: CLI override is applied by mutating `Repo`

To apply the flag after loading settings, `Repo.sequentialMacOSJobs` is a `public var` (`Repo.swift:50`), while sibling settings such as `firstlast` are `let`. `SwiftCI.generate(for:)` then mutates it (`SwiftCI.swift:47-50`). This works. It also means `--create-config --parallel-macos-jobs` writes the override into the new `.swift-ci.json`, which is plausibly intended but not documented: the README says a flag overrides the file "for that generation".

**Action:** either pass the override into `Repo(forPackage:)` and keep the property `let`, or leave it as is and say in the README that `--create-config` records the flag's value.

### 5. Suggestion: document `after:`

The doc comment on `callerJob` (`Platform.swift:119`) predates the new parameter. Passing `after:` adds a `needs` dependency and an `if: ${{ !cancelled() }}` condition, so the job runs even when its predecessor fails. That is the non-obvious part, and it deserves a sentence.

## Codebase Effect

### Made Obsolete

**Recommended action:** remove `Platform.yaml(repo:compilers:)` as part of Finding 2. Nothing else is made obsolete.

### Simplification Now Possible

**Recommended action (later):** make the EndToEnd fixture expressible by the generator, so `refresh-endtoend.sh` stops rewriting its output.

The refresh script now does more than drop the Swift 6.2 Apple jobs. It re-threads the dependency chain around the jobs it removes and rewrites each `needs`/`if` pair to add the freshness gate (`refresh-endtoend.sh:43-66`). That is a second implementation of the sequencing rule, in Perl, kept in step with `Platform.callerJob` by regex. The freshness check cannot catch drift between them, because the script produces both sides of the comparison. The job-count guard catches only a missing gate. The root cause is that the generator cannot express "Swift 6.2 on Linux only" or "every job depends on an extra gate job". Supporting either in configuration would delete most of this Perl. This predates the PR, but the PR roughly quintuples the script's share of the work, so it is now worth a ticket.

### Duplication

**Recommended action:** covered by Finding 3. No other duplication found.

### Design Clarity

**Recommended action:** decide how this PR and elegantchaos/SwiftWorkflowBuilder#14 relate before merging the second of them.

Both PRs respond to Mac runner pressure: #14 lets generated macOS jobs use a configured self-hosted runner, and this one serialises them. They touch the same files (`Platform.swift`, both copies of `EndToEndTests.yml`, `GeneratorTests.swift`, `README.md`, the journal index). Whichever lands second needs a rebase and a fixture refresh. The two features compose, and sequencing by default suits a single self-hosted Mac well. On hosted runners, though, a default-on chain is a trade-off that consumers will meet on their next `swift ci generate`. The evidence favours the default: in main's last EndToEnd run (47129345531) the four Apple jobs were already queuing behind each other (iOS started ten minutes after the gate, macOS thirty), with about 13 minutes of actual job time. Serialising them costs almost nothing in wall-clock time. The behaviour change still belongs in the next release notes.

No further full package review is needed for this change. It is narrow, and the affected seams (generator, platform job emission, settings, CLI) were read in full here.

## Not Checked

- The full local validation recorded in the PR description for `f6df6f5` was not independently re-run. It is the author's recorded result.
- Fixture freshness was not reproduced locally. The EndToEnd freshness job will check it when CI runs (Finding 1).
- GitHub's actual scheduling of the chained reusable-workflow jobs is unverified until the EndToEnd run completes (Finding 1).
- Checks run during review: `actionlint` on the PR's three EndToEnd workflow files, passing with the unknown `xcode-27` runner-label diagnostic ignored.
