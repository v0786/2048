# Playable companion preview

Private live browser preview: https://ember-2048-vaibhav.verdantimage8.chatgpt.site

`preview/index.html` is a self-contained original Ember visual variant of 2048; the primary native app in `flutter/` retains the Lumen Tiles implementation already on the branch. The companion is a browser game, not an APK or iOS binary. It has no active advertising or purchases.

## OpenGame verification

Built OpenGame Studio from nexu-io/opengame source. Created an owned draft and used its local game service for source writes, validation, headless playtesting and cover capture. The host does not expose native OpenGame MCP tools; calls used the repository's exported local dispatcher. This is not a claim that an MCP connection was registered in ChatGPT.

Browser controls: swipe the board, use arrow keys, or use the four direction buttons. Modes: Classic 4×4, Mini 3×3, Advanced 5×5, Expert 6×6, seeded UTC daily. Undo, per-mode saves, personal records, milestones, pause and three themes are available. The daily generator follows the native engine seed algorithm. The preview is free to play and stores data in browser storage.

Automated evidence: OpenGame validation passed with no diagnostics; headless playtest passed merge-once, deterministic RNG, undo, game-over, valid state and 390×844 horizontal-layout assertions. Frame callback pacing was approximately 60 FPS; this does not prove phone GPU performance. A separate browser test exercised every mode, keyboard controls, undo, save/reload and theme switching with no console errors. Tests are in `scripts/preview-test.mjs` and evidence in `store/preview-test-report.json`.

The preview and native app have separate storage and visual designs. They do not synchronize purchases, progress or undo budgets. No paid media was generated. Audio listening, real touch devices and human gameplay acceptance remain unverified.

## Reproduce

Install OpenGame according to its `docs/opengame-setup.md`. The local scripts currently point to `/tmp/opengame` and the authoring workspace; change those paths for your machine. Studio source and dependencies are separate from the mobile app. The installed toolchain is not included in this repository.

`node scripts/preview-test.mjs` expects puppeteer-core in the OpenGame checkout and a local headless Chrome at the configured path. Change those two paths before running elsewhere. No paid services or API keys are needed to run the companion HTML.
