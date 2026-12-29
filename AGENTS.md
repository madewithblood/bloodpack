# BloodPack development notes

BloodPack is a pure-Blood CLI, MCP server, and library for packing repositories into LLM-friendly context.

## Build & test

Requires Blood **0.0.25** (`toolchain` pinned in `package.blood`) and Clang 16+.

```sh
blood check
blood test
blood build -o bloodpack
```

Inner loop: after edits run `blood check` and `blood test`. Pin the toolchain with `BLOOD_TOOLCHAIN=local` when using the matching local compiler.

## Layout

- `main.blood` — namespace `bloodpack`: core packing library, CLI entry (`bloodpack.main`), MCP server (`bloodpack mcp`), and tests.
- `package.blood` — package manifest (`mcp` + `mcp.stdio` dependencies, toolchain pin).
- `package.lock` — pinned dependency commits/hashes.

## Behavior contracts

- Root `.gitignore` is parsed for glob rules; default skip dirs/files and hidden entries are skipped unless `--hidden`.
- Secrets are redacted by default; PEM private key blocks and common token/key assignments are replaced with `<REDACTED>` / `[REDACTED PRIVATE KEY]`.
- Token counts are approximate: `ceil(bytes / 4)`.
- MCP tool: `pack_repository` with `path` required and optional `max_tokens`, `max_file_bytes`, `redact`, `format`.

See `skills/blood/SKILL.md` in the Blood repository for Blood syntax/rules.
