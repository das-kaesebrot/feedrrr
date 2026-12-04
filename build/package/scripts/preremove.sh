#!/bin/sh

set -e

FEEDRRR_SERVICE="feedrrr.service"

if [ "$1" = "remove" ] || [ "$1" = "0" ]; then
    if [ -d /run/systemd/system ]; then
        systemctl disable --now "${FEEDRRR_SERVICE}" || true
    fi
fi
