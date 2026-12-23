#!/usr/bin/env bash
# Covers one link per kind, a moved repo, a hidden target, a third-party target and an unlinked archived repo.
set -euo pipefail
cd "$(dirname "$0")"

repos=$(jq -n '[("acme/app", "acme/shells", "Acme/ci", "acme/setup", "acme/collection", "acme/module", "other/collector", "acme/retired")
  | {full_name: ., owner: {login: (split("/")[0] | if . == "Acme" then "acme" else . end)},
     html_url: "https://github.com/\(.)", archived: (. == "acme/retired"), fork: false}]')

diff -u expected.txt <(
  jq -s --slurpfile repos <(echo "$repos") --slurpfile aliases <(echo '{"acme/old-shells": "acme/shells"}') \
    -f ../graph.jq report.json |
    jq -r '(.links[] | "\(.source) \(.relation)/\(.context) \(.target)"),
           "unresolved \(.graph.unresolved | join(" "))", "nodes \(.nodes | length)"'
)
echo "graph.jq: ok"
