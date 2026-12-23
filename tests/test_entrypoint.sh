#!/usr/bin/env bash
# entrypoint.sh の失敗系と正常系を、偽の curl を使ってネットワーク無しで確かめる。
# 使い方: bash tests/test_entrypoint.sh (bash と jq が必要)
set -o nounset

ENTRYPOINT="$(cd "$(dirname "$0")/.." && pwd)/entrypoint.sh"
WORK="$(mktemp -d)"
trap 'rm -rf "${WORK}"' EXIT

# 偽の curl。実物と同じく、指定されたオプションに応じて振る舞いを変える
cat >"${WORK}/curl" <<'STUB'
#!/usr/bin/env bash
args=" $* "
url="${*: -1}"
respond_http_error() {
  if [[ "${args}" == *" --fail-with-body "* ]]; then
    printf '%s' "$1"
    exit 22
  fi
  [[ "${args}" == *" --fail "* ]] && exit 22
  printf '%s' "$1"
  exit 0
}
page() {
  printf '{"next":%s,"results":[{"name":"%s","full_size":1,"last_updated":"2026-01-01"}]}' "$1" "$2"
}
case "${url}" in
  */library/missing/*) respond_http_error '{"message":"object not found","errinfo":{}}' ;;
  */library/offline/*)
    [[ "${args}" == *" --show-error "* ]] && echo "curl: (6) Could not resolve host" >&2
    exit 6
    ;;
  */library/noresults/*) echo '{"message":"unexpected response"}' ;;
  */library/html/*) echo '<html></html>' ;;
  */library/empty/*) echo '{"next":null,"results":[]}' ;;
  */library/paged/*) page '"https://example.invalid/page2"' first ;;
  */page2) page null second ;;
  *) exit 99 ;;
esac
STUB
chmod +x "${WORK}/curl"

failures=0

run() {
  PATH="${WORK}:${PATH}" bash "${ENTRYPOINT}" "$@" >"${WORK}/stdout" 2>"${WORK}/stderr"
  status=$?
}

ng() {
  echo "NG: $1 (rc=${status})"
  sed 's/^/    stderr: /' "${WORK}/stderr"
  failures=$((failures + 1))
}

# expect_error <標準エラーに含まれる文字列> <引数...>
expect_error() {
  local expected="$1"
  shift
  run "$@"
  if [[ "${status}" -ne 0 ]] && grep -qF -- "${expected}" "${WORK}/stderr"; then
    echo "ok: 失敗する: $*"
  else
    ng "非 0 終了と '${expected}' を期待: $*"
  fi
}

# expect_tags <期待するタグ(空白区切り)> <引数...>
expect_tags() {
  local expected="$1" actual
  shift
  run "$@"
  actual="$(tail -n +3 "${WORK}/stdout" | awk '{print $1}' | tr '\n' ' ')"
  if [[ "${status}" -eq 0 && "${actual% }" == "${expected}" ]]; then
    echo "ok: 成功する: $*"
  else
    ng "タグ '${expected}' を期待 (実際: '${actual% }'): $*"
  fi
}

# 存在しないイメージ名と通信の失敗
expect_error "object not found" missing
expect_error "Could not resolve host" offline

# HTTP は成功でも、タグ一覧ではない応答
expect_error "unexpected response" noresults
expect_error "タグを取得できませんでした" html

# 引数の誤り
expect_error "docker-tags [-p PAGE]"
expect_error "docker-tags [-p PAGE]" ""
expect_error "docker-tags [-p PAGE]" -p
expect_error "docker-tags [-p PAGE]" -p 0 paged
expect_error "docker-tags [-p PAGE]" -p abc paged

# 正常系
expect_tags "" empty
expect_tags "first second" paged
expect_tags "first" -p 1 paged
expect_tags "first second" -a paged

if [[ "${failures}" -gt 0 ]]; then
  echo "${failures} 件失敗"
  exit 1
fi
echo "すべて成功"
