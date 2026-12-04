# Releasing

Releases are tags on `main`. Pushing a `v*` tag runs
[`.github/workflows/release.yml`](.github/workflows/release.yml), which builds the
release notes from the commits since the previous tag with
[git-cliff](https://git-cliff.org) (see [`cliff.toml`](cliff.toml)) and creates the
GitHub release.

`install.sh` installs the latest tag by default, so a change reaches users only
once it is released.

## Before releasing

- Every commit subject follows [conventional commits](https://www.conventionalcommits.org/):
  `feat:`, `fix:`, `refactor:`, `perf:`, `test:`, `ci:`, `docs:`, `style:` or
  `chore:`. CI checks this on pull requests, and the type decides the section of
  the release notes.
- Pull requests are merged with **Rebase and merge**, not squash, so each commit
  reaches `main` and gets its own line in the notes.
- CI is green on `main`.

## Cut a release

1. Pick the version from what changed since the last tag (`git describe --tags --abbrev=0`):
   - **major** (`v2.0.0`): a breaking change, such as a new minimum Neovim version,
     a removed plugin or a changed keymap; mark the commit with `!` (`feat!:`) or a
     `BREAKING CHANGE:` footer
   - **minor** (`v1.64.0`): new features
   - **patch** (`v1.63.1`): fixes only
2. Preview the notes:

   ```bash
   git switch main && git pull
   git cliff --unreleased --tag v1.64.0
   ```

3. Tag and push:

   ```bash
   git tag v1.64.0
   git push origin v1.64.0
   ```

4. Check the run under **Actions → Release** and the new release on the
   [releases page](https://github.com/schlerp/nvim-conf/releases).

## If something goes wrong

- **The workflow failed:** fix it on `main`, then move the tag and push again:
  `git tag -f v1.64.0 && git push -f origin v1.64.0`. Delete the half-made
  release first if one was created.
- **The notes are wrong:** edit the release on GitHub, or fix `cliff.toml` and
  re-run the workflow from the Actions tab.
- **A release is broken:** release a fix as the next patch version rather than
  moving a tag people may already have installed.

## Plugin updates

A weekly workflow ([`update-plugins.yml`](.github/workflows/update-plugins.yml))
updates `nvim/lazy-lock.json` and opens a `chore: update plugins` PR when the tests
pass. Merge those like any other PR; they appear under "Chores" in the next release.
