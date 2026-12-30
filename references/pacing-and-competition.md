# Pacing and Competition (`M10`, `M11`, `M12`, `M18`)

Load this file when sessions feel monotonous, exhausting, decided too early, or stalled by passive play. Every number below is a Gogna starting example, a labeled starting value, or an illustration, never an acceptance target.

---

### M10 — The Power Spike

- **Player promise:** Surviving sustained pressure earns me a brief, unmistakable role reversal before vulnerability returns.
- **Fit / Avoid:** **Fits:** arcade chase games, action roguelites, arena shooters, wave survival, racing boosts. **Avoid:** grounded survival horror where feeling unstoppable breaks tone, or tactical puzzles where invincibility bypasses the puzzle.
- **Source starting point:** Gogna starting example: a rare power-up granting ~10 s of unstoppable momentum, flipping enemies from pursuers to fleeing targets, shifting the music, and flashing a warning during the final 3 s. The card plots a low hunted baseline, a short hunter spike, and a return to being hunted; the spike feels dramatic only because the baseline stays low.
- **Build and tune:**
  1. Establish genuine vulnerability and enemy pressure before introducing the first spike; without contrast, empowerment feels like default speed.
  2. Switch AI behavior (chase → flee or stagger), audio, and visuals on the same simulation tick so the role flip stays synchronized.
  3. Warn clearly before expiry (Gogna starting example: final 3 s audio and visual countdown) and declare a brief post-expiry grace window or enemy re-aggro delay so contact on the expiry tick does not deal instant damage.
  4. Keep uptime scarce (heuristic starting value: ≤10–15% of active play time) and scope the expiry timer to the active attempt and buff ID ([reset contract](runtime-and-playtest.md#reset-contract)).
- **Failure signals:** Paraphrased classic mistake: handing out spikes so often that being strong feels ordinary. Watch for damage applied within the post-expiry grace window, stale expiry callbacks canceling a new attempt's buff, or spikes spawning in empty rest rooms.
- **Interactions:** Check [T02](interactions.md#t02) (pause/draft clock domain), [T09](interactions.md#t09) (breaking M08 scarcity), [T10](interactions.md#t10) (stale expiry after retry, wasted in rest, or deciding final zone), and [T16](interactions.md#t16) (last-3 s flash rate limit). Pairs with `M18` (scheduled during peak pressure).
- **Verify:**
  - `AUTOMATED_TEST`: AI transitions `Chase -> Flee -> Chase` with warning at declared remaining time; a fresh buff after retry survives the previous attempt's expiry deadline ([T10](interactions.md#t10)); no damage applies before the declared post-expiry grace ends; empowered duty cycle stays within the configured cap.
  - `RUNTIME_VERIFIED`: AI state, audio swap, and visual flip trigger on the same simulation tick at 30/60/120 Hz.
  - `PLAYTEST_REQUIRED`: Players shift visibly from evasive to aggressive play on pickup and disengage cleanly once the warning starts ([playtest protocol](runtime-and-playtest.md#playtest-protocol)).
- **Precedent:** *Pac-Man* — one Power Pellet turns the hunted player into the hunter of fleeing ghosts until they flash a warning.

---

### M11 — The Comeback

- **Player promise:** Falling behind hurts, yet sharp play can still pull me back into contention without cheating the leader.
- **Fit / Avoid:** **Fits:** party racers, casual/social multiplayer, brawlers, multi-round arcade matches. **Avoid:** ranked competitive ladders, pure time-trials, or modes where asymmetric assistance destroys competitive legitimacy.
- **Source starting point:** Gogna starting example: scale item or opportunity quality with the measured gap to the leader (distance, score, or lives), hand out a chance that still takes skill rather than a guaranteed win, and turn help off once the race is close.
- **Build and tune:**
  1. Measure true progress gap (spline distance, score deficit, or round deficit) and never throttle the leader secretly.
  2. Grant *skill-requiring opportunities* (boosts, tactical tools, shortcuts) rather than guaranteed position swaps.
  3. Use a smooth, capped assistance curve that is non-increasing as the gap shrinks and reaches `0` at or below a declared gap `g0 > 0`.
  4. In multiplayer, compute comeback rolls server-authoritatively and exclude assisted sessions from pure skill leaderboards and personal-best ghosts.
- **Failure signals:** Watch for **sandbagging** (skilled players deliberately trailing before item gates to farm superior items) or trailing players winning without execution.
- **Rule 0 (ethics):** Answer `REFUSE` to secret leader nerfs, outcome rigging designed to sell items, or hidden handicap math.
- **Interactions:** Check [T09](interactions.md#t09) (do not hand out free M08 shared resource) and [T11](interactions.md#t11) (sandbagging exploit and ghost/leaderboard contamination). When paired with `M12`, run the 5-question conflict check in [interactions.md](interactions.md) to verify comeback help arrives early enough to reach safety.
- **Verify:**
  - `AUTOMATED_TEST`: On identical seeds with matched-skill bots, an "always try" policy beats an "intentionally trail/sandbag" policy ([T11](interactions.md#t11)); assistance is non-increasing as the gap shrinks and equals `0` for `gap <= g0`.
  - `RUNTIME_VERIFIED`: Assisted sessions are excluded from competitive ghosts and pure time-trial records.
  - `PLAYTEST_REQUIRED`: Leading players perceive losses as earned plays rather than hidden handicapping, while trailing players stay engaged ([playtest protocol](runtime-and-playtest.md#playtest-protocol)).
- **Precedent:** *Mario Kart* — position-based item odds give trailing racers stronger items while requiring skilled use to recover.

---

### M12 — The Closing Space

- **Player promise:** Every match builds naturally from open exploration into a decisive finale with no endless stalling.
- **Fit / Avoid:** **Fits:** battle royales, arena survival, extraction finales, multiplayer brawlers, anti-camping skirmishes. **Avoid:** contemplative exploration, Metroidvanias (`M19`), puzzle games, or cozy sandboxes where forced relocation breaks curiosity.
- **Source starting point:** Gogna starting example: a safe zone shrinking across ~5 steps (wide start to explore → mid-match contact → chaotic tiny finale), showing the next zone on the map ~30 s early and raising outside damage with each step.
- **Build and tune:**
  1. Give the opening phase genuine time for exploration, looting, or setup before the first move.
  2. Announce every next safe zone clearly on both world cues and minimap well before contraction begins.
  3. Use straight-line `dist / speed` only for rough screening; validate full **traversable reachability** against the moving boundary at every waypoint along the route at the slowest supported movement speed ([T12](interactions.md#t12)).
  4. Escalate outside damage across steps so early mistiming costs resources while late camping becomes untenable.
- **Failure signals:** Paraphrased classic mistake: closing so fast that players die to the boundary rather than to opponents. Watch for random circle shifts trapping players behind walls or cliffs, or early phases stalling without contact.
- **Interactions:** Check [T10](interactions.md#t10) (power spike swinging the tiny final zone) and [T12](interactions.md#t12) (traversable reachability and preventing "rest" from becoming a forced sprint). When paired with `M11`, use the 5-question check in [interactions.md](interactions.md) so comeback assistance is not nullified by an unreachable zone.
- **Verify:**
  - `AUTOMATED_TEST`: From every valid spawn or outer-ring point, the traversable arrival time at the slowest supported movement speed precedes the moving boundary's arrival at every waypoint along the route by at least the declared margin (acceptance); outside damage ticks on authoritative time ([time domains](runtime-and-playtest.md#time-domains)).
  - `RUNTIME_VERIFIED`: Map preview, world boundary visual, and damage volume align within declared spatial tolerance; zone share of eliminations stays ≤ declared target (acceptance).
  - `PLAYTEST_REQUIRED`: Endgame feels tense rather than hopeless, and players die primarily to encounters rather than unreadable traversal traps ([playtest protocol](runtime-and-playtest.md#playtest-protocol)).
- **Precedent:** *Fortnite* — staged storm circles funnel an open island into escalating contact with advance map warnings.

---

### M18 — Tension and Release

- **Player promise:** Quiet valleys give me room to breathe so every rising peak lands harder than the last.
- **Fit / Avoid:** **Fits:** campaign levels, co-op survival, horror, action-adventure, boss gauntlets, run-based games. **Avoid:** ultra-short 30 s micro-arcade loops where recovery happens between runs rather than inside one.
- **Source starting point:** Gogna starting example: sketch the level's tension curve first—alternating rising peaks (`Fight` → `Bigger fight` → `Boss`) with genuine rest stretches (~20–30 s with no enemies, calmer music, and space to look around), saving the highest peak for last.
- **Build and tune:**
  1. Plot the intended intensity arc (peaks, valleys, climax) before placing enemy spawners or encounter triggers.
  2. Make rest valleys genuinely safe: zero hidden threats, softer audio, clear sightlines, and no decaying timer punishing players for pausing.
  3. Differentiate successive peaks by encounter mix or arena layout rather than larger HP pools—and cut overlong fights before adding extra waves.
  4. Use rest stretches for optional preparation (healing, loadout checks, story beats) without forcing rushed menu work.
- **Failure signals:** Paraphrased classic mistake: uninterrupted action turns into noise (Gogna's common mistake notes fatigue after ~5 min). Watch for players stopping reacting differently to later peaks, fights that outstay their welcome, or "rest" rooms that kill active combos, force sprinting, or ambush the player.
- **Interactions:** Check [T01](interactions.md#t01) (rest killing M03 combo), [T05](interactions.md#t05) (banking M02 before forced transitions), [T10](interactions.md#t10) (don't waste M10 spikes in rest rooms), and [T12](interactions.md#t12) (closing space overriding rest).
- **Verify:**
  - `AUTOMATED_TEST`: Dynamic director or encounter script enforces the declared quiet window after high-intensity events, spawns zero threats in rest states, and entering rest one tick before combo expiry yields the promised settle or freeze result exactly once ([T01](interactions.md#t01)).
  - `RUNTIME_VERIFIED`: Active timers obey the declared rest-zone policy with zero unintended expiration during quiet segments.
  - `PLAYTEST_REQUIRED`: Players visibly relax during valleys (reloading, scouting) and respond more sharply to later peaks than in a flat constant-action baseline ([playtest protocol](runtime-and-playtest.md#playtest-protocol)).
- **Precedent:** *Left 4 Dead* — the AI Director alternates intense hordes with quiet stretches so every crescendo hits fresh.
