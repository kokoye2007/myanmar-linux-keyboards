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

   curl -fsSL https://raw.githubusercontent.com/kokoye2007/myanmar-linux-keyboards/unofficial-installer/installers/unofficial/bootstrap.sh | sudo sh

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
``--version V``              Install a specific release tag (default: latest).
``--dry-run``                Show the plan, change nothing.
``--yes``                    Skip the confirmation prompt.
``--uninstall``              Restore the original XKB files.
===========================  ==================================================

Environment
~~~~~~~~~~~

``MYANMAR_XKB_REPO``
   Override ``owner/repo`` (default ``kokoye2007/myanmar-linux-keyboards``).

``MYANMAR_XKB_REF``
   Override the git ref used for raw scripts (default
   ``unofficial-installer``).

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
