#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

./build_repo.sh

if [ ! -d .git ]; then
    git init
    git branch -M main
    git remote add origin git@github.com:leopheard/repository.git
fi

git add .

if git diff --cached --quiet; then
    echo "Nothing new to commit."
    exit 0
fi

git commit -m "Update repository"
git push -u origin main

echo "Pushed to https://github.com/leopheard/repository"
