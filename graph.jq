# Input (slurped): Renovate extract reports.
# --slurpfile repos: GitHub repository objects. --slurpfile aliases: {"old/name": "current/name"}.
# --slurpfile deploys: the output of deploys.jq, or [].
# Output: a Graphify graph.json. A link points from the consumer to what it depends on.

def slug:
  sub("^(git::)?(https://|ssh://)?(git@)?github\\.com[:/]"; "")
  | split("/")[0:2] | join("/") | sub("\\.git$"; "") | ascii_downcase;

def kind($manager):
  if $manager == "github-actions" then (if .depType == "workflow" then "reusable-workflow" else "action" end)
  else {"nix": "nix-flake", "terraform": "tofu-module", "ansible-galaxy": "ansible-galaxy",
        "renovate-config": "renovate-preset", "pre-commit": "pre-commit"}[$manager] // "version-pin" end;

# Graphify's impact query follows only its own relation names, so each kind maps to one of them.
def relation:
  {"nix-flake": "imports", "reusable-workflow": "calls", "renovate-preset": "extends",
   "action": "uses", "tofu-module": "uses"}[.] // "requires";

($repos[0] | map({key: (.full_name | ascii_downcase), value: .full_name}) | from_entries) as $known
| ($repos[0] | map(.owner.login) | unique) as $owners
| ($owners | map(ascii_downcase)) as $owner_keys
| ($aliases[0] | with_entries(.key |= ascii_downcase | .value |= ascii_downcase)) as $moved
| [ .[].repositories | to_entries[] | (.key | ascii_downcase) as $from
    | .value.packageFiles // {} | to_entries[] | .key as $manager
    | .value[] | .packageFile as $file | .deps[]?
    | ((.packageName // .depName // "") | slug | $moved[.] // .) as $to
    | select(($to | split("/")[0] // "") | IN($owner_keys[]))
    | select($from != $to)
    | {from: $from, to: $to, kind: kind($manager), file: $file, ref: (.currentValue // .currentDigest)}
  ] as $references
| ($deploys[0] | map(.to = (.repo | slug | $moved[.] // .))) as $targets
| ($references | map(select($known[.from] and $known[.to]))) as $kept
| ($kept
    | group_by([.from, .to])
    # A flake input with a version tag is reported twice; keep the specific kind.
    | map(if any(.kind != "version-pin") then map(select(.kind != "version-pin")) else . end)
    | add // [] | group_by([.from, .to, .kind])
    | map({
        source: $known[.[0].from], target: $known[.[0].to],
        relation: (.[0].kind | relation), context: .[0].kind, confidence: "EXTRACTED",
        source_file: (map(.file) | unique | join(", ")), refs: (map(.ref | values) | unique)
      })
    + ($targets | map(select($known[.to]) | {
        source: .id, target: $known[.to], relation: "uses", context: .kind, confidence: "EXTRACTED",
        source_file: .file, refs: []
      }))) as $links
| ([$links[] | .source, .target] | unique) as $linked
| {
    directed: true, multigraph: true,
    graph: {unresolved: ($references + $targets | map(.to | select($known[.] | not)) | unique)},
    nodes: ([
      $repos[0][] | .owner.login as $owner
      # An empty repository has size 0 and is never read.
      | select(((.archived or .fork or .size == 0) | not) or (.full_name | IN($linked[])))
      | {id: .full_name, label: .full_name, community: ($owners | index($owner)), community_name: $owner,
         file_type: "repo", source_file: .html_url, description: (.description // ""),
         topics: (.topics // [])}
    ] + ($targets | unique_by(.id) | map({
      id, label, community_name: .system,
      community: (.system as $system | ($owners | length) + (["Semaphore", "Terrakube"] | index($system))),
      file_type: "deploy", source_file: .file, description: ""
    }))),
    links: $links
  }
