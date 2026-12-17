# Workflows waiting to be installed

These are Revizo's workflows (CI, changelog check, release). They belong in
`.github/workflows/`, but the GitHub token used to push the v0.1.0 work
had no `workflow` scope, and GitHub refuses any push that adds a workflow
without it (issue "CI workflows could not be pushed").

To install them, once, with a token that has the scope:

```sh
gh auth refresh -h github.com -s workflow
git switch feat/v0.1.0 && git pull
mkdir -p .github/workflows
git mv .github/workflows.pending/*.yml .github/workflows/
git rm .github/workflows.pending/README.md
git commit -m "ci: install the workflows"
git push
```

CI then runs on the pull request, which can be merged once it is green.
