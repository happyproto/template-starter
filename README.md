# HappyView template starter

A starting point for a [HappyView](https://happyview.dev) template: lexicons, the TypeScript scripts that serve them, and the settings they need, packaged so any HappyView instance can install, upgrade, and remove them. It comes with a working example, checks on every pull request, and releases that publish to the HappyProto registry under your own atproto account.

## Prerequisites

- A GitHub account. Click **Use this template** at the top of this page to make your own copy.
- An atproto account (a Bluesky account works). Releases are published as your account.
- A domain you control, for your template's namespace.
- [`gh`](https://cli.github.com), signed in. `scripts/fetch-tools.sh` uses it to download HappyView and the plugins.
- [`hpy`](https://happyview.dev/docs/getting-started/installation), the HappyView command line, to run your template locally and to create the publishing credential.

## Choose a namespace and rename

The example lives in the placeholder namespace `com.example.notes`, with the template id `example-notes`. Pick your own:

- **Namespace:** your domain, reversed, plus a name: `alice.example.com` gives `com.example.alice.notes`. Every lexicon your template owns goes under it. If your template implements a lexicon family that publishes its own queries and procedures, implement those under the family's names instead.
- **Template id:** 1 to 64 of `a-z`, `0-9`, and `-`. It's unique among your templates, and it's how people install it.

Then run:

```sh
scripts/rename.sh com.example.alice.notes alice-notes
```

This moves the lexicons and shared modules and updates every reference. Afterwards, set `name` in `template/template.toml`, rewrite `template/README.md` (it's shown on your template's registry page and in the install preview), and put your own name in `LICENSE`.

## Layout

```text
template/                   the package; everything in here is what gets installed
├── template.toml           id, name, HappyView requirement, plugins, variables, backfill notes
├── happyview.toml          the settings the template adds to a project
├── README.md               the template's own page
└── src/
    ├── lexicons/com/example/notes/
    │   ├── note.json       a record lexicon
    │   ├── defs.json       shared definitions
    │   ├── createNote.json, createNote.ts
    │   ├── getNote.json, getNote.ts
    │   ├── listNotes.json, listNotes.ts
    │   └── deleteNote.json, deleteNote.ts
    └── lib/templates/example-notes/   shared functions, one per file
scripts/                    fetch-tools, check, pack, publish, rename
.github/workflows/          CI on pull requests, releases on main, beta, and alpha
```

A package holds only `template.toml`, `happyview.toml`, `README.md`, `LICENSE`, and `src/`. `happyview template check` refuses anything else.

## Writing scripts

- **A query or procedure is a lexicon plus a script beside it** with the same name: `listNotes.json` and `listNotes.ts`. The script's default export handles the call.
- **Name routes verb then noun:** `createNote`, `deleteSubscription`, not `post` or `unsubscribe`.
- **Scripts are TypeScript**, run by the `happyview-typescript` interpreter. Import a lexicon's types from `happyview:lexicons/<nsid>` and the context from `happyview:ctx`.
- **Shared code goes in `src/lib/templates/<id>/`, one function per file**, imported by relative path where it's used. The directory is named for your template id so two templates can't collide.
- **Plugins your scripts import** (`happyview.db`, `happyview.record`, and so on) go under `[requires]` in `template.toml`, with `version = ">=1.0.0"`.
- **Refer to lexicons other people publish; don't copy them.** Add their record lexicons to `[network_lexicons] include` in `template/happyview.toml`.
- **Don't put tests in the package.** `scripts/check.sh` checks the template from outside it.

For depth, see [Scripts](https://happyview.dev/docs/getting-started/scripts), [Project structure](https://happyview.dev/docs/getting-started/project-structure), and the [Templates reference](https://happyview.dev/docs/reference/admin/templates). To make your own lexicons resolvable on the network, see [Publishing lexicons](https://happyview.dev/docs/guides/publishing-lexicons).

For editor types, run your template in a local project (below): `hpy happyview dev` writes declarations into `.dev/.happyview/types/` and a `tsconfig.json` that points at them.

## Check it locally

```sh
scripts/fetch-tools.sh   # HappyView and the plugins, into .tools/
scripts/check.sh         # check the template, pack it, add it to a scratch project, and remove it
```

CI runs the same two scripts on every pull request.

To call your XRPCs, install the template into a local HappyView project:

```sh
hpy happyview create --name .dev --interpreter typescript --library happyview.db --library happyview.record
rm .dev/src/lexicons/com/example/hello.*
.tools/bin/happyview template add .dev template
cd .dev && hpy happyview dev
```

Then `curl http://127.0.0.1:<port>/xrpc/com.example.notes.listNotes`. After changing the template, run `.tools/bin/happyview template upgrade .dev template` to bring the changes in.

## Release

Releases are cut by [semantic-release](https://semantic-release.gitbook.io) from your commit messages, so write [conventional commits](https://www.conventionalcommits.org): `fix:` releases a patch, `feat:` a minor version, and `feat!:` or a `BREAKING CHANGE:` footer a major one. Nothing is released from pull requests.

| Branch | Version | Registry channel |
| --- | --- | --- |
| `main` | `1.2.0` | `latest` |
| `beta` | `1.3.0-beta.1` | `beta` |
| `alpha` | `1.3.0-alpha.1` | `alpha` |

Before your first release, add the credential the workflow publishes with. On your own machine:

```sh
hpy registry login --export
```

Store what it prints as a repository secret named `HPY_CREDENTIAL` (**Settings > Secrets and variables > Actions**). It's a session of its own: signing out locally doesn't break CI, and you can revoke it from the HappyView dashboard.

The release job is skipped in `happyproto/template-starter` itself, so the starter never publishes; it runs only in repos made from it. On each merge to a release branch, the workflow checks the template, works out the next version, stamps it into `template.toml`, packs `template/` as `<id>-<version>.tar.gz`, attaches that to a GitHub release, and publishes it to the registry (see [Not yet available](#not-yet-available)).

## Install

Any HappyView project can install a release package from its GitHub release:

```sh
happyview template add . https://github.com/<you>/<repo>/releases/download/v1.0.0/<template-id>-1.0.0.tar.gz
```

Add `--sha256 <hex>` to pin the exact package. `happyview template upgrade` and `happyview template remove` take it from there.

### Coming soon

- Installing from the registry with `hpy happyview template add <your-handle>/<template-id>`.
- Installing on a running instance from its dashboard, under **Integrations > Templates**.

## License

MIT. Replace the copyright line in `LICENSE` with your own.

## Not yet available

Registry publishing for templates isn't released yet. Until it is, the release workflow cuts the GitHub release with its package as described above, then skips the registry step with a warning. It's wired to the planned command, so it starts publishing once `hpy` supports it, with these assumptions:

- `hpy registry template publish -C template --version <version> --track <channel>` packs and publishes the `template/` directory, and refuses a version that differs from `template.toml`'s.
- That command creates and updates your template's registry listing from its own metadata, with no manual step.
