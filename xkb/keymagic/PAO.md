# Pa'O keyboard (`blk`)

The Linux layout uses the physical mappings from `PaOStandard.kms`. In KeyMagic, `PaOh.kms` is the older bundled default. On Linux, `blk`, `blk(default)`, `blk(basic)` and `blk(standard)` all load the same map.

On the number row, each key has three assigned levels. For example, physical `2` produces Myanmar digit two (`U+1042`), Shift+2 produces `ၒ` (`U+1052`), and Right Alt+2 produces Pa'O digit two (`U+116D2`). Right Alt acts as `ISO_Level3_Shift`. The Pa'O digits occupy `U+116D0` through `U+116D9` and need a font that covers them.

Preview the workspace layout without changing the active keyboard. From `linux-keyboards-xkb-ibus/`, run:

```sh
XKB_CONFIG_EXTRA_PATH="$PWD/xkb/keymagic" tecla blk
```

In that same window select **1** (Normal), **2** (Shift), then **3** (AltGr). These are levels within group 1, not separate layouts. The third level adds digits on the number row; it is not a third alphabet. See the [libxkbcommon guide](https://xkbcommon.org/doc/current/) for how XKB key types select levels.

Shift+R (physical `AD04`) produces a fixed sequence in KeyMagic. In plain XKB it selects `VoidSymbol` and types nothing: there is no placeholder or substitute character. Unshifted R still produces `U+1019`. Context-sensitive KeyMagic features such as reordering, double-tap conversions and smart backspace require an input method.

Plain minus types the minus sign (`U+2212`), and Shift+minus types underscore. The slash key, Shift+slash and Shift+Space produce no text from an empty KeyMagic composition; the XKB port uses `VoidSymbol` for those positions.

Tecla previews: [Normal](../../exports/karen/blk-normal.png), [Shift](../../exports/karen/blk-shift.png), [Right Alt](../../exports/karen/blk-altgr.png).
