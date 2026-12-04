# Contributing to Exradius

## Before you start

Open an issue first for anything bigger than a small fix, so the approach is agreed before the
work. Each repository's README has its development commands; the core's `CLAUDE.md` describes
its architecture.

Report security problems privately, as [SECURITY.md](SECURITY.md) says, never in an issue.

## Changes

- Branch from `main` and open a pull request. `main` takes no direct pushes.
- Pull requests are squash-merged: the pull request's title becomes the commit subject. Write
  it as a short imperative sentence without a scope prefix ("Retry the broker connection on
  start", not "feat(worker): retry").
- One pull request is one change. A contract changes on both sides in the same pull request:
  the `Run` and `Build` resources with the worker that creates them, a message format with its
  publisher and its consumers.
- The `ci` check must pass. Add or change tests with the code they cover.
- Unknown keys in `exradius.yaml` are errors: keep validators strict.
- Code, comments, commit messages and documentation are in English.

## License

Each repository is licensed under the Apache License 2.0. A contribution is licensed under the
same terms as the repository it goes into.
