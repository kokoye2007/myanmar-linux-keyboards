# Plain XKB: blank keys and former Compose bindings

Baseline: `783c562`, immediately after Compose removal. At that revision all 24 bindings below selected `VoidSymbol` and emitted no text. A former sequence counts as manually typeable if every code point can be typed in order on the same layout without Compose or an input method.

## Baseline coverage after removing Compose

| Layout | Newly blank bindings | Sequences still typeable | Sequences not typeable | Missing from the former outputs |
|---|---:|---:|---:|---|
| Eastern Pwo (`kjp`) | 1 | 1 | 0 | None |
| Sgaw (`ksw`) | 15 | 12 | 3 | `U+1063` `ၣ` Sgaw Karen tone mark Hathi |
| Western Pwo (`pwo`) | 7 | 1 | 6 | `U+103E` `ှ` Myanmar medial Ha |
| Pa'O (`blk`) | 1 | 0 | 1 | `U+104E` `၎` Myanmar symbol aforementioned |
| **Total** | **24** | **14** | **10** | **3 code points** |

| Layout | Newly blank without Shift | Newly blank with Shift |
|---|---|---|
| `kjp` | None | Y |
| `ksw` | A, M, period | A, B, E, L, M, O, T, U, V, Y, semicolon, period |
| `pwo` | F, right bracket | M, N, right bracket, comma, period |
| `blk` | None | R |

Pa'O also had three blank bindings before Compose removal: slash, Shift+slash, and Shift+Space. They are excluded from the counts. Its ten Right Alt digits remain available.

## Former Compose bindings at baseline

Physical keys are named by US position. A letter without `Shift+` means the unshifted key. The private-use keysyms are historical identifiers, not characters to type or restore. Every number in the code-point column is hexadecimal Unicode, in the original output order.

| Layout | Physical binding | Former keysym | Former text | Code points | Typeable at baseline? |
|---|---|---|---|---|---|
| `kjp` | Shift+Y | `UE100` | `ါဲ` | `102B 1032` | Yes: G, then Shift+J |
| `ksw` | Shift+E | `UE200` | `ၢၢ်` | `1062 1062 103A` | Yes |
| `ksw` | Shift+T | `UE201` | `ၢၥ်` | `1062 1065 103A` | Yes |
| `ksw` | Shift+Y | `UE202` | `ၢၣ်` | `1062 1063 103A` | No: missing `1063` |
| `ksw` | Shift+U | `UE203` | `ွ့` | `103D 1037` | Yes |
| `ksw` | Shift+O | `UE204` | `ှု` | `103E 102F` | Yes |
| `ksw` | A | `UE205` | `ဒ်` | `1012 103A` | Yes |
| `ksw` | Shift+A | `UE206` | `မ်` | `1019 103A` | Yes |
| `ksw` | Shift+L | `UE207` | `လီၤ` | `101C 102E 1064` | Yes |
| `ksw` | Shift+semicolon | `UE208` | `ဒီး` | `1012 102E 1038` | Yes |
| `ksw` | Shift+V | `UE209` | `ျ့` | `103B 1037` | Yes |
| `ksw` | Shift+B | `UE20A` | `ှ့` | `103E 1037` | Yes |
| `ksw` | M | `UE20B` | `ၥ်` | `1065 103A` | Yes |
| `ksw` | Shift+M | `UE20C` | `န့ၣ်` | `1014 1037 1063 103A` | No: missing `1063` |
| `ksw` | Period | `UE20D` | `ၣ်` | `1063 103A` | No: missing `1063` |
| `ksw` | Shift+period | `UE20E` | `ၢ်` | `1062 103A` | Yes |
| `pwo` | Right bracket | `UE300` | `ှူ` | `103E 1030` | No: missing `103E` |
| `pwo` | Shift+right bracket | `UE301` | `ှု` | `103E 102F` | No: missing `103E` |
| `pwo` | F | `UE302` | `ွှ` | `103D 103E` | No: missing `103E` |
| `pwo` | Shift+N | `UE303` | `ွ့` | `103D 1037` | Yes |
| `pwo` | Shift+M | `UE304` | `ရွှ့` | `101B 103D 103E 1037` | No: missing `103E` |
| `pwo` | Shift+comma | `UE305` | `ရှု` | `101B 103E 102F` | No: missing `103E` |
| `pwo` | Shift+period | `UE306` | `ရှူ` | `101B 103E 1030` | No: missing `103E` |
| `blk` | Shift+R | `UE404` | `၎င်း` | `104E 1004 103A 1038` | No: missing `104E` |

The old Pa'O fragment also defined `UE400`, `UE401`, and `UE402`, but the active `blk` map did not emit them. They were not lost keystrokes and are not counted here.

## Historical proposal (not applied at baseline)

| Layout | Blank binding | Proposed output | Reason |
|---|---|---|---|
| `ksw` | Period | `U+1063` | First code point of the former Period output |
| `pwo` | Right bracket | `U+103E` | First code point of the former right-bracket output |
| `blk` | Shift+R | `U+104E` | First code point of the former Shift+R output |

The proposal projected that all 24 sequences would become manually typeable, with 21 former bindings still blank. The changes actually made differ from that proposal.

## Present coverage

Five formerly blank **unshifted** bindings now emit only the first character of their former sequence. A subsequent Eastern Pwo correction assigned Shift+Y to `ရ` (U+101B) and Shift+7 to `&` (U+0026).

### Unshifted key assignments

| Layout | Unshifted physical key | Former Compose output | Current XKB output |
|---|---|---|---|
| Sgaw (`ksw`) | `A` | `ဒ်` | `ဒ` (`U+1012`) |
| Sgaw (`ksw`) | `M` | `ၥ်` | `ၥ` (`U+1065`) |
| Sgaw (`ksw`) | `.` | `ၣ်` | `ၣ` (`U+1063`) |
| Western Pwo (`pwo`) | `]` | `ှူ` | `ှ` (`U+103E`) |
| Western Pwo (`pwo`) | `F` | `ွှ` | `ွ` (`U+103D`) |

### Coverage by layout

| Layout | New base outputs (physical US keys) | Former bindings still blank | Former sequences manually typeable |
|---|---|---:|---:|
| `kjp` | None | 0 | 1/1 |
| `ksw` | A: `U+1012`; M: `U+1065`; period: `U+1063` | 12 | 15/15 |
| `pwo` | Right bracket: `U+103E`; F: `U+103D` | 5 | 7/7 |
| `blk` | None | 0 | 1/1 |
| **Total** | **5 base assignments** | **17** | **24/24** |

Sgaw period supplies `U+1063` and Western Pwo right bracket supplies `U+103E`. Pa'O Shift+R now types `၎` (`U+104E`). To type the former sequence `၎င်း`, press Shift+R, I, F, then semicolon. All 24 former sequences are manually typeable. None of the 24 one-stroke sequence shortcuts is restored.
