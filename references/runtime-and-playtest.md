# Runtime and Playtest

For each mechanic, record its clock, state owner, and observable result. Keep source examples,
prototype settings, measurements, and acceptance requirements separate in the report.

## Time Domains

### Choose the clock before setting a duration

| Clock | Use | Pause and restart policy |
| --- | --- | --- |
| Game | Simulation steps, attacks, combo decay, buffs | Freeze during a paused draft. Specify hitstop and slow motion per timer. |
| Unscaled | Monotonic elapsed time for UI and loss-to-control measurement | Keep UI responsive through game pause. Mark background intervals separately. |
| Authoritative | The local simulation or server that decides hits, scores, and finish order | Use the match policy. Opening one client’s menu cannot stop a live server. |
| Replay | Elapsed time since the recorded start under that run’s timing rules | Match the recorded pause policy, reset on restart, and seek explicitly. |

Authority identifies who decides the outcome. A local game may use its game clock as the authority.
Map timestamps into the same domain before subtraction. Record clock origins and changes in time scale.
For network play, validate input sequence and bound any rewind on the server.
Test pause during a draft, hitstop on the final combo tick, and resume after backgrounding.

### Input and quantization

1. Capture press and release edges in input callbacks or the render-loop input queue.
   Preserve event timestamp, action, sequence number, and attempt ID. Prefer device event time when available.
   Polling only the held state can miss a tap that begins and ends between physics ticks.
2. Drain eligible events in order once per simulation step. Retain future events across frames.
   One render can span zero or several physics steps. Never consume a press twice during catch-up.
   On restart drop stale edges. On resume discard menu inputs that would otherwise fire an attack.
3. Buffer for action eligibility separately from grading. Use the original mapped press time
   even when a queued action executes on a later tick. See [T06](interactions.md#t06).

For a prototype 100 ms perfect band, define `offset = pressTime - targetTime` in integer time units.
Use `[-50, +50) ms`. The lower edge qualifies and the upper edge falls outside.
Keep normal success available in the wider band. Quantization changes what the player can observe.

| Render rate | Frame interval | 100 ms in frame intervals | Duration if hard-coded to six frames |
| --- | ---: | ---: | ---: |
| 30 Hz | 33.33 ms | 3 | 200 ms |
| 60 Hz | 16.67 ms | 6 | 100 ms |
| 120 Hz | 8.33 ms | 12 | 50 ms |

- `AUTOMATED_TEST` — At 30/60/120 Hz, inject offsets `-51, -50, -49, 0, +49, +50, +51 ms`.
  Expect `out, in, in, in, in, out, out` for perfect. Shift the target between physics ticks,
  vary render phase, and deliver a −51 ms press inside the band after buffering. It stays outside.
- `RUNTIME_VERIFIED` — Capture actual press, cue onset, authoritative hit, and first visible response
  on the target device. Report observed polling resolution and lag separately from classification.
  A simulated timestamp test cannot establish the latency of a controller or display.

### Delta time, hitches, and cues

For smooth decay over seconds use `value *= exp(-k*dt)` with `k` in inverse seconds.
For a half-life of `H` seconds use `k = ln(2) / H`. For a hard expiry use a deadline on the chosen clock.
Clamp presentation dt to a documented maximum, for example `clamp(dt, 0, 0.05)` for visual easing.
A long stall must not buy extra match time. Check authoritative deadlines against elapsed clock time.
For fixed simulation, bound catch-up steps per frame and define how to retain or reconcile backlog.
Inject a hitch longer than the active attack. Resolve crossed event boundaries once in timestamp order.

Drive wind-up, active hitbox, and recovery from gameplay state. Let animation and audio read that state.
With Unity’s [Cull Completely](https://docs.unity3d.com/ScriptReference/AnimatorCullingMode.CullCompletely.html),
offscreen animation can stop and skip telegraph events. Move the attacker out of view during wind-up
and return during recovery. Verify the active interval and ensure a delayed event cannot hit twice.
If an attack can land from offscreen, provide a directional warning or defer that attack.

Pair a visible anticipation cue with sound. Test muted play and inject ~150 ms of Bluetooth audio latency
as a stress case. Measure actual output lag per device and offer calibration where timing matters.
Check the earliest readable cue against the last usable input time after display and input delays.

### Engine notes

- **Unity** — Queue input edges in callbacks or `Update`. Consume them in `FixedUpdate` for physics.
  Check the selected input update mode and keep UI timing independent of the simulation time scale.
- **Godot** — Collect actions in `_input` or `_unhandled_input` as appropriate. Apply movement in
  [`_physics_process`](https://docs.godotengine.org/en/stable/tutorials/scripting/idle_and_physics_processing.html).
  Check node process modes while the tree is paused.
- **Unreal** — Set [tick groups and prerequisites](https://dev.epicgames.com/documentation/en-us/unreal-engine/actor-ticking-in-unreal-engine)
  so a hit query observes the intended physics step. Compare predicted and authoritative event IDs.
- **Web** — Queue DOM input and use the [`requestAnimationFrame`](https://developer.mozilla.org/en-US/docs/Web/API/Window/requestAnimationFrame)
  (`rAF`) timestamp for presentation. Handle hidden tabs explicitly and rebase frame deltas on return.

## Reset Contract

### State lifetimes

Give each field one owner. Declare whether retry restores a snapshot, clears a value, or keeps it.
A checkpoint retry and starting a new run invalidate different sets of state.

| Lifetime | Typical state | Boundary |
| --- | --- | --- |
| Attempt | Input queue, velocity, temporary buffs, unbanked pot, pending hit events | Invalidate on every retry. Restore the checkpoint pose and controls. |
| Encounter | Arena gates, enemy roster, phase checkpoint, pending encounter offer | Restore declared encounter facts on retry. Retire on encounter exit. |
| Run | Build, banked score, route seed, run-scoped pity | Keep through checkpoint retries. Clear on new run. |
| Profile | Settings, unlocks, eligible personal best, cross-run guarantees | Keep across runs. Commit changes once per result ID. |
| External | Server match results, receipts, cloud writes in flight | Reconcile by durable operation ID. Local retry cannot reverse a confirmed write. |

1. Freeze new actions and capture the immutable result. Resolve competing bank, hit, and exit events in declared order.
2. Advance the attempt ID. Cancel timers, listeners, delayed effects, and queued spawns.
   Check the captured ID inside callbacks too, including completions already waiting for dispatch.
3. Restore the snapshot, rebuild derived stats, clear pooled entities, and restore camera and collision state.
   Reapply committed outcomes once. Publish the new attempt only after the spawn is safe and controls work.

### Rebuild stats from immutable values

Keep a declarative modifier stack keyed by source and lifetime. Rebuild on each boundary.
Use stable ordering and explicit caps. Repeatedly subtracting expired bonuses from a mutated base causes drift.

```text
base = immutableTemplate(character)
active = modifiers.where(ownerStillValid).uniqueBy(sourceID, stackID)
flat = base + sum(active.flatBonuses)
scaled = flat * product(active.factorsInStableOrder)
current = clamp(scaled, minimum, maximum)
```

Test taking a multiplier twice under distinct stack IDs, removing one, retrying, and starting a new run.
With no persistent modifiers the new run must reproduce the template exactly.

### Retry soak and state hash

- Run 50–100 retries from a fixed checkpoint. Alternate immediate retry, double press, pause,
  pending reward, projectile in flight, and expiry during reset. Include a full run restart.
- At the same pre-input tick, hash a canonical serialization of restored state sorted by stable IDs.
  Include transforms, effective stats, active timers, entity counts, and relevant RNG cursors.
  Compare against a clean restore from the same snapshot and committed facts.
- Exclude changing attempt IDs and wall timestamps from equality. Assert ID advancement separately.
  Diff the first mismatched fields, check for accumulating listeners, and verify exactly one committed payout.
  Advance past old expiry deadlines to catch callbacks that a snapshot alone would miss.

### Randomness, records, and propagation

- **RNG** — Derive independent streams for layouts, offers, loot, and cosmetic effects.
  Persist the outstanding offer ID and choices together with the post-draw cursor before display.
  Commit selection, reward, pity change, and resolution ID together. Retry an interrupted transaction by ID.
  A canceled reveal cannot reroll a choice or count as another miss. Check [T14](interactions.md#t14)
  by varying cosmetic draws and reloading on each side of a commit.
- **Ghosts** — Sample poses at 20 Hz of replay time. Interpolate position with lerp and rotation with slerp.
  Compare crossing times at equivalent lap and spline progress, falling back to shared checkpoint splits
  on branches. Reject incompatible level-version hashes and assisted records. See [M16](failure-and-replay.md#m16--race-your-ghost).
- **System reactions** — Track root event, parent, depth, rule, and target. Deduplicate cycles per root.
  Set a recursion cap and a per-frame propagation budget shared across sources, plus a bounded queue.
  For a prototype, try depth 8 and 128 reactions per frame, then profile the worst legal chain.
  Defer excess work in stable order, retaining provenance across frames. Define a deterministic overflow rule.
  Clear queued attempt work on reset. Test both cycles and fan-out under [T08](interactions.md#t08).

## Playtest Protocol

### One change per comparison

1. **Hypothesis** — Describe a decision and a predicted observation before editing.
   For example, players miss the first jump after retry because the summary covers the landing.
2. **One change** — Move the summary away from the landing. Hold checkpoint, physics, seed, and timing fixed.
   Compare baseline and variant. Alternate order across players to reduce practice effects.
3. **Non-leading observation** — Give a goal such as “Reach the next platform.”
   Watch the first input, hesitation, and correction without directing attention to the overlay.
   Afterwards ask “What happened there?” and “What would you try next?”
4. **Rejection condition** — Set this before testing. Reject the explanation if players already saw the
   landing and still miss for the same reason after the move. If evidence is mixed, describe the uncertainty.

Record build, input method, frame rate, settings, prior experience, and opportunities to encounter the change.
Keep observations and interpretation separate. A player may retry because the exit is hard to find.
Never infer fun, fairness, or readability from playtime or retry count alone.
Use local notes or existing consented instrumentation. Add no analytics SDK by default.

### Accessibility defaults

- Offer assistive timing, adjustable windows or slower practice, and a usable ordinary action.
  Explain record eligibility before the run. Keep presentation preferences independent of competitive assistance.
- Encode counters with shape plus color and labels. Test in grayscale and at the smallest supported size.
- Pair visual and audio warnings. Test with sound muted, delayed audio, and competing action sounds.
  Cap simultaneous voices and reserve priority for critical warnings.
- Provide reduce-flash mode with steady symbols. Limit the combined output even at default settings.
  For [WCAG 2.3.1](https://www.w3.org/WAI/WCAG22/Understanding/three-flashes-or-below-threshold.html),
  use the conservative frequency rule of at most three flashes in any rolling second.
  The alternative requires assessing general and red flash thresholds. Inspect the composited capture
  under [T16](interactions.md#t16) before exposing testers to stacked effects.

### Report only evidence obtained

Use `STATIC_ONLY` for inspection, `AUTOMATED_TEST` for executed checks, and `RUNTIME_VERIFIED` for behavior
observed in a running build. Include the tested conditions and failures. Use `PLAYTEST_OBSERVED` for specific
human observations and `PLAYTEST_REQUIRED` for unresolved experience claims, even when timing tests pass.
