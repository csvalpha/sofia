import globals from "globals";
import eslintjs from "@eslint/js";
import pluginVue from "eslint-plugin-vue";

export default [
  {
    ignores: [
      "app/assets/builds/",
      "node_modules/",
      "public/assets/",
      "vendor/",
      "tmp/",
      "log/",
    ],
  },
  // The app still runs on Vue 2, so use the Vue 2 ruleset of eslint-plugin-vue.
  // In eslint-plugin-vue 10 the unprefixed configs target Vue 3.
  ...pluginVue.configs["flat/vue2-essential"],
  eslintjs.configs.recommended,
  {
    files: ["**/*.{js,mjs,vue}"],
    languageOptions: {
      globals: {
        ...globals.browser,
        ...globals.node,
      },
      ecmaVersion: 2020,
      sourceType: "module",
    },
    rules: {
      indent: ["error", 2],
      "linebreak-style": ["error", "unix"],
      quotes: ["error", "single"],
      semi: ["error", "always"],
    },
  },
];
