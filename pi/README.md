# Pi config — what's managed where

`~/.pi/agent` is symlinked here, so this directory is shared by every
machine. All plugins are installed **imperatively** and loaded at
**runtime** from this directory — none of them are compiled into the
pi-bolt binary by Nix anymore.

## Plugins (runtime, imperative)

| Plugin | How it is installed | Where it lives |
| --- | --- | --- |
| `rtk` | `rtk init --agent pi --global` (copies `hooks/pi/rtk.ts` from the rtk source tree) | `extensions/rtk.ts` (tracked here) |
| `@juicesharp/rpiv-ask-user-question` | `pi install npm:@juicesharp/rpiv-ask-user-question` | declared in `settings.json` `packages`, installed into `npm/` |
| `pi-context-view` | `pi install npm:pi-context-view` | declared in `settings.json` `packages`, installed into `npm/` |

`npm/` is gitignored, but the `packages` list in `settings.json` is
tracked: on a fresh machine Pi re-installs the declared packages on the
next start (or `/reload`). On a Pi-Bolt executable without npm available,
Pi installs them with the bun package manager built into the executable —
no Node.js needed either way.

## rtk

The extension shells out to the `rtk` binary, so the binary still has to be
on `PATH`:

```sh
nix shell nixpkgs#rtk        # NixOS
brew install rtk             # macOS / Linux
winget install rtk-ai.rtk    # Windows
curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | sh
```

Then install the extension (this writes `~/.pi/agent/extensions/rtk.ts`,
which is tracked in this repo):

```sh
rtk init --agent pi --global
```

## Updating

```sh
pi install npm:pi-context-view@latest          # re-install / bump a package
# or edit the version in ~/.pi/agent/npm/package.json
```

`extensions/rtk.ts` is refreshed by re-running `rtk init --agent pi --global`
after upgrading the `rtk` binary.

## Note on the pi-bolt binary

On odin the `pi-bolt` executable itself is still built by `~/nixos`
(`modules/optional/pi-bolt.nix`), but it only ships the binary/runtime now —
plugins come from this directory at runtime. Version pinning for the binary
is covered in `TODO.md`.
