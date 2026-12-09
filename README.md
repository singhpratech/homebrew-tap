# singhpratech/homebrew-tap

Homebrew formulae for [gpuviewer](https://github.com/singhpratech/gpuviewer), the GPU task
manager that remembers.

```sh
brew install singhpratech/tap/gpuviewer
gpuviewer demo   # 8h of simulated history, opens scrolled back to the answer
gpuviewer-gui    # the desktop window app (0.3+)
gpuviewer-tray & # keeps recording in the background (0.3+)
```

| Platform | What you get |
|---|---|
| macOS, Apple Silicon | prebuilt binaries from the GitHub release |
| macOS, Intel | built from source (needs Rust, pulled in automatically) |
| Linux x86_64 | prebuilt binaries from the GitHub release, plus app-menu entries and icons |

From 0.3 on every platform installs all three programs: `gpuviewer` (CLI + terminal UI),
`gpuviewer-gui` and `gpuviewer-tray`.

The formula follows new releases automatically: `.github/workflows/bump.yml` checks the
latest gpuviewer release daily, takes each platform's sha256 from the release's
`SHA256SUMS-<target>` files, installs and tests the result, and commits it.

Issues with gpuviewer itself belong in the
[main repository](https://github.com/singhpratech/gpuviewer/issues).
