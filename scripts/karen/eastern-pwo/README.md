# Eastern Pwo Karen (kjp) Keyboards

Eastern Pwo Karen keyboard layouts and input methods.

## Character Features
- **Unique characters**: ၮ (nna), ၯ (ywa), ၰ (ghwa)
- **Mon integration**: ၜ, ၚ, ၞ
- **Shan features**: ႂ, ႋ
- **Myanmar digits**: ၀-၉

## Key Mappings
- P → စ; Shift+P → ဏ (U+100F) in standalone XKB `kjp`, or ၮ (U+106E) in the legacy `mm(kjp)` variant.
- [ → ဟ, Shift+[ → ၯ (ywa)
- ] → ☆, Shift+] → ၰ (ghwa)

## Files
- `ibus-table/` - ibus-table input method
- `keymagic/` - KeyMagic layout with ligatures
- `xkb/` - XKB system layout

## Installation
```bash
# XKB layout
setxkbmap mm kjp

# ibus-table
# Add via Settings → Input Sources → Other → EasternPwoKaren
```
