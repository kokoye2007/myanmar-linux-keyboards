# Sgaw Karen (Kawthoolei) keyboard

This sheet documents the KeyMagic-derived XKB layout at [`xkb/keymagic/symbols/ksw`](../../xkb/keymagic/symbols/ksw). The PNG and PDF show the direct output for each physical key: the center is unshifted and the upper-right value is shifted.

- [PNG layout](ksw.png)
- [PDF layout](ksw.pdf)
- [SVG layout](ksw.svg)
- Source and limitations: [`KAREN.md`](../../xkb/keymagic/KAREN.md)

The base outputs include A=`ဒ` (`U+1012`), M=`ၥ` (`U+1065`), and period=`ၣ` (`U+1063`), each emitting only the first character of the former KeyMagic sequence. Shift on all three emits nothing. Other keys retain US punctuation unless overridden: for example, Shift+slash produces `?`. Context-sensitive medial, diacritic, e-vowel, and shortcut behavior remains outside this static XKB layout.
