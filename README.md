# Prime Agent integration for Agent of Empires

This repository is being prepared for [AoE #7560](https://github.com/agent-of-empires/agent-of-empires/issues/7560). It is not installable yet. The first release must let an approved plugin supply host Terminal launch and status under the existing `prime-agent` tool ID. AoE retains native ACP, Sandbox, conversation capture, managed resume, and fork.

## Native smoke

On Linux x86-64, run the smoke with Bash, `bubblewrap` (with user namespaces enabled), `curl`, `jq`, `tmux`, and core utilities:

```sh
bash tests/prime-native-smoke.sh
```

The smoke downloads the official [Prime Agent `v0.10.0` release](https://github.com/PrimeIntellect-ai/prime-agent/releases/tag/v0.10.0) and checks its SHA-256 digest before extraction. It runs the pinned binary in an offline namespace with a disposable home, working directory, socket, and tmux server. It submits no prompt and reads no user credentials.

The smoke checks that the native daemon reports exactly one attached, idle root for the pane and stops reporting it as attached when the pane closes. It does not exercise AoE admission, plugin selection, or status consumption. The pin identifies one verified runtime, not a compatibility range.

## License

MIT
