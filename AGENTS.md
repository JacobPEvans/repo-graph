# AI agent instructions

`graph.jq` and `map.html` are the only code here. Renovate finds the references, Cytoscape.js and ELK draw the map, and
Graphify draws the network view. Fix a missing link in the Renovate settings of `.github/workflows/_build-graph.yml`
before adding a parser.

- Run `bash tests/run.sh` after every change to `graph.jq`.
- Keep `relation` to the names that Graphify's `affected` query follows. Put our own link kind in `context`.
- In `map.html`, use a Cytoscape.js or ELK option before writing drawing or graph code.
- This repository and its logs are public. Never print an unresolved repository name.
