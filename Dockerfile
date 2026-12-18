# Copyright 2022 NEC Corporation
# Released under the MIT license.
# https://opensource.org/licenses/mit-license.php
#

# ビルド用ステージ：開発用の依存を含めて、TypeScript をビルドする
FROM node:24.23.0-bookworm-slim AS build

WORKDIR /usr/src/app

# Install node modules (package-lock.json のとおりに入れる)
COPY package*.json ./
RUN npm ci

# Build production
COPY . ./
RUN npm run build

# 本番用ステージ：本番の依存とビルド結果だけを入れる
FROM node:24.23.0-bookworm-slim

WORKDIR /usr/src/app

# OS パッケージを最新にする
RUN apt-get update && apt-get upgrade -y && rm -rf /var/lib/apt/lists/*

# Install node modules (本番の依存のみ)
COPY package*.json ./
RUN npm ci --omit=dev

# ビルド結果と、実行時に読むファイル（./config）
COPY --from=build /usr/src/app/dist ./dist
COPY --from=build /usr/src/app/config ./config

# Node.js application port binding.
EXPOSE 3009

# Start a container with this line.
CMD [ "npm", "start" ]
