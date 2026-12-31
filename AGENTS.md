# AI agent instructions

`graph.jq` and `map.html` are the only code here. Renovate finds the references, Cytoscape.js and ELK draw the map, and
Graphify draws the network view. Fix a missing link in the Renovate settings of `.github/workflows/_build-graph.yml`
before adding a parser.

- Run `bash tests/run.sh` after every change to `graph.jq`.
- Keep `relation` to the names that Graphify's `affected` query follows. Put our own link kind in `context`.
- In `map.html`, use a Cytoscape.js or ELK option before writing drawing or graph code.
- This repository and its logs are public. Never print an unresolved repository name.

Map colors name each area's best-known vendor unless that color is taken.
Ansible: #FF4D5E; OpenTofu: #FFDA18; Nix: #7F9FF5; Splunk: #F56BB5; Cribl: #19D3D3;
AI: #E88A5A; Secrets: #B48CF2; Observability: #86CC5E; GitHub defaults and Shared defaults: #D5DEE5; Other: #8FA5B2.
