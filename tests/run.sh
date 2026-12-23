#!/usr/bin/env bash
# Covers one link per kind, a moved repo, a hidden target, a third-party target and an unlinked archived repo.
# Covers a named and an unnamed workspace, and templates from a catalog and from a resource.
set -euo pipefail
cd "$(dirname "$0")"

repos=$(jq -n '[("acme/app", "acme/shells", "Acme/ci", "acme/setup", "acme/collection", "acme/module", "acme/infra", "other/collector", "acme/retired")
  | {full_name: ., owner: {login: (split("/")[0] | if . == "Acme" then "acme" else . end)},
     html_url: "https://github.com/\(.)", archived: (. == "acme/retired"), fork: false}]')

diff -u expected.txt <(
  jq -s --slurpfile repos <(echo "$repos") --slurpfile aliases <(echo '{"acme/old-shells": "acme/shells"}') \
    --slurpfile deploys <(jq -s -f ../deploys.jq deploys.json) \
    -f ../graph.jq report.json |
    jq -r '(.links[] | "\(.source) \(.relation)/\(.context) \(.target)"),
           "unresolved \(.graph.unresolved | join(" "))", "nodes \(.nodes | length)"'
)
echo "graph.jq and deploys.jq: ok"
