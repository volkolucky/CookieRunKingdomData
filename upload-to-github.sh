#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
[[ ! -e .git/preparing-compression ]] || { echo 'Compression is still running. Please wait for it to finish.' >&2; exit 1; }
expected='https://github.com/volkolucky/CookieRunKingdomData.git'
[[ "$(git remote get-url origin)" == "$expected" ]] || { echo 'Unexpected remote; stopped.' >&2; exit 1; }
git diff --quiet && git diff --cached --quiet || { echo 'Commit local changes before uploading.' >&2; exit 1; }
command -v gh >/dev/null
git config --local core.compression 9
git config --local pack.compression 9
git config --local pack.window 250
git config --local pack.depth 100
git config --local pack.windowMemory 256m
git config --local pack.threads 4
if ! gh auth status --hostname github.com >/dev/null 2>&1; then
  gh auth login --hostname github.com --git-protocol https --web
fi
git_remote() {
  git -c credential.helper= -c 'credential.helper=!gh auth git-credential' "$@"
}
git_remote fetch origin
branch=$(git_remote ls-remote --symref origin HEAD | sed -n 's@^ref: refs/heads/\([^[:space:]]*\)[[:space:]]HEAD$@\1@p')
branch=${branch:-main}
base="refs/remotes/origin/$branch"
if git show-ref --verify --quiet "$base"; then
  if ! git merge-base --is-ancestor "$base" main; then
    echo 'The remote contains history that is not in this copy. Stopped without overwriting it.' >&2
    echo 'Send this output back to the chat so the histories can be combined.' >&2
    exit 1
  fi
  mapfile -t commits < <(git rev-list --reverse main --not "$base")
else
  mapfile -t commits < <(git rev-list --reverse main)
fi
for commit in "${commits[@]}"; do
  git show -s --format='Uploading: %s' "$commit"
  git_remote push origin "$commit:refs/heads/$branch"
done
git branch --set-upstream-to="origin/$branch" main
remote_sha=$(git_remote ls-remote origin "refs/heads/$branch" | cut -f1)
[[ "$remote_sha" == "$(git rev-parse main)" ]] || { echo 'Remote verification failed.' >&2; exit 1; }
echo 'Upload verified: https://github.com/volkolucky/CookieRunKingdomData'
