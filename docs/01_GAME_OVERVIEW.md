# 01 — Game Overview (v5)

**Comment Section** is a turn-based strategy game where invented peoples, made of
colored code text, fight for representation on a page of script. The share of the
page your text fills is how much voice you have.

## Design principles

- **Invented peoples only.** Factions are code token types, never real-world groups.
- **A real code palette.** Colors come from PowerShell syntax highlighting: the light
  ISE theme and the dark console theme.
- **Never name a faction by its color.** Players meet "the Comments", never "the Greens".
- **One core loop first.** Anything beyond it is logged as a LATER feature.

## Factions — first build (4)

| ID | Faction | Role | Light (ISE) | Dark (console) | Home theme |
| --- | --- | --- | --- | --- | --- |
| F-COMMENTS | Comments | Present everywhere, ignored by the interpreter: the voiceless | #006400 | DarkGreen | None (neutral): looks the same in both |
| F-VARIABLES | Variables | Shapeshifters holding whatever they are handed | #FF4500 | Green | Light (loudest color on the page) |
| F-COMMANDS | Commands | Doers and builders; the establishment | #0000FF | Yellow | Dark (blends with Default text by day) |
| F-STRINGS | Strings | Voices and storytellers; carry meaning, never execute | #8B0000 | DarkCyan | None (neutral) |

Not factions: **Default text** (the unaligned public; light #0000FF, dark White),
**Error** (a hazard; light #E50000, dark Red), **Background** (the space everyone competes for).

**Home themes (Q-23, Q-26b).** A faction spreads **+1 cell per turn** in its home theme.
The neutral factions, Comments and Strings, have no home theme. Instead they get the
+1 in **both themes on every other turn**, and have no reason to fight over the clock.
Simulated over 1000 games this gave the most comebacks of the options tested.

LATER: Keywords, Parameters, Numbers, Types, Operators, Members.

## Core loop (one turn)

1. **Spread.** Your text claims cells on the page.
2. **Bargain.** Form or break coalitions. Allied text can blend toward gray, which costs identity.
3. **Spend on the clock.** Hold or hasten the next theme flip.
4. **Count seats.** Representation is your share of visible text.

## Theme cycle

- The page flips between light (day) and dark (night) every **12 turns**. The clock always runs.
- Factions spend influence to **hold** (delay) or **hasten** the flip.
- **The Toggle** is a contested seat on the page; its holder pays less to hold or hasten.
- After a flip, a short **cooldown** locks the clock.
- Playtest order if 12 feels short: try 14, then 16. Never below 12.

## Layer: All the same

When two factions look alike in the current theme, their text is pooled and seats split
by influence. A faction can pay to **stand out** (bold or underline marker) or accept
the blur and **stand together** as one voting bloc. Each flip reshuffles the pairs.
First build has two pairs: Commands + Default text in the light theme, and
Comments + Variables in the dark theme (kin by night).
By day, only public cells **touching** Commands' text count toward Commands (Q-22).

## Opponents

Single-player against AI factions. First AI: claims space and holds or hastens toward
its home theme. It does not negotiate.

## Game setup

The player picks these before a game starts:

| Setting | Options | Default |
| --- | --- | --- |
| Game length | 4 to 12 theme cycles | 6 cycles (72 base turns) |
| Majority rule | On or off | On |
| Page size | Small 40 × 24 · Standard 80 × 24 · Large 120 × 30 character cells | Standard |

## Winning

- **Seat count (always on):** the faction with the most seats when the last chosen
  theme cycle ends wins. Ties are broken by cells held, then total influence. (Q-10, Q-24)
- **Majority (optional early win):** a faction holding more than 50% of seats for one
  full theme cycle wins at once. (Q-13)

## LATER features

The other six factions · multiplayer · AI that negotiates · Mac builds ·
simultaneous turns · win modes: Coalition, Fair representation (co-op), Faction goals ·
a code-shaped page (lines of varied length, indentation as
open ground) · a possible future merge with Kindred Polis.
