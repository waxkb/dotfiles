# TODO

## Remove the `minimax-m4` workaround from `models.json`

`models.json` declares `opencode-go/minimax-m4` by hand because Pi's catalog server
(`https://pi.dev/api/models/providers/opencode-go`) serves a per-client-version snapshot, and
Pi-Bolt 1.4.0 identifies as `pi/1.7.0`, which only gets the 2026-12-01 catalog (no M4).

**Done when:** `pi-bolt --version` reports a client version of at least **1.7.1**
(Pi-Bolt **1.4.1** = Pi 1.9.0 is the first such release), and

```bash
curl -s -H 'User-Agent: pi/<that version> (linux; bun; x64)' \
  'https://pi.dev/api/models/providers/opencode-go?types=chat,image,classifier' \
  | python3 -c 'import json,sys; print("minimax-m4" in [m["id"] for m in json.load(sys.stdin)])'
```

prints `True`. Then delete the whole `"opencode-go"` block from `models.json` (it exists only
for this model) and run `pi-bolt update --models`.

Note: the Nix wrapper (`Shrub24/Pi-Bolt.nix`) still pins `bolt-v1.4.0`; this cannot be fixed by
`nix flake update` until that wrapper bumps its pin (its release VERSION must match its
`nix/runtime.nix`).
