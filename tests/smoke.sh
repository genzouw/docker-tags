#!/usr/bin/env bash
#
# ビルドしたイメージで docker-tags が起動し、必要なコマンドが入っていることを確かめる。
# .github/workflows/docker-image.yml から実行する。
#
# 使い方:
#   bash tests/smoke.sh <イメージ名>

set -euo pipefail

IMAGE="${1:?イメージ名を指定してください}"

ng() {
  printf '%s\n--- 終了コード: %s\n%s\n' "$1" "$status" "$out" >&2
  exit 1
}

# run <docker run に渡す引数>...: 終了コードを status に、標準エラーを含む出力を out に入れる。
# README の例は Docker Hub の API を呼び、応答とレート制限で結果が変わる。
# そのため通信を切り、通信しなくても決まる結果だけを確かめる。
run() {
  status=0
  out="$(docker run --rm --network none "$@" 2>&1)" || status=$?
}

# ヘルプの終了コードは 1 が正しい (entrypoint.sh の usage)。
run "$IMAGE" -h
{ [ "$status" -eq 1 ] && [[ "$out" == *"docker-tags [-p PAGE]"* ]]; } || ng "ヘルプを表示できません"
echo "ok - ヘルプ"

# 通信できないとき、curl が接続に失敗し、理由を出して終了コード 1 になる。
run "$IMAGE" mysql
{ [ "$status" -eq 1 ] && [[ "$out" == *"curl: (6)"* ]] && [[ "$out" == *"library/mysql のタグを取得できませんでした"* ]]; } ||
  ng "通信の失敗を報告できません"
echo "ok - 通信の失敗の報告"

# 上の 2 つは、jq が無くても成功する。
run --entrypoint jq "$IMAGE" --version
{ [ "$status" -eq 0 ] && [[ "$out" == jq-* ]]; } || ng "jq を実行できません"
echo "ok - jq の起動"
