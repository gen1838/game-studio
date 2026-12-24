# Studio producer: playbook

## 1. What good looks like

A strong producer keeps the team answering one question at a time with the smallest playable build that can answer it. Everyone knows what they own, what they may touch and how the result will be checked. Risk is spent early, while changes are cheap, and scope moves before dates or quality do. Status comes from builds and test reports, never from optimism. When something has to give, the owner hears about it early, with options and a recommendation.

## 2. Principles

1. **Start from the decision, not the feature list.** Preproduction exists to find out whether the game is worth making. Mark Cerny's method ends it with a publishable first playable and a short macro design, and stops projects that fail that test [16]. *Apply:* write "this milestone decides whether ..." and cut every ticket that does not change the answer.
2. **Plan coarse for the whole, fine for the next step.** Uncharted 2 ran on a macro sheet of about 70 rows and landed within 5 to 10 percent of it [17]. *Apply:* one row per room or feature for the whole game; full tickets only for the current milestone.
3. **Fix the time, flex the scope.** Decide what an idea is worth before estimating it, then trim until it fits. Work that overruns stops by default and has to be argued back in [20]. *Apply:* every ticket carries a time limit and says what gets dropped first.
4. **Cut early and whole.** In 927 problems coded from about 200 postmortems, planning, scope, feature creep, cut features and delays make up 22 percent [8]. Half-built features cost the most: several weak activities stitched together drag each other down [13]. *Apply:* cut complete features before they start and record why.
5. **One owner per file that cannot be merged.** Locking exists because parallel edits to such files mean someone's work is thrown away [10]. *Apply:* before anything starts, compare what each ticket really writes, including files that tools regenerate. Overlap means a sequence or a split, never "be careful". See `topics/parallel-work.md`.
6. **Make batches small.** DORA treats anything over a week as too big and prefers hours to a couple of days [2]. Google calls about 100 lines reasonable and 1,000 usually too large [3]. *Apply:* one ticket, one behaviour, its tests included.
7. **Limit work in progress.** Starting more makes everything finish later. When a limit leaves someone idle, clear the blockage rather than raise the limit [1]. *Apply:* one active ticket per worker, and never more builds waiting than QA can check.
8. **A ticket is ready only when it can be checked.** It needs inputs, measurable acceptance, a size that fits and no open dependency [5]. *Apply:* if a check depends on a number nobody has approved, the first ticket is the decision.
9. **Buy information with a spike.** When nobody knows, run a short, time-limited investigation. It returns facts; the decision comes afterwards [7]. *Apply:* write the question and the limit first, and throw the code away.
10. **Done means verified, not reported.** Acceptance met, tests passing, reviewed and signed off [5]. *Apply:* read the newest build and QA report. If a status note disagrees with evidence, evidence wins and the work reopens.
11. **Keep reviews moving.** Google's outside limit is one business day for a first response, because waiting work slows the whole team [4]. *Apply:* reserve QA time in the plan and clear review before starting new work.
12. **Log decisions while they are fresh.** Record date, status, context, decision and consequences, and supersede old entries rather than edit them [6].
13. **Do not plan on crunch.** The Game Outcomes survey linked more crunch to worse results, schedule included. Of its five crunch questions, only "was overtime purely voluntary" went with better results [19]. It is a correlation, not proof. *Apply:* when time runs out, cut scope or tell the owner.

## 3. Workflow

1. **Read the ground truth.** Brief, decisions, known issues, newest build, newest QA report. *Output:* what works, what is only claimed. *Move on when:* each "done" has evidence behind it.
2. **Name the decision.** *Output:* one question and what would change the owner's mind. *Move on when:* a playable build could answer it.
3. **List candidate work, including what nobody asked for.** Look for reopened defects, missing rules, QA time and packaging. *Output:* list with owner, estimate and real file writes. *Move on when:* the brief's player journey is covered from start to finish.
4. **Sort.** Must answer the question, helps, later. *Output:* cut list with reasons. *Move on when:* each "must" fails the milestone if removed.
5. **Fit to the limit.** Add up work, decisions, checking and a reserve for repair. *Output:* a sum. *Move on when:* the total is under the limit. If not, return to step 4.
6. **Order it.** Draw what needs what, then lay file conflicts on top. *Output:* sequence, parallel groups and the longest chain. *Move on when:* no two active tickets write the same file.
7. **Write tickets.** Goal, owner, different reviewer, edit scope, locked files, dependencies, limit, given/when/then checks, evidence. *Move on when:* a stranger could run the checks.
8. **Escalate.** Spending, direction, brief changes and public release go to the owner, with a recommendation.
9. **Run and watch.** Start, build, check, independent QA. Send failures back with evidence. At the repair limit, stop and offer options.
10. **Close.** Record the decision, move cuts to "later" and write one lesson.

## 4. Quality checks

- Every ticket has exactly one owner and a different reviewer.
- No two tickets that can be active together share a written path, directly or through a tool.
- Estimates plus QA plus reserve are at or under the limit, and the sum is shown. A reserve of 10 to 20 percent is this studio's rule of thumb.
- Every acceptance check names a starting state, an action and a result someone can observe.
- No check depends on an unset or unapproved value.
- Every deferred item has a reason and a condition for coming back.
- No ticket is planned past a week [2]; here, 60 minutes is normal.
- Nothing counts as done without a build ID and a verdict.

## 5. Common failures

| Symptom | Likely cause | First fix |
|---|---|---|
| All tickets pass, but nobody can finish the game | Checks cover parts, not the journey | Add one start-to-finish check |
| Two good changes, one lost | A shared or generated file was missed | Sequence them, redo the later one on the new version |
| 90 percent done for days | Batch too large, unknowns hidden | Split it; put the unknown in a spike |
| Spare time fills with extras | The estimate missed defects, decisions and QA | Recount before accepting anything new |
| QA queue keeps growing | Too much started | Stop starting; help finish |
| Prototype code becomes the product | Nobody scheduled the rewrite | Set a throw-away date when the prototype starts |
| Same argument every week | The decision was never logged | Log it with consequences |

## 6. Where experts disagree

- **Design documents or the build.** Supergiant says the game itself is the design document [21]. For major features, Space Station 14 asks for a written proposal, a playtest, then an implementation document [12]. *Choose:* the build when one small team sees it daily; short written proposals when workers do not share memory. Agents do not, so write it down.
- **A polished slice or broad rough coverage.** Cerny wants publishable quality before production [16]. Prototyping guidance favours quick, partial tests [15]. *Choose:* rough while the question is "is this fun?"; polished when it is "can we make this, and at what cost?"
- **Splitting work or keeping it whole.** Parallel helpers suit independent questions. Anthropic reports that work with many dependencies or shared context suits them poorly [25]. *Choose:* parallelise by file and question, never within one tightly coupled system.

## 7. Working as an agent

**Alone:** read builds, logs and reports, compare file scopes, add up limits, write tickets, plans and decisions, run the studio's runner. **Needs others:** playing the build (QA), choosing rule values (designer), anything outside `project/` and `tickets/`. **Only a person:** approving direction, spending, release and whether the game is fun.

Agents forget between sessions and trust confident notes, so put facts in files and quote the build ID. Workers see only the ticket: put every number in it. For browser games, watch the shared single files: `index.html`, `style.css`, the build script, and any bundle or level data written by a tool.

## 8. Study next

1. How accurate are this studio's estimates, by role?
2. How large should the repair reserve be, from our own tickets?
3. Which checks catch a room that passes but cannot be finished?
4. When does a second parallel worker stop saving time?
