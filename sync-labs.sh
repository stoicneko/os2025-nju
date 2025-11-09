#!/usr/bin/env bash
set -e

# === 配置区 ===
SOURCE_REMOTE="labs"   # 源远程仓库 (南大 GitLab)
TARGET_REMOTE="origin" # 目标远程仓库 (GitHub)
IGNORE_BRANCH="HEAD"   # 不同步 labs/HEAD

# === 逻辑区 ===
echo "🔄 Fetching latest from $SOURCE_REMOTE..."
git fetch "$SOURCE_REMOTE"

# 检查工作区是否干净
if [[ -n "$(git status --porcelain)" ]]; then
  echo "⚠️ 工作区有未提交的修改，请先提交或暂存后再执行。"
  exit 1
fi

# 遍历 labs 的所有远程分支
for branch in $(git branch -r | grep "${SOURCE_REMOTE}/" | grep -v "${SOURCE_REMOTE}/${IGNORE_BRANCH}" | sed "s|${SOURCE_REMOTE}/||"); do
  echo "🚀 同步分支: $branch"

  # 检查本地是否已有该分支
  if git show-ref --verify --quiet "refs/heads/${branch}"; then
    echo "   🔁 本地已有 $branch，切换并更新"
    git switch "$branch"
    git merge "${SOURCE_REMOTE}/${branch}" --ff-only || echo "⚠️ 合并非快进，跳过"
  else
    echo "   🌱 创建本地分支 $branch"
    git switch -c "$branch" "${SOURCE_REMOTE}/${branch}"
  fi

  # 推送到 GitHub
  git push -u "$TARGET_REMOTE" "$branch"
done

echo "✅ 全部分支同步完成！"
