# Plan review: unofficial installer strategy

Date: 2026-12-11
Scope: the overall approach in `REF-unofficial-installer.md` (patching distro-owned XKB files via bash/deb/rpm/arch installers) rather than the individual code defects, which are in `REPORT-unofficial-installer-audit.md`.

## The plan, restated

Ship Karen, Pa'o, and Shan variants immediately by patching `/usr/share/X11/xkb/` files in place, with once-only backups in `/var/backups/myanmar-xkb/`, restore on removal, and four delivery channels (bash script, `.deb`, `.rpm`, Arch package + local repo). Upstreaming via `upstream/` is the long-term home.

## What the plan gets right

1. **Patching in place instead of shipping full distro files is the correct call.** The installed `symbols/mm` and rules files differ per distro and per release (Debian ships 2.46 today, upstream master already diverges). A payload that carries whole files would clobber distro-specific patches and rot on every update. Patching survives version drift and keeps the diff reviewable.

2. **Backup-once is the right invariant.** Overwrite-on-install backups are the classic trap: install → distro upgrade → uninstall restores a *patched* file as if it were pristine. Refusing to overwrite the first backup eliminates that class of failure entirely.

3. **`/var/backups/` is the right location.** It is the conventional place for locally-created recovery data, survives package operations, and is included in most backup regimes.

4. **Four delivery channels match how users actually install things.** A tarball-only answer would exclude the majority of targets; matching each distro's native format makes removal behave like removal.

5. **Explicitly framing upstream as the end state** keeps the right incentive. Every doc points back to `upstream/README.md`; the unofficial route is labelled a stopgap in every README. This prevents the patch layer from becoming permanent infrastructure.

## Where the plan is weak

1. **The upgrade story is the real gap, and the plan defers it.** Any `xkb-data`/`xkeyboard-config` upgrade replaces the patched files and silently drops the variants. The plan notes "re-run the installer" but installs no hook. Users will lose the layouts within weeks and reasonably conclude the package is broken. A pacman hook, an apt `DPkg::Post-Invoke`, or a dnf plugin is not optional polish — it is the difference between a working distribution method and a support burden. The REF lists this as an open question; it should be a requirement for any release.

2. **The `prerm`-deletes-files step contradicts the plan's own safety goal.** The REF's stated principle is "restore on removal", but the Debian flow (and current implementation) deletes the live files *before* the restore runs, creating a window where the system has no XKB data. The plan should have specified: packages never remove the XKB files; they only restore. This is fixed in the audit (F1) but it originated in the plan's flow table.

3. **Plan and implementation split responsibility awkwardly.** The REF says the bash installer should "validate the patch applies (`patch --dry-run`) or the files are unmodified since the recorded hash" — but the implementation patch by composition instead, and never checks for third-party modifications. Either drop the requirement from the REF or implement it (audit F6). A plan that outlives its implementation as unmet requirements is worse than no plan.

4. **No answer for `base.lst`/`evdev.lst` necessity.** The plan flags it as optional, the implementation writes both, the docs say desktops mostly read the XML. Shipping code for something the plan itself doubts is backwards; decide first, then implement.

5. **Version and payload provenance are plan-level gaps.** The payload is generated from the local xkeyboard-config commit (`d61d8888`), which is good — but nothing records that linkage in the package (no `payload-source` file, no version string in `package-version`). When someone asks in two years "which upstream commit is this patch against?", nothing answers. The plan should require every artifact to carry its provenance.

6. **Testing plan promised more than it delivered.** The REF's testing section lists "backup idempotency, missing-backup fallback, XML + xkbcomp validation" — all implemented — but also implied cross-distro validation that never happened (RPM built only, Arch syntax-checked only). A plan should not present unshipped validation as shipped.

## Risks the plan accepts (worth stating explicitly)

- **Conflict with the distro package owner is structural, not incidental.** `dpkg -S symbols/mm` will report `xkb-data` owns the file we modified; a future `apt install --reinstall xkb-data` silently erases our work without warning. The plan cannot fix this; only the upstream merge can.
- **Backups are unowned, unversioned state.** After `purge` (once F4/F5 land) they vanish; before that they accumulate. There is no tooling to answer "is my backup current with what was installed?"
- **No signature or checksum story for the packages themselves.** A local Arch repo with `SigLevel = Required` needs a key; none is provisioned. The README now documents the `pacman-key --add/--lsign-key` client step and HTTPS hosting, but no key exists yet, so the flow is documented rather than ready.
- **Wayland compositors may ignore the patched files entirely** until relogin; nothing in the plan or docs tells the user how to verify activation beyond `setxkbmap` on X11.

## Verdict on the plan

**Sound architecture, incomplete operations story.** The core decisions (patch in place, backup once, native packaging, upstream as terminus) are correct and I would not change them. The plan's weaknesses are operational: no upgrade hook, a self-contradicting removal flow, requirements stated but not implemented, and cross-distro testing promised but not done. Fix F1–F6 from the audit, promote the upgrade hook from "open question" to "release blocker", and record payload provenance in every artifact. After that, the plan is fit to distribute as an explicitly temporary measure.

## Sequencing recommendation

1. Land audit fixes F1–F6 on `unofficial-installer`.
2. Implement one upgrade re-application mechanism per distro family (pacman hook first: cheapest, most concrete).
3. Add provenance (`payload-source` with the xkeyboard-config commit hash) and single-source the version.
4. Native-distro install tests (containers are fine) for RPM and Arch.
5. Only then publish; keep the upstream request moving in parallel, since that is the actual fix.
