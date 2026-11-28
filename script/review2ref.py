#!/usr/bin/env python3
"""レビューコメントのエクスポート形式を `@ファイル#L行 コメント` 形式に変換する。

全体構成:
  1. 標準入力を1行ずつ読み、行の種類(File / Source / Line(s) / Excerpt /
     引用 / User comment)ごとに状態を更新する
  2. `Line(s)` で行範囲を、`User comment:` でコメント本文を確定させ、
     「直近の File + 行範囲 + コメント」を1件として出力する
  3. File・Source・Excerpt(引用部分)は出力に含めない

入力例:
  File: docs/a.md
  Source: markdown

  Lines 23-31
  Excerpt:
  > 引用
  User comment: "質問"

出力例:
  @docs/a.md#L23-31 質問

File 行は入力の冒頭に1回だけ現れる想定だが、途中で別の File が来た場合も
以降のコメントをそのファイルに紐づけるようにしている(複数ファイル混在対応)。
"""
import re
import sys

FILE_PATTERN = re.compile(r"^File:\s*(.+?)\s*$")
# "Line 63" / "Lines 23-31" / "Line: 282" / "Lines: 107-114" を受ける。
# エクスポート元によって "Lines" 直後のコロン有無が揺れるため両対応にしている。
# 範囲の区切りはハイフン/全角ダッシュ類を許容
LINE_PATTERN = re.compile(r"^Lines?\s*:?\s*(\d+)(?:\s*[-–—~]\s*(\d+))?\s*:?\s*$")
COMMENT_PATTERN = re.compile(r"^User comment:\s*(.*)$")


def strip_quotes(text):
    """コメント全体を囲む二重引用符(半角/全角)を1組だけ外す。

    本文中の引用符は残したいので、両端が対応している場合のみ除去する。
    """
    text = text.strip()
    for left, right in (('"', '"'), ("“", "”"), ("「", "」")):
        if len(text) >= 2 and text.startswith(left) and text.endswith(right):
            return text[1:-1].strip()
    return text


def format_ref(path, start, end):
    """行範囲を `@path#L10` または `@path#L10-12` に整形する。

    開始と終了が同じ範囲は単一行として扱う。
    """
    if end is None or end == start:
        return f"@{path}#L{start}"
    return f"@{path}#L{start}-{end}"


def convert(lines):
    results = []
    current_file = None
    current_range = None  # (start, end)
    # コメントが複数行にわたる場合に備え、確定前の本文をためておく
    comment_buf = None

    def flush():
        nonlocal comment_buf
        if comment_buf is None:
            return
        body = strip_quotes("\n".join(comment_buf))
        comment_buf = None
        if current_file is None or current_range is None:
            # 参照先が決まらないコメントは黙って捨てず、変換失敗として扱う
            raise ValueError(f"File または Line が見つからないコメントがあります: {body}")
        results.append(f"{format_ref(current_file, *current_range)} {body}")

    for raw in lines:
        line = raw.rstrip("\n")
        stripped = line.strip()

        m = FILE_PATTERN.match(stripped)
        if m:
            flush()
            current_file = m.group(1)
            continue

        m = LINE_PATTERN.match(stripped)
        if m:
            flush()
            start = int(m.group(1))
            end = int(m.group(2)) if m.group(2) else None
            current_range = (start, end)
            continue

        m = COMMENT_PATTERN.match(stripped)
        if m:
            flush()
            comment_buf = [m.group(1)]
            continue

        if stripped.startswith("Source:") or stripped.startswith("Excerpt:"):
            flush()
            continue

        # 引用行は Excerpt の本文。コメント中に現れることはない前提で捨てる
        if stripped.startswith(">"):
            continue

        if comment_buf is not None:
            # 空行でコメントの終端とみなす。それ以外はコメントの続き
            if stripped == "":
                flush()
            else:
                comment_buf.append(stripped)

    flush()
    return results


def main():
    results = convert(sys.stdin)
    if not results:
        print("変換対象のコメントが見つかりません", file=sys.stderr)
        sys.exit(1)
    # 1件ごとに空行で区切る。コメントが複数行でも境界がわかるようにするため
    sys.stdout.write("\n\n".join(results))


if __name__ == "__main__":
    try:
        main()
    except ValueError as e:
        print(str(e), file=sys.stderr)
        sys.exit(1)
