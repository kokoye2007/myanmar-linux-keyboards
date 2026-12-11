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
Adds Eastern Pwo Karen (kjp), Western Pwo Karen (pwo), S'gaw Karen (ksw), and
Pa'o (blk) variants to the Burmese (mm) layout, and changes mm(shn) to emit Shan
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

%pre
. %{_datadir}/myanmar-xkb/lib-myanmar-xkb.sh
backup_all || { echo 'myanmar-xkb: backup failed; refusing to install' >&2; exit 1; }
exit 0

%post
. %{_datadir}/myanmar-xkb/lib-myanmar-xkb.sh
patch_xkb %{_datadir}/myanmar-xkb/payload || { echo 'myanmar-xkb: patch failed' >&2; exit 1; }
exit 0

%preun
if [ "$1" -eq 0 ]; then
    . %{_datadir}/myanmar-xkb/lib-myanmar-xkb.sh
    for rel in $XKB_FILES; do rm -f -- "$XKB_PREFIX/$rel" 2>/dev/null || true; done
fi
exit 0

%postun
if [ "$1" -eq 0 ]; then
    . %{_datadir}/myanmar-xkb/lib-myanmar-xkb.sh
    if restore_all; then
        :
    else
        echo 'myanmar-xkb: no backup found; run: dnf reinstall xkeyboard-config' >&2
    fi
fi
exit 0

%files
%{_datadir}/myanmar-xkb

%changelog
* Fri Dec 11 2026 Myanmar Linux Keyboards <dev@users.noreply.github.com> - 1.0.0-1
- Initial unofficial package: Karen and Pa'o variants, Shan digits.
