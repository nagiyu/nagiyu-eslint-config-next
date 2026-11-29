# nagiyu-eslint-config-next

nagiyu の Next.js の Web サービス向けの ESLint 設定を、`@nagiyu/eslint-config-next` として配る。

持つのは Next.js 向けの差分だけで、base は含めない。React・jsx-a11y・import などの plugin を連れてくるので、base だけを使う側 (libs・core・batch・infra) へ持ち込まないよう、base (`@nagiyu/eslint-config`) とは別のパッケージにしている。

中身は次のとおり。

- `eslint-config-next/core-web-vitals`。`next/typescript` は除く (typescript-eslint のルールは base が持つ)
- parser を typescript-eslint に戻す設定。`eslint-config-next` が babel 系の parser に差し替えるため
- `react-hooks/set-state-in-effect` と `react-hooks/immutability` の off

## 使い方

```sh
npm install --save-dev @nagiyu/eslint-config @nagiyu/eslint-config-next eslint typescript
```

`next` も要る (`eslint-config-next` が `next` の中の parser を読み込むため)。Next.js のアプリなら入っている。

```js
// eslint.config.mjs
import { defineConfig } from 'eslint/config';
import base from '@nagiyu/eslint-config';
import next from '@nagiyu/eslint-config-next';

export default defineConfig([
  ...base,
  ...next,
  // UI の制限など、使う側に固有の設定をここに足す
]);
```

- base の後ろに並べる。parser を typescript-eslint に戻す設定は、`eslint-config-next` の後ろにあれば効く
- MUI の直接 import の制限は持たない (`@nagiyu/ui` が持つ)

運用ルール・skill・agent・docs の正本は [nagiyu-platform](https://github.com/nagiyu/nagiyu-platform) にある。

## 作った直後にやること

<!-- やり終えたら、この節は消す -->

### テンプレートから作るとき

- 「Include all branches」はオフのままにする。オンにすると、ブランチどうしの履歴がつながらず、`develop` から `master` への PR を作れなくなる
- 作ったら、`develop` から `master` を切る

### GitHub の設定

- Settings → General
  - Default branch を `develop` にする
  - Pull Requests → Automatically delete head branches を ON にする
- Settings → Rules → Rulesets で、ブランチの保護を設定する

### npmjs.com の設定

publish は `.github/workflows/publish.yml` から nagiyu/nagiyu-workflows の `npm-publish.yml` を呼んで行う。ふだんはトークンを使わず、trusted publishing (OIDC) で出す。まだ無いパッケージには Trusted Publisher を登録できないので、初回だけトークンで出す。

1. 初回の publish だけ、npmjs.com で publish できる一時的なトークン (granular access token。期限は短くする) を作ってリポジトリの secret `NPM_TOKEN` に置き、`master` に入れて CI で出す。`publish.yml` は書き換えなくてよい (secret があればトークンで、無ければ OIDC で出る)
2. npmjs.com のパッケージの Settings → Trusted Publisher に、GitHub Actions として次を登録する
   - Organization or user: `nagiyu`
   - Repository: このリポジトリの名前
   - Workflow filename: `publish.yml` (登録に使うので、ファイル名を変えない)
   - allowed actions に `npm publish` を付ける。付けないと publish が 403 になる
3. トークンを npmjs.com で消し、リポジトリの secret `NPM_TOKEN` も消す

## ブランチとリリース

- 既定のブランチは `develop`。作業ブランチから `develop` へ PR で入れる
- リリースするときは、`develop` から `release/vX.Y.Z` を切って `package.json` の `version` を上げ (`npm version X.Y.Z --no-git-tag-version` で `package-lock.json` もそろう)、`master` へ PR を出す
- `master` に入ると、その版が未公開なら npmjs.com へ publish される。公開済みなら何もしない
- 依存には、ほかのパッケージの公開済みの版だけを使う
- 考え方は nagiyu-platform の [ブランチの規約](https://github.com/nagiyu/nagiyu-platform/blob/develop/docs/platform/rules/branching.md) と同じ

## ライセンス

MIT と Apache-2.0 のどちらかを選んで使える (`MIT OR Apache-2.0`)。

- [MIT License](./MIT_LICENSE)
- [Apache License 2.0](./Apache_LICENSE)
