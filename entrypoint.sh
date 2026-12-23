#!/usr/bin/env bash
set -o errexit
set -o nounset
# 取得(サブシェル)の失敗を、後段の整形ループの終了コード 0 で打ち消さないために必要
set -o pipefail

REST_OF_OUTPUT_PAGE=5

opts=':p:ah'

usage() {
  echo "docker-tags [-p PAGE] [-a] [-h]"
  echo "    -p : Output the specified number of pages.( DEFAULT : 5 )"
  echo "    -a : Output all pages."
  echo "    -h : Output Help."

  exit 1
}

# 応答本文に message があれば添えて、標準エラーに出して終了する
fail() {
  local message
  # 本文が空や JSON でない場合も、ここで落とさずに下の出力まで進める
  message="$(echo "$1" | jq -r '.message // empty' 2>/dev/null)" || message=""
  echo "docker-tags: ${DOCKER_IMAGE} のタグを取得できませんでした${message:+: ${message}}" >&2
  exit 1
}

while getopts ":${opts}" opt ; do
  case "${opt}" in
    a)
      REST_OF_OUTPUT_PAGE=
      ;;
    p)
      [[ "${OPTARG}" =~ ^[1-9][0-9]*$ ]] || usage >&2
      REST_OF_OUTPUT_PAGE="${OPTARG}"
      ;;
    :)
      usage >&2
      ;;
    h|\?)
      usage
      ;;
  esac
done

shift $((OPTIND -1))

[[ -n "${1:-}" ]] || usage >&2

DOCKER_IMAGE="${1}"

# Prepend "library" string if a parameter is not contains "/" char.

echo "${DOCKER_IMAGE}" \
  | grep '/' >/dev/null \
  || DOCKER_IMAGE="library/${DOCKER_IMAGE}"

URL="https://registry.hub.docker.com/v2/repositories/${DOCKER_IMAGE}/tags/"
(
  echo "TAG SIZE UPDATED"
  echo "----- ----- -----"
  while [ "${URL}" != null ]; do
    [[ -n "${REST_OF_OUTPUT_PAGE}" ]] && (( REST_OF_OUTPUT_PAGE-- <= 0 )) && break

    # --fail-with-body は、HTTP エラーを非 0 にしつつ、原因の入った応答本文も残す
    if ! RESPONSE="$(
      curl --keepalive-time 300 -4 --silent --show-error --fail-with-body "${URL}"
    )"; then
      fail "${RESPONSE}"
    fi
    # HTTP が成功でも results が無ければ、タグ 0 件とは扱わない
    echo "${RESPONSE}" | jq -e '.results | type == "array"' >/dev/null 2>&1 \
      || fail "${RESPONSE}"

    URL="$(echo "${RESPONSE}" | jq -r '."next"')"
    echo "${RESPONSE}" | jq -r '."results"[] | .name+" "+(.full_size|tostring)+" "+.last_updated'
  done
) | while read -r TAG SIZE LAST_UPDATED; do
  printf "%-20s\t%10s\t%s\n" "${TAG}" "${SIZE}" "${LAST_UPDATED}"
done
