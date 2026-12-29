#!/usr/bin/env bash
# Adjusts the release workflows of a checkout of openeverest/openeverest to
# run in the scratch repository recharte/openeverest-release-rehearsal, and
# nothing else:
# - every other workflow is removed, so pushes, schedules and release events
#   start nothing there (CI, Pages, the Homebrew dispatch, labelers, ...),
#   and so is dependabot.yml, so Dependabot opens no pull requests there;
# - secrets.ROBOT_TOKEN, which the scratch repository does not have, becomes
#   the job's GITHUB_TOKEN; the "Record the release on main" job then needs
#   the write permissions the robot token had, to push its branch and open
#   its pull request.
# Images and charts go to ghcr.io/<repository owner>, i.e. ghcr.io/recharte,
# with no change: the workflow derives the registry from the repository.
#
# usage: adjust-workflows.sh <checkout>
set -euo pipefail
cd "$1"
for f in .github/workflows/*; do
  case $(basename "$f") in
    release.yml|release-cli.yml) ;;
    *) git rm -q "$f" ;;
  esac
done
git rm -q .github/dependabot.yml
perl -pi -e 's/\$\{\{ secrets\.ROBOT_TOKEN \}\}/\${{ github.token }}/g' .github/workflows/release.yml
# record-release-on-main: contents: read -> contents: write + pull-requests: write
perl -0pi -e 's/(  record-release-on-main:\n(?:.*\n)*?    permissions:\n)      contents: read\n/$1      contents: write\n      pull-requests: write\n/' .github/workflows/release.yml
grep -q 'ROBOT_TOKEN' .github/workflows/release.yml && { echo "ROBOT_TOKEN left" >&2; exit 1; } || true
git add -A
