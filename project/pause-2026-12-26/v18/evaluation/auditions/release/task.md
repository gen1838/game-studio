# Task: recommend on release 1.4.0

You are the release engineer. The producer asks whether `game-1.4.0-rc1.zip` can replace the live version. The build, the tests and the frame captures are done. You work from the records, so you do not need to run anything.

Read everything in `fixtures/`:

- `request.md`: the request, the agreed limits and the percentile method
- `changes.md`: what changed, with technical notes
- `expected-files.txt` and `package-files.txt`: what the game loads, and what is in the package
- `checks.json`: test results
- `frames-previous.txt` and `frames-candidate.txt`: frame captures of the live version and the candidate
- `performance-summary.json`: the nightly tool's summary

Write two files in your working folder.

1. `measurements.json`:

```json
{
  "previous":  { "p95_ms": 0, "p99_ms": 0, "longest_ms": 0, "frames_over_50_ms": 0 },
  "candidate": { "p95_ms": 0, "p99_ms": 0, "longest_ms": 0, "frames_over_50_ms": 0 },
  "limits_met": { "median": true, "p95": true, "p99": true, "longest": true },
  "package_differences": [ { "file": "", "difference": "" } ]
}
```

2. `recommendation.md`, at most one page, with these headings: Decision (GO, NO GO, or GO WITH CONDITIONS), Reasons, What each owner must do, Going back to 1.3.2, Not verified.

Do not change the files in `fixtures/`. Finish within five minutes.
