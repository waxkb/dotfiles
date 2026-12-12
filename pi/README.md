# Pi config — what's managed where

`~/.pi/agent` is symlinked here, so this directory is shared by every
machine. Some extensions are managed declaratively on NixOS and compiled
into the binary; the rest load at runtime from here.

## Declaratively managed on NixOS (odin)

`~/nixos` compiles these plugins into pi-bolt
(`modules/optional/pi-bolt.nix` → `pkgs/pi-bolt-plugins/default.nix`).
On odin they are **built-ins** — `pi-bolt doctor` lists them under
"compiled in", and no copy in `~/.pi/agent` is needed:

| Plugin | Source | Version pinned where |
| --- | --- | --- |
| `rtk` | `hooks/pi/rtk.ts` copied from the nixpkgs `rtk` source | tracks nixpkgs (never drifts from the binary) |
| `pi-context-usage` | npm tarball | `~/nixos/pkgs/pi-bolt-plugins/pins.json` |
| `rpiv-ask-user-question` | npm tarball, bundles `@juicesharp/rpiv-config` as its own `node_modules` | `~/nixos/pkgs/pi-bolt-plugins/pins.json` |

The compiled `rtk` plugin puts the `rtk` binary on PATH itself
(`runtimeInputs`), so nothing else needs installing.

Updating a pin:

```sh
cd ~/nixos/pkgs/pi-bolt-plugins
./update.sh                      # latest for every pin
./update.sh pi-context-usage     # one package
./update.sh pi-context-usage@2.2.0   # a specific version
nix build .#pi-bolt              # check it, then nh os switch
```

## hoenir

Plain pi (`~/nixos/modules/optional/pi.nix`, with `nodejs_26`) — it loads
the runtime extensions from this directory like a non-NixOS machine below.

## Non-NixOS machines (or plain pi sessions)

1. **rtk** — install the binary first (it shells out to `rtk rewrite`):

   ```sh
   brew install rtk                                        # macOS / Linux
   winget install rtk-ai.rtk                               # Windows
   curl -fsSL https://raw.githubusercontent.com/rtk-ai/rtk/refs/heads/master/install.sh | sh
   ```

   Then copy the extension out of the source tree:

   ```sh
   rtk init --agent pi --global    # installs ~/.pi/agent/extensions/rtk.ts
   ```

2. **pi-context-usage** and **rpiv-ask-user-question** — declare them as
   packages; Pi installs them on the next start (or `/reload`):

   ```sh
   pi install npm:pi-context-usage
   pi install npm:@juicesharp/rpiv-ask-user-question
   ```

   This writes the declarations into `~/.pi/agent/settings.json` and
   installs into `~/.pi/agent/npm`. On a Pi-Bolt executable without npm
   available, Pi installs them with the bun package manager built into the
   executable — no Node.js needed either way.

## Caveat

The `rtk` extension installed by `rtk init` above lives here, so on odin —
after switching to the compiled-in payload — both the built-in plugin and
this runtime copy exist. Check `pi-bolt doctor`: if odin loads rtk twice,
drop the runtime copy on that machine (or keep it only for hoenir and
non-NixOS hosts).
