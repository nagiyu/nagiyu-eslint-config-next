#!/usr/bin/env bash
# pack した tarball を別のディレクトリに入れ、使う側と同じ形で設定を読み込んで lint できるかを確かめる。
# files や exports、依存の書き損じは、リポジトリの中のファイルを直接見ても気づけず、publish してから表に出るため、tarball で見る
set -euo pipefail

repo_dir=$(cd "$(dirname "$0")/.." && pwd)
work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

tarball=$(cd "$repo_dir" && npm pack --silent --pack-destination "$work_dir")

consumer="$work_dir/consumer"
mkdir -p "$consumer/app"
cd "$consumer"
npm init -y >/dev/null
# peerDependencies と base (@nagiyu/eslint-config) は使う側が入れるものなので、ここで入れる。
# 版はこのリポジトリの devDependencies にそろえる。eslint と typescript は @nagiyu/toolchain が範囲を決めて入れるので、このリポジトリに入った版にそろえる
peers=$(node -e '
  const path = require("path");
  const repo = process.argv[1];
  const p = require(path.join(repo, "package.json"));
  const names = [...Object.keys(p.peerDependencies), "@nagiyu/eslint-config"];
  const version = (n) => p.devDependencies[n] ?? require(path.join(repo, "node_modules", n, "package.json")).version;
  console.log(names.map((n) => `${n}@${version(n)}`).join(" "));
' "$repo_dir")
# shellcheck disable=SC2086
npm install --silent --no-save --no-package-lock --ignore-scripts "$work_dir/$tarball" $peers react@^19 react-dom@^19

# README の使い方の例と同じ形で、base の後ろに並べる
cat > eslint.config.mjs <<'CONFIG'
import { defineConfig } from 'eslint/config';
import base from '@nagiyu/eslint-config/base';
import next from '@nagiyu/eslint-config-next';

export default defineConfig([...base, ...next]);
CONFIG

# 型注釈を含む TSX を読めることと、react-hooks のルールが効くことを見る
cat > app/page.tsx <<'TSX'
import { useState } from 'react';

export default function Page({ flag }: { flag: boolean }) {
  if (flag) {
    useState<number>(0);
  }
  return <main>ok</main>;
}
TSX

set +e
output=$(npx --no-install eslint --format json app 2>&1)
set -e

# 報告されたルールを、重さとともに 1 行ずつ並べる。parse に失敗すると ruleId が null になる
rules=$(node -e '
  const results = JSON.parse(require("fs").readFileSync(0, "utf8"));
  for (const m of results.flatMap((r) => r.messages)) console.log(`${m.severity === 2 ? "error" : "warn"} ${m.ruleId}`);
' <<<"$output") || { echo "::error::eslint の出力を読めない"; echo "$output"; exit 1; }

if [ "$rules" != "error react-hooks/rules-of-hooks" ]; then
  echo "::error::react-hooks/rules-of-hooks だけが報告されるはずが、違う結果になった (設定が読み込めていないか、parser が合っていない)"
  echo "$rules"
  exit 1
fi

# `next` のブロックが差し替える babel 系の parser でも TSX は読めてしまうので、TypeScript の parser に戻っていることは設定から見る
parser=$(npx --no-install eslint --print-config app/page.tsx | node -e '
  console.log(JSON.parse(require("fs").readFileSync(0, "utf8")).languageOptions.parser);
')
if [[ "$parser" != typescript-eslint/parser@* ]]; then
  echo "::error::TSX の parser が typescript-eslint になっていない: $parser"
  exit 1
fi

echo "ok: @nagiyu/eslint-config-next"
