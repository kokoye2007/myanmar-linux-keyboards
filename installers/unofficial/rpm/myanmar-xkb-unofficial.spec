Name:           myanmar-xkb-unofficial
Version:        %{pkgversion}
Release:        1%{?dist}
Summary:        Unofficial Karen, Pa'o and Shan XKB variants

License:        MIT
URL:            https://github.com/kokoye2007/myanmar-linux-keyboards
Source0:        %{name}-%{version}.tar.gz
Requires:       xkeyboard-config
BuildArch:      noarch

%description
Adds Eastern Pwo Karen (kjp), Western Pwo Karen (pwo), S'gaw Karen (ksw),
Pa'o (blk), Chin (ctd) and Mizo (lus) variants to the Burmese (mm) layout, and changes mm(shn) to emit Shan
digits U+1090-U+1099. Unofficial: patches files owned by xkeyboard-config, backs
them up first, and restores them on removal.

%prep
%setup -q

%build
:

%install
mkdir -p %{buildroot}%{_datadir}/myanmar-xkb/payload
install -m 0644 lib-myanmar-xkb.sh %{buildroot}%{_datadir}/myanmar-xkb/
install -m 0644 payload/* %{buildroot}%{_datadir}/myanmar-xkb/payload/

# No scriptlet sources the library before the package files exist (%pre) or after
# they are gone (%postun). %post runs on install and upgrade (the new files are in
# place); %preun with $1 -eq 0 (final erase) restores while the library still exists.

%post
. %{_datadir}/myanmar-xkb/lib-myanmar-xkb.sh
payload=%{_datadir}/myanmar-xkb/payload
load_variants "$payload" || exit 1
backup_all || { echo 'myanmar-xkb: backup failed; refusing to patch' >&2; exit 1; }
patch_xkb "$payload" || { echo 'myanmar-xkb: patch failed' >&2; exit 1; }
exit 0

%preun
if [ "$1" -eq 0 ]; then
    lib=%{_datadir}/myanmar-xkb/lib-myanmar-xkb.sh
    if [ -f "$lib" ]; then
        . "$lib"
        safe_restore %{_datadir}/myanmar-xkb/payload
    else
        echo 'myanmar-xkb: library missing; run: dnf reinstall xkeyboard-config' >&2
    fi
fi
exit 0

%transfiletriggerin -- %{_datadir}/X11/xkb
# xkeyboard-config (or another package) replaced files under X11/xkb: refresh
# the stale backups and re-apply. Never fail the transaction.
if [ -f %{_datadir}/myanmar-xkb/lib-myanmar-xkb.sh ]; then
    . %{_datadir}/myanmar-xkb/lib-myanmar-xkb.sh
    patch_xkb %{_datadir}/myanmar-xkb/payload \
        || echo 'myanmar-xkb: re-apply failed after xkeyboard-config update; run: dnf reinstall myanmar-xkb-unofficial' >&2
fi
exit 0

%postun
# Nothing here needs the library (it is already removed).
exit 0

%files
%{_datadir}/myanmar-xkb

%changelog
* Mon Dec 14 2026 Myanmar Linux Keyboards <dev@users.noreply.github.com> - 1.0.5-1
- Restore in %preun (final erase) while the library exists; no lib use in %pre/%postun.
* Fri Dec 11 2026 Myanmar Linux Keyboards <dev@users.noreply.github.com> - 1.0.0-1
- Initial unofficial package: Karen and Pa'o variants, Shan digits.
