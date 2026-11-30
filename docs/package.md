---
sources:
  - package.json
  - index.mjs
sources_hash: 291a023eadc3413154d96a913f081e83240b595a16f845f1585533685cd97317
---

# 配るものと、その約束

Next.js の Web サービス向けの ESLint の flat config を、`@nagiyu/eslint-config-next` として配る。持つのは Next.js 向けの差分だけで、TypeScript 全般のルール (base) は持たない。

## 配るもの

`exports` は `"."` だけで、`index.mjs` の default export が flat config の配列を返す。配列には、先頭から次のものが入っている。

| 中身 | 何をするか |
|---|---|
| `eslint-config-next/core-web-vitals` から `next/typescript` を除いたもの | `**/*.{js,jsx,mjs,ts,tsx,mts,cts}` に React・React Hooks・import・jsx-a11y・Next.js の plugin とそのルールを当て、`.next/**`・`out/**`・`build/**`・`next-env.d.ts` を lint の対象から外す。Core Web Vitals に効く Next.js のルールの一部は、warn ではなく error になる。`@eslint/compat` の `fixupConfigRules` で包み、plugin が ESLint 10 で無くなった API を呼んでも動くようにしている |
| `languageOptions.parser` に typescript-eslint の parser を置く設定 | `files` を持たないので、すべてのファイルの parser を typescript-eslint に戻す |
| `react-hooks/set-state-in-effect` と `react-hooks/immutability` を `off` にする設定 | eslint-config-next 16.2.3 で入ったこの 2 つのルールを止める |

依存は次のように分けている。

| 種類 | パッケージ |
|---|---|
| `dependencies` | `eslint-config-next`、`@eslint/compat`、`typescript-eslint` |
| `peerDependencies` | `eslint` (10 以上)、`next` (16 以上)、`typescript` (6 以上) |

## 使う側が当てにしてよいこと

- default export は flat config の配列で、spread して並べられる
- base を含まない。typescript-eslint のルールと、`node_modules/**`・`dist/**`・`coverage/**` などを外す ignores は持たないので、`@nagiyu/eslint-config/base` と一緒に使う
- base の後ろに並べれば、TypeScript のファイルの parser は typescript-eslint になる。このパッケージより後ろに、parser を差し替える設定を置かない限り変わらない
- `next` が入っていないと読み込めない (`eslint-config-next` が `next` の中の parser を読み込むため)。Next.js のアプリで使う前提である
- ルールの大半は `eslint-config-next` が決め、`^16.2.3` の範囲で更新される。そのため、このパッケージの版を上げなくても、使う側が依存を更新すると lint の結果が変わることがある
- このパッケージが自分で足したり外したりするルールで lint を厳しくする (エラーが増える) 変更は、0.x のあいだはマイナーを上げて知らせる

## 理由

### base を含めず、使う側で並べる形にした

`eslint-config-next` は React・jsx-a11y・import などの plugin を連れてくる。base を含めた 1 つのパッケージにすると、base だけを使う側 (libs・core・batch・infra) にも、それらの plugin が入る。base と分け、Web のサービスだけがこのパッケージを足す形にした。

分けたことで、base とこのパッケージを、使う側がそれぞれの時期に上げられる。Next.js の更新に合わせてこのパッケージを上げても、base だけを使う側には影響しない。

同じ理由で、このパッケージは `@nagiyu/eslint-config` に依存しない。依存すると、このパッケージを上げるたびに base の版も引きずられる。devDependencies にはあるが、`check:package` で README の使い方と同じ並びで確かめるためだけで、配るパッケージには入らない。

### `next/typescript` を除いた

`next/typescript` は typescript-eslint の recommended を当てる。typescript-eslint のルールは base が持っているので、残すと同じルールを 2 か所で決めることになり、どちらの設定が効いているかが並べ方で変わる。

### parser を typescript-eslint に戻した

`eslint-config-next` の `next` のブロックは、対象のすべてのファイルの parser を `eslint-config-next/parser` (babel を使うもの) に差し替える。この parser でも TSX は読めるが、base が当てる typescript-eslint のルールは typescript-eslint の parser の出力を前提にしている。戻さずに base と並べると、アクセス修飾子の無いメソッドを持つクラスで `@typescript-eslint/explicit-member-accessibility` が `TypeError` を投げ、lint そのものが止まる (eslint 10.16.0、eslint-config-next 16.4.6、typescript-eslint 8.74.0 で確かめた)。base のルールがそのまま効くよう、後ろで parser を戻す。

### `eslint-config-next` を dependencies にした

使う側が `eslint-config-next` の版を選ぶのではなく、このパッケージの版を上げれば Next.js 向けの plugin も一緒に上がるようにするためである。`next` だけは peerDependencies にした。`eslint-config-next` が `next` の中の parser を読み込むので、使う側のアプリが入れている `next` を使う必要がある。

### React Hooks の 2 つのルールを止めた

eslint-config-next 16.2.3 で入ったルールで、nagiyu の Web のサービスの既存のコードに当てると直す箇所が多い。別に対応するまで止めている。

### 入れなかったもの

MUI の直接 import の制限は入れない。共通の UI コンポーネントを持つ `@nagiyu/ui` が、その制限も持つ。
