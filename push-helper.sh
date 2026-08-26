#!/bin/bash
# 使用方法: GITHUB_PAT=xxx bash push-helper.sh <owner/repo>
# 例如: GITHUB_PAT=ghp_xxx bash push-helper.sh eric0326/obsidian
set -e
REPO="${1:?usage: GITHUB_PAT=... bash push-helper.sh owner/repo}"
PAT="${GITHUB_PAT:?GITHUB_PAT env required}"
cd "$(dirname "$0")"
git remote set-url origin "https://eric0326:${PAT}@github.com/${REPO}.git"
git push -u origin main
