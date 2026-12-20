#!/usr/bin/env bash
set -euo pipefail

# Run inside the offline bwrap namespace; /work is a fresh private directory.
prime=/work/artifact/prime-agent
socket=/work/run/prime.sock
pane=(tmux -S /work/run/tmux.sock -f /dev/null)
export PRIME_AGENT_CODING_AGENT_DIR=/work/home/.prime/agent
export UV_OFFLINE=1 TERM=xterm-256color
mkdir -p "$PRIME_AGENT_CODING_AGENT_DIR/sessions"
cd /work/project

"$prime" --version
"$prime" --mode daemon --daemon-socket "$socket" </dev/null >/work/daemon.log 2>&1 &
daemon=$!
cleanup() {
    "${pane[@]}" kill-server 2>/dev/null || true
    kill "$daemon" 2>/dev/null || true
    wait "$daemon" 2>/dev/null || true
}
trap cleanup EXIT

observe() { timeout 1 "$prime" list --json --socket "$socket"; }
root='[.sessions[] | select(.rlmDepth == 0 and .attachedClients > 0)] | select(length == 1) | .[0]'
await_observation() {
    local filter=$1 dest=$2 deadline=$((SECONDS + 12))
    until observe >"$dest.tmp" 2>/work/query.log && jq -e "$filter" "$dest.tmp" >/dev/null; do
        if (( SECONDS >= deadline )); then
            cat /work/daemon.log /work/query.log "$dest.tmp" >&2
            "${pane[@]}" capture-pane -pt prime >&2 || true
            return 1
        fi
        sleep 0.1
    done
    mv "$dest.tmp" "$dest"
}

await_observation '.sessions == []' /work/before.json
"${pane[@]}" new-session -d -x 100 -y 28 -s prime \
    "exec $prime --cwd /work/project --session-dir $PRIME_AGENT_CODING_AGENT_DIR/sessions --daemon-socket $socket"
await_observation "$root | .workerState == \"ready\" and .activity == \"idle\" and .cwd == \"/work/project\" and (.sessionId | type == \"string\" and length > 0) and (.activeSessionId | type == \"string\" and length > 0)" /work/live.json
pane_pid=$("${pane[@]}" display-message -pt prime '#{pane_pid}')
test "$(readlink "/proc/$pane_pid/exe")" = "$prime"
jq -c "$root | {rlmDepth, attachedClients, workerState, activity, cwd}" /work/live.json
"${pane[@]}" kill-session -t prime
await_observation '[.sessions[] | select(.rlmDepth == 0 and .attachedClients > 0)] | length == 0' /work/after.json
printf 'PASS: daemon observed one attached idle root in the private project; pane closure removed the attachment\n'
