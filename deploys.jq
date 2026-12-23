# Input (slurped): arrays of {repo, file, hcl}, one entry per OpenTofu file as hcl2json prints it.
# Output: [{id, label, system, kind, repo, file}], one entry per deploy target and the repository it runs.

(add // []) as $files
| ($files | map(.hcl.variable.ansible_repositories[0].default // {}) | add // {} | map_values(.url)) as $urls
| def literal: select(type == "string" and (contains("${") | not));
  # Template keys may carry a project and a branch: `<project>/<repository>@<branch>`.
  def repository_url: sub("^.*/"; "") | sub("@.*$"; "") | $urls[.] // empty;
  def template($name; $url; $file):
    {id: "semaphore/\($name)", label: $name, system: "Semaphore", kind: "semaphore-template", repo: $url, file: $file};

[ $files[] | . as $f
  | ( .hcl.terraform[]?.cloud[]?
      | (.workspaces[0].name | literal) // null
      | {id: "terrakube/\(. // "\($f.repo)/\($f.file)")", label: (. // "set at run time (\($f.repo))"),
         system: "Terrakube", kind: "terrakube-workspace", repo: $f.repo, file: $f.file} ),
    # A template entry has a playbook, or its own name when a resource iterates over it.
    ( .hcl.locals[]? | .[] | objects | to_entries[] | select(.value | objects | .playbook or .name)
      | (.value.name // .key) as $name | .value.repository | literal | repository_url
      | template($name; .; $f.file) ),
    ( .hcl.resource.semaphoreui_project_template // {} | .[][]
      | (.name | literal) as $name
      | .repository_id | strings | capture("semaphoreui_project_repository\\.[^\\[]+\\[\"(?<key>[^\"]+)\"\\]").key
      | repository_url | template($name; .; $f.file) )
] | unique_by([.id, .repo])
