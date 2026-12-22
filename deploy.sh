#!/bin/bash

# Exit script if any command fails
set -e

# Files are shared across devices by cloud storage, but each device's Git HEAD is not.
# Move HEAD to origin first (working tree untouched). Skipped where the guard is not installed.
sync_python=$(git config --local --get blogsync.python || true)
sync_script=$(git config --local --get blogsync.script || true)
if [ -n "$sync_python" ] && [ -n "$sync_script" ]; then
  "$sync_python" "$sync_script" sync --repo . --repo public
fi

echo "⚡ Building Hugo site..."
hugo --minify
echo "✅ Build complete!"

echo "📌 Committing and pushing changes in gh-pages (public folder)..."
# Go To Public folder
cd public
# Add changes to git.
git add .

msg="rebuilding site $(date)"
if [ $# -eq 1 ]; then
  msg="$1"
fi
git commit -m "$msg"
git push origin gh-pages
cd ..

# add commit for main branch later if needed
