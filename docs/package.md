---
sources:
  - package.json
  - index.mjs
sources_hash: 738ee008dee907a1fc5d571e150d8fffa79739e39447bb2aa83af9cb3b040d51
---

# 配るものと、その約束

Next.js の Web サービス向けの ESLint の flat config を、`@nagiyu/eslint-config-next` として配る。持つのは Next.js 向けの差分だけで、TypeScript 全般のルール (base) は `@nagiyu/eslint-config` が持つ。

## 配るもの

flat config の配列を default export する (`exports` は `"."` だけ)。中身は次を、この順に並べたもの。

- `eslint-config-next/core-web-vitals` から `next/typescript` を除いたもの。`@eslint/compat` の `fixupConfigRules` で包んでいる
- すべてのファイルの parser を typescript-eslint に戻す設定
- `react-hooks/set-state-in-effect` と `react-hooks/immutability` を `off` にする設定

依存は次のとおり。

- `dependencies`: `eslint-config-next` (^16.2.3)、`@eslint/compat` (^2)、`typescript-eslint` (^8)。設定の中で import しているもの
- `peerDependencies`: `eslint` (^10.15.0)、`next` (>=16)、`typescript` (~6.0.3)。使う側が入れて、版を決めるもの。`eslint` と `typescript` の範囲は、`@nagiyu/toolchain` の範囲の中に収めている

## 使う側が当てにしてよいこと

- default export は flat config の配列で、spread して並べられる
- base を含まない。typescript-eslint のルールと、`node_modules/**`・`dist/**`・`coverage/**` などを外す ignores は持たないので、`@nagiyu/eslint-config/base` の後ろに並べて使う
- base の後ろに並べれば、TypeScript のファイルも typescript-eslint の parser で読まれる。このパッケージより後ろに parser を差し替える設定を置かない限り、変わらない
- `next` が入っていないと読み込めない (`eslint-config-next` が `next` の中の parser を読み込むため)
- ルールの大半は `eslint-config-next` が決め、`dependencies` の範囲 (^16.2.3) で更新される。そのため、このパッケージの版を上げなくても、使う側の依存の更新で lint の結果が変わることがある

版の上げ方は次のとおり。0.x の間も、壊れる変更はマイナーを上げる。

| 変更 | 版 |
|---|---|
| 今 lint を通っているコードが落ちうる変更 (ルールを足す、強める、`dependencies` の major を上げて中身が変わる、`peerDependencies` の範囲を狭める) | マイナー (1.0 以降はメジャー) |
| 落ちる箇所が増えない変更 (ルールを外す、弱める、`ignores` を足す) | パッチ |
| `exports` のパスを変える | しない |

## 理由

- **base を含めず、使う側で並べる形にした**: `eslint-config-next` は React・jsx-a11y・import などの plugin を連れてくる。base と 1 つにすると、base だけを使う側 (libs・各サービスの core と batch・infra) にも、それらの plugin が入る。分けたことで、base とこのパッケージを、使う側がそれぞれの時期に上げられる。同じ理由で `@nagiyu/eslint-config` には依存しない (devDependencies にあるのは、`check:package` で README の使い方と同じ並びで確かめるためだけで、配るパッケージには入らない)
- **`next/typescript` を除いた**: `next/typescript` は typescript-eslint の recommended を当てる。typescript-eslint のルールは base が持つので、残すと同じルールを 2 か所で決めることになり、効く設定が並べ方で変わる
- **parser を typescript-eslint に戻した**: `eslint-config-next` は、対象のすべてのファイルの parser を `eslint-config-next/parser` (babel を使うもの) に差し替える。この parser でも TSX は読めるが、base の typescript-eslint のルールは typescript-eslint の parser の出力を前提にしている。戻さずに base と並べると、アクセス修飾子の無いメソッドを持つクラスで `@typescript-eslint/explicit-member-accessibility` が `TypeError` を投げ、lint そのものが止まる (eslint 10.16.0、eslint-config-next 16.4.6、typescript-eslint 8.74.0 で確かめた)
- **`fixupConfigRules` で包む**: `eslint-config-next` が連れてくる plugin には、ESLint 10 で無くなった API をそのまま呼ぶルールがある (eslint-plugin-react 7.37.5 の `jsx-filename-extension` は `context.getFilename()` を呼ぶ)。`eslint-config-next` は 16.4.0 から自分でもその API を補うが、`dependencies` の範囲 (^16.2.3) には補わない 16.2.x と 16.3.x も入る。どの版に解決されても lint が止まらないよう、包んでおく
- **`eslint-config-next` を dependencies に、`next` を peerDependencies にした**: このパッケージの版を上げれば、Next.js 向けの plugin も一緒に上がるようにするため。`next` は、`eslint-config-next` が中の parser を読み込むので、使う側のアプリが入れているものを使う
- **`eslint` と `typescript` の peer の範囲を `@nagiyu/toolchain` の中に収めた**: 使う側は、道具の版を `@nagiyu/toolchain` で決める。その外の版を許しても、使う側がその版に立つことは無い。`engines.node` も、同じ理由で `@nagiyu/toolchain` の範囲にそろえている
- **React Hooks の 2 つのルールを止めた**: nagiyu の Web のサービスの今のコードに当てると直す箇所が多く、別に対応するまで止めている
- **MUI の制限は入れない**: MUI の部品を持つ `@nagiyu/ui` が、その制限も持つ
