#!/bin/bash
# Deploy hermes-log to GitHub Pages via gh-pages branch
# Usage: ./deploy.sh [optional commit message]
#
# Workflow:
#   1. Edit markdown files in docs/ or mkdocs.yml on the main branch
#   2. Run ./deploy.sh
#   3. Site builds, committed HTML pushed to gh-pages branch
#   4. GitHub serves it automatically — no Actions needed
#
# Prerequisites: Python 3 + mkdocs-material installed
#   pip install --user mkdocs-material

set -e

cd "$(dirname "$0")"

echo "🦉 Building MkDocs..."
pip install mkdocs-material 2>/dev/null || true
mkdocs build --clean

echo "📤 Pushing built site to gh-pages branch..."

git stash 2>/dev/null || true

git checkout gh-pages 2>/dev/null || true
rm -rf ./* site/* 2>/dev/null || true
cp -r site/* . 2>/dev/null || true

git add -A
GIT_AUTHOR_DATE="$(date +%Y-%m-%dT%H:%M:%S%z)"
GIT_COMMITTER_DATE="$GIT_AUTHOR_DATE" git commit -am "${1:-Deploy update}" --allow-empty

git push origin gh-pages --force --quiet

git checkout main 2>/dev/null || true
git stash pop 2>/dev/null || true

echo "✅ Live!"
