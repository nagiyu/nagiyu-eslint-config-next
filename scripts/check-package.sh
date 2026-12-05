#!/usr/bin/env bash
# pack した tarball を別のディレクトリに入れ、使う側と同じ形で設定を読み込んで lint できるかを確かめる。
# files や exports、依存の書き損じは、リポジトリの中のファイルを直接見ても気づけず、publish してから表に出るため、tarball で見る
#
# peerDependencies は使う側が版を決めるので、範囲の下限 (min) と範囲内の最新 (max) の両方で確かめる。
# 引数で片方だけを選べる。省くと両方を順に確かめる
set -euo pipefail

repo_dir=$(cd "$(dirname "$0")/.." && pwd)

if [ $# -eq 0 ]; then
  bash "$0" min
  bash "$0" max
  exit 0
fi

bound=$1
case "$bound" in
  min | max) ;;
  *) echo "::error::引数は min か max: $bound"; exit 1 ;;
esac

work_dir=$(mktemp -d)
trap 'rm -rf "$work_dir"' EXIT

tarball=$(cd "$repo_dir" && npm pack --silent --pack-destination "$work_dir")

consumer="$work_dir/consumer"
mkdir -p "$consumer/app"
cd "$consumer"
npm init -y >/dev/null

# peerDependencies は使う側が入れるものなので、ここで入れる。版は、範囲を満たす公開済みの版のうち、min なら最も古いもの、max なら最も新しいものにする
# (`npm view` は満たす版を古い順に返す)。max で範囲をそのまま渡さないのは、npm がほかの依存の peer に合わせて古い版を選び、範囲の上端を見なくなるため
peers=()
while read -r name range; do
  version=$(npm view "$name@$range" version --json | node -e '
    const v = [JSON.parse(require("fs").readFileSync(0, "utf8"))].flat();
    console.log(process.argv[1] === "min" ? v[0] : v.at(-1));
  ' "$bound")
  peers+=("$name@$version")
done < <(node -e '
  const p = require(process.argv[1]);
  for (const [n, r] of Object.entries(p.peerDependencies)) console.log(n, r);
' "$repo_dir/package.json")
# base (@nagiyu/eslint-config) も使う側が入れるものだが、peer ではないので、このリポジトリの devDependencies の版にそろえる
base=$(node -e 'console.log(require(process.argv[1]).devDependencies["@nagiyu/eslint-config"])' "$repo_dir/package.json")
npm install --silent --no-save --no-package-lock --ignore-scripts "$work_dir/$tarball" "${peers[@]}" "@nagiyu/eslint-config@$base" react@^19 react-dom@^19
echo "$bound: $(npm ls --depth=0 --parseable --long 2>/dev/null | sed -n 's#.*:\(\(eslint\|next\|typescript\)@[^:]*\).*#\1#p' | tr '\n' ' ')"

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

echo "ok ($bound): @nagiyu/eslint-config-next"
