Name:           myanmar-ibus-unofficial
# The version comes only from installers/unofficial/ibus/VERSION; build-rpm.sh
# passes it as --define "pkgversion X". There is deliberately no default.
%if "%{?pkgversion}" == ""
%{error:define pkgversion (build via ibus/rpm/build-rpm.sh)}
%endif
Version:        %{pkgversion}
Release:        1%{?dist}
Summary:        Unofficial Karen, Pa'o and Shan IBus engines

License:        MIT
URL:            https://github.com/kokoye2007/myanmar-linux-keyboards
Source0:        %{name}-%{version}.tar.gz
Requires:       ibus, ibus-table
Recommends:     python3, python3-gobject
BuildArch:      noarch

%description
Installs direct IBus tables for Eastern Pwo Karen, Sgaw Karen, Western Pwo
Karen, Pa'o and Shan Standard, plus the optional Western Pwo contextual engine.
Unofficial: these engines are not part of the distribution's IBus packages.

%prep
%setup -q

%build
:

%install
# The tarball already contains the staged tree built by build-ibus.sh.
cp -a %{_builddir}/%{name}-%{version}/. %{buildroot}/

%pre
# Back up hand-installed (unowned) tables we are about to replace. Uses only the
# system, never package files (not unpacked yet). Never fails the transaction.
# Only on a fresh install ($1 == 1): rpm has already rejected files owned by
# another package, so any table present now is unowned. Do not call rpm here;
# querying the database from a scriptlet can block on the transaction lock.
[ "$1" -eq 1 ] || exit 0
for name in eastern-pwo-karen sgaw-karen western-pwo-karen pao-karen shan-standard ctd; do
    f=/usr/share/ibus-table/tables/$name.db
    [ -f "$f" ] || continue
    mkdir -p /var/backups/myanmar-ibus 2>/dev/null || :
    if cp -p -- "$f" "/var/backups/myanmar-ibus/$name.db.$(date +%%Y%%m%%d%%H%%M%%S)" 2>/dev/null; then
        echo "myanmar-ibus: backed up unowned $f to /var/backups/myanmar-ibus" >&2
    else
        echo "myanmar-ibus: warning: replacing unowned $f (backup failed)" >&2
    fi
done
exit 0

%post
command -v ibus >/dev/null 2>&1 && ibus write-cache --system >/dev/null 2>&1 || :
echo "myanmar-ibus: run 'ibus restart' (or log out and in) to load the engines" >&2
exit 0

%postun
command -v ibus >/dev/null 2>&1 && ibus write-cache --system >/dev/null 2>&1 || :
echo "myanmar-ibus: run 'ibus restart' to refresh the engine list" >&2
exit 0

%files
%{_datadir}/ibus-table
%{_datadir}/ibus/component
%{_datadir}/myanmar-linux-keyboards

%changelog
* Mon Dec 14 2026 Myanmar Linux Keyboards <dev@users.noreply.github.com> - 1.0.3-1
- Version from ibus/VERSION; Chin (ctd) table included.
* Fri Dec 11 2026 Myanmar Linux Keyboards <dev@users.noreply.github.com> - 1.0.0-1
- Initial unofficial IBus engines: Karen, Pa'o, Shan.
