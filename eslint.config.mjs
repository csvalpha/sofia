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
  ...pluginVue.configs["flat/essential"],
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
