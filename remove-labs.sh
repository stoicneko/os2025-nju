#!/usr/bin/env bash
set -e

REMOTE="labs"

# 检查 labs 是否存在
if git remote get-url "$REMOTE" >/dev/null 2>&1; then
  echo "🧹 删除远程仓库: $REMOTE"
  git remote remove "$REMOTE"
else
  echo "✅ 未检测到远程 $REMOTE，无需删除。"
fi

# 删除所有 labs 的远程分支引用
echo "🧹 清理本地 remotes/$REMOTE 缓存引用..."
git for-each-ref --format '%(refname)' "refs/remotes/$REMOTE" | while read ref; do
  git update-ref -d "$ref"
done

# 验证结果
echo "🔍 当前远程仓库列表："
git remote -v
echo "✅ 已彻底清除 $REMOTE 的本地引用。"
