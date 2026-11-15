#!/bin/bash

# リリーススクリプト
# Cargo.tomlのバージョンを元にGitタグを作成・プッシュ

set -e

# カラー出力
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 関数定義
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Cargo.tomlからバージョンを取得
VERSION=$(grep '^version = ' Cargo.toml | head -1 | sed 's/version = "\(.*\)"/\1/')

if [ -z "$VERSION" ]; then
    log_error "Cargo.toml からバージョンを取得できませんでした"
    exit 1
fi

TAG="v${VERSION}"

log_info "バージョン: $VERSION"
log_info "タグ: $TAG"

# Git状態チェック
if ! git diff-index --quiet HEAD --; then
    log_error "コミットされていない変更があります。すべてコミットしてください。"
    git status
    exit 1
fi

# ブランチチェック
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" != "main" ]; then
    log_error "リリースは main ブランチからのみ実行できます。"
    log_info "現在のブランチ: $CURRENT_BRANCH"
    exit 1
fi

# タグが既に存在するかチェック
if git rev-parse "$TAG" >/dev/null 2>&1; then
    log_error "タグ '$TAG' は既に存在します。"
    exit 1
fi

# ユーザーに確認
log_info "タグを作成して、リモートにプッシュします。"
read -p "続行しますか？ (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    log_info "キャンセルしました。"
    exit 0
fi

# タグを作成
log_info "タグを作成しています: $TAG"
git tag -a "$TAG" -m "Release $TAG"

# リモートにプッシュ
log_info "タグをリモートにプッシュしています..."
git push origin "$TAG"

log_info "リリース完了: $TAG"
