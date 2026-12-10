"""OU-Shan direct RHS code points in US row order, independent of table data."""


def fixed_outputs():
    # Punctuation is ASCII identity. Digits use Shan digits U+1090-U+1099.
    # Space is passed through; grave starts a KMS state, not a direct rule.
    shifted = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ~!@#$%^&*()_+{}|:"<>?'
    rules = {chr(n): (chr(n) in shifted, chr(n)) for n in range(32, 127)
             if chr(n) != '`' and not chr(n).isdigit()}
    for digit in range(10):
        rules[str(digit)] = False, chr(0x1090 + digit)
    for keys, points in (
        ('qwertyuiop', '1078 1010 107C 1019 1022 1015 1075 1004 101D 1081'),
        ('QWERTYUIOP', 'AA61 107B A9E3 109E 103C 107F 1077 101B 101E 1080'),
        ('asdfghjkl;', '1031 1084 102D 103A 103D 1089 1087 102F 1030 1088'),
        ('ASDFGHJKL:', '1035 1085 102E 1082+103A 1082 1036 1086 A9E6 108A 1038'),
        ('zxcvbnm', '107D 1011 1076 101C 101A 107A 1062'),
        ('ZXCVBNM<>', '107E AA6A A9E0 AA6E 103B 109F 1083 104A 104B'),
    ):
        for key, seq in zip(keys, points.split(), strict=True):
            rules[key] = key in shifted, ''.join(chr(int(p, 16)) for p in seq.split('+'))
    return rules
