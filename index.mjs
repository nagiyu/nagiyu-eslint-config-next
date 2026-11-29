import { defineConfig } from 'eslint/config';
import { fixupConfigRules } from '@eslint/compat';
import nextVitals from 'eslint-config-next/core-web-vitals';
import tseslint from 'typescript-eslint';

/**
 * Next.js の Web サービス向けの ESLint 設定。Next.js 向けの差分だけを持つ。
 *
 * base (`@nagiyu/eslint-config`) は取り込まない。React や jsx-a11y などの plugin を、
 * base だけを使う側へ持ち込まないためである。使う側は base の後ろに spread して並べる。
 * `next/typescript` を除くのは、typescript-eslint のルールを base が持つためである。
 */
export default defineConfig([
  ...fixupConfigRules(nextVitals.filter((c) => c.name !== 'next/typescript')),
  // `next` のブロックが全ファイルの parser を babel 系に差し替えるので、TypeScript の parser に戻す
  { languageOptions: { parser: tseslint.parser } },
  {
    rules: {
      // eslint-config-next 16.2.3 で追加されたルール。既存のコードへの影響が大きいため、別に対応するまで止める
      'react-hooks/set-state-in-effect': 'off',
      'react-hooks/immutability': 'off',
    },
  },
]);
