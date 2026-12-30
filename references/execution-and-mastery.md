# Execution and Mastery (`M03`, `M04`, `M07`, `M09`)

Load this file when combat or action loops feel mashy, unreadable, unfair, or dominated by one move. Every number below is a Gogna starting example, a labeled starting value, or an illustration, never an acceptance target.

---

### M03 — The Combo Meter

- **Player promise:** When I keep the pressure on, my streak looks and sounds different from isolated hits.
- **Fit / Avoid:** **Fits:** action, character-action, rhythm, arcade score-attack, skating and trick chains. **Avoid:** contemplative stealth, cozy exploration, turn-based tactics, or levels with frequent mandatory pauses between targets.
- **Source starting point:** Gogna starting example: a 2 s countdown timer refilled on each qualifying hit while raising a multiplier, paired with escalating audiovisual feedback (larger numbers, brighter emphasis, rising hit pitch). The card plots a sawtooth curve climbing across multipliers (`×1`, `×2`, `×3`, `×4`) that drops to zero when the timer runs dry.
- **Build and tune:**
  1. Define the qualifying hit set (melee, projectiles, parries, environmental hits) and exclude zero-risk targets such as invulnerable props or defeated bodies.
  2. Stop single-move loops from both climbing and coasting: apply repeat-move diminishing returns or a move-variety check (heuristic starting value: track recent move IDs over a ~3 s window) so repeating one input neither raises rank nor refreshes an active max-rank timer indefinitely.
  3. Store a deadline on the game clock for hard expiry, or pair `exp(-k * dt)` smooth decay with an explicit expiry threshold. Freeze during pause/draft and declare whether hitstop freezes the timer ([time domains](runtime-and-playtest.md#time-domains)).
  4. Cap audiovisual escalation (heuristic starting value: step hit pitch along a scale and cap at +1 octave; enforce voice and flash limits) and pair sound with clear visual state.
- **Failure signals:** Paraphrased classic mistake: a single repeated move keeps the streak alive indefinitely. Watch for combos dying during forced cutscenes, traversal gaps, or rest zones, and players skipping exploration or defense solely to protect a multiplier.
- **Interactions:** Check [T01](interactions.md#t01) (rest zones), [T02](interactions.md#t02) (pause/draft clocks), [T03](interactions.md#t03) (waiting for telegraphs), [T04](interactions.md#t04) (multiplier stacking with M04), and [T16](interactions.md#t16) (flash and audio caps). Pairs with `M02` (banking a streak into permanent score).
- **Verify:**
  - `AUTOMATED_TEST`: Combo expires on the same simulation tick at 30/60/120 Hz render rates; repeating one move ID from both rank 1 and max rank fails to sustain the streak past its cap; decay obeys the declared pause and hitstop policies; stacked flashes stay ≤3 in any rolling second ([T16](interactions.md#t16)).
  - `RUNTIME_VERIFIED`: Audio voice count stays bounded during rapid multi-hit bursts.
  - `PLAYTEST_REQUIRED`: Escalation feels exciting rather than fatiguing, and enemy spacing allows skilled continuity without rushing exploration ([playtest protocol](runtime-and-playtest.md#playtest-protocol)).
- **Precedent:** *Devil May Cry* — style rank climbs with move variety and drops when hit, turning offense into expressive play.

---

### M04 — Perfect Timing

- **Player promise:** When I hit the exact peak moment, my ordinary action pays off visibly and audibly without punishing beginners who miss the tight band.
- **Fit / Avoid:** **Fits:** parries, active reloads, rhythm actions, dodges, charged strikes, sports swings. **Avoid:** high-latency network games without client-side prediction and server-validated press timestamps, pure strategic games where reflex checks undermine planning, or actions lacking a clear anticipation cue.
- **Source starting point:** Gogna starting example: an 80–120 ms perfect window (Gogna's prompt uses 100 ms) inside a wider normal-success window (`Nothing | 1× | 3× | 1× | Nothing`), celebrated with a distinct flash, sound, and bonus while normal timing still works for beginners.
- **Build and tune:**
  1. Ship a reliable normal-success window first so beginners succeed without hitting the perfect band.
  2. Anchor the window to a single authoritative timeline (prototype 100 ms band: `-50 ms <= pressTime - targetTime < +50 ms`) and evaluate in time, never render frames ([time domains](runtime-and-playtest.md#time-domains)).
  3. Pair a readable visual anticipation cue with audio so muted players and delayed audio setups (inject ~150 ms as a Bluetooth stress case; measure per device) stay viable; offer calibration or timing assist where the genre permits.
  4. Give early and late misses distinct labels or cues so players immediately know which way to adjust.
- **Failure signals:** Paraphrased classic mistake: hiding or drifting the cue so players guess blindly. Watch for players abandoning normal-timing attacks, clears requiring perfect hits, players unable to tell early from late misses, or buffered early presses graded on execution time instead of `pressTime`.
- **Interactions:** Check [T04](interactions.md#t04) (combo multiplier stacking), [T06](interactions.md#t06) (input buffer `pressTime` and telegraph sync), and [T16](interactions.md#t16) (flash safety). Pairs with `M09` (enemy wind-up supplies the readable cue).
- **Verify:**
  - `AUTOMATED_TEST`: Offsets `-51, -50, -49, 0, +49, +50, +51 ms` classify `out, in, in, in, in, out, out` at 30/60/120 Hz; a buffered press is graded by its original `pressTime` (so a `-40 ms` buffered press scores perfect while a `-51 ms` buffered press stays outside perfect).
  - `RUNTIME_VERIFIED`: Capture press, cue onset, authoritative hit, and first visible response on target hardware; report measured offsets and device lag separately ([time domains](runtime-and-playtest.md#time-domains)).
  - `PLAYTEST_REQUIRED`: Beginners succeed with normal timing and can tell after a miss whether they pressed early or late ([playtest protocol](runtime-and-playtest.md#playtest-protocol)).
- **Precedent:** *Sekiro* — deflecting just before impact breaks enemy posture, while holding block still protects learners.

---

### M07 — Hard Counters

- **Player promise:** When I read the enemy mix and switch approaches, I turn a tough matchup into a clear advantage without any single kit solving every fight.
- **Fit / Avoid:** **Fits:** tactical RPGs, RTS and autobattlers, action combat with weapon or stance switching, class-based arenas. **Avoid:** pure expression sandboxes built around one signature kit, or encounters where switching costs more than brute-forcing.
- **Source starting point:** Gogna starting example: a closed three-type loop (`Fast` closes in on `Ranged` → `Ranged` outranges `Heavy` → `Heavy` survives `Fast`), marked clearly by shape and color, spawned in mixed groups so one tool never solves every fight.
- **Build and tune:**
  1. Give each of the three archetypes an unmistakable silhouette, motion profile, and label—never rely on hue alone.
  2. Set counter advantage high enough to reward switching while leaving skilled positioning or defense viable in an unfavorable matchup (heuristic starting value: ~1.3×–1.6× effectiveness rather than near-immunity).
  3. Spawn mixed groups once each archetype is introduced solo; single-type rooms collapse into a solved check.
  4. Verify that switching weapons, stances, or targets takes less time than pushing through the mismatch.
- **Failure signals:** Paraphrased classic mistake: matchups decided before the fight starts. Watch for players brute-forcing with one highest-DPS kit because switching is slow, or misreading enemy roles in dense crowds.
- **Interactions:** Check [T07](interactions.md#t07) (random drafts or synergies breaking counter coverage). Pairs with `M08` (spending shared resource to answer a bad matchup) and `M09` (distinct attack silhouettes reinforce enemy roles).
- **Verify:**
  - `AUTOMATED_TEST`: No single loadout wins every mixed encounter in headless simulation; every legal build keeps at least one viable counter or escape path.
  - `RUNTIME_VERIFIED`: Each enemy type keeps a distinct silhouette and label with color removed (grayscale capture at gameplay camera distance).
  - `PLAYTEST_REQUIRED`: Players tell the types apart in live crowds and swap tactics deliberately rather than feeling locked out by pre-fight picks ([playtest protocol](runtime-and-playtest.md#playtest-protocol)).
- **Precedent:** *Pokémon* — the Water/Fire/Grass triangle teaches readable matchup switching without turning every disadvantage into an automatic loss.

---

### M09 — Telegraphed Danger

- **Player promise:** Every hit I take is something I saw coming and know how to answer next time.
- **Fit / Avoid:** **Fits:** nearly all real-time action, boss fights, stealth hazards, and turn-based intent previews. **Avoid:** authored jump-scare horror beats where surprise is the goal (keep those non-fatal or clearly scoped).
- **Source starting point:** Gogna starting example: a three-part attack timeline—clear pose and sound wind-up (~0.6 s), fast active strike (~0.1 s), and punishable recovery (~0.8 s)—where each part tells the player whether to read/dodge, survive, or counterattack.
- **Build and tune:**
  1. Until players have learned both attacks, give attacks needing opposite responses distinct poses and sounds from the first wind-up frame.
  2. Keep wind-up above human reaction time plus system latency (heuristic starting value: ≥250 ms + measured display/input lag for reactable threats) and leave enough recovery for the player's counterattack to land.
  3. Drive wind-up, active hitbox, and recovery from one authoritative gameplay state machine—never animation events that off-screen culling can skip ([time domains](runtime-and-playtest.md#time-domains)).
  4. Prevent unfair off-screen ambushes via camera framing, directional edge warnings, or an off-screen attack token limiter.
- **Failure signals:** Paraphrased classic mistake: reusing one wind-up for two different attacks before players can tell them apart. Watch for players calling hits "random", active hitboxes persisting into recovery, or overlapping enemies creating undodgeable hits.
- **Interactions:** Check [T03](interactions.md#t03) (telegraph duration vs combo decay) and [T06](interactions.md#t06) (telegraph cue sync with M04 timing window). Pairs with `M04` (readable cue for perfect timing) and `M14` (fast retry right after learning the tell).
- **Verify:**
  - `AUTOMATED_TEST`: Attack state machine traverses `WindUp -> Active -> Recovery -> Idle` strictly; active hitbox never enables during WindUp or Recovery even with animator culled; a hitch longer than Active resolves the strike once, not twice.
  - `RUNTIME_VERIFIED`: Recorded frame overlay confirms cue onset precedes the active hitbox within one render interval of the declared wind-up across 30/60/120 Hz.
  - `PLAYTEST_REQUIRED`: After taking a hit, players accurately name which attack hit them and change their response on the next attempt ([playtest protocol](runtime-and-playtest.md#playtest-protocol)).
- **Precedent:** *Punch-Out!!* — every opponent advertises each punch with a distinct visual and audio tell, turning defeat into immediate pattern learning.
