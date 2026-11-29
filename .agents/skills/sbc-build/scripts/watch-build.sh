#!/bin/bash
# Wait for a background build chain to finish, then wake the pi agent in tmux.
#
# PI-HARNESS ONLY: pi has no callback when a background process exits; other
# harnesses (e.g. Claude Code) notify the agent themselves and don't need this.
#
# Usage: watch-build.sh <statusfile> <done-pattern> [tmux-target]
#   watch-build.sh /tmp/sbc-build-all.status "MESA DONE" sbc:0.0
#
# Without a tmux target it just blocks until the pattern appears (useful for
# `&&`-chaining in a driver script). With a tmux target it additionally
# sends a prompt into the pi TUI pane, so the agent reports without being asked.

set -u

STATUSFILE=${1:?usage: watch-build.sh <statusfile> <done-pattern> [tmux-target]}
PATTERN=${2:?usage: watch-build.sh <statusfile> <done-pattern> [tmux-target]}
TMUX_TARGET=${3:-}

while ! grep -q "${PATTERN}" "${STATUSFILE}" 2>/dev/null; do
  sleep 60
done

if [ -n "${TMUX_TARGET}" ]; then
  tmux send-keys -t "${TMUX_TARGET}" \
    "De achtergrondbouw is af ('${PATTERN}' staat in ${STATUSFILE}). Geef me alsjeblieft een statusupdate." Enter
else
  tail -10 "${STATUSFILE}"
fi
