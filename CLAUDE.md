# CLAUDE.md

## 運用ルール

運用ルール・skill・agent・docs は [nagiyu-platform](https://github.com/nagiyu/nagiyu-platform) にある。
このリポジトリだけでセッションが始まったら、nagiyu-platform を add_repo で足して、その CLAUDE.md を読むこと。

## このリポジトリ固有のこと

- 配る設定の中身 (`index.mjs`) を変えると、使う側すべての lint が変わる。変えるときは、何が変わるかを PR に書く
- base (`@nagiyu/eslint-config`) を取り込まない。Next.js 向けの plugin を base だけを使う側へ持ち込まないためで、このパッケージは `@nagiyu/eslint-config` に依存しない
- `files`・`exports`・依存を変えたら `npm run check:package` で確かめる。pack した tarball から読み込んで lint できるか、TSX の parser が typescript-eslint になっているかを見ている
