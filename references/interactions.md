# Mechanic Interactions

Check the proposed change against mechanics already in play. Reproduce the conflict at the boundary
where both rules fire, then test the smallest fix that preserves the player’s choice.

## Conflict Traps

<a id="t01"></a>

### T01 — M03 Combo × M18 Rest
A mandatory enemy-free stretch outlasts the combo. Players try to drag enemies into the break.
Settle or bank the streak at the encounter boundary, or visibly suspend it until combat resumes.
Enter rest one tick before expiry and verify the promised result exactly once.

<a id="t02"></a>

### T02 — M03/M10 Timers × M05 Pause/Draft
An unscaled countdown consumes a streak or buff while the upgrade menu pauses play.
Assign explicit [time domains](runtime-and-playtest.md#time-domains) to gameplay and UI.
Leave the draft open longer than both timers and compare remaining durations on resume.

<a id="t03"></a>

### T03 — M03 Combo × M09 Telegraph
Reading a wind-up costs the streak, so attacking blindly pays better than defending.
Tune decay against actual enemy cadence or refresh on a clean defense or dodge.
Try the longest legal wind-up and check that idle dodge spam cannot sustain the combo.

<a id="t04"></a>

### T04 — M03 Combo × M04 Perfect Timing
A perfect hit at peak combo dwarfs ordinary play or overflows the score representation.
Declare stacking order, diminishing returns, and caps. Bound intermediate products before overflow.
Compare normal, perfect, and capped hits at both ends of the streak.

<a id="t05"></a>

### T05 — M02 Press Your Luck × M14 Retry / M18 Rest
Retry carries an unbanked pot forward or pays twice. A forced transition can also block banking.
Keep the attempt pot separate from committed score and offer a bank decision before locking controls.
Order bank, hit, and transition deterministically. Replay the same commit ID and verify one payout.

<a id="t06"></a>

### T06 — M04 Perfect Timing × Input Buffering & M09 Telegraph Sync
An early buffered press earns perfect on execution, or animation culling separates warning and hitbox.
Grade the original press timestamp. Schedule the cue and hitbox from one gameplay timeline.
Buffer just outside the window, hide the attacker mid-wind-up, then bring it back before impact.

<a id="t07"></a>

### T07 — M05 Draft / M06 Synergy × M07 Hard Counters
A random draft can deny every counter, while a dominant synergy makes enemy types irrelevant.
Keep baseline counterplay viable across offers. Track picks divided by offers for each item and build.
Test the worst legal draft and the strongest combination against a mixed group.

<a id="t08"></a>

### T08 — M06 Synergy × M20 Systems That Collide
Two tag reactions can trigger each other until the simulation hangs or crashes.
Track event provenance and enforce a recursion cap plus a shared per-frame propagation budget.
Seed a cycle and a wide chain. Check bounded work and queue size under the [reset contract](runtime-and-playtest.md#reset-contract).

<a id="t09"></a>

### T09 — M08 Shared Resource × M10 Spike / M11 Comeback
Free refills let players heal and attack without deciding which matters more.
Grant a tactical opening or situational item. Specify what carries into and out of the spike.
Enter with an empty meter and check both costs again on the first ordinary tick.

<a id="t10"></a>

### T10 — M10 Power Spike × M14 Retry / M18 Rest / M12 Final Zone
An old expiry cancels a fresh buff, rest consumes it, or a guaranteed spike decides the last zone.
Scope expiry to attempt and buff IDs. Spawn only as pressure rises and cap empowered duty cycle
(~10–15% of active play as a heuristic). Test retry at expiry, entry into rest, and the final collapse.

<a id="t11"></a>

### T11 — M11 Comeback × Sandbagging / M16 Ghost / Ranked
Deliberately trailing can improve the chance of winning. Assisted times can displace honest records.
Use a continuous capped benefit that fades near the lead. Exclude assisted runs from ghosts and leaderboards.
Run matched bots on identical seeds, one trying throughout and one trailing deliberately before trying.

<a id="t12"></a>

### T12 — M12 Closing Space × Traversable Reachability & M18 Rest
Walls and hazards can kill a moving player despite a favorable `dist/speed` estimate. Rest becomes a sprint.
Use straight-line time only for screening. Check a traversable path against the moving boundary at each arrival.
Test the slowest supported movement from blocked approaches and schedule recovery separately from relocation.

<a id="t13"></a>

### T13 — M13 So Close × M14 Instant Retry & M19 Non-Linear World
A mandatory summary breaks the <1 s retry target. A single global percentage misrepresents branching maps.
Overlay progress during quick respawn or accept a one-press skip with <1 s total to control on immediate retry.
Compare different branches. Use a local milestone bar or omit the global percentage.

<a id="t14"></a>

### T14 — M14 Retry × M15 Pity/RNG & M05 Offer Persistence
Reloading rerolls an offer or erases accumulated misses toward a guaranteed reward.
Isolate RNG streams and persist the outstanding offer, pity count, and resolution ID at their owning lifetime.
Interrupt before and after selection. Reopen the same offer or restore its committed outcome exactly once.

<a id="t15"></a>

### T15 — M17 Shortcut / M19 Tool × Triggers, M16 Ghost & M20 Sequence Breaks
A bypass strands the player beyond a required trigger or puts unrelated routes on the same ghost clock.
Check required trigger reachability and completion on every route. Keep enjoyable sequence breaks that cannot softlock.
Key ghosts to a level-version hash and compare equivalent track progress or shared splits after a merge.

<a id="t16"></a>

### T16 — M03/M04/M10 Stacked Flashes × Photosensitivity & Audio Cap
Hit flashes, streak glow, and expiry warnings can combine beyond the WCAG 2.3.1 frequency limit and flood audio voices.
Use a global limiter of at most three flashes in any sliding second, a reduce-flash option, and an audio voice cap.
Trigger all three together and inspect the [composited output](runtime-and-playtest.md#playtest-protocol) and warning audibility.

## Useful Pairings

These combinations describe compatible behavior. Default to one primary `ADD` per experiment.
Only `M09+M04`, `M05+M06`, and `M13+M14` qualify for two when they share state or a timer.

| Combination | What the player learns | Check |
| --- | --- | --- |
| `M09+M04` | The attack pose predicts when to parry. | [T06](#t06) |
| `M02+M03` | A growing streak makes the choice to bank consequential. | [T05](#t05) |
| `M13+M14+M16` | The loss marker identifies a weak split to practice against an existing ghost. | [T13](#t13), [T15](#t15) |
| `M05+M06` | A visible tag on an offer explains how it changes a current ability. | [T07](#t07), [T08](#t08) |

## 5-Question General Conflict Check

For an unlisted pairing, answer each question and turn the first uncertain answer into a test.

1. Which clock advances each rule during pause, hitstop, travel, and retry?
2. Who owns shared state, and which result persists if both actions resolve on the same tick?
3. Can stacking, deliberate failure, or repeated triggers erase a choice or exceed a limit?
4. Can every legal route and build still reach the goal, recover from a miss, and compete fairly?
5. When cues overlap, can players identify the danger and act with sound muted or flashes reduced?
