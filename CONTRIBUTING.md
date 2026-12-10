# Contributing to Myanmar Linux Keyboards

See [docs/new-keyboard.md](docs/new-keyboard.md) for the source-to-runtime workflow, provenance, and validation requirements. KeyMagic KMS files and [KeyMagic](https://keymagic.net) are source/reference material; Linux releases target XKB and/or IBus.

## How to Contribute

1. **Fork** the repository
2. **Create** a feature branch
3. **Make** your changes
4. **Test** thoroughly
5. **Submit** a Pull Request

## Adding New Languages

### Requirements
- Unicode specification compliance
- Native speaker validation
- Cross-platform compatibility
- Comprehensive documentation

### Process
1. Create language directory structure
2. Implement XKB layout
3. Create ibus-table definition
4. Add KeyMagic script (optional)
5. Update installers
6. Add documentation
7. Submit PR with tests

## Code Standards

- Follow existing naming conventions
- Include comprehensive comments
- Test on multiple distributions
- Document all features

## Language Experts Needed

We welcome contributions from native speakers and language experts for:
- Layout validation
- Character mapping verification
- Cultural usage guidance
- Translation of documentation
