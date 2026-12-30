---
name: gameplay-tuning
description: "Design, diagnose, implement, or verify game mechanics and core loops. Use when gameplay feels flat, unfair, repetitive, or not worth replaying, players quit instead of retrying, or when building or reviewing combos, parries, telegraphs, upgrades, rewards, comebacks, or retry flows (玩法设计、战斗手感、关卡节奏、数值平衡、失败重试、让游戏更好玩/更上瘾). Cuts before adding and labels evidence. Skip non-game retention and pure visual polish."
---

# Gameplay Tuning

A mechanic earns its place only if it gives the player a real decision, a readable test of skill, or a reason to try again that they want. Find the actual problem before reaching for a trick. The best change is often to cut or tune something that already exists.

## Rule 0: Ethics (check before anything else)

Answer `REFUSE` and offer a transparent, voluntary alternative when a request asks you to:
- sell random rewards for real money, or for currency bought with real money, in any form (paid loot boxes, gacha, paid boosters, paid rerolls);
- fake a near miss, progress bar, drop rate, or odds the player cannot check, or change disclosed odds or pity silently;
- secretly throttle a leader or rig outcomes with rules the player cannot see;
- punish leaving: streak loss, decay, or expiring timers designed to force a return, or sold as a way out;
- aim spending or session pressure at minors or players flagged as vulnerable.
Making players want to retry is craft. Making them feel unable to stop is not.

## Canonical tokens (use verbatim, no synonyms)

- **Verdicts:** `KEEP | CUT | TUNE | ADD | REWORK | REFUSE`. `KEEP` and `CUT` are successful outcomes, not failures to help.
- **Evidence labels:** `STATIC_ONLY` (read code or design only), `AUTOMATED_TEST` (a test asserts it), `RUNTIME_VERIFIED` (observed in a running build), `PLAYTEST_OBSERVED` (seen with real players), `PLAYTEST_REQUIRED` (only people can settle it). Claims about fun, fairness, readability, or tension stay `PLAYTEST_REQUIRED` even when tests pass; the labels can coexist.
- **Addition cap:** at most 1 primary `ADD` per experiment. Allow 2 only for coupled pairs that share state or a timer: `M13+M14`, `M05+M06`, `M09+M04`. `CUT`, `TUNE`, and bug fixes do not count. The user may override the cap; run the conflict check anyway.
- **Numeric discipline:** source example != prototype starting value (label rules of thumb "heuristic starting value") != measured value != acceptance requirement. Label every number with which one it is. Card numbers are starting points, not targets.

## Modes

| Mode | Use when | Output |
| --- | --- | --- |
| `Design` | Building a loop or mechanic from scratch | Player fantasy, core verb, smallest playable loop, assumptions to test |
| `Diagnose` | It feels flat, unfair, tiring, or players quit | Competing causes ranked by evidence, cut pass, verdicts, one change |
| `Implement` | Writing or fixing a specific mechanic | Conflict check, time and reset contract, scoped code, automated tests |
| `Verify` | Reviewing code, a PR, or a build | Observed behavior vs claims, interaction bugs, labeled checks |

`Critique Only` is a modifier on any mode: report findings and verdicts, change no files.

## Workflow

1. **Minimal context.** Establish genre, player fantasy, core verb, session length, platform and input, what already ships, and the symptom with its evidence. Infer from the code or design when you can; ask only for what changes the verdict.
2. **Cut-before-add pass.** List the mechanics touching the symptom. For each, ask whether it creates a decision, tests a skill, or motivates a retry. Mark redundant, noisy, or dominated ones `CUT` or `TUNE` before you consider any `ADD`.
3. **Pick at most one card, or one whitelisted coupled pair (`M13+M14`, `M05+M06`, `M09+M04`) when they share state or a timer.** Use the router below, then open the matching family file. Check each card's Fit / Avoid against the genre and fantasy; a mismatch means `REWORK` or no card.
4. **Conflict check.** For every `ADD`, `TUNE`, or `REWORK`, scan the cited `T01`-`T16` rows in [references/interactions.md](references/interactions.md), plus any timer, RNG, retry, or pause the change touches.
5. **Verify.** Attach an evidence label to each claim. Use [time domains](references/runtime-and-playtest.md#time-domains) for timers and frame rates, [reset contract](references/runtime-and-playtest.md#reset-contract) for retry and persistent state, and [playtest protocol](references/runtime-and-playtest.md#playtest-protocol) for anything experiential.

## Card index

| Family file | Cards |
| --- | --- |
| [references/decisions-and-stakes.md](references/decisions-and-stakes.md) | `M01` Risk and Reward, `M02` Press Your Luck, `M08` One Resource, Two Uses, `M15` The Surprise Reward |
| [references/execution-and-mastery.md](references/execution-and-mastery.md) | `M03` The Combo Meter, `M04` Perfect Timing, `M07` Hard Counters, `M09` Telegraphed Danger |
| [references/builds-and-systems.md](references/builds-and-systems.md) | `M05` Pick One of Three, `M06` Synergy, `M19` Tools That Open the World, `M20` Systems That Collide |
| [references/pacing-and-competition.md](references/pacing-and-competition.md) | `M10` The Power Spike, `M11` The Comeback, `M12` The Closing Space, `M18` Tension and Release |
| [references/failure-and-replay.md](references/failure-and-replay.md) | `M13` So Close, `M14` Instant Retry, `M16` Race Your Ghost, `M17` The Hidden Shortcut |

## Symptom router

| Symptom | Check first | Candidate cards |
| --- | --- | --- |
| Cluttered, noisy, worse since the last feature | `CUT` first: remove or merge the newest or most redundant mechanic, retest | none until retested |
| Players quit instead of retrying | Time from death to control, unskippable screens | `M14`, `M13` |
| Hits feel cheap or unfair | Cue visibility, cue-to-hitbox sync, shared wind-ups | `M09`, `M04` |
| Combat is mashy or one move wins | Dominant move, missing counters, free resources | `M03`, `M07`, `M08` |
| Runs all feel the same | Flat stat bumps in the pool (`TUNE` before `ADD`) | `M05`, `M06` |
| Safe play is always optimal, no tension | Reward per second of safe vs risky options | `M01`, `M02`, `M08` |
| Exhausting, constant action | Rest moments, peak spacing | `M18`, `M10` |
| Losing players check out; matches drag | Gap visibility, whether help is visible | `M11`, `M12` |
| World feels flat; backtracking is dull | Visible unreachable places, tool reuse | `M19`, `M17` |
| Only the designer's solution works | Scripted special cases vs global rules | `M20` |
| Rewards feel flat | Reward spread and reveal (Rule 0 applies) | `M15`, `M10` |
| No reason to replay solo | Personal targets, hidden routes | `M16`, `M17` |

## Output contract

Match length to the question. A one-line question gets a short answer with a verdict and its evidence label. For `Diagnose`, `Implement`, and `Verify`, use:

```
Verdict: <token> on <mechanic or system>   (one line each; at most one primary ADD, or one whitelisted coupled pair)
Problem: symptom, most likely cause, evidence label
Change: the smallest change; label each number (source example, starting value, heuristic starting value, measured, acceptance)
Conflicts: T-rows checked and the result
Verify: each claim or check with its evidence label; feel claims stay PLAYTEST_REQUIRED
```

Never claim something is fun, fair, or readable from code alone. Say what a playtest must show.

Inspired by Gogna's (@gognaa) 20 game-design mechanic cards. Unofficial, not affiliated. All prose here is original and MIT-licensed.
