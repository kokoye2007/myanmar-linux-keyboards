#!/bin/bash
# Install specific language keyboards

LANGUAGE=$1

if [ -z "$LANGUAGE" ]; then
    echo "Usage: $0 <language>"
    echo "Available: burmese, mon, karen, shan"
    exit 1
fi

case $LANGUAGE in
    "karen")
        echo "Installing Karen keyboards..."
        installers=$(dirname -- "$0")
        bash "$installers/install-all-xkb.sh" || exit 1
        printf 'ibus\nkjp ksw pwo\n' | "$installers/../run"
        ;;
    "mon"|"shan"|"burmese")
        echo "No $LANGUAGE installers are available in this release." >&2
        exit 1
        ;;
    *)
        echo "Unknown language: $LANGUAGE"
        exit 1
        ;;
esac
