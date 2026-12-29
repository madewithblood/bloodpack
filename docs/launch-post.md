# BloodPack Launch Posts

## One-liner
**BloodPack — pack any repository into token-efficient LLM context. Single tiny binary, written in Blood, with built-in MCP server and secret redaction.**

## Hacker News (Show HN)

**Title:** Show HN: BloodPack – pack repos into LLM context in a tiny Blood binary

**Body:**
I built BloodPack because I kept pasting/scraping repositories into LLM chats and hitting the same problems: huge files, ignored junk, leaked secrets, and token limits.

BloodPack is a CLI + MCP server + library that turns a directory into one clean Markdown or JSON context file:
- respects `.gitignore` and skips common generated/binary/lock files
- redacts API keys, JWTs, password assignments, and PEM private keys by default
- enforces file-size and ~token budgets
- works as a stdio MCP server (`bloodpack mcp`) with a `pack_repository` tool for Claude Code, Codex, OpenCode, or Cursor
- has zero runtime dependencies and makes no network calls

It's written from scratch in [Blood](https://github.com/anomalyco/blood) and compiles to a tiny native binary (Linux x86_64/arm64, macOS arm64).

Example:
```sh
bloodpack . -o context.md
bloodpack ./src --max-tokens 50000 --json
```

Repo: https://github.com/madewithblood/bloodpack (MIT). Early v0.1 — feedback welcome, especially on secret redaction and ignore rules. Root `.gitignore` only; nested gitignores and AST-aware chunking are next.

## Reddit (r/LocalLLaMA, r/selfhosted, r/ClaudeAI)

**Title:** BloodPack: tiny local repo packer for LLM/MCP coding agents (secret redaction built in)

I made a local tool called BloodPack that packs a repository into one Markdown/JSON file for LLM context. It's an early v0.1, MIT licensed, no network calls, no Node/Python runtime.

Highlights:
- `.gitignore` + default skip lists for `node_modules`, `.git`, lockfiles, build dirs, binaries, `.env*`, keys
- redacts common tokens, `password/token/api_key = ...`, JWTs, PEM private keys
- `--max-tokens` budget and per-file size cap
- CLI + MCP server (`bloodpack mcp` → `pack_repository` tool) + Blood library
- builds as a standalone native binary via [Blood](https://github.com/anomalyco/blood)

It's not trying to replace RAG/vector DBs or a browser — it's the small "make this repo ready for an LLM" step. Would love feedback from people using coding agents: what would make it useful for your workflow?

## Product Hunt

**Tagline:** Pack any repo into clean LLM context — tiny binary, MCP built in.

**Description:**
BloodPack turns a repository into a token-friendly Markdown or JSON context file for AI coding assistants. It respects `.gitignore`, skips binaries/generated files, redacts secrets, and respects token budgets. Use it as a CLI, as an MCP server (`pack_repository`) in Claude Code/Codex/OpenCode/Cursor, or as a Blood library. Offline, deterministic, zero runtime dependencies.

## X / Twitter thread

1/ I built BloodPack: pack any repo into token-efficient LLM context in one tiny binary, written in Blood. CLI + MCP server + library. MIT. https://github.com/madewithblood/bloodpack

2/ `bloodpack . -o context.md` → file tree + code blocks + token estimates. Respects .gitignore, skips node_modules/binaries/lockfiles, redacts secrets by default.

3/ Use it from Claude Code/Codex/OpenCode/Cursor as an MCP server: `bloodpack mcp` exposes `pack_repository`. No network calls, no Python/Node runtime.

4/ Early v0.1 — looking for feedback on ignore rules, secret redaction, and AST-aware chunking. Next: nested .gitignore, include/exclude globs, tokenizer options, benchmarks.

## Launch checklist
- [ ] Create v0.1.1 tag and verify GitHub Release binaries + SHA256SUMS.txt
- [ ] Verify GHCR multi-arch image is public
- [ ] Update Homebrew formula checksums from SHA256SUMS.txt
- [ ] Post Show HN (morning US time), Reddit, Product Hunt, X
- [ ] Pin a comment with installation one-liners:
  - `curl -fsSL https://raw.githubusercontent.com/madewithblood/bloodpack/main/install.sh | sh`
  - `docker run --rm -v "$PWD:/src:ro" ghcr.io/madewithblood/bloodpack /src`
  - `./bloodpack mcp`
- [ ] Watch issues for false-positive redactions / ignore bugs
