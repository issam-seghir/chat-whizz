# Dependency upgrade campaign — 2026-10-24

## Baseline (main @ 23b577d)

- `pnpm audit`: **39 advisories** — 5 critical, 20 high, 13 moderate, 1 low
  (next, axios, follow-redirects, brace-expansion, js-yaml, zod, sharp, source-map-js, postcss-selector-parser)
- typecheck: 0 errors · lint: 0 errors / 27 warnings · test: no script (SKIPPED) · build: PASS
- Prep commits on main before branching:
  - `a7ebf56` pnpm 12 ignores the `"pnpm"` field in package.json → moved `allowBuilds` + `overrides` to `pnpm-workspace.yaml` (install was failing with ERR_PNPM_IGNORED_BUILDS).
  - `ec5a817` removed a no-op `disabled` prop on `CldUploadButton` that broke typecheck and `next build`.
  - `23b577d` added `scripts/verify.sh`.

## Clusters

| Cluster | Branch | Packages |
|---|---|---|
| framework | `upgrade/framework` | next, eslint-config-next, react, react-dom, @types/react, @types/react-dom |
| data | `upgrade/data` | prisma, @prisma/client, @prisma/extension-accelerate, @next-auth/prisma-adapter |
| styling | `upgrade/styling` | tailwindcss 3→4, postcss, tailwind-merge, tailwind-variants, tailwindcss-animate, tailwindcss-radix, @tailwindcss/forms, @tailwindcss/typography |
| ui | `upgrade/ui` | axios, lucide-react, @radix-ui/react-select, react-hook-form, react-hot-toast, react-spinners, zustand, next-cloudinary |
| tooling | `upgrade/tooling` | eslint 9→10, typescript, @types/node, @types/lodash, ts-node |

Known before starting: TypeScript 7 is blocked — `typescript-eslint@8.72.0` (latest, used by eslint-config-next) peers `typescript >=4.8.4 <6.1.0`.
Prisma's `latest` dist-tag is a release candidate (8.0.0-rc.27); the newest stable is 7.10.1.

## Gate log

### [ui] 12:07 axios 1.19.0 → 1.20.0 — PASS
- verify: install/typecheck/lint/build PASS, test SKIPPED; tsc 0, lint 0 errors / 27 warnings (= baseline)
- lockfile kept follow-redirects 1.16.0 (still vulnerable); see next entry

### [ui] 12:07 follow-redirects 1.16.0 → 1.16.1 (transitive via axios, `pnpm update follow-redirects`) — PASS
- verify: all PASS (test SKIPPED); tsc 0, lint 0 errors / 27 warnings
- pnpm audit: 39 → 25 advisories; cleared 12 axios (7 high, 5 moderate) + 2 high follow-redirects

### [framework] 12:07 react 19.3.1 + @types/react(-dom) 19.3.0 — PASS
- react/react-dom 19.2.8 → 19.3.1, @types/react 19.2.18 → 19.3.0, @types/react-dom 19.2.4 → 19.3.0 (next still 16.3.1)
- verify: install/typecheck/lint/build PASS, test SKIPPED; tsc 0 errors; lint 0 errors / 27 warnings (unchanged)
- note: scripts/verify.sh is committed as mode 100644 (not executable); run it with `bash ./scripts/verify.sh`

### [tooling] 12:08 @types bumps (@types/node 24.13.3→24.19.2, @types/lodash 4.17.25→4.17.27) — PASS
- verify: install/typecheck/lint/build PASS, test SKIPPED; tsc 0; lint 0 errors / 27 warnings (unchanged).
- @types/node held on 24.x on purpose (runtime is Node 24 LTS); 26.x is a deliberate hold-back.
- Note: scripts/verify.sh is tracked as mode 100644, so `./scripts/verify.sh` gives "permission denied". Run it with `bash scripts/verify.sh`.

### [data] 12:08 remove @prisma/extension-accelerate — PASS
- Dead dep since 5c47ecf (no import/withAccelerate anywhere); removed in 881f108 on upgrade/data.
- verify: install/typecheck/lint/build PASS, test SKIPPED; tsc 0, lint 0 errors / 27 warnings.
- prisma validate passes (with dummy DATABASE_DIRECT_URL; see note below on pre-existing env loading).
- Prisma 7.10.1 does NOT support MongoDB (no driver adapter exists); holding prisma/@prisma/client on 6.19.3 (already newest 6.x).

### [framework] 12:09 next + eslint-config-next 16.4.2 — PASS
- next 16.3.1 → 16.4.2, eslint-config-next 16.3.1 → 16.4.2; sharp (next optional dep) 0.35.3 → 0.35.5. No source changes needed; no 16.4 codemods exist (only 16.3 Cache Components ones, n/a here)
- verify: install/typecheck/lint/build PASS, test SKIPPED; tsc 0 errors; lint 0 errors / 27 warnings (same 27 as before); build output unchanged apart from version/timings

### [data] 12:09 hold Prisma on 6.x + keep deepmerge-ts override — PASS
- WHY WE ARE STAYING on prisma/@prisma/client 6.19.3: the 7.0.0 release notes say "Currently, MongoDB is not supported in Prisma 7. For folks using MongoDB, please stay on Prisma v6." (https://github.com/prisma/prisma/releases/tag/7.0.0). No 7.1–7.10.1 release note mentions MongoDB, and the upgrade guide still says "Prisma ORM v7 does not yet support MongoDB" (https://www.prisma.io/docs/orm/more/upgrade-guides/upgrading-versions/upgrading-to-prisma-7). MongoDB support is landing in the 8.0.0 RCs.
- Scratch probe with 7.10.1 + dummy URL: validate/generate succeed, but runtime throws PrismaClientInitializationError "A driver adapter is required" and no MongoDB adapter exists on npm.
- deepmerge-ts override kept + commented (412fe51): @prisma/config 6.19.3 pins 7.1.5, affected by GHSA-ggr8-5vv4-36mx (high, < 8.0.0).
- verify PASS (tsc 0, lint 0 errors / 27 warnings, build PASS). @next-auth/prisma-adapter 1.0.7 is already latest; unchanged.

### [framework] 12:12 cluster done, pnpm audit — PASS
- branch upgrade/framework: 70c7b5e (react 19.3.1 + types 19.3.0), 0a72b30 (next + eslint-config-next 16.4.2)
- audit 39 → 24: cleared all 13 next advisories (5 critical, 2 high, 5 moderate, 1 low) + 2 high sharp (now 0.35.5). No new advisories
- still reachable through framework deps (transitive, for the transitive/overrides cluster): source-map-js <1.2.2 via next>postcss; brace-expansion, js-yaml, zod via eslint-config-next plugins

### [ui] 12:10 remaining ui libs (lucide 1.61.0, radix-select 2.4.1, rhf 7.90.0, hot-toast 2.6.1, spinners 0.17.1, zustand 5.0.16, next-cloudinary 6.19.3) — PASS
- verify: all PASS (test SKIPPED); tsc 0, lint 0 errors / 27 warnings (= baseline); no src changes needed
- lucide: all 6 used icons still exported, not deprecated, glyphs identical; next-cloudinary: CldUploadButton source + .d.ts unchanged (still forces disabled={isLoading})
- pusher, pusher-js, date-fns, lodash, react-icons, react-select, clsx, next-themes, @headlessui/react, bcrypt, next-auth already at latest in-range; nothing to bump

### [ui] 12:11 final gate on committed upgrade/ui (036d5a3, 3f4bdea) — PASS
- verify: all PASS (test SKIPPED); tsc 0, lint 0 errors / 27 warnings
- pnpm audit: 39 → 25 (critical 5→5, high 20→11, moderate 13→8, low 1→1); every axios + follow-redirects advisory is cleared
- remaining 25 are in other clusters' trees: next (13), sharp via next (2), brace-expansion/js-yaml via eslint (7), source-map-js/postcss-selector-parser via tailwind/postcss, zod

### [merge] 12:11 upgrade/data + upgrade/framework → main — PASS
- main @ 9b4a57c: data merged (1792d1a), then framework (lockfile auto-merged; `pnpm install --frozen-lockfile` consistent).
- verify on main after each merge: PASS (tsc 0, lint 0 errors / 27 warnings, build PASS).

### [ui] 12:11 note: zod advisory via next-cloudinary not fixable in range — INFO
- zod "memory exhaustion validating oversized constrained collections" (high, patched >=4.6.6) is found at zod 3.25.76 via next-cloudinary>@cloudinary-util/url-loader@5.10.4 (needs zod ^3.22.4; no patched 3.x exists)
- fix requires next-cloudinary 7 (only v7.0.0-beta.* exists) → out of scope for a minor bump; the zod 4.4.3 copy belongs to eslint-config-next (framework/tooling)

### [styling] 12:12 tailwind v4 codemod output — FAIL
- Ran official `@tailwindcss/upgrade`: tailwindcss ^3.4.19 → ^4.3.3, +@tailwindcss/postcss, globals.css → `@import 'tailwindcss'` + `@config`, template renames (shadow/rounded/outline-hidden/grow/shrink/bg-linear).
- Codemod crashes in its template step on this repo (stale `tailwindcss/colors` resolution after its own pnpm add); template edits produced on a scratch export and copied in.
- Gate FAIL as expected: tsc 1 error (`tailwindcss/types/config` gone in v4, from tailwind.config.ts) → build fails on typecheck. lint 0 errors / 27 warnings. Next: CSS-first @theme migration.

### [tooling] 12:13 merge main (9b4a57c: Next/eslint-config-next 16.4.2) into upgrade/tooling — PASS
- Conflict in package.json @types lines resolved: kept main's @types/react(-dom) ^19.3.0 and tooling's @types/node ^24.19.2 / @types/lodash ^4.17.27. Lockfile regenerated from main's by pnpm install.
- verify: all PASS (test SKIPPED); tsc 0; lint 0 errors / 27 warnings. Still on ESLint 9 at this point.

### [merge] 12:13 upgrade/ui → main — PASS
- main @ fe38d97. package.json conflicts resolved (kept both sides' bumps; accelerate stays removed). Lockfile regenerated from main's + `pnpm update follow-redirects`.
- verify on main: PASS (tsc 0, lint 0 errors / 27 warnings, build PASS). `pnpm audit`: 39 → 10 (7 high, 3 moderate).

### [tooling] 12:14 eslint 9.39.5→10.13.0 (on eslint-config-next 16.4.2) — PASS
- verify: all PASS (test SKIPPED); tsc 0; lint 0 errors / 27 warnings (same 25 no-unused-vars + 2 react-hooks/incompatible-library). print-config is unchanged at 113 rules / 83 enabled / 7 plugins. A stdin probe confirms react, react-hooks, import, jsx-a11y and @next/next rules all fire.
- Requires eslint-config-next >= 16.4.2: its new rule-context shim (fixupPluginRules on react+import) is what makes it work. On 16.3.1 it crashes with "TypeError: Error while loading rule 'react/display-name': contextOrFilename.getFilename is not a function" (eslint-plugin-react 7.37.5 lib/util/version.js:31).
- Expected unmet-peer warnings from pnpm: eslint-plugin-import@2.32.0 (^9), eslint-plugin-jsx-a11y@6.10.2 (^9), eslint-plugin-react@7.37.5 (^9.7). All three are already at npm latest, with no ESLint 10 release yet. Their unshimmed SourceCode calls (isSpaceBetweenTokens, getTokenOrComment*) are only in rules Next doesn't enable.
- Official codemod (npx codemod @eslint/v9-to-v10) was not run (the permission classifier blocked external code). It isn't needed: no eslintrc, flags, eslint-env comments or custom rules.

### [tooling] 12:14 hold-backs: typescript 7, @types/node 26, ts-node 11 — PASS (no change)
- typescript stays ~6.0.3 (latest 6.x). TS 7.0.2 is blocked by typescript-eslint: 8.72.0 (latest) and 8.72.1-alpha.8 (canary) both peer "typescript": ">=4.8.4 <6.1.0", and no v9 prerelease exists. TS 7's root export is only ./lib/version.cjs, with no classic compiler API, which typescript-eslint needs. Next 16 build would not block it (useTypeScriptCli defaults to true and runs the tsc CLI). Revisit when typescript-eslint ships TS 7 support.
- @types/node stays on 24.x (24.19.2) to match the Node 24 LTS runtime (local + Vercel). 26.x is a deliberate hold-back until the runtime moves.
- ts-node stays 10.9.2 (npm latest; only 11.0.0-beta.1 exists). It's used only by the prisma seed command, which was not run.

### [merge] 12:15 upgrade/tooling → main — PASS
- main @ 1c16dff. package.json auto-merged; lockfile conflict resolved by regenerating from main's.
- verify on main: PASS (tsc 0, lint 0 errors / 27 warnings, build PASS).

### [styling] 12:17 CSS-first @theme migration + manual fixes — PASS
- tailwind.config.ts removed; theme moved to `@theme inline` (runtime hsl tokens) + `@theme` (hex scales, keyframes); plugins via `@plugin` (radix, animate, typography, forms{strategy:class}); dark = `@custom-variant dark (&:where(.dark, .dark *))`.
- Fixed what the codemod missed: `bg-opacity-*` ×3 (modal overlays would have gone fully opaque) and `ring-opacity-75` → `/NN` modifiers.
- Compiled CSS checked against a v3 baseline build: class diff = only the renames; dark: variants, theme colors, animate-in/fade-in-80 (identical to v3) present.
- tsc 0, lint 0 errors / 27 warnings, build PASS.

### [styling] 12:20 minor bumps + advisory fixes — PASS
- postcss 8.5.26→8.5.31, tailwind-merge 3.6.0→3.7.0 (ranges also bumped: tailwind-variants ^3.3.1, @tailwindcss/typography ^0.5.20).
- source-map-js advisory CLEARED: transitive 1.2.1→1.2.2 (lockfile-only `pnpm update --depth 99 source-map-js`; also covers next's pinned postcss 8.5.23).
- postcss-selector-parser advisory CLEARED: pnpm-workspace override `@tailwindcss/typography>postcss-selector-parser: ^7.1.6` (typography 0.5.20 pins 6.0.10; prose output verified byte-identical). Audit 39→37.
- tsc 0, lint 0 errors / 27 warnings, build PASS.

### [merge] upgrade/styling → main, transitive refresh — PASS
- Styling merged (e1e40d7): package.json conflicts resolved, lockfile regenerated from main's, source-map-js 1.2.2 refresh re-applied. Compiled CSS spot-checked (dark: variants, bg-black/40 overlays, animate-in, brand colors present; no bg-opacity left).
- 9141009: lockfile-only refresh of brace-expansion (1.1.21 / 5.0.12) and zod 4 (4.6.7).
- verify on main: PASS (tsc 0, lint 0 errors / 27 warnings, build PASS).

## Result

`pnpm audit`: **39 → 1** (5 critical / 20 high / 13 moderate / 1 low → 1 high).

### Upgraded
| Package | Old → New |
|---|---|
| next, eslint-config-next | 16.3.1 → 16.4.2 |
| react, react-dom | 19.2.8 → 19.3.1 |
| @types/react, @types/react-dom | 19.2.18 / 19.2.4 → 19.3.0 |
| tailwindcss | 3.4.19 → 4.3.3 (+ @tailwindcss/postcss 4.3.3; tailwind.config.ts → `@theme` in globals.css) |
| postcss | 8.5.26 → 8.5.31 |
| tailwind-merge | 3.6.0 → 3.7.0 |
| eslint | 9.39.5 → 10.13.0 |
| axios | 1.19.0 → 1.20.0 (follow-redirects 1.16.0 → 1.16.1) |
| lucide-react | 1.33.0 → 1.61.0 |
| @radix-ui/react-select | 2.3.7 → 2.4.1 |
| react-hook-form | 7.85.0 → 7.90.0 |
| next-cloudinary | 6.18.8 → 6.19.3 |
| react-hot-toast, react-spinners, zustand | 2.6.0 → 2.6.1, 0.17.0 → 0.17.1, 5.0.15 → 5.0.16 |
| @types/node, @types/lodash | 24.13.3 → 24.19.2, 4.17.25 → 4.17.27 |
| @prisma/extension-accelerate | removed (unused since 5c47ecf) |

### Held back — why we are staying
- **prisma / @prisma/client 6.19.3** (latest 6.x): Prisma 7 does not support MongoDB — 7.0.0 notes: "For folks using MongoDB, please stay on Prisma v6"; still true in the upgrade guide at 7.10.1; a 7.10.1 probe fails at runtime with "A driver adapter is required" and no MongoDB adapter exists. MongoDB support is in the 8.0.0 RCs. The deepmerge-ts override stays until then.
- **typescript ~6.0.3**: TS 7 is blocked — typescript-eslint 8.72.0 (and its canary) peers `typescript >=4.8.4 <6.1.0`, and TS 7.0.2 no longer exports the compiler API typescript-eslint uses.
- **@types/node 24.x** (not 26): types track the Node 24 runtime.
- **zod 3.25.76 under next-cloudinary** (GHSA-mrhx-c7xc-m3w5, high, last open advisory): @cloudinary-util/url-loader requires zod ^3.22.4 and no patched 3.x exists; the way out is next-cloudinary 7 (still 7.0.0-beta.17). Not overridden to zod 4 because v4 changes the API that package uses. Low exposure: it validates the app's own image/upload options, not user input.
- **Unmet-peer warnings (accepted):** eslint-plugin-import 2.32.0, eslint-plugin-jsx-a11y 6.10.2, eslint-plugin-react 7.37.5 declare eslint ≤ 9; eslint-config-next 16.4's rule-context shim makes them run on ESLint 10 (same 113 rules / 83 enabled, same 27 warnings).

---

# Follow-up — 2026-12-06

In-range refresh (`pnpm update`) first: next 16.4.2 → 16.5.0, eslint 10.13 → 10.16,
lucide-react 1.61 → 1.88, axios 1.20 → 1.22, react-hook-form 7.90 → 7.92,
tailwind 4.3.3 → 4.3.5, zustand 5.0.16 → 5.1.0. `pnpm audit` showed 2 high (zod, effect).
Baseline verify: PASS (tsc 0, lint 0 errors / 27 warnings, build PASS).

### [ui] next-cloudinary 6.19.3 → 7.1.1 — PASS
- Clears GHSA-mrhx-c7xc-m3w5 (zod, high) — v7 ships `@cloudinary-util/url-loader` 6.3.2, which has no zod dependency at all.
- Requirement check: Next 16 ✓, React 19.3.1 ✓, Node 24 ✓. Breaking changes that matter here: `onUpload` removed (we already used `onSuccess`), package `exports` map (we import only from `next-cloudinary`), CldVideoPlayer v4 (not used). No source changes needed.
- Browser smoke: settings modal → Change opens the Cloudinary upload widget (v2.79.0), 0 console errors.
- verify: PASS (tsc 0, lint 0 errors / 27 warnings, build PASS).

### [data] effect 3.21.0 → 3.22.6 (override) — PASS
- Clears GHSA-7589-6fvf-x4pw (high: ReDoS in `Schema.TemplateLiteral`, patched ≥ 3.22.1).
- `@prisma/config@6.19.3` pins `effect: 3.21.0` exactly, so a pnpm-workspace override is the only route. Same minor series; prisma config only uses `Schema` / `Either` / `identity`.
- `prisma validate` (dummy DATABASE_DIRECT_URL, as before) passes: "The schema at prisma/schema.prisma is valid".

### [ui] tailwind-variants 3.3.1 → 4.1.0 (major) — PASS
- v4 breaking changes reviewed: peers `tailwind-merge`/`tailwindcss` dropped, empty class lists return `""` instead of `undefined`, unknown variant/slot keys are type errors, bundled twMerge tables.
- Our three tv() definitions (button, input/fieldset, spinner) only use supported keys; `VariantProps` still exported. No source changes needed.
- Visual check in browser: dark + light screenshots match the 2026-10-24 baseline (buttons, ring/shadow, radix select, modal).

### [verify] browser E2E — PASS (17/17)
- Playwright 1.65 (headless Chromium) against `next start` on :3000; server stopped after the run.
- Covered: login render + dark default, resolved theme colors, register variant + empty submit (API 400, no navigation), prefilled defaults, credentials login, sidebar/conversation list, settings modal, radix theme select, light switch (html class), modal close, conversations list, conversation header/messages/composer, profile drawer, dark conversation view, mobile conversations + bottom nav, mobile logged-out login.
- No page errors. The only 4xx is the intentional empty `/api/register`; the aborted requests are in-flight navigations (pusher auth, seen, next/image), not failures.

### Result
- `pnpm audit`: **2 high → 0**. `pnpm outdated` now only lists deliberate holds.

### Held back (unchanged from 2026-10-24)
- **prisma / @prisma/client 6.19.3** — MongoDB is not supported in 7.x; `latest` is an 8.0.0 RC.
- **typescript ~6.0.3** — typescript-eslint still peers `typescript <6.1.0`.
- **@types/node 24.x** — types track the Node 24 runtime.
