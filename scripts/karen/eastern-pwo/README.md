# Eastern Pwo Karen (kjp) Keyboards

Eastern Pwo Karen keyboard layouts and input methods.

## Character Features
- **Unique characters**: ၮ (nna), ၯ (ywa), ၰ (ghwa)
- **Mon integration**: ၜ, ၚ, ၞ
- **Shan features**: ႂ, ႋ
- **Myanmar digits**: ၀-၉

## Key Mappings
- Standalone XKB `kjp`, direct IBus, and updated KeyMagic source: Shift+Y → ရ (U+101B), Shift+7 → `&` (U+0026), and Shift+P → ဏ (U+100F). Unshifted P → စ.
- [ → ဟ, Shift+[ → ၯ (ywa)
- ] → ☆, Shift+] → ၰ (ghwa)

## Files
- `ibus-table/` - ibus-table input method
- `keymagic/` - KeyMagic layout with ligatures
- `xkb/` - XKB system layout

## Installation
```bash
# Standalone XKB layout
setxkbmap -layout kjp

# ibus-table
# Add via Settings → Input Sources → Other → EasternPwoKaren
```

KeyMagic sources are for the [KeyMagic input method](https://keymagic.net); the release installers do not install KeyMagic.
