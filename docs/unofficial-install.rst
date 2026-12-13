Unofficial installers
=====================

These install the Karen, Pa'o and Shan XKB variants system-wide without cloning
the repository or editing XKB files by hand.

.. warning::

   **Unofficial.** The packages modify files owned by ``xkb-data`` (Debian,
   Ubuntu) or ``xkeyboard-config`` (Fedora, RHEL, Arch). A distribution upgrade
   replaces those files. On Arch a pacman hook re-applies the patch; on Debian
   and RPM you must re-run the installer after an upgrade. The permanent fix is
   the upstream request in ``upstream/``.

Quick install
-------------

One command, no git clone::

   curl -fsSL https://raw.githubusercontent.com/kokoye2007/myanmar-linux-keyboards/main/installers/unofficial/bootstrap.sh | sudo sh

The script prints your distribution and version, asks for confirmation, then:

* Debian/Ubuntu: downloads the ``.deb`` and installs it with ``apt-get``.
* Fedora/RHEL: downloads the ``.rpm`` and installs it with ``dnf``.
* Arch: patches the XKB files directly (no repository is published).
* Unknown distribution: uses the generic file patcher.

Pass ``--source`` to skip the package and always patch files directly::

   curl -fsSL .../bootstrap.sh | sudo sh -s -- --source

Options after ``sh -s --``:

===========================  ==================================================
``--source``                 Patch files directly, do not use a package.
``--version V``              Install release ``X.Y.Z`` (or a tag such as
                             ``xkb-vX.Y.Z``) for the selected stream(s);
                             default: latest. Must exist, or the run fails.
``--xkb-version V``          Same, XKB only.
``--ibus-version V``         Same, IBus only.
``--dry-run``                Show the plan, change nothing.
``--yes``                    Skip the confirmation prompt.
``--uninstall``              Restore the original XKB files.
===========================  ==================================================

Environment
~~~~~~~~~~~

``MYANMAR_XKB_REPO``
   Override ``owner/repo`` (default ``kokoye2007/myanmar-linux-keyboards``).

``MYANMAR_XKB_REF``
   Opt-in override of the git ref used for raw scripts. By default source
   installs are pinned to the release tag that was resolved (never ``main``).
   Setting this (for example ``main``) runs unpinned, unverified scripts as
   root and prints a warning. It is also the only way to use the source
   installer when no release exists yet.

``GITHUB_TOKEN``
   Optional. Sent only to the GitHub API when listing releases, to avoid the
   anonymous rate limit of 60 requests per hour.

Verification and failure behaviour
~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

Each package is checked against ``SHA256SUMS.xkb`` / ``SHA256SUMS.ibus`` from
the same release tag (only the package's own line is used). Downloads use
HTTPS only (TLS 1.2 or newer).

======================================  =====================================
Situation                               Result
======================================  =====================================
Checksum matches                        Package is installed.
Checksum mismatch, sums file missing    Abort, nothing installed, no source
or unfetchable, or no line for the      fallback (a security failure).
package
GitHub API fails (rate limit, 403/500,  Abort with a clear message; suggests
network)                                ``GITHUB_TOKEN`` or ``--version``.
Latest release exists but has no        Source install pinned to that tag.
package for your distribution
No release for the stream               Abort unless ``MYANMAR_XKB_REF`` is
                                        set (see above).
Explicit ``--version`` that does not    Abort, no fallback.
exist
Invalid version string (not             Rejected before any download
``X.Y.Z``)                              (exit 2).
``apt-get``/``dnf``/``yum`` fails       Abort, no source fallback.
======================================  =====================================

What gets installed
-------------------

============================  =========================================
File                          Change
============================  =========================================
``symbols/mm``                Add ``kjp``, ``ksw``, ``pwo``, ``blk``;
                              set ``shn`` digits to U+1090–U+1099
``rules/base.xml``            Register the four variants under ``mm``
``rules/evdev.xml``           Same
``rules/base.lst``, ``.lst``  Add the ``mm:`` lines for pickers
============================  =========================================

Originals are copied once to ``/var/backups/myanmar-xkb/`` as ``*.orig`` and are
never overwritten, so a second install cannot destroy the pristine file. The
patch is idempotent: re-running adds only what is missing.

Activate
--------

X11::

   setxkbmap -layout mm -variant kjp

Wayland: choose the layout in your desktop's input settings; ``setxkbmap`` has no
effect there. The variants appear under **Burmese** in the picker.

Verify::

   setxkbmap -query
   # or open a text field and type; check code points, not glyphs

Remove
------

:: 

   curl -fsSL .../bootstrap.sh | sudo sh -s -- --uninstall

If no backup exists, the script tells you the exact reinstall command for your
distribution instead of guessing.

Native packages
---------------

Prebuilt packages are attached to each release:

* ``myanmar-xkb-unofficial_<version>_all.deb``
* ``myanmar-xkb-unofficial-<version>-1.noarch.rpm``
* ``SHA256SUMS``

Install manually::

   sudo apt install ./myanmar-xkb-unofficial_1.0.0_all.deb
   sudo dnf install ./myanmar-xkb-unofficial-1.0.0-1.noarch.rpm

Building from source
--------------------

Debian::

   cd installers/unofficial/debian && ./build-deb.sh

RPM::

   cd installers/unofficial/rpm && ./build-rpm.sh

Arch (requires ``base-devel``)::

   cd installers/unofficial/arch && ./build-pkg.sh
   sudo pacman -U myanmar-xkb-unofficial-1.0.0-1-any.pkg.tar.zst

Troubleshooting
---------------

Layout not listed
   The desktop reads ``evdev.xml`` at login. Log out and back in, or restart
   the session.

Layout listed but wrong output
   Check ``/var/backups/myanmar-xkb/package-version`` to see which ``xkb-data``
   version was backed up. A distribution upgrade may have replaced the patched
   file; re-run the installer.

``setxkbmap`` has no effect
   You are probably on Wayland. Use the desktop's input settings.

Cannot remove cleanly
   If the backup is gone, reinstall the distribution package
   (``apt-get install --reinstall xkb-data``, ``dnf reinstall xkeyboard-config``,
   ``pacman -S xkeyboard-config``) and then reinstall this package.
