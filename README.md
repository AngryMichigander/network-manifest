# network-manifest

Shared site manifest for the **AngryMichigander Network** — the canonical source
of truth for the per-site "Sister Sites" footer rendered across every member
property.

This repo is intentionally small. It holds:

- [`network.json`](./network.json) — the manifest itself (list of peer sites,
  network name, manifest version).
- [`network.schema.json`](./network.schema.json) — JSON Schema describing the
  manifest shape.
- [`scripts/verify-network-footer.sh`](./scripts/verify-network-footer.sh) —
  a shell verifier that fetches each site and confirms its rendered HTML
  contains the network name plus an `<a href>` to every peer site.

## Schema

`network.json` has three top-level keys:

| Field          | Type     | Required | Description                                              |
| -------------- | -------- | -------- | -------------------------------------------------------- |
| `network_name` | string   | yes      | Human-readable network name shown in the footer.         |
| `version`      | string   | yes      | Semver string matching the git tag for this manifest.    |
| `sites`        | array    | yes      | One entry per peer site (see below).                     |

Each entry in `sites` has the shape:

| Field     | Type   | Required | Description                                          |
| --------- | ------ | -------- | ---------------------------------------------------- |
| `name`    | string | yes      | Display name.                                        |
| `url`     | string | yes      | Canonical `https://` URL for the site root.          |
| `role`    | string | yes      | `"hub"` for AngryMichigander, `"member"` otherwise.  |
| `tagline` | string | no       | Optional short tagline (unused in v0.1.0).           |

The full machine-readable schema lives in `network.schema.json`.

## How to consume

Every member site embeds this repo as a **git submodule** at
`vendor/network-manifest/`. We do **not** publish to npm — submodules keep the
manifest version pinned and reproducible across Hugo, Astro, plain
TypeScript, and OnlyPhiles (PHP) consumers.

### Add the submodule

Run this once per consumer repo:

```bash
git submodule add git@github.com:AngryMichigander/network-manifest.git vendor/network-manifest
cd vendor/network-manifest
git checkout v0.1.0      # pin to a release tag
cd ../..
git add .gitmodules vendor/network-manifest
git commit -m "chore: vendor network-manifest @ v0.1.0"
```

Anyone cloning the consumer repo afterwards must initialise submodules:

```bash
git clone --recurse-submodules <consumer-repo>
# or, on an existing clone:
git submodule update --init --recursive
```

### Read the manifest

| Stack                     | How to read `vendor/network-manifest/network.json`                                  |
| ------------------------- | ----------------------------------------------------------------------------------- |
| **Hugo**                  | `{{ $m := getJSON "vendor/network-manifest/network.json" }}` then range `.sites`.   |
| **Astro**                 | `import manifest from "../../vendor/network-manifest/network.json";` (TS-friendly). |
| **TypeScript / Next.js**  | `import manifest from "@/vendor/network-manifest/network.json" assert { type: "json" };` or `fs.readFileSync` at build time. |
| **OnlyPhiles (PHP)**      | `$manifest = json_decode(file_get_contents(__DIR__ . '/vendor/network-manifest/network.json'), true);` |

### Bumping the version

1. Edit `network.json` (and update `version`).
2. Commit on `main`:
   ```bash
   git commit -am "Bump to v0.x.y: <reason>"
   ```
3. Tag and push:
   ```bash
   git tag -a v0.x.y -m "v0.x.y: <reason>"
   git push origin main --tags
   ```
4. Open a tracking issue in this repo enumerating each consumer that needs a
   submodule bump:
   - AngryMichigander (hub)
   - AlligatorPelican
   - DinoKent
   - CheatingChelsea
   - OnlyPhiles

5. In each consumer repo:
   ```bash
   cd vendor/network-manifest
   git fetch --tags
   git checkout v0.x.y
   cd ../..
   git commit -am "chore: bump network-manifest to v0.x.y"
   ```

### Verifying live sites

```bash
./scripts/verify-network-footer.sh                 # uses ./network.json
./scripts/verify-network-footer.sh https://angrymichigander.com https://dinokent.com
```

The script does static-HTML `grep`, which is sufficient because there are
no SPA consumers in v0.1.0 — every member renders the footer at build time
or via server-side template. No Playwright dependency is required.

## Scope

v0.1.0 includes:

- AngryMichigander (hub)
- AlligatorPelican
- DinoKent
- CheatingChelsea
- OnlyPhiles

AreYouSievious is intentionally **excluded** from v0.1.0 and will be added in a
subsequent release if/when it joins the network.

## License

MIT — see [`package.json`](./package.json).
