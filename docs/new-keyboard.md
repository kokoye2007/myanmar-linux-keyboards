# Adding a Language and Keyboard

Use this guide when contributing a keyboard for a new language or a new layout for a language already represented here. A language and a keyboard layout are separate things: identify the language, writing system, and intended users, then describe each layout and input method independently.

## 1. Establish the source and provenance

Before implementing a layout, collect the best available sources and record where every mapping decision came from. Useful sources include a published standard, a community-approved layout, existing software definitions, and direct review by fluent users. A screenshot or photograph can help recover a legacy layout, but OCR and visual interpretation are provisional evidence: verify every key and output against a native speaker or authoritative source before calling it validated.

Review existing definitions as evidence, not as interchangeable formats:

- [KeyMagic](https://keymagic.net) KMS files describe rules for a composing input method. Inspect the rules and test their actual output; a screenshot of a KeyMagic keyboard is not an executable specification.
- Microsoft Keyboard Layout Creator (MSKLC) `.klc` files describe physical keys and modifier levels, including dead-key and ligature behavior. Parse or inspect the file and validate outputs with the target layout runtime where possible.
- Keyman `.kmn` files contain executable rule behavior. `.kvks` files describe a visual keyboard and `.keyman-touch-layout` describes a touch layout; these help explain the interface but do not alone establish the complete executable behavior. Compare visual key labels with the rules and test the `.kmn` in Keyman.
- Images, scans, and OCR output can suggest physical key positions and legends. Keep them labeled as provisional until checked against an executable source or confirmed by language reviewers.

For each source, record its title or URL, creator or maintainer, version/date, retrieval date, applicable license or permission, and the specific mappings it supports. Do not copy material into the repository unless its license permits redistribution. If terms are unclear, ask the source maintainer or use it only as a reference without redistributing it.

## 2. Define the mapping

Make a mapping table before translating it into XKB, IBus, KeyMagic, or another runtime. Record one row per physical key and modifier combination. Use the hardware key identifier (for example, XKB `<AD01>`), not only the printed legend. Store output as an ordered sequence of Unicode scalar values, written as `U+` code points; do not normalize, reorder, or omit combining marks based on appearance alone.

Recommended schema (YAML shown; a TSV or Markdown table is also acceptable if it carries the same fields):

```yaml
language: "Language name"
language_code: "BCP 47 or ISO code, if established"
layout_name: "Descriptive layout name"
writing_system: "Script name"
sources:
  - id: source-1
    title: "Source title"
    url: "https://example.org/layout"
    version: "Version or publication date"
    retrieved: "YYYY-MM-DD"
    license: "SPDX identifier, permission statement, or unknown"
    status: verified # verified | provisional
mappings:
  - physical_key: "<AD01>"
    modifiers: [Shift]
    output: ["U+1000", "U+1039", "U+1001"]
    provenance: [source-1]
    status: verified # verified | provisional
    note: "Optional explanation, ambiguity, or reviewer decision"
```

The `output` list is ordered and may contain zero, one, or multiple scalars. Represent no output explicitly as `[]`. Name modifiers consistently (`Shift`, `AltGr`, `Shift+AltGr`, or the modifier names required by the target format). Include a row for every supported key/modifier combination and state whether unspecified combinations are intentionally empty or not yet reviewed. Keep source IDs stable so reviewers can trace decisions to evidence.

## 3. Resolve conflicts before implementation

Compare sources row by row. Record disagreements in the mapping notes with the competing outputs, evidence, and the decision owner. Do not silently prefer OCR, a familiar language's layout, or the behavior of one input method. Ask a fluent reviewer to resolve language and orthography questions; ask the layout maintainer to resolve platform-specific behavior. Mark unresolved rows provisional and exclude them from claims of complete validation.

Pay particular attention to distinctions that may look identical in a rendered image: scalar order, combining marks, variation selectors, ZWJ/ZWNJ, duplicate-looking glyphs, dead keys, and multi-scalar compositions. Validate code points and sequences as text, not only by visual appearance or font rendering.

## 4. Choose the Linux input model

Choose the runtime based on the language's input behavior and document the reason:

- **Direct XKB** maps a physical key plus modifier state directly to a keysym/output. Use it when each stroke is independent and the required outputs fit the target XKB implementation. It is not a general rule engine for composing sequences or context-sensitive transformations.
- **IBus table** maps typed key sequences to candidate text and is suitable for table-driven transliteration or sequence lookup. Document the input codes, candidate behavior, selection keys, and any duplicate or ambiguous sequences.
- **Context-aware input (such as IBus engine or KeyMagic)** is needed when output depends on prior input, reordering, state, or composition rules that direct XKB cannot express. Document rule precedence, backspace behavior, commit boundaries, and how users recover from an unintended composition.

Formats are not equivalent. A layout may have a visual diagram in `.kvks` or `.keyman-touch-layout`, executable rules in `.kmn`, a KeyMagic `.kms`, an MSKLC `.klc`, and a Linux implementation. State which one is authoritative for each behavior and test each shipped implementation against the mapping table. Do not describe a visual layout file as proof that its runtime rules work.

## 5. Implement and validate

Put files under a language-specific directory following the repository's existing structure. Keep source mappings and documentation close to the implementation, and update installers only for formats that are actually supported and maintained. Include provenance and license information with redistributed source files.

Validation should cover:

1. **Mapping completeness:** every key/modifier row is accounted for; every output is the documented ordered Unicode scalar sequence; provisional rows and source conflicts are visible.
2. **Native format validation:** compile or load the XKB symbols with the system XKB/libxkbcommon tools; load IBus table data with the relevant IBus tooling; and compile/run KeyMagic, Keyman, or MSKLC sources with their native tool/runtime when available. Record tool and version. A visual inspection alone is not native validation.
3. **Behavior:** exercise each key and modifier, plus representative sequences, dead keys, backspace, cancellation, and commit behavior for composing engines. Capture actual output as code points and compare it with the mapping specification.
4. **Language review:** have fluent users confirm orthography, common words, punctuation, and real typing workflows. Include reviewer name or community role and date, with consent.
5. **Linux staging:** install into a temporary `DESTDIR` or equivalent staging root where supported; inspect installed paths and run uninstall/upgrade checks without changing the host's active keyboard settings. Follow the [developer guide](developer-guide.md) for the existing standalone XKB installer workflow.
6. **Release integration:** add or update focused tests, installer selection and documentation, user examples, and an Unreleased changelog entry. Verify a clean install and upgrade path, then report tested distributions, desktop/input method, package versions, and any known limitations in the pull request.

Do not mark a keyboard ready for release while its core mappings are provisional, source licensing is unresolved, or the native implementation cannot be exercised. Clearly identify any platform or runtime that remains unvalidated.
