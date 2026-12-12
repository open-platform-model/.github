#!/usr/bin/env bash
# Runnable check: can the resolver's tree-less, main-only bare clone learn
# whether a tag is on a second branch?
#
#   bash check.sh          the offline part: a local remote served over file://
#   bash check.sh --live   also the same steps against core on github.com
#
# It writes only under a temporary folder that it removes at the end.
set -euo pipefail
export LC_ALL=C GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1 GIT_TERMINAL_PROMPT=0
export GIT_AUTHOR_NAME=check GIT_AUTHOR_EMAIL=check@example.invalid
export GIT_COMMITTER_NAME=check GIT_COMMITTER_EMAIL=check@example.invalid

T=$(mktemp -d "${TMPDIR:-/tmp}/branch-fetch.XXXXXX")
trap 'rm -rf "$T"' EXIT

# g <dir> <git args...>: git as the resolver's git_isolated runs it.
g() {
  local d="$1"
  shift
  git -C "$d" -c credential.helper= -c gc.auto=0 -c maintenance.auto=false "$@"
}

# ancestor <clone> <tag> <branch>: prints the exit status of the ancestor test.
ancestor() {
  local rc=0
  g "$1" merge-base --is-ancestor "refs/tags/$2^{commit}" "refs/heads/$3" 2>"$T/err" || rc=$?
  printf '%s' "$rc"
}

# steps <url> <tag on main> <tag on the branch> <branch> <forged tag or ->
steps() {
  local url="$1" tmain="$2" tbranch="$3" branch="$4" forged="$5" c="$T/clone-$RANDOM.git" rc
  g "$T" clone --bare --quiet --filter=tree:0 --no-tags --single-branch --branch main "$url" "$c"
  echo "clone: refs after the clone: $(g "$c" for-each-ref --format='%(refname)' | tr '\n' ' ')"
  for t in "$tmain" "$tbranch"; do
    g "$c" fetch --quiet --no-tags origin "+refs/tags/$t:refs/tags/$t"
  done
  echo "tag $tmain against main: exit $(ancestor "$c" "$tmain" main)"
  echo "tag $tbranch against main: exit $(ancestor "$c" "$tbranch" main)"
  g "$c" fetch --quiet --no-tags origin "+refs/heads/$branch:refs/heads/$branch"
  echo "branch $branch fetched: refs now: $(g "$c" for-each-ref --format='%(refname)' | tr '\n' ' ')"
  echo "tag $tbranch against $branch: exit $(ancestor "$c" "$tbranch" "$branch")"
  echo "tag $tmain against $branch: exit $(ancestor "$c" "$tmain" "$branch")"
  if [ "$forged" != - ]; then
    g "$c" fetch --quiet --no-tags origin "+refs/tags/$forged:refs/tags/$forged"
    echo "forged tag $forged against main: exit $(ancestor "$c" "$forged" main)"
    echo "forged tag $forged against $branch: exit $(ancestor "$c" "$forged" "$branch")"
  fi
  rc=0
  g "$c" fetch --quiet --no-tags origin "+refs/heads/v97:refs/heads/v97" 2>"$T/err" || rc=$?
  echo "fetch of the missing branch v97: exit $rc, stderr: $(head -c 200 "$T/err" | tr '\n' ' ')"
  echo "object types in the clone: $(g "$c" cat-file --batch-all-objects --batch-check='%(objecttype)' | sort | uniq -c | tr '\n' ' ')"
}

echo "== offline: a local remote over file://"
R="$T/remote.git"
git init -q --bare "$R"
git -C "$R" config uploadpack.allowFilter true
W="$T/work"
git init -q -b main "$W"
echo one >"$W/a" && git -C "$W" add a && git -C "$W" commit -q -m "main 1"
git -C "$W" branch v1
echo two >"$W/a" && git -C "$W" commit -q -a -m "main 2"
git -C "$W" tag v2.0.0
git -C "$W" checkout -q v1
echo three >"$W/b" && git -C "$W" add b && git -C "$W" commit -q -m "v1 only"
git -C "$W" tag v1.2.0
git -C "$W" checkout -q --orphan forged
echo four >"$W/c" && git -C "$W" add c && git -C "$W" commit -q -m "forged"
git -C "$W" tag v1.9.9
git -C "$W" push -q "$R" main v1 v2.0.0 v1.2.0 v1.9.9
steps "file://$R" v2.0.0 v1.2.0 v1 v1.9.9

if [ "${1:-}" = --live ]; then
  echo "== live: core on github.com"
  steps https://github.com/open-platform-model/core v2.0.0-beta.4 v1.1.0 v1 -
fi
