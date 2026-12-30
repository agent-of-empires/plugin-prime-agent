# Prime Agent integration for Agent of Empires

This plugin lets an approved declaration launch an installed `prime-agent` executable in new host Terminal sessions and restart sessions it already owns. The tool ID remains `prime-agent`. Without an active, approved plugin, AoE uses its built-in launch. AoE still provides Prime status and pane readiness, native ACP and sandbox handling, conversation capture, explicit resume, and fork.

Official installation requires an AoE build that includes both [the host integration](https://github.com/agent-of-empires/agent-of-empires/pull/7860) and a Featured pin for this plugin release. Prime Agent itself must already be on the launch PATH. See [AoE #7560](https://github.com/agent-of-empires/agent-of-empires/issues/7560) for distribution status.

## Native smoke

On Linux x86-64, run the smoke with Bash, `bubblewrap` (with user namespaces enabled), `curl`, `jq`, `tmux`, and core utilities:

```sh
bash tests/prime-native-smoke.sh
```

The smoke downloads the official [Prime Agent `v0.10.0` release](https://github.com/PrimeIntellect-ai/prime-agent/releases/tag/v0.10.0) and checks its SHA-256 digest before extraction. It runs the pinned binary in an offline namespace with a disposable home, working directory, socket, and tmux server. It submits no prompt and reads no user credentials.

The smoke checks that the native daemon reports exactly one attached, idle root for the pane and stops reporting it as attached when the pane closes. It does not exercise AoE admission, plugin selection, or status consumption. The pin identifies one verified runtime, not a compatibility range.

## Releasing

Release Please opens a PR with the next version and changelog. If GitHub
requests approval to run the bot's checks, select **Approve workflows to run**
on the latest commit. Review the version and changelog, then merge after CI passes.

The merge creates a `vX.Y.Z` tag and a draft release. GitHub Actions validates
the manifest and runs the native smoke on that commit. It adds a source archive
and SHA-256 checksum before publishing the draft. To retry an unpublished draft,
run `gh workflow run release.yml --ref main -f tag=vX.Y.Z`. A retry keeps assets
that match the tested archive and checksum. Unexpected or mismatched assets
block publication; ask a maintainer to review the draft.

Before using these workflows, administrators must restrict updates and deletions
of `v*` tags, including bypass access that could move a tag during publication.
Release Please needs permission to create new release tags.

If Release Please fails before creating a draft, fix the failure and rerun
**Release Please** from `main` (`gh workflow run release-please.yml --ref main`).
Use `release.yml` only after a draft exists. If a tag exists but the draft
cannot be recovered, leave the tag unchanged and ask a maintainer to recover
the draft for that exact commit.

If workflow files at the draft commit differ from `main`, leave the draft
unpublished and ask a maintainer to review the pinned release.

The archive does not bundle the Prime Agent executable. Official installation
still requires an AoE Featured pin for that release.

## License

MIT
