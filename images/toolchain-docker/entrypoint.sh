#!/bin/sh
# Starts the engine beside the session's own command rather than in front of
# it: a host that cannot run one still gets a working session.
# ORKBOX_DOCKERD_ARGS adds flags, e.g. through ORKBOX_SESSION_ENV.
# shellcheck disable=SC2086
dockerd ${ORKBOX_DOCKERD_ARGS:-} >/var/log/dockerd.log 2>&1 &
exec "$@"
