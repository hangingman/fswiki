#!/bin/sh
# Fly.io 用の起動スクリプト。
# Fly Volume（$DATA_DIR）に保存先を集め、アプリ側（$APP_DIR）の
# 各ディレクトリをそこへのシンボリックリンクに置き換えてから本来のコマンドを実行する。
# setup.dat の相対パス（./data など）は変えないので、docker-compose 側の動きは変わらない。
set -e

APP_DIR=${APP_DIR:-/app}
DATA_DIR=${DATA_DIR:-/data}

DIRS="data backup attach pdf log config"

for d in $DIRS; do
	mkdir -p "$DATA_DIR/$d"
done

# 初期データの投入（data と config のみ、ボリューム側が空のときだけ写す）
for d in data config; do
	if [ ! -L "$APP_DIR/$d" ] && [ -d "$APP_DIR/$d" ] && [ -z "$(ls -A "$DATA_DIR/$d")" ]; then
		cp -a "$APP_DIR/$d/." "$DATA_DIR/$d/"
	fi
done

# アプリ側のディレクトリをボリューム側へのシンボリックリンクに置き換える
for d in $DIRS; do
	if [ -L "$APP_DIR/$d" ]; then
		continue
	fi
	if [ -e "$APP_DIR/$d" ]; then
		rm -rf "$APP_DIR/$d"
	fi
	ln -s "$DATA_DIR/$d" "$APP_DIR/$d"
done

# ログファイルを用意する（Dockerfile がイメージ側 log に作っている4ファイルと同じ）
touch "$APP_DIR/log/access.log" "$APP_DIR/log/attach.log" \
	"$APP_DIR/log/freeze.log" "$APP_DIR/log/download_count.log"

exec "$@"
