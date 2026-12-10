# Writing the upstream request

Two artifacts: a GitLab issue to agree on scope, then a merge request (MR) with
the change. Do the issue first — a digit change to `mm(shn)` alters existing
users' output and should not arrive unannounced.

## 0. Fill in the language template

Copy [templates/language.md](templates/language.md) to `languages/<code>.md`
and complete it first: ISO 639-3 link, screenshots, adopted keyboard sources,
key summary, and test checklist. [languages/shn.md](languages/shn.md) is a
worked example. The issue and MR below use that content.

## 1. Open an issue

Project: <https://gitlab.freedesktop.org/xkeyboard-config/xkeyboard-config>
(new issue), or the mailing list if the tracker is closed to new accounts.

Title:

```text
Shan digits on mm(shn) digit row (U+1090–U+1099)
```

Body template:

```markdown
## Summary
The Shan variant mm(shn) currently types ASCII digits 0–9 on the number row.
The Shan script has digits U+1090–U+1099, and Shan users expect them directly.

## Request
Either (a) change mm(shn) to emit U+1091…U+1099, U+1090 on the digit row, or
(b) add a new variant (e.g. mm(shan-standard)) that does, leaving mm(shn) as-is.

## Current behaviour
- mm(shn): `1`→`1` (U+0031) … `0`→`0` (U+0030)
- Proposed: `1`→U+1091 … `9`→U+1099, `0`→U+1090
- Shift row stays ASCII ! @ # $ % ^ & * ( )

## Why a variant/change
[explain native-user expectation, cite a reference or standard]

## Tested on
xkeyboard-config <version>, <distro>, X11/Wayland; xkbcomp clean.

## Patch
[link to MR once open]
```

## 2. Prepare the branch and MR

Fork xkeyboard-config, branch from `master`, and keep the diff to two files:

```sh
git checkout -b shan-digits master
# edit symbols/mm (or add symbols/shn) and rules/base.xml.in
git add symbols/mm rules/base.xml.in
git commit -s -m "mm(shn): use Shan digits on the digit row"
git push origin shan-digits
```

`-s` adds the Developer Certificate of Origin sign-off; xkeyboard-config expects
it. Rebase on `master` before pushing.

## 3. Commit message

```text
mm(shn): use Shan digits U+1090-U+1099 on the digit row

The Shan variant currently emits ASCII digits. Emit the Shan digits
U+1091..U+1099 and U+1090 on the number row, matching Shan script usage.
Shift row is unchanged.

Tested with xkbcomp and in GTK/Qt clients on <distro>, X11 and Wayland.
```

## 4. What reviewers check

- **Correctness:** `xkbcomp` compiles without warnings; keys map to the intended
  code points; combining marks sit beside consonants.
- **Naming:** the variant name matches `rules/base.xml.in`; ISO 639 codes correct
  (`shn`); `description`/`shortDescription` present and translatable.
- **Scope:** only the symbols block/file and `base.xml.in` change; no reformatting
  of unrelated keys; generated files not hand-edited.
- **Compatibility:** whether existing `mm(shn)` users are affected, and whether a
  new variant name is the safer choice.
- **Testing evidence:** which distro, session type, and code points verified.
- **Sign-off:** DCO `Signed-off-by` line present.

## 5. After review

- Address review in new commits; squash only if asked.
- If they prefer a new layout instead of a variant, move the block to
  `symbols/shn` and add a `<layout>` entry — the review usually states this.
- Once merged, remove any side-loaded copy from our installer that duplicates
  the upstream variant, or keep it only for distros that lag the release.

## Etiquette

Be concise, cite sources for the code points, keep the discussion to scope, and
thank reviewers. Maintainers are volunteers; a small, tested, focused patch lands
fastest.
