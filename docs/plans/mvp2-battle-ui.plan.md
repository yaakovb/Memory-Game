---
name: Battle UI → Playtest
overview: Enemy sidebar redesign inside MVP 2, then friends playtesting. Optional Step 10 tuning after the UI reads clearly. Run / playmat is the next MVP and lives outside this plan.
todos:
  - id: ui-audit-baseline
    content: Describe how the current battle sidebar looks and what is hard to read
    status: completed
  - id: art-sidebar-direction
    content: Art direction and assets for enemy portraits, bars, and state badges
    status: completed
  - id: code-sidebar-redesign
    content: Implement the enemy sidebar redesign without changing combat rules
    status: pending
  - id: test-sidebar-coverage
    content: Checklist for target mark, special charge, armor, death, and win/lose
    status: pending
  - id: ui-playable-slice-ship
    content: Land a playable battle-UI change players can try
    status: pending
  - id: friends-playtest-prep
    content: Prep a build, short controls card, and feedback questions for friends
    status: pending
  - id: friends-playtest-run
    content: Send the build to friends and collect notes on clarity and feel
    status: pending
  - id: playtest-triage
    content: Sort feedback into UI fixes or MVP 2 Step 10 tuning
    status: pending
  - id: step10-tune-if-needed
    content: Optional MVP 2 Step 10 pair/enemy number pass after the UI reads clearly
    status: pending
isProject: true
---

# Memory Arena — Battle UI → Playtest

This plan follows the **existing** repo work plan. It covers only the enemy sidebar work inside **MVP 2** and friends playtesting after it.

**Repo context (for orientation only):**

| Milestone | Focus | Status |
| --------- | ----- | ------ |
| **MVP 1** | Single-enemy 4×4 match battle | Done (archived) |
| **Balance Tools** | Debug Log + Dummy Player | Done |
| **MVP 2** | 6×6, colors, mana, multi-enemy, money, specials | Steps 1–9 done; Step 10 pending |
| **Run / playmat** | Next MVP after this plan | Out of scope here |

**Where we are:** Memory Arena is active. Next product step is the battle UI (enemy sidebar), inside MVP 2 after Steps 1–9.  
**Game:** Godot 4 project in the Memory-Game repo.  
**How we work:** Planning, coding, art, and testing stay separate. Approve the plan before starting new work. Prefer small changes you can actually play.

When a piece of work lands, update that item’s status in the list at the top of this file.

---

## Order of work

1. Art direction for the enemy sidebar, and a test checklist, in parallel  
2. Coding implements the redesign (look only; no combat rule changes)  
3. Testing signs off  
4. Ship a playable UI slice  
5. Friends playtesting  
6. Sort feedback: UI fix, or **MVP 2 Step 10** number tuning  

After the UI ships, Step 10 (pair mix and enemy numbers) can wait until playtest says the pain is balance, not presentation. If people still cannot tell who is about to hit them, fix the UI first.

---

## MVP 2 — Battle UI / enemy sidebar

*(Extra work inside MVP 2, after Steps 1–9. Not a new MVP.)*

### Why now

Combat for MVP 2 Steps 1–9 is in place: 6×6 board, mana, two enemies, specials, money. The right-side panel works, but it is dense text. It is hard to see at a glance who swings next, who you are hitting, and whether a special is charging. Todoist’s next step is to redesign that sidebar.

### What it looks like today

- Right column (~250px): player HP and gold, enemy list, mana, buffs, combat log  
- Each enemy row: name, HP text, HP bar, attack bar, special bar  
- Default target shown as the word “(target)” after the name  
- Armor shown as the word “Armor” after the name  
- Special charge empties the attack bar and fills the special bar  
- Dead enemies stay in the list, faded  

This work changes how that information is shown. It does not change combat rules.

### Goals

1. See threat in about a second: who swings next, special vs normal, alive vs dead  
2. Default target obvious without reading a label  
3. Roles clear: Tank, Cleric, Assassin (portrait or silhouette plus name)  
4. Enemies are the main thing on the right; player stats and the log take less attention  
5. The board stays fully visible; the sidebar must not cover the 6×6 grid  

### Not in this plan

- Manual targeting keys  
- New enemy types or specials  
- **MVP 2 Step 10** balance retunes (unless something tiny blocks the UI)  
- **Run / playmat** (next MVP; separate plan when you start it)  
- Full tile art or sound  

### Art

- One-page visual direction: palette, type, bar style, panel look (toy-shelf feel; enemies as toys)  
- Assets: portraits for Tank, Cleric, Assassin (idle; hurt/dead if useful); target mark; armor badge; distinct attack vs special bar colors  
- Place assets under the game’s UI asset folders so coding can wire them  
- A simple mock of a two-enemy sidebar (~250px), or a proposed width that still leaves the board clear  

### Coding

- Redesign each enemy row: portrait, name, HP, attack/special bars, state badges  
- Make target, armor, and special charge visual; stop relying on words stuck on the name  
- Optional: reorder the right column so enemies read first and the log is quieter  
- Keep win/lose, R to restart, Dummy Player, and Debug Log working  
- No combat rule changes  
- Prefer one small playable PR, then asset polish if needed  

### Testing

Check at least:

| Case | Expect |
| ---- | ------ |
| Two different roles | Correct names and portraits |
| Default target | First living enemy marked; after a kill, mark moves |
| Attack bar | Fills with the swing timer; resets on hit |
| Special charge | Special bar fills; attack bar empty while charging |
| Tank armor | Clear armored look while armor lasts |
| Cleric heal | Healed enemy HP updates; log still makes sense |
| Assassin strike | Special resolves; UI returns to normal attack cycle |
| Enemy death | Dead look; target not stuck on a corpse |
| Win / lose | Overlay; bars stop; R restarts |
| Dummy Player batch | Still runs without sidebar script errors |
| Layout | Full board visible at the default window size |

Full checklist: [Battle UI test plan](/cursor/stores/bc-01a28021-8cd0-7e80-b6e2-56f343e8f166/docs/mvp2-battle-ui-test-plan.md).  
Friends brief (for later): [Playtest brief](/cursor/stores/bc-01a28021-8cd0-7e80-b6e2-56f343e8f166/docs/mvp2-playtest-brief.md).

### Work already done (needs your decision)

Art direction and a first asset pack exist. Open GitHub PRs (not merged):

- [PR #11](https://github.com/yaakovb/Memory-Game/pull/11) — art pack  
- [PR #10](https://github.com/yaakovb/Memory-Game/pull/10) — sidebar wiring (depends on #11)  
- [PR #9](https://github.com/yaakovb/Memory-Game/pull/9) — separate test tooling  

A first pass against PR #10 was **pass with gaps**:

1. Portraits/badges may break in an exported build  
2. Player block still sits above the enemy list  
3. Armor badge is easy to miss  
4. After a loss, yellow target chrome can linger until R  
5. Some special cases were only lightly checked by hand  

Do not treat this sidebar work as done until you decide whether to fix those gaps and merge.

### Done when

- [ ] Redesigned enemy sidebar is merged (or you explicitly accept the open PRs) with art wired  
- [ ] Target, armor, special, and death are readable without long text labels  
- [ ] Testing checklist signed off  
- [ ] Debug Log and Dummy Player still usable for **MVP 2 Step 10**  
- [ ] Todoist next step can move to friends playtesting  

---

## Friends playtesting

### Gate

The enemy sidebar work above is playable.

### Prep

- How to run or export the build  
- Short controls card: WASD move, Space reveal, R restart; true pair vs color match; enemies attack in real time  
- Five feedback questions:
  1. Did you always know who would hit you next?  
  2. Could you tell specials from normal attacks?  
  3. Was Assassin pressure fair and readable?  
  4. Anything confusing on the right sidebar?  
  5. Fun vs frustrating in one sentence  
- Optional: a couple of friends play with Dummy Player off and note fight length and damage feel (feeds Step 10)  

### Run

You send the build. Agents do not message friends unless you ask.  
Notes go into this plan under **Playtest findings**.

### How to sort feedback

| What they say | What to do next |
| ------------- | --------------- |
| Can’t read target, bars, or roles | UI hotfix |
| Fight too hard / too long / too short | **MVP 2 Step 10** tuning after the UI is clear |
| Want a map or shops | Later — next MVP (Run / playmat), not this plan |
| Want manual targeting or extra keys | Later design; do not expand mid-playtest |

### Done when

- [ ] At least one outside playtest with notes  
- [ ] Feedback sorted (UI fix / Step 10 / later)  
- [ ] Playtest Todoist item closed or follow-ups filed  

---

## Who does what

| Phase | Planning | Art | Coding | Testing |
| ----- | -------- | --- | ------ | ------- |
| Now | Keep this plan and Todoist honest | Sidebar look + assets | After plan approval, implement UI | Checklist and sign-off |
| Ship UI | Mark todos; note playtest gate | Polish from screenshots | Address review | Sign-off + short clips |
| Playtest | Help triage | Fix art if readability fails | Fix UI bugs | Prep pack + file findings |
| After playtest | Update Todoist next | — | UI fixes or **Step 10** | Re-check |

**Handoffs people can open:** art assets and a mock for coding; a PR link and how to run for testing; checklist results and screenshots for everyone; Todoist updates from planning.

---

## Out of scope

- Changing enemy damage, intervals, or HP as part of “UI work”  
- Manual targeting controls  
- Icon-only matches granting XP  
- Sound design  
- Full tile art refresh  
- **Run / playmat** (next MVP)  

---

## Playtest findings

_(Empty until friends playtesting.)_

---

## Related docs in the repo

These open from the Memory-Game checkout (not GitHub web pages):

- [Work plan](../../WORK_PLAN.md)  
- [Game design](../../GAME_DESIGN.md)  
- [Architecture](../../ARCHITECTURE.md)  
- [Enemies](../../ENEMIES.md)  
- [Balance tools](../../BALANCE_TOOLS.md)  
