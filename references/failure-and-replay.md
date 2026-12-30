# Failure and Replay (`M13`, `M14`, `M16`, `M17`)

Use these cards when a player loses, wants to improve, and has trouble deciding what to try next.
First check what happens between the mistake and the next meaningful input.
The verification labels below describe checks to run. Report results only after performing them.

---

### M13 — So Close

- **Player promise:** I can see where this attempt ended and how it compares with my best.
- **Fit / Avoid:** **Fits:** races, survival targets, and bosses with a known sequence of phases.
  **Avoid:** a world completion estimate when players can choose different goals or visit areas in any order.
- **Source starting point:** Gogna’s example puts the goal, the loss position, and the personal best
  on one scale, with retry directly below. The space between the marks shows what remains.
- **Build and tune:**
  1. Choose a measure the player can check against the action.
     For a timed defense, show seconds survived out of the required duration.
     For a healing boss, label remaining HP at defeat separately from the lowest HP reached.
  2. Capture the result at the authoritative loss event, before respawn changes the world.
     Read the previous best for the same challenge, rules, and starting point.
     If this attempt set a record, label the shared mark once. Omit an absent prior best.
  3. Give the marks distinct shapes and labels. Reserve the finish mark for a confirmed clear.
     A failed attempt at 99.8% must never round up to a win.
     `REFUSE` any request to move the mark closer to the goal to manufacture a near miss.
  4. In a non-linear world, name the local milestone, such as “Tower switches 2 of 3.”
     If progress has no stable denominator, show the last landmark or omit the bar.
     Never imply that two switches represent two thirds of the journey.
  5. Let the player retry immediately or leave. Keep the summary available on demand
     if it would otherwise cover the first hazard of the next attempt.
- **Failure signals:** Players dispute the result after a phase change, see the same near-win
  position after very different losses, or mash through a compulsory tally animation.
- **Interactions:** [T13](interactions.md#t13) covers branching routes and retry delay.
  Pair with `M14` by passing an immutable result to the overlay while the world resets.
- **Verify:**
  - `AUTOMATED_TEST` — Feed first loss, regression, tie, late loss, and branch change into the display.
    Compare each label with the saved event and verify that a reset cannot move the marker.
  - `RUNTIME_VERIFIED` — Capture loss through first input using the [unscaled clock](runtime-and-playtest.md#time-domains).
    Check that the overlay accepts the first retry press and leaves the spawn visible.
  - `PLAYTEST_REQUIRED` — Ask “What did those marks mean?” using the [playtest protocol](runtime-and-playtest.md#playtest-protocol).
    Rework the display if players mistake a phase for the full fight.
- **Precedent:** *Cuphead* — a marker on the boss timeline locates the point of defeat.

---

### M14 — Instant Retry

- **Player promise:** I can try the move I missed again while I still remember the timing.
- **Fit / Avoid:** **Fits:** precision jumps, short combat drills, and time trials.
  **Avoid:** silently undoing a committed choice, restarting a shared match, or forcing another attempt.
- **Source starting point:** Gogna’s example aims for one press and under 1 s from loss to control
  with an immediate press. Restore the nearby challenge in memory and skip the scene reload.
- **Build and tune:**
  1. Timestamp defeat, retry request, first controllable tick, and first visible response.
     Measure the full path with an immediate press. Report voluntary reading time separately
     when the player waits. A fade ending early can conceal a lingering input lock.
  2. Capture a reusable checkpoint just before the difficult action.
     Preserve enough approach distance to regain normal speed and see the first warning.
     Remove compulsory celebration, failure, and confirmation screens from this path.
  3. Accept one fresh press during the death effect and consume it once.
     Invalidate the old attempt ID before canceling timers and returning objects to pools.
     A second press during reset must neither spend a life nor start another reset.
  4. Apply the [reset contract](runtime-and-playtest.md#reset-contract) before enabling controls.
     Restore velocities, camera, enemies, and collision masks. Discard pending damage.
     Keep committed rewards, the pending draft, and the appropriate pity counter intact.
  5. Restore control on a safe tick. Keep quit and checkpoint selection available.
     If the same opening walk dominates every retry, time the walk separately and move the checkpoint.
- **Failure signals:** Players wait through a death pose, spawn into an active projectile,
  lose a new buff to an old callback, or learn that dying changes an unwanted draft.
- **Interactions:** [T05](interactions.md#t05) covers payouts, [T10](interactions.md#t10) covers expiry,
  and [T14](interactions.md#t14) covers persistent offers. Pair with `M13` under [T13](interactions.md#t13).
- **Verify:**
  - `AUTOMATED_TEST` — Soak 50–100 retries including double presses, bank-on-death, and a queued expiry.
    Compare state hashes against a fresh checkpoint and check the payout ledger independently.
  - `RUNTIME_VERIFIED` — On target hardware, capture the first retry and repeated retries under load.
    Report median, worst case, and any misses against the chosen loss-to-control target.
  - `PLAYTEST_REQUIRED` — Watch where players first change their approach.
    If they repeat a mastered stretch before reaching the decision, reconsider the spawn.
- **Precedent:** *Super Meat Boy* — rapid respawn lets a player adjust a jump on the next attempt.

---

### M16 — Race Your Ghost

- **Player promise:** I can tell which corner cost me time against my own best run.
- **Fit / Avoid:** **Fits:** repeatable courses with a common start and ordered splits.
  **Avoid:** incomparable layouts, hidden assistance, or replays that obscure hazards.
- **Source starting point:** Gogna’s example records position and orientation at 20 Hz.
  A translucent, non-colliding replay of the personal best accompanies the next run with a live time gap.
- **Build and tune:**
  1. Record a candidate separately. Promote it only after a valid, faster, unassisted finish.
     Key it by level-version hash, rules, and start. Keep an incompatible best out of playback.
     With no compatible record, allow a solo run. Make hiding the ghost a persistent choice.
  2. Sample every 50 ms on the [replay clock](runtime-and-playtest.md#time-domains).
     Three position floats and four quaternion floats at 4 bytes each give `7 × 4 × 20 = 560 B/s`
     (~560 B/s before headers, split times, and discontinuity flags, with implicit sample times).
     Store exact start and finish times separately from the sample grid.
  3. Between adjacent samples use position lerp and shortest-arc quaternion slerp
     with `alpha = (t - t0) / (t1 - t0)` clamped to [0, 1]. Snap across marked teleports.
     Exclude the ghost from triggers, collisions, AI queries, and pickup collection.
  4. Index each forward crossing by lap, ordered checkpoint, and distance along that segment’s spline.
     Interpolate the ghost’s crossing time at the player’s progress.
     `gap = player elapsed - ghost elapsed at that crossing`. A gap of −0.4 s means 0.4 s ahead.
  5. Across divergent routes show the last shared checkpoint split with its label.
     Resume live comparison at a shared gate. Suppress ambiguous readings during reversals.
     Two cars side by side at a hairpin may be an entire sector apart.
- **Failure signals:** The game offers only an unreachable world record instead of the player's own best.
  The gap changes sign on an overpass, or a recorded vehicle trips a switch before the player arrives.
- **Interactions:** Pair with `M17` to reveal time gained at the merge.
  Check [T15](interactions.md#t15) for route equivalence and [T11](interactions.md#t11) for assisted records.
- **Verify:**
  - `AUTOMATED_TEST` — Replay a known trace against itself for zero split deltas.
    Test a known lead, repeated lap, branch, teleport, failed run, assistance, and version mismatch.
  - `RUNTIME_VERIFIED` — At 30/60/120 Hz, check a tight turn and a pause for jitter or drift.
    Replay identical inputs with the ghost hidden and visible and compare gameplay events.
  - `PLAYTEST_REQUIRED` — Ask where time changed and watch whether the player can still see the braking cue.
- **Precedent:** *Trackmania* — a personal reference run makes a small improvement visible mid-course.

---

### M17 — The Hidden Shortcut

- **Player promise:** I can spot an unusual route and earn a faster finish by learning to use it.
- **Fit / Avoid:** **Fits:** repeatable tracks, platforming challenges, and routes revisited with new tools.
  **Avoid:** mandatory tutorials whose only explanation the bypass would skip, or routes with no safe rejoin.
- **Source starting point:** Gogna’s example suggests one optional bypass per level.
  A subtle clue invites a skill check, with a suggested saving of 10–15% of full-level time.
  Treat that range as an experiment whose value depends on the cost of a miss.
- **Build and tune:**
  1. Establish the ordinary route first. Mark the departure, landing, and first shared checkpoint.
     List every required event between them, including invisible progression flags and save triggers.
  2. Place a clue before the last point where the player can change direction.
     A visible ledge above the ordinary path can suggest a jump without revealing its takeoff point.
     Check the sightline at normal speed and with a narrow camera.
  3. Give execution a separate challenge, such as preserving enough speed to clear the gap.
     Let a miss return to the longer route where practical. Keep that route rewarding and legible.
  4. Compare paired clean finishes by the same player under the same rules.
     Compute `(ordinary time - shortcut time) / ordinary time` over the entire level.
     Also record failed entries and recovery time so a single perfect run cannot hide the cost.
  5. Allow deliberate sequence breaks that still leave a finish and a valid save.
     Move a required trigger to the merge or grant its effect once on either route.
     Test backtracking through the original trigger after taking the shortcut.
- **Failure signals:** Nobody notices the clue without coaching, discovery alone guarantees the win,
  or a fast arrival leaves the exit locked and the missing trigger unreachable.
- **Interactions:** Pair with `M19` for a return visit or `M16` for an honest split at the merge.
  Use [T15](interactions.md#t15) for tools, systemic movement, mandatory events, and ghost compatibility.
- **Verify:**
  - `AUTOMATED_TEST` — Traverse both paths with each relevant tool state, miss the landing, and reload at the merge.
    Assert a reachable finish and exactly one grant of every required effect.
  - `RUNTIME_VERIFIED` — Capture entry and exit splits on both routes. Confirm the correct checkpoint
    after respawn and no ghost delta across incomparable segments.
  - `PLAYTEST_REQUIRED` — Observe unprompted discovery before demonstrating the route.
    Then test execution separately using the [playtest protocol](runtime-and-playtest.md#playtest-protocol).
- **Precedent:** *Super Mario Bros.* — reaching the space above the ceiling reveals a route to the Warp Zone.
