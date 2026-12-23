# AI agent instructions

`graph.jq` is the only code here. Renovate finds the references and Graphify draws the page, so fix a missing link in
the Renovate settings of `.github/workflows/_build-graph.yml` before adding a parser.

- Run `bash tests/run.sh` after every change to `graph.jq`.
- Keep `relation` to the names that Graphify's `affected` query follows. Put our own link kind in `context`.
- This repository and its logs are public. Never print an unresolved repository name.
