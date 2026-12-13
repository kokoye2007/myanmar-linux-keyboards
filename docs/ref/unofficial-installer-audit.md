# Audit report: unofficial XKB installers

Date: 2026-12-11
Scope: `installers/unofficial/**` (bash installer, Debian, RPM, Arch packaging), commit `cae099f` on branch `unofficial-installer`.
Method: static code review plus execution of the two shipped test suites. No native RPM/Arch install, no real system install, no live desktop check.

Verdict: the happy path works as tested, but **one design flaw makes removal unsafe on a real system**, and several smaller defects could corrupt or mislead. Do not distribute until F1–F3 are fixed.

## Findings

### F1 · High · `prerm` destroys the only recovery copy
**Status: fixed.** No script deletes live distro files. Debian `prerm remove|deconfigure`, RPM `%preun` (`$1 -eq 0`) and Arch `pre_remove` restore while the library is still installed; `postrm`/`%postun`/`post_remove` need no library. Restore failure logs a reinstall hint and exits 0. Covered by `tests/test-deb.sh` (dpkg ordering, library deleted before `postrm`).

`DEBIAN/prerm` (phase `remove-files`) deletes `symbols/mm`, `rules/base.xml`, and `rules/evdev.xml`. The *only* copies of the originals are in `/var/backups/myanmar-xkb/`. Between `prerm` and `postrm` the system has no working XKB data; if the machine crashes there, `postrm` never runs, and the user is left with a broken XKB tree and only our backups to recover from.

Worse: the REF (line 70) says `prerm` should not delete the backups — it doesn't — but the *deletion of the live files* was never part of the REF's Ubuntu flow either. The correct Debian pattern is: `prerm` does nothing to the XKB files; `postrm` restores them from the backups.

Test gap: `tests/test-deb.sh` asserts only that `symbols/mm` is gone after `prerm`. It cannot catch this because it never simulates a crash between phases. The test passes while encoding the wrong behaviour.

Fix: make `prerm` a no-op for the XKB tree (or restore there instead), and let `postrm` restore. Then the "deleted but not restored" window disappears entirely.

### F2 · High · payload and library are not atomic as a unit
**Status: fixed.** Symbols, XML and `.lst` are each built as a same-directory temp copy and moved into place; temps are removed on failure. `tests/test-installer.sh` asserts no temp files remain. (No `xkbcomp` dry run yet.)

`add_symbol_variants` appends variant blocks directly with `>> "$mm"` (lib-myanmar-xkb.sh:109). If the process dies mid-append — power loss, OOM kill, disk full — `symbols/mm` is left truncated or half-written, and the pristine backup is the only recovery. The other steps use `atomic_install`/`.tmp`+`mv`; the append does not.

Fix: write the composed file to `mm.myanmar-tmp` in the same directory, verify it parses (`xkbcomp` dry run or at least non-empty and ends with a `};`), then `mv` over. Same for the `.lst` awk outputs, which already use `.tmp` but never verify.

### F3 · Medium · no verification that backups are actually restorable
**Status: fixed.** Every backup has a `.sha256` sidecar; `restore_one` verifies it and refuses a mismatching file with a reinstall hint. Covered in `test-installer.sh` and `test-deb.sh`.

`ensure_backup` records a `.sha` sidecar (lib:58) but **nothing ever reads it**. `restore_all` copies blindly. If a backup is corrupt or zero-byte despite the `-s` check at creation, restore "succeeds" into a broken XKB tree.

Fix: in `restore_all`, compare `file_sha backup` against the `.sha` sidecar when present and fail loudly on mismatch; optionally verify the restored tree with `xmllint` for the XML files.

### F4 · Medium · Debian maintainer scripts ignore the `$1` phase argument entirely
**Status: fixed.** Scripts dispatch on the real `$1`: `preinst install|upgrade` does nothing; `postinst configure` backs up then patches; `postinst abort-*` re-patches; `prerm upgrade` does nothing; `postrm purge` removes the backup directory. Upgrade and purge are driven by `test-deb.sh`.

`preinst`/`postinst`/`prerm`/`postrm` run their PHASE on **every** invocation, including `postrm`-upgrade (`$1 = upgrade`, `$2 = <old-version>`) and failed-install unwinds. Concretely:

- `postrm` with `$1 = purge` should also delete `/var/backups/myanmar-xkb/`; it never does, so user data survives purge forever.
- On `upgrade`, `postinst` re-patches over a possibly-different xkb-data version without checking the recorded `package-version` still matches — silently wrong output.

Fix: dispatch on `$1`: `install|upgrade` → backup+patch; `purge` → restore + delete backup dir; `remove` → restore only. Guard `dpkg`-related actions on `$1`.

### F5 · Medium · purge keeps user-visible state
**Status: fixed.** Backups are removed after a successful restore (final remove) and on `postrm purge`. They are kept when restore fails, so recovery data is not lost.

Related to F4: nothing ever cleans `/var/backups/myanmar-xkb/`. The backups are "never overwritten" by design (good) but also never removed, so a user who purges keeps stale backups of a years-old xkb-data, and a later reinstall could confuse the operator about which original is authoritative.

Fix: `postrm purge` removes the backup directory after a successful restore. Keep backups on plain `remove` (reinstall may follow).

### F6 · Medium · patch does not detect a third-party-modified `symbols/mm`
**Status: fixed, with a different policy.** `ensure_backup` keeps the backup while the live file is our patched output (recorded `.patched.sha256`), and refreshes it when the distro replaced the file. Restore leaves a distro-replaced file alone. Third-party patches are not detected separately.

The REF (step 4) required a `patch --dry-run` or hash check before modifying. The implementation backs up whatever is on disk, then appends. If another unofficial package already patched `symbols/mm` differently, we stack our patch on theirs, and `--uninstall` then restores *their* file, not the distro's. The user's mental model — "uninstall returns me to stock" — breaks.

Fix: at backup time, if a backup already exists, compare the current file's hash to the recorded `.sha`; on mismatch, warn that a third-party change is present and require `--force` (bash) or refuse (packages).

### F7 · Low · `install-xkb-system.sh` strips `-` prefixed lines from its own usage
**Status: open** (cosmetic; usage range adjusted for the new header only).

`usage()` is implemented as `sed -n '2,13p' "$self" | sed 's/^# \{0,1\}//'`. It prints comment lines 2–13 of the file. Fragile: reordering the header comment changes help output silently, and the `--help` text can drift from actual behaviour with no test. Low impact, but it is the one thing every user reads.

Fix: heredoc the usage text in the script body like the other installers do.

### F8 · Low · `set -eu` + sourced library with unbound defaults
**Status: fixed** for new code: library state variables are `_xx_`-prefixed and set before use.

`install-xkb-system.sh` runs `set -eu`, then sources `lib-myanmar-xkb.sh`, which assigns `XKB_ROOT=${XKB_ROOT:-/}` — fine. But `restore_all` uses `restored`/`missing` without `local` (not available in POSIX `sh`) and `add_symbol_variants` uses `added`; if any of these were ever set in the caller's environment the behaviour would change silently. Currently unreachable, but one refactor away from a bug.

Fix: prefix internal state variables (`_mxk_restored` etc.) or unset them at function entry.

### F9 · Low · RPM/Arch paths are unverified
**Status: partly addressed.** RPM scriptlets inspected with `rpm -qp --scripts` after a local build (no `%pre`); Arch source tarball built and verified by `arch/build-pkg.sh --source-tarball`. No native RPM/Arch install test yet. Version is single-sourced from `VERSION`.

`rpmbuild` produced a valid package and `bash -n`/`shellcheck` pass on the Arch hooks, but neither package was installed on its native distro. The RPM `%postun` uses `$1 -eq 0` correctly, but the Arch `pre_upgrade` forwards `"$@"` into `backup_all`-taking-no-args — harmless only because the hooks ignore arguments. Both packages also embed `1.0.0` in four places each (spec, PKGBUILD, build scripts, README); bumping the version requires editing all of them, and they can drift.

Fix: single-source the version (e.g. a `VERSION` file both build scripts read), and add native-distro CI or a container-based install test before distributing.

### F10 · Low · README overstates test coverage
**Status: fixed.** README test section states what each suite covers and what is not exercised natively.

`installers/unofficial/README.md` says the suites assert "removal restores the original hash, and a missing backup is handled" — true for the bash and deb tests — but the same section implies all four installers are tested. The RPM and Arch packages are built/syntax-checked only. A reader could ship them untested.

Fix: split the "Tests" section into verified (bash, deb) and built-but-uninstalled (rpm, arch), matching the TODO item that already says this.

## What is actually solid

- Backup-once policy with `.sha` sidecars and `cp -a` is right, and the tests prove restore returns the exact original hash.
- Fake-root testing via `XKB_ROOT` is genuinely useful; both suites run hermetically and would catch payload drift.
- Payload generated from the verified xkeyboard-config commit (`d61d8888`) rather than hand-copied; the Shan digit and variant blocks match what upstream review will see.
- `setxkbmap`-style `.lst` and DTD-validated XML changes are consistent with what a desktop picker reads.
- Idempotency is real: re-running does not duplicate blocks (tested).

## Recommended order of work

1. F1 (prerm/postrm swap) — safety.
2. F2 (atomic composition) — data integrity.
3. F4+F5 (phase dispatch and purge) — correctness of the Debian contract.
4. F3, F6 — verification before and after.
5. F7–F10 — polish before any distribution.

## Test gaps to close

- No test simulates failure *between* phases (crash after `prerm`, disk-full during `postinst`).
- No test drives the maintainer scripts through `$1 = upgrade` and `purge`.
- No test covers a third-party-modified `symbols/mm` (F6 path).
- No native RPM or Arch install test.
- `--help` output is not asserted anywhere.

## Additional defects fixed (2026-12-14)

- RPM `%pre` sourced the library before the package files existed, aborting a fresh install: `%pre` removed; backup and patch run in `%post`.
- Debian upgrade failed (old `prerm upgrade` deleted the files, then `ensure_backup` checked the live file before the backup): `prerm upgrade` is a no-op and `ensure_backup` heals a missing live file from a valid backup.
- `XKB_VARIANTS` was hard-coded to four names while the payload carries six: it is now the first column of `payload/variants.lst`, and `tests/test-payload.sh` checks the lst, XML and symbols sets agree.
- `.lst` files were patched but never backed up or restored: now optional backed-up files (skipped when absent).
- Stale once-only backup after a distro upgrade: refreshed when the live file is not ours; restore never overwrites a distro-replaced file.
