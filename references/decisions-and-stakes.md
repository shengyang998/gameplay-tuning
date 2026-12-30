# Decisions and Stakes (`M01`, `M02`, `M08`, `M15`)

Load this file when play lacks tension, the safe option always wins, a resource never forces a choice, or rewards feel flat. Every number below is a Gogna starting example, a prototype or heuristic starting value, or an illustration, never an acceptance target. Rule 0 in `SKILL.md` applies to all four cards, and most strictly to `M15`.

---

### M01 — Risk and Reward

- **Player promise:** I can see the danger, I choose to go near it anyway, and when I make it the payoff is clearly bigger than playing safe.
- **Fit / Avoid:**
  - **Fits:** racing lines, arcade score attack, platformer side paths, stealth with optional loud routes, extraction loops, close-call boost mechanics.
  - **Avoid:** games where failure is slow and expensive (a long walk back turns every risk into a chore), or contexts where the risky option is the only route forward and so is not a choice.
- **Source starting point:** Gogna starting example: wherever a secure path exists, offer a dangerous alternative that is quicker and pays roughly 3x, and show its hazard before the decision locks in. Structurally the card is a fork, with one slow, secure branch and one quick branch whose prize sits beside the hazard.
- **Build and tune:**
  1. Ship the safe option first and make it fully viable. It is the baseline the risk is measured against.
  2. Put the prize physically or temporally next to the danger, and show both before the commit point. A hazard revealed after the commit is a trap.
  3. Compare reward per second, not raw reward. Illustration: safe pays 100 in 10 s (10 pts/s). Risky pays 300 in 8 s, but a failure forfeits the prize and costs 4 s of recovery. The risky rate is `300 * s / (8 + 4 * (1 - s))` for success rate `s`:
     - `s = 25%`: 75 / 11 s = **6.82 pts/s** (worse than safe).
     - `s = 80%`: 240 / 8.8 s = **27.27 pts/s** (2.7x safe).
     - Break-even is `s ≈ 35.3%`.
  4. The same "3x reward" therefore punishes beginners and dominates for experts. Decide which player you are tuning for, measure `s` per skill band, and adjust the prize, the hazard, or the failure cost until the safe route keeps a purpose at the skill bands you care about. A safe route can also keep value through something other than score (healing, ammo, a collectible).
- **Failure signals:** The paraphrased classic mistake: the risky option pays so much that the safe one stops being worth taking. Watch for:
  - Risky route take rate near 100% among experienced players (safe route is dead content) or near 0% among everyone (risk is not worth it or is not legible).
  - Players dying to a hazard they never saw before committing.
  - Failure cost so high that players reload instead of living with the result.
- **Interactions:** If the risky prize is held unbanked, check [T05](interactions.md#t05). Comeback items that make the hazard free erase the choice; see [T11](interactions.md#t11). A risky route that doubles as a shortcut must not skip required triggers ([T15](interactions.md#t15)). Pairs well with `M09` (the hazard's telegraph is what makes the risk visible) and `M02` (the pot is a risk you keep choosing).
- **Verify:**
  - `AUTOMATED_TEST`: Scripted runs at fixed success rates reproduce the expected reward-per-second for both routes within tolerance; the failure path forfeits exactly what the design says.
  - `RUNTIME_VERIFIED`: The hazard and the prize are rendered on screen, unoccluded, for at least the designed lead time before the commit point, measured at the slowest supported frame rate ([time domains](runtime-and-playtest.md#time-domains)).
  - `PLAYTEST_REQUIRED`: Players read the hazard and judge the risk before committing; route choice splits by skill band as intended, and players describe the risky route as their own choice rather than a trick ([playtest protocol](runtime-and-playtest.md#playtest-protocol)).
- **Precedent:** *Burnout* — driving into oncoming traffic fills the boost meter, so the dangerous line is also the fast one.

---

### M02 — Press Your Luck

- **Player promise:** I decide when to stop. Every extra step is my bet, and when I lose it, I know exactly which step I got greedy on.
- **Fit / Avoid:**
  - **Fits:** trick and combo chains, dice and card push-your-luck loops, extraction runs, multi-step heists, chained score streaks.
  - **Avoid:** loops where the hazard is invisible or purely random with no player read, or where banking would be interrupted by forced cutscenes and transitions.
- **Source starting point:** Gogna starting example: an unbanked score that grows faster with each success, a bank action the player can use at any moment, and a single hit that wipes the whole unbanked amount. The three parts are: grow the pot, always allow banking, lose everything on a slip.
- **Build and tune:**
  1. Keep two separate values: committed (banked) and at-risk (pot). Display both, and never let UI rounding blur them.
  2. Make banking one input, always available, including during hitstop, transitions, and the frame of a hit (define who wins a same-frame tie and test it).
  3. Give the decision an interior optimum. With constant growth and constant hazard the choice is trivial: either always push or always bank. Illustration: pot grows 1.25x per step and failure chance starts at 5%, rising 3 points per step. Pushing is worth it while `(1 - p) * 1.25 > 1`, i.e. `p < 20%`. Step 6 has `p = 20%`, so `0.8 * 1.25 = 1`: under risk-neutral, zero-time-cost assumptions, banking after the 5th success and taking step 6 have equal expected payout, which makes step 5 the earliest optimal stop; step 7 (`p = 23%`) loses value. That is payout per attempt. If steps and restarts cost time, optimize reward per second instead (as in `M01`): step 6 then adds time with no expected gain, so the rate-optimal stop is at step 5 or earlier, depending on step time and restart cost. Rising hazard (faster enemies, tighter windows) is what creates the tension.
  4. Make the loss feel earned: the slip should come from a visible hazard the player chose to keep facing, not from a hidden roll.
- **Failure signals:** The paraphrased classic mistake: banking automatically, which deletes the decision. Watch for:
  - Bank rate at step 1 near 100% (growth too weak) or banking almost never happening (hazard too low or bank too awkward).
  - Bank input dropped during animations or forced transitions.
  - A retry or quit that keeps or duplicates the pot.
- **Interactions:** [T05](interactions.md#t05) is the core trap: separate attempt state from committed state and resolve banking exactly once. When the pot is a combo multiplier, also check [T01](interactions.md#t01) (rest zones) and [T02](interactions.md#t02) (paused menus). Retry flows must follow the [reset contract](runtime-and-playtest.md#reset-contract). Pairs with `M03` (the combo is the pot) and `M13` (show how much was lost and at which step).
- **Verify:**
  - `AUTOMATED_TEST`: Bank-then-hit and hit-then-bank on the same frame resolve per spec; retry, quit, and scene change never carry or double the pot; banking fires exactly once per pot.
  - `RUNTIME_VERIFIED`: The bank input is accepted during every animation state, including transitions.
  - `PLAYTEST_REQUIRED`: Stop points spread across players and situations instead of clustering at one step; players can name the step where they got greedy.
- **Precedent:** *Tony Hawk's Pro Skater* — the combo only counts once you land, and bailing throws the whole chain away.

---

### M08 — One Resource, Two Uses

- **Player promise:** Every time I spend, I give something up, and I earn more by playing well, not by waiting.
- **Fit / Avoid:**
  - **Fits:** action combat (heal vs special), survival (fuel for light vs warmth), shooters (ammo for primary vs alt-fire), tactics (action points for move vs attack).
  - **Avoid:** games where one of the two uses is essential to survival and the other is a luxury, because the "choice" then has one answer; very short sessions where the bar never fills twice.
- **Source starting point:** Gogna starting example: healing and special attacks draw on a single energy bar that fills when the player lands hits, sized so that most of the time there is enough for one use but not both. In short, let two competing needs draw on a shared supply, keep that supply tight, and pay it back through skilled play.
- **Build and tune:**
  1. Pick two uses that pull in opposite directions (survive now vs progress faster). If both serve the same goal, merge them or `CUT` one.
  2. Prototype starting value: a bar capped at about three spends, with both uses at the same cost. The cap limits hoarding; scarcity comes from the refill rate. Tune refill so a typical encounter earns one or two spends, then check the premise at meaningful decision points (low health while an opening for the special exists): log the share of those points where the player can afford exactly one use, both, or neither. "Exactly one" should be the most common case; a large "both" share means scarcity is gone, and a large "neither" share means the bar is starved.
  3. Refill through active, skilled events (hits, parries, clean dodges). Passive regeneration, if any, is a separate capped floor (heuristic starting value: it stops at half of one spend) and fills far slower than active refill.
  4. Show the bar next to the character or the action, and show what each use costs before the player commits.
- **Failure signals:** The paraphrased classic mistake: a free refill over time, which teaches players to hide and wait. Watch for:
  - Idle time rising before fights or after damage (players waiting for regen).
  - Spend split toward one use above roughly 90/10 (heuristic starting value; the other use is decoration).
  - Bar sitting full for long stretches, or most decision points affording both uses (scarcity is gone).
  - Pickups or comeback handouts that refill the bar for free.
- **Interactions:** [T09](interactions.md#t09) covers free refills from power spikes and comebacks: hand out chances or items, not free refills, and define what carries over during a spike. If the special use is how players break a counter, check [T07](interactions.md#t07). Pairs with `M07` (spending to answer a bad matchup) and `M09` (a clean dodge as a refill source).
- **Verify:**
  - `AUTOMATED_TEST`: Every active refill event carries a source tag, and only the defined skilled actions emit one; the passive floor, if present, is a separate source that over a scripted 60 s idle never adds more than its design ceiling and never fills past its own cap; costs and the bar cap are enforced at the boundary values.
  - `RUNTIME_VERIFIED`: Telemetry logs every spend with its use and, at each tagged decision point, whether the player could afford exactly one use, both, or neither, so the spend split and the affordability shares can be measured per session.
  - `PLAYTEST_REQUIRED`: Players hesitate between the two uses at least sometimes and describe the trade-off unprompted ([playtest protocol](runtime-and-playtest.md#playtest-protocol)).
- **Precedent:** *Hollow Knight* — Soul either heals or casts spells, and you gather it by striking enemies.

---

### M15 — The Surprise Reward

- **Player promise:** Opening something always gives me something, and once in a while it gives me something huge. I never paid for the chance.
- **Fit / Avoid:**
  - **Fits:** run-based games, looter loops, exploration rewards, end-of-encounter drops, any free in-game reward the player has already earned.
  - **Avoid:** anything a player can buy with real money or with currency bought with real money. That is `REFUSE` under Rule 0, with a transparent alternative such as direct purchase or a fixed, disclosed reward.
- **Source starting point:** Gogna starting example: chests that always hold something, a huge result about 5% of the time (roughly 1 in 20), a guaranteed huge result on the 30th chest without one, and a short reveal of about 2 s.
- **Build and tune:**
  1. Never give an empty result. The small reward is the floor and should still be worth having.
  2. Do the pity math before balancing the economy. With a 5% base rate and a guarantee on the 30th chest (counter resets on any huge result), the expected chests per huge result are `sum(0.95^k, k = 0..29) ≈ 15.71`, an effective rate of **about 6.37%**, not 5%. About 22.6% of cycles reach the guarantee (`0.95^29`). Budget progression on 6.37%.
  3. Make the huge reward unmistakably bigger than the small one (more picks, a rarer tier), or the rarity is wasted.
  4. Keep the reveal short and let players skip or shorten it after they have seen it. Repeated many times per session, a fixed 2 s reveal adds up to real waiting.
  5. Decide whether retrying or reloading can reroll the result, and make it deliberate. Persist the pity counter across retries.
  6. Apply the ethics and disclosure rules:
     - Never sell the roll, directly or through purchasable currency, boosters, or paid rerolls.
     - If a rate or guarantee exists, show it truthfully. Never fake a near miss or change disclosed odds silently.
     - Pity is per player and visible when it matters ("guaranteed within N").
     - Laws differ (China requires published odds for paid random items; Belgium treats paid loot boxes as gambling). Flag the issue; do not give legal advice.
- **Failure signals:** The paraphrased classic mistake: selling the surprise for real money, which turns it into gambling. Also watch for:
  - Players skipping chests because the reveal is too slow.
  - The pity counter resetting on retry or reload, or huge rewards arriving in visibly suspicious streaks.
  - The huge reward not changing anything in play.
- **Interactions:** [T14](interactions.md#t14) is the core trap: isolate the reward RNG stream and persist pity across retries. Reveal flashes stacked with other effects can exceed safe flash rates ([T16](interactions.md#t16)). A reveal that pauses play must not drain gameplay timers ([T02](interactions.md#t02)). A chest that refills a shared resource can break scarcity ([T09](interactions.md#t09)).
- **Verify:**
  - `AUTOMATED_TEST`: A seeded simulation of 1,000,000 chests lands near 6.37% huge results; no run of 30 chests goes without a huge one; the pity counter survives retry and reload per the [reset contract](runtime-and-playtest.md#reset-contract).
  - `RUNTIME_VERIFIED`: The reveal can be skipped after first view, and paused-reveal time does not advance gameplay clocks ([time domains](runtime-and-playtest.md#time-domains)).
  - `PLAYTEST_REQUIRED`: Players look forward to opening chests and can describe the odds roughly; nobody reports feeling cheated by a streak.
- **Precedent:** *Vampire Survivors* — a chest can hand out one, three, or five upgrades, so every opening carries a small hope.
