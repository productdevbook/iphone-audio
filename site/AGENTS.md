# iphone-audio-site

<!-- hamur:begin -->

## Hamur

This app runs on Hamur with React (`@hamur/adapter-react`).

- Read `node_modules/hamur/docs/agents/hamur.md` first, then the page of your topic in `node_modules/hamur/docs/`. They match the installed version.
- Pages are `app/pages/`, layouts `app/layouts/`, server code is `server/` as `defineHandler`. `app/` holds no server code.
- A page or layout names the handlers it shows in `export const reads = { post: read(getPost, { id: param("id") }) }` and takes their data from `useData(reads)`.
- Import every name where you use it, from `hamur/app`, `hamur/server`, `@hamur/adapter-react`, a module or a relative path. There are no auto-imports.
- Before you add a package, read the section "Use a first-party module before you add a package" of `node_modules/hamur/docs/agents/hamur.md`. Use a `@hamur/*` module when one does the job; add a third-party package only when none does.
- `.hamur/` and `.output/` are generated: never edit them. Config is `hamur.config.ts`.
- Check a change with `bun run typecheck`.
- While `hamur dev` runs, `.hamur/dev.lock` has its `mcp` URL: call `get_errors` after an edit and `get_routes` or `get_page` before guessing a route.

<!-- hamur:end -->
