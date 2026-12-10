# Sgaw Karen (ksw) Keyboards

Sgaw Karen keyboard layouts and input methods for Kawthoolei region.

[IBus layout and typing guide](../../../dev/keyboards/ibus/ksw/README.md)

## Character Features
- **Traditional characters**: ၡ (sha), ၢ (eu), ၣ (hathi), ၤ (kepho), ၥ (tha), ၦ (pwa)
- **Complex combinations**: ၢၢ်, ၢၣ်, ၢၥ်, န့ၣ်, လီၤ
- **Cultural identity**: Kawthoolei focus
- **Myanmar digits**: ၀-၉

## Key Mappings
- Q → ဆ, Shift+Q → ၡ (sha)
- E → န, Shift+E → ၢၢ်, Shift+X → ၢ (eu)
- R → မ, Shift+R → ၤ (kepho)
- P → စ, Shift+P → ၦ (pwa)

## Files
- `ibus-table/` - ibus-table input method
- `keymagic/` - KeyMagic layout with ligatures
- `xkb/` - XKB system layout

## Installation
```bash
# Standalone XKB layout (X11)
setxkbmap -layout ksw

# ibus-table
# Add SgawKaren via Settings → Input Sources
```
