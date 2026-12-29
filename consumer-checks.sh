#!/usr/bin/env bash
# Consumer-side checks of a rehearsal release, through proxy.golang.org only,
# from an empty module outside the repository.
# usage: consumer-checks.sh <version> <workdir>
set -uo pipefail
V=$1; W=$2
M=github.com/recharte/openeverest-release-rehearsal
MODS="$M/v2 $M/api/v2 $M/client/v2 $M/provider-runtime/v2 $M/provider-sdk/v2 $M/backupstorageclasses/v2"
export GOWORK=off GOPROXY=https://proxy.golang.org GOFLAGS=-mod=mod GOMODCACHE=$W/gomodcache GOFLAGS=-mod=mod
rm -rf "$W/empty" && mkdir -p "$W/empty" && cd "$W/empty"
echo "== go list -m -versions (proxy list) and @latest"
for m in $MODS; do
  printf '%s\n  versions: %s\n  @latest: %s\n' "$m" "$(go list -m -versions -f '{{.Versions}}' $m 2>&1)" "$(go list -m -f '{{.Version}}' $m@latest 2>&1)"
done
echo "== replace/require lines in each go.mod as the proxy serves it at $V"
for m in $MODS; do
  echo "-- $m@$V"
  curl -fsS "https://proxy.golang.org/$(echo $m | tr 'A-Z' 'a-z')/@v/$V.mod" | grep -nE "replace|$M|=>" || echo "  (no line names the repository)"
done
echo "== go get each module at $V in an empty module"
for m in $MODS; do
  rm -rf "$W/get" && mkdir -p "$W/get" && cd "$W/get" && go mod init example.com/consumer >/dev/null 2>&1
  if out=$(go get "$m@$V" 2>&1); then echo "PASS go get $m@$V"; else echo "FAIL go get $m@$V"; echo "$out" | tail -5; fi
  grep "$M" go.mod | sed 's/^/    /'
done
