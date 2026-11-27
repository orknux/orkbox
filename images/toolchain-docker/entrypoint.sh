#!/bin/sh
# Starts the engine beside the session's own command rather than in front of
# it: a host that cannot run one still gets a working session.
dockerd >/var/log/dockerd.log 2>&1 &
exec "$@"
