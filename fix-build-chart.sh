#!/usr/bin/env bash
# Rehearsal-only workaround for finding F2 (build-chart cannot use the
# workflow-level GOCACHE/GOMODCACHE on /mnt): gives build-chart the same
# "Enable /mnt" step every other Go job of release.yml has, so the second
# cut exercises push-chart, attest-chart and attach-chart.
# usage: fix-build-chart.sh <checkout>
set -euo pipefail
cd "$1"
perl -0pi -e 's/(  build-chart:\n(?:.*\n)*?    steps:\n)/$1      - name: Enable \/mnt (big volume) to be used by runner\n        run: |\n          sudo chown -v runner:runner \/mnt\n\n/' .github/workflows/release.yml
git add .github/workflows/release.yml
