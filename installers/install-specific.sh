#!/bin/bash
# Install specific language keyboards

LANGUAGE=$1

if [ -z "$LANGUAGE" ]; then
    echo "Usage: $0 <language>"
    echo "Available: burmese, mon, karen, shan (shn)"
    exit 1
fi

case $LANGUAGE in
    "karen")
        echo "Installing Karen keyboards..."
        installers=$(dirname -- "$0")
        bash "$installers/install-all-xkb.sh" || exit 1
        printf 'ibus\nkjp ksw pwo\n' | "$installers/../run"
        ;;
    "shan"|"shn")
        echo "Installing Shan Standard IBus..."
        installers=$(dirname -- "$0")
        printf 'ibus\nshn\n' | "$installers/../run"
        ;;
    "mon"|"burmese")
        echo "No $LANGUAGE installers are available in this release." >&2
        exit 1
        ;;
    *)
        echo "Unknown language: $LANGUAGE"
        exit 1
        ;;
esac
