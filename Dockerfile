FROM alpine:3.25.1

LABEL maintainer "genzouw <genzouw@gmail.com>"

# apk add は指定したパッケージと依存だけを入れ、ベースイメージに入っている busybox などは更新しない。
# 修正版のあるパッケージを取り込むため、apk upgrade も実行する。
RUN apk upgrade --no-cache \
  && apk add --no-cache \
    bash \
    curl \
    jq

# ビルド元のファイル権限に関係なく、非 root ユーザーが読み取り・実行できるようにする
COPY --chmod=0755 entrypoint.sh /usr/local/bin

# タグ一覧の取得と表示に root 権限は要らないため、非 root で実行する
# 数値で指定するのは、ホスト側がユーザー名を解決できない場合があるため (hadolint DL3066)
USER 65534:65534

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
