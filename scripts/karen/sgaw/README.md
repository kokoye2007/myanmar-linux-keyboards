# Sgaw Karen (ksw) Keyboards

Sgaw Karen keyboard layouts and input methods for Kawthoolei region.

## Character Features
- **Traditional characters**: ၡ (sha), ၢ (eu), ၣ (hathi), ၤ (kepho), ၥ (tha), ၦ (pwa)
- **Complex combinations**: ၢၢ်, ၢၣ်, ၢၥ်, န့ၣ်, လီၤ
- **Cultural identity**: Kawthoolei focus
- **Myanmar digits**: ၀-၉

## Key Mappings
- Q → ဆ, Shift+Q → ၡ (sha)
- In standalone XKB, E → န and Shift+E produces no text.
- R → မ, Shift+R → ၤ (kepho)
- P → စ, Shift+P → ၦ (pwa)

## Files
- `ibus-table/` - ibus-table input method
- `keymagic/` - KeyMagic layout with ligatures
- `xkb/` - XKB system layout

## Installation
```bash
# Standalone XKB layout
setxkbmap -layout ksw

# ibus-table
# Add via Settings → Input Sources → Other → SgawKaren
```

KeyMagic sources are for the [KeyMagic input method](https://keymagic.net); the release installers do not install KeyMagic.
