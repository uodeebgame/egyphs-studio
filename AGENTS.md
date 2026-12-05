# Egyphs project instructions — egyphs-studio

Before implementation, read `studio/product.yaml`, `studio/STATE.json`, `studio/brand-lock.json`, the package manifest and the repository README. Inspect the actual stack before selecting commands.

Use the package manager and lockfile already present. Do not upgrade major versions or replace working toolchains without approval.

A stage may be marked `PASSED` only after its verification command exits 0, required artifacts exist, and `scripts/studio-receipt.sh` writes a valid receipt. Never edit `studio/STATE.json` by hand to skip a failed stage.

Never read, print, commit, or copy private files from the studio secrets directory. Use environment variables or Gradle properties outside Git. Do not place service-account JSON or signing files in the repository.

Keep the product's selected monetization policy. For this studio default, ads are opt-in rewarded only; do not add banners or automatic interstitials unless the product manifest explicitly changes that policy and the user approves it.

Do not push, publish, send Play changes for review, or roll out production without explicit confirmation immediately before the action.


For Android app/game lifecycle work, or Google Play, AdMob, and Firebase release tasks, load the OpenCode skill `google-play-console-publisher` before implementation. This is a skill, not an MCP server; use the skill tool and do not search for an MCP server with that name.


For end-to-end tasks, perform every supported step with the available tools; do not ask the user to run commands, click through screens, or complete routine work that you can perform. Do not stop at a plan or generic checklist. Before calling a step manual, inspect and use the supported API/CLI alternatives and record the exact failure. Preserve explicit confirmation gates for pushes, production releases, and other actions restricted by these instructions.

For authenticated browser work, use only the browser attached to the OpenCode desktop session and reuse its current tab. Never launch Chrome/Edge, a second profile, or a separate browser, and never use Playwright/Puppeteer MCP as a substitute; those servers are disabled by default. Use only browser tools present in the current catalog and their exact schema. If the browser API is available only through `execute`, call it there with the documented `tools.browser.*` names; do not invent methods. If the attached browser is unavailable, continue independent local/API work and report the exact `BLOCKED_BROWSER_CAPABILITY`; ask only for an unavailable session, sign-in/MFA, or required confirmation, then resume the task. Do not hand back a generic manual checklist as a substitute for execution.
