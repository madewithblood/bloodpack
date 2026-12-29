# BloodPack

[![BloodPkg](https://bloodpkg.org/badge/madewithblood/bloodpack.svg)](https://bloodpkg.org/pkg/madewithblood/bloodpack/)

**Pack any repository or directory into token-efficient LLM context — a single tiny binary written in [Blood](https://github.com/anomalyco/blood).**

BloodPack is a fast, zero-dependency alternative to Repomix / gitingest / code2prompt for AI coding agents. It walks a directory, respects `.gitignore`, skips binaries/generated files, redacts common secrets, and outputs clean Markdown or JSON. It works as a **CLI**, an **MCP server**, or a **Blood library**.

> **Status:** v0.1.1 — early, but functional and tested. Blood itself is early pre-alpha; pin the Blood toolchain version shown in `package.blood` when building from source.

> **Community project:** Made with Blood is an independent community organization, not affiliated with or endorsed by [anomalyco](https://github.com/anomalyco) or the Blood project.

## Features

- Recursive deterministic directory walk (sorted paths)
- Root `.gitignore` support: `*`, `?`, `**`, `/` anchors, directory rules, `!` negation
- Default skips: `.git`, `node_modules`, `target`, `dist`, `out`, `.next`, `.blood`, `.cache`, `coverage`, `.venv`, `venv`, `vendor`, `build`, lockfiles, `.env*`, keys, minified/map files
- Hidden files skipped by default (`--hidden` to include)
- Binary / invalid UTF-8 detection and skipping
- File size cap and approximate token budget
- Secret redaction (on by default):
  - `sk-*`, `ghp_*`, `github_pat_*`, `glpat-*`, `AIza*`, `xoxb-*`, `xoxp-*`, `AKIA*`, `npm_*`, `pypi-*`, `hf_*`, JWTs
  - `password` / `token` / `secret` / `api_key` / `private_key` assignments
  - PEM private key blocks
- Markdown output: summary, file tree, per-file fenced code blocks with language, line/byte/token stats, skipped list
- JSON output: structured `PackReport` (`files`, `skipped`, `total_bytes`, `estimated_tokens`, `redacted_count`, `ignored_count`)
- Language detection for ~30 common extensions
- MCP stdio server exposing `pack_repository` for Claude Code / Codex / OpenCode / Cursor
- No network access, no runtime dependencies

## Install

### Install script (Linux x86_64/arm64, macOS arm64)

```sh
curl -fsSL https://raw.githubusercontent.com/madewithblood/bloodpack/main/install.sh | sh
```

The installer downloads the latest GitHub Release binary, verifies `SHA256SUMS.txt`, and installs to `~/.local/bin/bloodpack` (override with `BLOODPACK_INSTALL_DIR`).

### Homebrew (tap from this repo)

```sh
brew tap madewithblood/bloodpack https://github.com/madewithblood/bloodpack
brew install bloodpack
```

### Docker

```sh
docker run --rm -v "$PWD:/src:ro" ghcr.io/madewithblood/bloodpack /src --max-tokens 50000
docker run --rm -i ghcr.io/madewithblood/bloodpack mcp   # MCP over stdio
```

### Build from source

Requirements: Blood **0.0.25** and Clang 16+ (Linux arm64/x86_64 or macOS arm64).

```sh
blood check
blood test
blood build -o bloodpack
```

Or build the Docker image locally (installs Blood 0.0.25, Clang, LLD):

```sh
docker build -t bloodpack .
docker run --rm -v "$PWD:/src:ro" bloodpack /src --max-tokens 50000
```

### CLI

```sh
# Pack current directory to Markdown
./bloodpack . -o context.md

# Pack a subdirectory with a token budget
./bloodpack ./src --max-tokens 50000

# Structured JSON output
./bloodpack . --json > context.json

# See all options
./bloodpack --help
```

Options:

| Flag | Description |
|---|---|
| `PATH` | Directory to pack (default `.`) |
| `-o, --output PATH` | Write output to file (default stdout) |
| `--max-tokens N` | Stop adding files after ~N estimated tokens (0 = unlimited) |
| `--max-file-bytes N` | Skip files larger than N bytes (default 1,000,000) |
| `--json` | Emit structured JSON |
| `--format markdown\|json` | Output format |
| `--no-redact` | Disable secret redaction |
| `--hidden` | Include hidden files/dirs |
| `-h, --help` | Show help |
| `--version` | Print version |

Stats are printed to stderr so stdout stays clean for piping (`bloodpack . > context.md`).

### MCP server

```sh
./bloodpack mcp
```

Example MCP client config (Claude Code / Codex / OpenCode / Cursor):

```json
{
  "mcpServers": {
    "bloodpack": {
      "command": "/absolute/path/to/bloodpack",
      "args": ["mcp"]
    }
  }
}
```

Tool: **`pack_repository`**

Arguments:

| Field | Type | Required | Default | Description |
|---|---|---:|---|---|
| `path` | string | yes | — | Repository or directory path to pack |
| `max_tokens` | integer | no | `0` (unlimited) | Approximate token budget |
| `max_file_bytes` | integer | no | `1000000` | Skip larger files |
| `redact` | boolean | no | `true` | Redact secrets |
| `format` | string | no | `markdown` | `markdown` or `json` |

The tool returns the packed Markdown/JSON as text content.

### Library

Add the package to a Blood workspace/package:

```sh
blood pkg add github:madewithblood/bloodpack@v0.1.1
```

Public API (namespace `bloodpack`):

```blood
let opts = bloodpack.PackOptions { root: ".", max_tokens: 50_000, max_file_bytes: 1_000_000, redact: true, include_hidden: false, format: "markdown", output: "" }
let report = bloodpack.build_report(opts)?          // needs std.sys.Fs
let md = bloodpack.render_markdown(report, opts)
let json = bloodpack.render_json(report)
let clean = bloodpack.redact_secrets(text)
let n = bloodpack.estimate_tokens(text)
let ok = bloodpack.glob_match("**/*.ts", "src/app.ts")
```

## Output example

~~~~markdown
# Repository Pack: my-project

Generated by **BloodPack v0.1.1** · 2 files · 26 bytes · ~7 tokens

> Secrets redacted: yes (1 value(s)) · Skipped: 0 · Ignored: 2

## File tree

- `README.md`
- `src/app.ts`

## Files

### src/app.ts

_typescript · 1 lines · 19 bytes · ~5 tokens · 1 secret(s) redacted_

```typescript
secret: <REDACTED>
```
~~~~

## Design choices / limitations

- **Approximate token count**: uses `ceil(bytes / 4)` (code/English heuristic), not an exact tokenizer. Fast and dependency-free.
- **Root `.gitignore` only** in v0.1; nested `.gitignore` files and `--include/--exclude` globs are planned for v0.2.
- **Secret redaction is deterministic/pattern-based** — a safety net, not a formal DLP/audit tool.
- **Symlinks are skipped** to avoid cycles and leaking files outside the root.
- **Binary files are skipped** (NUL byte or invalid UTF-8).
- **No network access** in CLI/MCP operation.

## Development

```sh
blood check
blood test
blood lint
```

Tests cover glob matching, secret redaction (tokens, assignments, PEM), language/token helpers, temporary-directory packing with `.gitignore` + redaction, and JSON/Markdown rendering. The MCP server is tested over stdio (`initialize` → `tools/list` → `tools/call`).

## Links

- GitHub: https://github.com/madewithblood/bloodpack
- Releases: https://github.com/madewithblood/bloodpack/releases
- Container image: `ghcr.io/madewithblood/bloodpack`
- Launch notes: [docs/launch-post.md](docs/launch-post.md)

## License

[MIT](LICENSE)
