#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Convert Review Comments to File Reference
# @raycast.mode silent
# @raycast.packageName Clipboard Utilities

# Optional parameters:
# @raycast.icon 💬

# クリップボードのレビューコメント(File/Lines/Excerpt/User comment 形式)を
# `@path#L10-12 コメント` 形式に変換してクリップボードに戻す。
# 変換ロジックは dotfiles/script/review2ref.py に置き、ここは呼び出しのみ

# Raycast はログインシェルの設定を読まずにスクリプトを起動するため LANG が未設定になる。
# pbpaste/pbcopy はロケールから入出力の文字コードを決めており、未設定だと C ロケール
# (実質 ASCII) と判断されて日本語が化ける。そのためここで明示する。
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# Raycast の PATH には Homebrew が含まれないことがあるため補う
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

SCRIPT="$HOME/.local/bin/review2ref.py"

if [ ! -r "$SCRIPT" ]; then
  echo "review2ref.py が見つかりません: $SCRIPT"
  exit 1
fi

src=$(pbpaste)
if [ -z "$src" ]; then
  echo "クリップボードが空です"
  exit 1
fi

# 直列パイプだと変換失敗時に pbcopy が空でクリップボードを上書きしてしまうため、
# 「変換 → 成否確認 → 適用」の順に分ける
converted=$(printf '%s' "$src" | python3 "$SCRIPT" 2>&1) || {
  echo "変換に失敗しました(${converted})。クリップボードは変更していません"
  exit 1
}

printf '%s' "$converted" | pbcopy
echo "ファイル参照形式に変換しました"
