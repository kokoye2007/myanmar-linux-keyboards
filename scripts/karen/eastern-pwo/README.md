# Eastern Pwo Karen (kjp) Keyboards

Eastern Pwo Karen keyboard layouts and input methods.

## Character Features
- **Unique characters**: ၮ (nna), ၯ (ywa), ၰ (ghwa)
- **Mon integration**: ၜ, ၚ, ၞ
- **Shan features**: ႂ, ႋ
- **Myanmar digits**: ၀-၉

## Key Mappings
- Standalone XKB `kjp`, the direct IBus table, and the KeyMagic source: Shift+Y → ရ (U+101B), Shift+7 → `&` (U+0026), Shift+P → ဏ (U+100F). Unshifted P types စ.
- Legacy `mm(kjp)` differs: Shift+P → ၮ (U+106E).
- [ → ဟ, Shift+[ → ၯ (ywa)
- ] → ☆, Shift+] → ၰ (ghwa)

## Files
- `ibus-table/` - ibus-table input method
- `keymagic/` - KeyMagic layout with ligatures
- `xkb/` - XKB system layout

## Installation
```bash
# Standalone XKB layout (X11)
setxkbmap -layout kjp

# Legacy XKB variant (X11)
setxkbmap -layout mm -variant kjp

# ibus-table
# Add via Settings → Input Sources → Other → EasternPwoKaren
```
