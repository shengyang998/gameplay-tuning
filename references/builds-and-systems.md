# Builds and Systems (`M05`, `M06`, `M19`, `M20`)

Load this file when runs feel identical, upgrades are flat number bumps, the world feels linear, or only the designer's intended solution works. Every number below is a Gogna starting example, a prototype or heuristic starting value, or an illustration, never an acceptance target. `M05+M06` is one of the coupled pairs that may count as a single experiment under the addition cap.

---

### M05 — Pick One of Three

- **Player promise:** Every few minutes I make a choice that changes how I play, so this run becomes mine.
- **Fit / Avoid:**
  - **Fits:** roguelites and roguelikes, run-based deckbuilders, survivor-likes, wave shooters, any loop where a build resets between runs.
  - **Avoid:** cozy, narrative, or flow-state games where a popup every few actions breaks the mood; persistent-progression games where the choice is really a skill tree; any project that is adding it only because other indie games have it. Grafted on by reflex, it becomes choice fatigue.
- **Source starting point:** Gogna starting example: when a level ends, freeze play and offer a random set of 3 upgrades from which the player takes 1. Every option alters how the player acts, and the 3 come from 3 distinct categories. The reasoning: a small offer keeps things moving (a longer list slows the game), behavior changes beat stat increases, and the action waits while the player decides.
- **Build and tune:**
  1. Audit the pool before building the screen. Classify each upgrade as behavior-changing (new trigger, new verb, changed targeting) or a flat bump. If most are bumps, `TUNE` the pool first; a new offer screen will not fix it.
  2. Generate offers with rules: no duplicates, all 3 options from distinct categories, and at least one option the current build can use. Keep at least 3 categories with eligible upgrades in the pool so the rule can always be met.
  3. Pause on an explicit gameplay clock so timers and buffs do not drain during the choice ([time domains](runtime-and-playtest.md#time-domains)).
  4. Store the offer as state. Retry, reload, and alt-tab must show the same three options unless rerolling is a deliberate, visible feature.
  5. Set cadence from session length, not habit. Starting value: one offer per level or major encounter; slow it down if playtesters start picking without reading.
- **Failure signals:** The paraphrased classic mistake: one option that is always best, so the choice is not real. Watch for:
  - Any option picked well above the 33% baseline when offered (heuristic starting value: above about 60% warrants a look).
  - Median decision time dropping toward zero as players click through.
  - Two options from the same category in one offer, or the same upgrade offered twice.
  - Offers changing after a retry or reload.
- **Interactions:** [T02](interactions.md#t02) (paused menu draining unscaled timers), [T07](interactions.md#t07) (random offers leaving no viable counter, or one pick dominating), [T14](interactions.md#t14) (offers rerolled on retry). Pairs with `M06`: tags are what make three options feel different rather than three sizes of the same thing.
- **Verify:**
  - `AUTOMATED_TEST`: Over 100,000 seeded offers, no offer contains a duplicate and every offer's 3 options come from 3 distinct categories; offers persist across retry per the [reset contract](runtime-and-playtest.md#reset-contract); gameplay timers do not advance while the menu is open.
  - `RUNTIME_VERIFIED`: Telemetry records offered and picked IDs, so pick rate per offer is measurable.
  - `PLAYTEST_REQUIRED`: Players hesitate on some offers and can explain a pick in terms of their build ([playtest protocol](runtime-and-playtest.md#playtest-protocol)).
- **Precedent:** *Slay the Spire* — a choice of three cards after each fight, with the option to skip, shapes every deck differently.

---

### M06 — Synergy

- **Player promise:** Two things that looked weak on their own did something absurd together, and I found it myself.
- **Fit / Avoid:**
  - **Fits:** run-based builders, deckbuilders, autobattlers, single-player action RPGs, any game with a pool of upgrades or items to combine.
  - **Avoid:** competitive PvP where a broken combo ruins the match for the other player (cap it or keep it out of ranked); games with too few items for combinations to emerge.
- **Source starting point:** Gogna starting example: attach 1 or 2 tags to each upgrade, have at least 1 in 3 upgrades respond to tags carried by other items, and let certain effects scale multiplicatively rather than purely additively. The reasoning: label every item (fire, oil, coins, speed), let items respond to those labels, and permit a handful of combinations to run out of control.
- **Build and tune:**
  1. Keep the tag vocabulary small enough to learn. Prototype starting value: about 6 to 10 tags, one or two per item, each tag shown on the item.
  2. Write reactions as rules over tags ("fire does more to oily targets"), never as named item pairs. Rules scale as the pool grows; pairs do not.
  3. Declare the stacking order once: flat additions, then additive percentages, then multipliers. Say whether multipliers compound and where caps apply.
  4. Allow a small number of combinations to explode, but make them take assembly (several picks, some luck, some skill), so the payoff feels earned.
  5. Guard the math: very large values must not overflow, turn into `NaN`, or break the UI. Event chains need a recursion cap and a per-frame budget.
- **Failure signals:** The paraphrased classic mistake: balancing until nothing can ever be overpowered, which removes the reason to experiment. Watch for:
  - Every build converging on one tag (pick rates collapse to one family).
  - Players unable to tell which items interact because tags are hidden.
  - Frame hitches or hangs when chains trigger each other.
  - Damage numbers that stop fitting on screen or wrap to negative.
- **Interactions:** [T04](interactions.md#t04) (stacked multipliers need a declared order and caps), [T07](interactions.md#t07) (a dominant synergy erases counterplay), [T08](interactions.md#t08) (recursive chains need event provenance, a recursion cap, and a propagation budget). Pairs with `M05` (offers that surface tags) and `M20` (tags as global rules).
- **Verify:**
  - `AUTOMATED_TEST`: A fuzz test of random max-stack builds produces no overflow, `NaN`, or unbounded loop; the stacking order matches the spec on a fixed example; every chain terminates within the budget.
  - `RUNTIME_VERIFIED`: Frame time stays within budget during the worst chain found by the fuzz test.
  - `PLAYTEST_REQUIRED`: Players describe at least one combination they discovered, and win rates do not collapse onto one archetype ([playtest protocol](runtime-and-playtest.md#playtest-protocol)).
- **Precedent:** *Balatro* — some jokers add and others multiply, so ordering and combination turn small cards into huge scores.

---

### M19 — Tools That Open the World

- **Player promise:** I remember a place I could not reach. When I get the right tool, I know exactly where to go, and the tool is fun everywhere else too.
- **Fit / Avoid:**
  - **Fits:** metroidvanias, Zelda-likes, open zones with gated regions, 3D platformers with hub worlds.
  - **Avoid:** strictly linear levels with no return; roguelites without a persistent map, unless the gates live inside a single run.
- **Source starting point:** Gogna starting example: put 3 visible but unreachable spots in the world, then hand over a single traversal ability that unlocks all of them and still earns its keep in ordinary play. The reasoning: reveal each blocked spot early, give an ability instead of a key, and route the player back to it soon afterward.
- **Build and tune:**
  1. For each tool, list its gates (starting value: at least three) and its uses outside gates (movement, combat, puzzles). If it has no use outside gates, it is a key; `REWORK` it.
  2. Show each gate before the tool exists, in a spot that is easy to remember or that the map marks.
  3. Put the first gate payoff close to where the tool is gained so the player feels the change immediately.
  4. Build the reachability graph: regions, gates, tools, required triggers. Check every allowed acquisition order, including sequence breaks you intend to keep.
- **Failure signals:** The paraphrased classic mistake: a tool that opens one door and is never used again. Watch for:
  - Tool use falling to near zero outside gates.
  - Players not returning to seen gates without a map marker or prompt.
  - Long empty backtracking walks between a new tool and its gates.
  - Sequence breaks that skip a required trigger and softlock the game.
- **Interactions:** [T15](interactions.md#t15) (tools skipping mandatory triggers or breaking ghosts; allow sequence breaks only when they cannot softlock), [T13](interactions.md#t13) (a single global progress percentage misleads in a branching map). Pairs with `M17` (a tool reveals a shortcut) and `M20` (a tool that interacts with global rules gains uses for free).
- **Verify:**
  - `AUTOMATED_TEST`: A graph search over all allowed acquisition orders reaches every required trigger and the ending; no reachable state is a softlock.
  - `RUNTIME_VERIFIED`: Telemetry counts tool uses per context (gate vs non-gate) per session.
  - `PLAYTEST_REQUIRED`: After gaining the tool, players head to a remembered gate unprompted and keep using the tool in ordinary play ([playtest protocol](runtime-and-playtest.md#playtest-protocol)).
- **Precedent:** *Metroid* — the Morph Ball turns gaps you passed earlier into new paths.

---

### M20 — Systems That Collide

- **Player promise:** The world follows rules I can learn, so I can solve problems in ways nobody planned.
- **Fit / Avoid:**
  - **Fits:** open-world sandboxes, immersive sims, physics puzzles, survival crafting, systemic roguelikes.
  - **Avoid:** tightly authored puzzles with one intended answer, competitive modes where an emergent exploit decides matches, or projects without time to test interactions.
- **Source starting point:** Gogna starting example: world-wide element rules (flame consumes grass, gusts carry flame further, water extinguishes it) that hold for every object, the player, and enemies alike. The reasoning: author rules rather than scripts, link each new element to 2 or more existing ones, and keep exploits that are enjoyable and wrong nobody.
- **Build and tune:**
  1. Keep an interaction matrix of elements against materials. Every cell has a defined outcome, including an explicit "nothing happens".
  2. Apply each rule everywhere, including the player and enemies. A special case that only works in one room is a script, and it teaches players the rules lie.
  3. Before adding an element, connect it to at least two existing ones. If it touches nothing, `CUT` it or wait.
  4. Bound propagation: a per-frame budget, a cap on chain depth, and deterministic order so outcomes replay the same way.
  5. Teach each rule once in a safe place before it matters.
  6. Classify each emergent outcome before deciding to keep or fix it (bounded emergence):

     | Emergent outcome | Verdict | Action |
     | --- | --- | --- |
     | Clever, takes setup or skill, harms nobody | `KEEP` | It is a feature; consider acknowledging it |
     | Trivializes an encounter but needs effort | `KEEP` or `TUNE` | Keep it; raise its cost only if it replaces all other play |
     | Zero-effort loop that repeats forever (infinite resource) | `TUNE` | Add a cost, diminishing returns, or a cap |
     | Destroys a required object or trigger (softlock) | `REWORK` | Make required objects immune or provide a recovery path |
     | Hang, crash, or unbounded spread | `REWORK` | Enforce the propagation budget and recursion cap |
     | Hurts other players (griefing, economy, ranked) | `TUNE` or `REWORK` | Limit it in shared modes only |
     | Breaks ghost or leaderboard comparison | `KEEP` | Put it in its own category |

- **Failure signals:** The paraphrased classic mistake: blocking every clever solution so only the designer's works. Watch for:
  - Invisible walls or "it doesn't work here" exceptions to stated rules.
  - Players stopping experiments after a rule fails once.
  - Frame spikes or hangs when fire, wind, and fuel meet at scale.
  - Required objects destroyed by spreading effects.
- **Interactions:** [T08](interactions.md#t08) (chains need event provenance, recursion caps, and a propagation budget), [T15](interactions.md#t15) (emergent sequence breaks must not skip required triggers). Pairs with `M06` (tags as elements) and `M19` (tools that use the rules).
- **Verify:**
  - `AUTOMATED_TEST`: Every matrix cell has a test; a seeded worst case (fire and wind across a map full of grass) terminates within the budget; every required object either survives every element or, when destroyed, has a verified recovery path (respawn or alternate trigger) that keeps the game completable with no softlock; replays of the same seed match.
  - `RUNTIME_VERIFIED`: Frame time stays within budget during the worst case on the lowest supported hardware.
  - `PLAYTEST_REQUIRED`: Count solutions players invent that are not on the designer's list, and whether they try a rule again after it fails ([playtest protocol](runtime-and-playtest.md#playtest-protocol)).
- **Precedent:** *Breath of the Wild* — burning grass makes an updraft that lifts the paraglider, a result of rules rather than a script.
