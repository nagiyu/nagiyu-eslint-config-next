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
import base from '@nagiyu/eslint-config/base';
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
