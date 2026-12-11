# New keyboard: requirements template

Use this when adopting an existing community keyboard or adding a new layout to
upstream xkeyboard-config. Copy to `upstream/languages/<code>.md`, fill every
field, then work through the phases in order. A phase with an unchecked box means
the request is not ready.

Replace `{{ISO}}` (ISO 639-3), `{{CC}}` (ISO 3166-1 alpha-2), `{{NAME}}`, and
`{{VARIANT}}` throughout. Do not submit with placeholders remaining.

---

## 0. Identity

| Field | Value | Source |
|---|---|---|
| Language name | `{{NAME}}` | SIL page below |
| ISO 639-3 code | [`{{ISO}}`](https://iso639-3.sil.org/code/{{ISO}}) | must exist; if it does not, stop — no code, no layout |
| Script | {{SCRIPT}} | Unicode block and range |
| Country file | `symbols/{{CC}}` | **Layouts go in a country file, never a language file** (CONTRIBUTING rule: language-based filenames are not accepted) |
| Extra countries | {{list other countries sharing the layout, if any}} | those files `include "{{CC}}({{VARIANT}})"` instead of duplicating |
| Variant name | `{{VARIANT}}` | lowercase, short; check `rules/base.xml` for existing conventions |
| Type | {{new variant / new layout / update to variant}} | |
| Extras? | {{base.xml or base.extras.xml — see phase 2}} | speakers < 10K → almost certainly extras |
| Unicode range | {{e.g. U+1000–U+109F Myanmar}} | confirm glyphs exist in fonts before promising output |

## 1. Sources (adoption evidence)

Every mapping must be traceable. Reviewers ask "where did this come from?"

- [ ] Primary source: {{name + URL + version/commit, e.g. a KeyMagic .kms, Keyman package, Windows layout, published standard}}
- [ ] Secondary/reference image: {{URL to a keyboard chart or photo}}
- [ ] License status of the source: {{license, or "mapping-only derivation, no files copied"}}
- [ ] Differences from the source: {{what you changed and why; XKB cannot reorder text, so list dropped contextual rules}}
- [ ] Native-speaker review: {{who confirmed the mappings, when}}
- [ ] Adopted keyboard website: {{URL}}
- [ ] Screenshots of the original (adopted) keyboard: {{URLs or attached images}}

## 2. Popularity and extras decision

Upstream rejects personal/experimental layouts and questions every new one's
user base. Prepare evidence **before** the issue.

- Speaker count: {{number + source, e.g. Ethnologue}}. <10K → extras; <100K → likely extras.
- Where users type today: {{existing tools: KeyMagic, Zawgyi, mobile apps…}}
- Why they need it in the OS: {{one sentence}}
- Decision: {{base.xml (main) or base.extras.xml}}
- If extras: the symbols block goes after `// EXTRAS:` at the end of the file.

## 3. Artifacts to produce

| # | File | What | Notes |
|---|---|---|---|
| 1 | `symbols/{{CC}}` | `xkb_symbols "{{VARIANT}}"` block | single group; `name[Group1]` = description below; keys **sorted alphabetically by keycode** (`<AB01>` before `<AC01>` before `<AD01>` before `<AE01>` before `<BKSL>` before `<TLDE>`); only redefine keys that differ; `include` the base you inherit from |
| 2 | `rules/base.xml` (or `base.extras.xml`) | `<variant>` inside the `{{CC}}` layout's `variantList` | `name` = variant; `shortDescription` = short label (2 letters preferred for indicators); `description` = `{{NAME}}` or `{{NAME}} ({{variation}})`; `languageList` first entry = `{{ISO}}`; `countryList` if the layout lacks one |
| 3 | `docs/iso639.csv` | one row for the language | sorted by English name using the file's collation; format `Name,french,{{ISO}},` — match how recent rows handle the French column |
| 4 | `changes/layouts/+{{slug}}.feature.md` | changelog fragment | required by towncrier; past tense, one sentence |
| 5 | shared `include` (only if several countries) | `symbols/{{CC}}` holds the real block; other countries' files get a stub | stub pattern: `xkb_symbols "{{VARIANT}}" { include "{{CC}}({{VARIANT}})" ; name[Group1] = "…"; };` |

Group-name rule: the string in `name[Group1]` **must equal** the `<description>`
in `rules/base.xml` — the `verify-group-names` test fails otherwise (watch
apostrophes: `S'gaw Karen`).

## 4. Layout content requirements

- [ ] Single group (group 1) only; multi-group layouts are rejected
- [ ] No `Ctrl`/`Alt` remapping; modifiers are not layout content
- [ ] `include` used rather than redefining every key; only overrides listed
- [ ] Level structure documented: what Shift / AltGr / Shift+AltGr produce
- [ ] Dead keys: {{list, or "none"}}
- [ ] Combining marks: confirm each mark's dotless-base rendering in a font; note any that need font work
- [ ] Digits: {{which digits on the number row; state the deliberate choice if not ASCII}}
- [ ] Space / Shift+Space: {{usually `space` / `VoidSymbol`}}
- [ ] State explicitly what the layout **cannot** do (XKB has no text buffer: no reordering, no smart Backspace) so reviewers do not expect input-method behaviour

## 5. Testing (all boxes required)

Environment: {{distro, xkeyboard-config version, X11/Wayland}}

- [ ] `ninja -C build` — clean build of the upstream tree
- [ ] `xmllint --noout --dtdvalid rules/xkb.dtd rules/base.xml`
- [ ] `meson test -C build` — includes `verify-group-names`
- [ ] `xkbcomp` compiles the variant with zero errors
- [ ] `xkbcli compile-keymap --layout {{CC}} --variant {{VARIANT}}` — clean
- [ ] `setxkbmap -layout {{CC}} -variant {{VARIANT}}` in Xvfb, typed into GTK and Qt; **verified code points, not glyphs**
- [ ] Wayland (GNOME or other compositor) picks it up in the picker
- [ ] Screenshots: layout sheet + a real typing check, committed and linked
- [ ] Regenerated `rules/*.lst` if applicable (build does it; never hand-edit)

## 6. Submission package

Upstream MRs use a fixed template (`.gitlab/merge_request_templates/New Layout.md`).
Fill its fields exactly:

- Name: `{{NAME}}`
- Author: `{{your name}}`
- License: `{{license of the submitted symbols block}}`
- Target country: `{{COUNTRY}}`
- Target language: `{{LANGUAGE}}`
- Webpage: `{{adopted keyboard site}}`
- Repository: `{{source repo}}`

Checklist:

- [ ] Read the contribution instructions; note "highly personal or experimental
      layouts will not be accepted"
- [ ] Justify inclusion with **popularity evidence** in the MR body (phase 2) —
      this is the single most common reason new layouts are refused
- [ ] Formatting matches the rest of the file (indentation, key ordering)
- [ ] Changelog entry added (`changes/layouts/+{{slug}}.feature.md`)
- [ ] Commit messages are self-sufficient (explain what and why, not "fix")
- [ ] CI pipeline passes
- [ ] Branch from current `master`; diff touches only the four artifact files
- [ ] No reformatting of unrelated keys; no generated files
- [ ] Issue opened first if scope or extras placement is unclear; link it with
      `Part-of: <MR url>` in the commit body (as recent layout commits do)
- [ ] Screenshots attached to the MR

## 7. Rejection risks (check before submitting)

| Risk | Mitigation |
|---|---|
| "Who uses this?" | phase 2 evidence prepared |
| "Why a new variant vs. existing?" | explain the delta from the closest existing variant |
| Missing ISO 639-3 code | stop; request one from SIL first |
| Language file name (`symbols/{{ISO}}`) | rename to country file |
| Multi-group layout | collapse to one group |
| Unsorted keys | sort by keycode before diffing |
| Group name ≠ XML description | make them byte-identical |
| No popularity evidence | refusal; prepare phase 2 sources first |
| Personal/experimental layout | do not submit; use local user layout instructions |
| Source license unclear | mapping-only derivation; record hashes, do not copy files |
| Native review missing | find a speaker; upstream asks |

## Notes for reviewers

{{Anything else maintainers should know: compatibility impact, deferred rules,
alternative naming considered, relationship to existing variants of the same
language.}}
