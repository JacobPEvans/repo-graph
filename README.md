# repo-graph

An interactive map of how the public repositories in the JacobPEvans organizations depend on each other.

[![Repository dependency graph](https://jacobpevans.github.io/repo-graph/preview.png)](https://jacobpevans.github.io/repo-graph/)

**[Open the graph](https://jacobpevans.github.io/repo-graph/)**. Each repository
sits to the right of what it depends on. Click or search for one to trace what it inherits from and what a change to it
could affect. Filter by area or by kind of link. The
[network view](https://jacobpevans.github.io/repo-graph/graph.html) shows the same links grouped by organization.

Repositories that 20 or more others use share the frame "Shared defaults", with dependency lines like every other
frame. The overview draws one line between frames for each cross-area dependency pair and weights it by link count.
A repository trace leaves out a redundant edge when it reaches the same dependency through another repository, but
its counts include every link.

Area colors follow the map legend in `AGENTS.md`; amber marks the dependency chain for a traced repository.

## Areas

A repository's GitHub topics decide its areas; `TOPICS` in [`map.html`](map.html) lists them. The first
match is the frame it is drawn in, and the area filter uses every match.

## What a link means

| Kind | Source |
| --- | --- |
| `nix-flake` | An input in `flake.nix` |
| `reusable-workflow`, `action` | A `uses:` line in a GitHub Actions workflow |
| `tofu-module` | A module source in OpenTofu |
| `ansible-galaxy` | An entry in an Ansible `requirements.yml` or `galaxy.yml` |
| `renovate-preset` | An `extends` entry in the Renovate config |
| `pre-commit` | A repository in `.pre-commit-config.yaml` |
| `version-pin` | Another version pin that Renovate tracks |

References inside scripts, and flakes without a `flake.lock`, do not appear.

A private build can also link what deploys a repository. The public graph has none of these:

| Kind | Source |
| --- | --- |
| `terrakube-workspace` | A `cloud` block in OpenTofu |
| `semaphore-template` | A template in the OpenTofu directory that `semaphore_root` names |

A template that takes its repository from an inventory does not appear.

## How it works

1. [Renovate](https://github.com/renovatebot/renovate) reads every repository in extract mode. It opens nothing.
2. [`graph.jq`](graph.jq) turns the reports into one `graph.json`. [`deploys.jq`](deploys.jq) adds the deploy links.
3. [`map.html`](map.html) draws the map with [Cytoscape.js](https://js.cytoscape.org) and the
   [ELK](https://eclipse.dev/elk/) layout.
4. [Graphify](https://github.com/Graphify-Labs/graphify) renders the network view.

The [Publish](.github/workflows/publish.yml) workflow does this every day.

## Installation

There is nothing to install to view the graph. The queries below need [uv](https://docs.astral.sh/uv/).

## Usage

[`graph.json`](https://jacobpevans.github.io/repo-graph/graph.json) is a Graphify graph, so its command line and MCP
server can read it:

```sh
curl -sO https://jacobpevans.github.io/repo-graph/graph.json
uvx --from graphifyy graphify affected jpe-ansible/homelab-contracts --depth 1 --graph graph.json
```

## Test

```sh
bash tests/run.sh
```
