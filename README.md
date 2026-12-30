# gameplay-tuning

An agent skill for designing, diagnosing, implementing, and verifying **game mechanics and core loops**. It prioritizes player agency, subtraction before addition, cross-mechanic conflict checks, and honest evidence labels.

> A player who understands why they lost, knows what they want to try next, and can stop whenever they want is a better design outcome than a player who feels unable to leave.

## Why Not Paste a List of Mechanics?

When a game feels flat, the default AI reflex is to bolt on a combo meter, Pick-1-of-3 upgrades, and a loot chest. That usually hides the real bug while adding timers, UI clutter, and broken system interactions.

**Illustrative example (why `CUT` or `TUNE` beats `ADD`):**

> **Request:** *"My roguelite feels repetitive after ten minutes. Add something to make each run more exciting."*
> **Naive mechanics dump:** Adds a combo meter, surprise chests, and a fourth upgrade slot.
> **`gameplay-tuning`:** Inspects the existing pool, finds 15 of 18 upgrades are flat `% damage` bumps with identical enemy mixes, keeps the upgrade frame (`KEEP`), cuts three redundant stat cards (`CUT`), replaces two with behavior-changing triggers (`TUNE`), and defines how to test whether player decisions diverge. Zero new screens added.

## What This Skill Enforces (and Refuses)

- **Cut before adding:** `KEEP`, `CUT`, and `TUNE` are successful outcomes. Default to **1 primary `ADD`** per experiment; allow 2 only for the coupled pairs `M13+M14`, `M05+M06`, and `M09+M04` when they share state or a timer.
- **Cross-mechanic conflict checks (`T01`–`T16`):** Catches silent multi-system bugs: rest zones killing combo timers, paused draft menus draining unscaled buffs, buffered inputs graded on execution time instead of `pressTime`, sandbagging exploits in comeback curves, and stacked flash-rate overload.
- **Runtime and frame-rate checks:** Enforces explicit time domains, 30/60/120 Hz boundary tests, timestamped timing windows, 5-lifetime retry reset contracts, immutable base stats with modifier stacks, and exact probability math (5% base + guarantee on chest 30 = **6.37%** long-run rate, not 5%).
- **Honest evidence labels:** Distinguishes `STATIC_ONLY`, `AUTOMATED_TEST`, `RUNTIME_VERIFIED`, `PLAYTEST_OBSERVED`, and `PLAYTEST_REQUIRED`. Never claims a mechanic feels fun, fair, or readable from code alone.
- **Hard ethical boundary (`REFUSE`):** Refuses random rewards sold for real money or real-money currency, fabricated near misses or silently altered odds/pity, hidden leader throttling or rigged outcomes, coercive streak/return punishment, and spending or session pressure aimed at minors or vulnerable players. Offers transparent, voluntary alternatives instead.

## Modes

| Mode | When to use | Primary output |
| --- | --- | --- |
| **Design** | Starting a core loop from scratch | Player fantasy, core verb, smallest playable loop, assumptions to test |
| **Diagnose** | Game feels flat, unfair, exhausting, or players quit | Ranked causes, subtraction pass, verdicts (`KEEP` · `CUT` · `TUNE` · `ADD` · `REWORK` · `REFUSE`), one change |
| **Implement** | Building or fixing a specific mechanic | Conflict check, time and reset contract, scoped code, automated tests |
| **Verify** | Auditing code, PRs, or builds | Observed behavior vs claims, interaction bugs, labeled checks |

`Critique Only` modifies any mode: report findings and verdicts, change no files.

## All 20 Mechanics (Organized by Player Problem)

| Reference | Mechanics |
| --- | --- |
| [decisions-and-stakes.md](references/decisions-and-stakes.md) | `M01` Risk and Reward · `M02` Press Your Luck · `M08` One Resource, Two Uses · `M15` The Surprise Reward |
| [execution-and-mastery.md](references/execution-and-mastery.md) | `M03` The Combo Meter · `M04` Perfect Timing · `M07` Hard Counters · `M09` Telegraphed Danger |
| [builds-and-systems.md](references/builds-and-systems.md) | `M05` Pick One of Three · `M06` Synergy · `M19` Tools That Open the World · `M20` Systems That Collide |
| [pacing-and-competition.md](references/pacing-and-competition.md) | `M10` The Power Spike · `M11` The Comeback · `M12` The Closing Space · `M18` Tension and Release |
| [failure-and-replay.md](references/failure-and-replay.md) | `M13` So Close · `M14` Instant Retry · `M16` Race Your Ghost · `M17` The Hidden Shortcut |
| [interactions.md](references/interactions.md) | `T01`–`T16` conflict traps, useful pairings, and 5-question general conflict check |
| [runtime-and-playtest.md](references/runtime-and-playtest.md) | Time domains, 30/60/120 Hz timing, retry reset contract, and playtest protocol |

## Install

Portable across **Claude Code**, **Codex**, **Kiro CLI**, **Antigravity**, **Gemini CLI**, **OpenCode** (and `omp`, if configured to read `~/.config/opencode/skills`), and `~/.agents/skills`.

```bash
git clone https://github.com/shengyang998/gameplay-tuning
cd gameplay-tuning
./install.sh
```

**Default and safety:** With no flags, `./install.sh` installs to `~/.agents/skills/gameplay-tuning`, installs to `~/.claude/skills/gameplay-tuning` if `~/.claude` exists, and refreshes any existing `gameplay-tuning` copies in the other harness locations. Upgrades track `.installed-manifest` so renamed package files are cleaned up without deleting unrelated user files; if an unmanaged file differs at a target, that target is skipped with a warning and a nonzero exit status. Run `./install.sh --help` for all targets (`--agents`, `--claude`, `--codex`, `--kiro`, `--antigravity`, `--gemini`, `--opencode`, `--all`, `--dry-run`). To uninstall a copy, remove its directory (for example `rm -rf ~/.agents/skills/gameplay-tuning`).

```bash
./install.sh --dry-run
./install.sh --claude --codex
./install.sh --antigravity --kiro
./install.sh --all
```

## Usage

Invoke by name (`/gameplay-tuning` where slash skills are supported, or `$gameplay-tuning` in Codex):

- `"/gameplay-tuning Players love my platformer's movement, but quit after dying twice; death takes 8 seconds to restart. Critique only."`
- `"$gameplay-tuning Add a 100 ms perfect parry without breaking normal blocking or input buffering."`
- `"/gameplay-tuning Review how my 2 s combo meter interacts with 25 s rest zones and paused upgrade screens."`
- `"/gameplay-tuning 让我的治愈系种田游戏更有意思；现在每收获三次就弹三选一升级，先判断要不要删。"`

## Benchmarks

Controlled Before/After runs across **Gemini Neon (Antigravity)**, **Claude Opus 5.5 (Kiro CLI)**, and **GPT-6.3 Astra (Codex)** are recorded in [examples/ab-benchmarks.md](examples/ab-benchmarks.md).

## Credits & Attribution

- **Inspiration:** Inspired by Gogna's (`@gognaa`) 20 game-design mechanic cards ([original X post, Dec 2026](https://x.com/gognaa/status/2137959034422776174)) and the practitioner discussion in its replies. All prose, diagnostic workflows, interaction traps, engineering invariants, and playtest protocols here are original and MIT-licensed. Unofficial; not affiliated with or endorsed by `@gognaa`.
- **Related work:** For an unofficial transcription of the 20 cards packaged as a Claude Code skill, see [luisMDev/game-mechanics-skill](https://github.com/luisMDev/game-mechanics-skill).
- **Co-authored by:** Gemini Neon (Antigravity), Claude Opus 5.5 (Kiro CLI), and GPT-6.3 Astra (Codex).

## License

MIT
