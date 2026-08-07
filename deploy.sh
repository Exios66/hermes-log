#!/bin/bash
# Deploy hermes-log to GitHub Pages via gh-pages branch
# Usage: ./deploy.sh [optional commit message]
#
# Workflow:
#   1. Edit markdown files in docs/ or mkdocs.yml on the main branch
#   2. Run ./deploy.sh
#   3. Site builds, commits built HTML to gh-pages, pushes to GitHub
#   4. GitHub serves it automatically — no Actions needed
#
# Prerequisites: Python 3 + mkdocs-material installed
#   pip install --user mkdocs-material

set -e

cd "$(dirname "$0")"

echo "🦉 Building MkDocs..."
pip install mkdocs-material 2>/dev/null || true
mkdocs build --clean

echo "📤 Deploying to gh-pages branch..."

git checkout --orphan __gh-pages-tmp
git rm -rf . 2>/dev/null || true

cp -r site/* .
rm -rf site docs overrides mkdocs.yml README.md deploy.sh css logs

GIT_AUTHOR_DATE="$(date +%Y-%m-%dT%H:%M:%S%z)"
GIT_COMMITTER_DATE="$GIT_AUTHOR_DATE" git add -A
git commit -am "${1:-Deploy update}" --allow-empty

git checkout main 2>/dev/null || true
git push origin __gh-pages-tmp:gh-pages --force --quiet
git branch -D __gh-pages-tmp 2>/dev/null || true

echo "✅ Live!"
