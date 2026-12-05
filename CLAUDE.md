# CLAUDE.md

## 運用ルール

運用ルール・skill・agent・docs は [nagiyu-platform](https://github.com/nagiyu/nagiyu-platform) にある。
このリポジトリだけでセッションが始まったら、nagiyu-platform を add_repo で足して、その CLAUDE.md を読むこと。

## このリポジトリ固有のこと

- 配る設定の中身 (`index.mjs`) を変えると、使う側すべての lint が変わる。変えるときは、何が変わるかを PR に書く
- base (`@nagiyu/eslint-config`) を取り込まない。Next.js 向けの plugin を base だけを使う側へ持ち込まないためで、このパッケージは `@nagiyu/eslint-config` に依存しない。devDependencies にあるのは、`check:package` で README の使い方と同じ並びで確かめるためだけで、配るパッケージには入らない
- `files`・`exports`・依存を変えたら `npm run check:package` で確かめる。`peerDependencies` の範囲の下限と範囲内の最新のそれぞれで、pack した tarball を `@nagiyu/eslint-config/base` の後ろに並べて lint できるか、TSX の parser が typescript-eslint になっているかを見ている
- 配るものと、その約束を `docs/package.md` に書いている。frontmatter の `sources` に出典を持ち、`sources_hash` で出典のコードに追従しているかを PR で検査する (`.github/workflows/docs-sources.yml`)。落ちたら、文書の本文が今のコードと合っているかを見直してから、コメントに出るハッシュを書く
