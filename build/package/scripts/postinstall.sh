#!/bin/sh

set -e

FEDRRR_USER="feedrrr"
FEEDRRR_SERVICE="feedrrr.service"

# Find out if this is a first install or an update.
# DEB: $1 is "configure". $2 is empty on first install.
# RPM: $1 is "1" on first install and "2" on update.
action="install"
case "$1" in
    configure)
        if [ -n "$2" ]; then
            action="upgrade"
        fi
        ;;
    2)
        action="upgrade"
        ;;
esac

if ! getent group "${FEDRRR_USER}" >/dev/null 2>&1; then
    groupadd --system "${FEDRRR_USER}"
fi
if ! getent passwd "${FEDRRR_USER}" >/dev/null 2>&1; then
    useradd --system --gid "${FEDRRR_USER}" --no-create-home \
        --shell /usr/sbin/nologin "${FEDRRR_USER}"
fi

if [ -d /run/systemd/system ]; then
    systemctl daemon-reload

    if [ "$action" = "install" ]; then
        systemctl enable --now "${FEEDRRR_SERVICE}"
    else
        if systemctl is-active --quiet "${FEEDRRR_SERVICE}"; then
            systemctl restart "${FEEDRRR_SERVICE}"
        fi
    fi
fi
