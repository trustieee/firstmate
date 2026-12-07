#!/usr/bin/env bash
# Live-validation lab for "a local-only ship may name a base branch".
# Builds a disposable, marked firstmate lab home plus a scratch project whose
# origin default is `main` while local work happens on `dev`.
# Prints LAB=<dir> for the later driver steps.
set -eu
ROOT=$1
LAB=$(mktemp -d "${TMPDIR:-/tmp}/fm-lab.XXXXXX")
"$ROOT/bin/fm-lab-home.sh" create "$LAB" >/dev/null
export GIT_AUTHOR_NAME=fmlab GIT_AUTHOR_EMAIL=fmlab@example.invalid
export GIT_COMMITTER_NAME=fmlab GIT_COMMITTER_EMAIL=fmlab@example.invalid

# origin: default branch main, plus a dev branch one commit ahead of main.
SEED="$LAB/seed"
git init -q -b main "$SEED"
printf 'demo project\n' > "$SEED/README.md"
git -C "$SEED" add README.md
git -C "$SEED" commit -qm 'initial on main'
git -C "$SEED" checkout -qb dev
printf 'dev-only line\n' > "$SEED/dev.txt"
git -C "$SEED" add dev.txt
git -C "$SEED" commit -qm 'dev work not on main'
git -C "$SEED" checkout -q main
mkdir -p "$LAB/remotes"
git clone -q --bare "$SEED" "$LAB/remotes/demo.git"
rm -rf "$SEED"

# The project clone: origin/HEAD -> origin/main, the captain works on dev.
git clone -q "file://$LAB/remotes/demo.git" "$LAB/projects/demo"
git -C "$LAB/projects/demo" config user.name fmlab
git -C "$LAB/projects/demo" config user.email fmlab@example.invalid
git -C "$LAB/projects/demo" checkout -q -b dev --track origin/dev

cat > "$LAB/data/projects.md" <<'EOF'
- demo [local-only] - scratch local-only project for base-branch validation (added 2026-12-07)
EOF
touch "$LAB/state/.last-watcher-beat"
printf 'LAB=%s\n' "$LAB"
