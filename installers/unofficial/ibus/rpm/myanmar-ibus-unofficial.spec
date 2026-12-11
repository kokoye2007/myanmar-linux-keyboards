Name:           myanmar-ibus-unofficial
Version:        %{pkgversion}
Release:        1%{?dist}
Summary:        Unofficial Karen, Pa'o and Shan IBus engines

License:        MIT
URL:            https://github.com/kokoye2007/myanmar-linux-keyboards
Source0:        %{name}-%{version}.tar.gz
Requires:       ibus, ibus-table
Recommends:     python3-gobject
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

%files
%{_datadir}/ibus-table
%{_datadir}/ibus/component
%{_datadir}/myanmar-linux-keyboards

%changelog
* Fri Dec 11 2026 Myanmar Linux Keyboards <dev@users.noreply.github.com> - 1.0.0-1
- Initial unofficial IBus engines: Karen, Pa'o, Shan.
