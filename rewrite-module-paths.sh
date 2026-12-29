#!/usr/bin/env bash
# Rewrites a checkout of openeverest/openeverest so that its Go modules are
# served from the scratch repository github.com/recharte/openeverest-release-rehearsal.
# Mechanical: every occurrence of the module path prefix
# github.com/openeverest/openeverest that is not part of a URL (not preceded
# by "/", "." or a word character) and that ends the path or continues it
# with "/", is rewritten. Repositories such as openeverest-operator are not
# touched (the next character is "-"), nor https:// URLs.
#
# usage: rewrite-module-paths.sh <checkout>
set -euo pipefail
cd "$1"
OLD='github\.com/openeverest/openeverest'
NEW='github.com/recharte/openeverest-release-rehearsal'
PAT="(?<![/\\w.])${OLD}(?=[/\"')\\s@\`:,.\\]]|\$)"
n=$(git grep -lP "$PAT" | wc -l)
git grep -lzP "$PAT" | xargs -0 perl -pi -e "s{$PAT}{$NEW}g"
echo "rewrote $n files"
# Anything left that is a Go module/import path (not a URL) is a bug in the pattern.
if git grep -nP "(?<![/\\w.])${OLD}(/|\$)" -- ':!*.md' | grep -v 'https\?://' ; then
  echo "leftover module paths above" >&2; exit 1
fi
