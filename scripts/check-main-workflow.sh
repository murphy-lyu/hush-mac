#!/bin/zsh
# Read-only preflight. Never create/switch branches, worktrees or alter files.
set -euo pipefail

project_root="${0:A:h:h}"
cd "$project_root"

fail() {
  print -u2 -- "FAIL: $1"
  print -u2 -- "只读核对实际状态；不得自动切分支、创建分支或 worktree。参见 harness/OPC_WORKFLOW.md。"
  exit 1
}

repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || fail "当前目录不属于 Git 仓库。"
[[ "${repo_root:A}" == "$project_root" ]] || fail "脚本目录不是本项目仓库根目录。"

git_dir=$(git rev-parse --absolute-git-dir) || fail "无法读取 Git 工作目录。"
common_dir=$(git rev-parse --git-common-dir) || fail "无法读取 Git 公共目录。"
[[ "${git_dir:A}" == "${common_dir:A}" ]] || fail "当前处于额外 worktree，默认工作方式禁止在此开发。"

branch=$(git symbolic-ref --quiet --short HEAD) || fail "当前为 detached HEAD，默认开发要求 main。"
[[ "$branch" == main ]] || fail "当前分支为 $branch，默认开发要求 main。"

print -- "PASS: 当前位于本项目主工作目录的 main 分支。"
print -- "创建分支或 worktree 仍须用户针对当前任务明确授权。"
