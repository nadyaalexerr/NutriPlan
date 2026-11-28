#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repo_root"

git config core.hooksPath .githooks
printf 'NutriPlan pre-commit QA hook enabled for this local checkout.\n'
