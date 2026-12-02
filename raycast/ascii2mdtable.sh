#!/bin/bash

# Required parameters:
# @raycast.schemaVersion 1
# @raycast.title Convert ASCII Table to Markdown
# @raycast.mode silent
# @raycast.packageName Clipboard Utilities

# Optional parameters:
# @raycast.icon 📋

# Raycast はログインシェルの設定を読まずにスクリプトを起動するため LANG が未設定になる。
# pbpaste/pbcopy はロケールから入出力の文字コードを決めており、未設定だと C ロケール
# (実質 ASCII) と判断されて日本語や罫線が化ける。そのためここで明示する。
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8

# Raycast の PATH には Homebrew が含まれないことがあるため補う
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

SCRIPT="$HOME/.local/bin/ascii2md.py"

if [ ! -r "$SCRIPT" ]; then
  echo "ascii2md.py が見つかりません: $SCRIPT"
  exit 1
fi

src=$(pbpaste)
if [ -z "$src" ]; then
  echo "クリップボードが空です"
  exit 1
fi

# 直列パイプだと変換失敗時に pbcopy が空でクリップボードを上書きしてしまうため、
# 「変換 → 成否確認 → 適用」の順に分ける
converted=$(printf '%s' "$src" | python3 "$SCRIPT") || {
  echo "変換に失敗しました。クリップボードは変更していません"
  exit 1
}

printf '%s' "$converted" | pbcopy
echo "Markdownテーブルに変換しました"

