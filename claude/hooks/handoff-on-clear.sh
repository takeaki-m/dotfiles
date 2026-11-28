#!/usr/bin/env bash
#
# SessionStart(clear) hook — /clear 直後に、前セッションの引き継ぎがある旨を通知する。
#
# 全体設計:
#   `/handoff` が `.claude/plans/handoff-<ブランチ名>.md` を書き、`/clear` でコンテキストが
#   破棄された直後に本スクリプトが走る。標準出力はそのまま新セッションのコンテキストへ
#   注入される（SessionStart は stdout がコンテキストに入る数少ないイベント）。
#
# 通知だけに留め、引き継ぎ内容そのものを注入しない理由:
#   hook が渡せるのは「背景情報」であって「応答すべき指示」ではないため、内容を注入しても
#   Claude が自分から作業を再開するとは限らない（実測で成功率 1/4）。作業再開の起点は
#   `/resume-work` コマンドに一本化し、hook はその存在を知らせる役割に限定する。
#   決定的に起きてほしい動作をモデルの自律判断に委ねない、という切り分け。
#   出力を数行に抑えることは、文脈を軽く保つというリセット本来の目的にも合う。
#
# 該当ファイルが無い場合は何も出力せず正常終了する（無関係な作業を始めた際のノイズを避ける）。

set -euo pipefail

# git 管理外のディレクトリでは引き継ぎ対象を特定できないため何もしない
repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0

# detached HEAD ではブランチ名が空になる。この場合もファイルを特定できないため何もしない
branch=$(git -C "$repo_root" branch --show-current 2>/dev/null) || exit 0
[ -n "$branch" ] || exit 0

# ブランチ名に含まれる `/` はパス区切りと衝突するため `-` に置換する。
# bash 組み込みの置換（${branch//\//-}）は macOS 標準の bash 3.2 が二重引用符内で
# 誤解析するため、環境差の出ない tr を使う。
branch_slug=$(printf '%s' "$branch" | tr '/' '-')
handoff_file="$repo_root/.claude/plans/handoff-$branch_slug.md"
[ -f "$handoff_file" ] || exit 0

# 変数参照は必ず `${...}` で囲む。macOS 標準の bash 3.2 はマルチバイト非対応で、
# `$branch）` のように直後へ全角文字が続くと、その文字のバイト列まで変数名として読んでしまう。
cat <<EOF
前のセッションからの引き継ぎがあります（ブランチ: ${branch}）。
引き継ぎファイル: $handoff_file

この引き継ぎから作業を再開する場合は、オーナーに \`/resume-work\` の実行を促してください。
（引き継ぎの読み込みと再開手順は \`/resume-work\` に定義されています）
EOF
