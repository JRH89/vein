<div align="center">

<img src="docs/assets/social-preview.png" alt="Vein — Semantic Git Diff & Effect-Drift Auditor for Blood" width="100%">

<br><br>

[![CI](https://github.com/JRH89/vein/actions/workflows/ci.yml/badge.svg)](https://github.com/JRH89/vein/actions/workflows/ci.yml)
[![Release](https://img.shields.io/badge/version-v1.0.1-e11d48)](https://github.com/JRH89/vein/releases/tag/v1.0.1)
[![Blood](https://img.shields.io/badge/Blood-v0.0.25%2B-be123c)](https://github.com/anomalyco/blood)
[![Dependencies](https://img.shields.io/badge/deps-0%20(pure%20std)-10b981)](#architecture)
[![License: MIT](https://img.shields.io/badge/license-MIT-3f3f46)](LICENSE)
[![BloodPkg](https://bloodpkg.org/badge/jrh89/vein.svg)](https://bloodpkg.org/pkg/jrh89/vein/)

**Semantic Git Diff & Effect-Drift Auditor for [Blood](https://github.com/anomalyco/blood) — written in pure, dependency-free Blood.**

*Instead of noisy line-by-line `git diff`, `vein` diffs Blood repositories by definition and immediately flags typed effect & error drift, breaking public API changes, moved functions, and `package.blood` capability expansion.*

[Website](https://jrh89.github.io/vein/) · [Demo](#demo) · [Install](#install) · [Quick Start](#quick-start) · [CI Gate](#github-actions-ci) · [MCP Server](#mcp-server-vein-mcp) · [CLI Reference](#cli-reference)

</div>

---

## Demo

![Vein Demo](docs/assets/vein-preview.gif)

*Full 1080p launch video with audio: [`docs/assets/vein-demo.mp4`](docs/assets/vein-demo.mp4) · [Watch on landing page](https://jrh89.github.io/vein/#demo)*

---

## Why Vein?

Standard `git diff` only sees lines of text. In **Blood**, the most important changes in a pull request are semantic: a pure function quietly gaining `needs { std.sys.Net }`, a public function adding a new failure mode `fails { IoError }`, a `package.blood` manifest adding `.Process`, or a function moved cleanly between files.

**Vein parses Blood's top-level definitions directly across git refs** (`fn`, `struct`, `enum`, `trait`, `service`, `layer`, `bundle`, `const`, `type`, `test`) and audits what actually changed:

- **Typed Effect & Error Drift (`[EFF!]`)** — Detects added/removed `needs { ... }` and `fails { ... }` clauses on every function.
- **Breaking Public API Guard (`--breaking`)** — Flags removed `pub` definitions, narrowed visibility, changed `pub` signatures, newly added effects/errors, and newly added manifest capabilities; exits `1` in CI.
- **Manifest Capability Audit** — Tracks `caps: [...]` additions and removals in `package.blood` and `workspace.blood`.
- **Move Detection (`[MOVE]`)** — Recognizes functions relocated to another file without flooding your review with fake delete+add noise.
- **Built-in MCP Server (`vein mcp`)** — Gives coding agents (`vein_diff`) instant semantic diff & effect-drift visibility before they commit.

*Directly addresses [`anomalyco/blood#2821`](https://github.com/anomalyco/blood/issues/2821) ("Show Git changes by Blood definition").*

---

## Install

Requires [Blood](https://github.com/anomalyco/blood) `v0.0.25+` on your `PATH` (for building from source) and `git`.

### Prebuilt binary (Linux x86-64 & macOS Apple Silicon)

```sh
curl -fsSL https://raw.githubusercontent.com/JRH89/vein/main/install.sh | sh
```

### Or build from source

```sh
git clone https://github.com/JRH89/vein.git
cd vein
blood build -o vein
install -m 0755 vein "$HOME/.local/bin/vein"
```

Verify the install:

```sh
vein --version
```

---

## Quick Start

```sh
# Diff working tree against HEAD by Blood definition
vein

# Diff staged changes before committing
vein --staged

# Diff a PR / commit range
vein main..HEAD

# Show ONLY definitions/manifests with effect, error, or capability drift
vein main..HEAD --effects-only

# Gate CI on breaking public API changes or newly added capabilities
vein main..HEAD --breaking --markdown >> "$GITHUB_STEP_SUMMARY"

# Machine-readable JSON output
vein HEAD~1..HEAD --json
```

### Sample terminal output

```text
vein v1.0.1 — Semantic Blood Diff (main..HEAD)
  +1 added  -0 removed  ~1 modified  →1 moved  !1 effect drift  ⚠ 1 breaking

Manifest Capability Drift:
  package.blood  +caps: .Net

Definitions (4):
  [EFF!] fn lancet.run_mutations (runner.blood:142) [BREAKING]
    needs: +std.tasks.Tasks
    - pub fn run_mutations(cfg: Config) -> Report needs { std.sys.Fs }
    + pub fn run_mutations(cfg: Config) -> Report needs { std.sys.Fs, std.tasks.Tasks }
  [ADD ] fn lancet.format_summary (report.blood:88)
  [MOVE] fn lancet.hash_cone (cache.blood:41)
    discovery.blood:112 -> cache.blood:41
  [MOD ] fn lancet.parse_args (main.blood:34)
```

---

## GitHub Actions CI

```yaml
- name: Audit Blood PR for effect drift & breaking API changes
  run: |
    vein origin/main..HEAD --breaking --markdown >> "$GITHUB_STEP_SUMMARY"
```

---

## MCP Server (`vein mcp`)

Give coding agents (Claude Code, Codex, Antigravity, Cursor) semantic diff & effect-drift visibility before they commit:

```json
{
  "mcpServers": {
    "vein": {
      "command": "/path/to/vein",
      "args": ["mcp"]
    }
  }
}
```

Exposes **`vein_diff`** (`path`, `base_ref`, `head_ref`, `staged`, `effects_only`) over JSON-RPC 2.0 stdio.

---

## CLI Reference

```text
USAGE:
  vein [BASE..HEAD] [OPTIONS]   Show Blood changes by definition, effect drift, and caps
  vein mcp                      Start the MCP stdio server for coding agents
```

| Flag | Description |
|---|---|
| `--path, -C <DIR>` | Path to Blood git repository (default: `.`) |
| `--staged, --cached` | Diff staged index changes against `HEAD` |
| `--effects-only` | Only show definitions with `needs`/`fails`/`caps` drift |
| `--breaking` | Exit `1` if any breaking API change or new capability is detected |
| `--no-tests` | Hide `test "..."` definition changes |
| `--markdown, --md` | Emit Markdown report (for PR comments / CI summaries) |
| `--json` | Emit structured JSON report |
| `--no-color` | Disable ANSI colors (also honors `NO_COLOR`) |
| `-h, --help` | Show help |
| `-V, --version` | Show version |

**Exit codes:** `0` clean / non-breaking · `1` breaking change or capability expansion detected with `--breaking` · `2` CLI usage or git/IO error.

---

## Architecture

100% pure `std` Blood (`0` third-party dependencies):

| File | Responsibility |
|---|---|
| [`types.blood`](types.blood) | Definition kinds, change kinds, diff reports, and CLI config |
| [`parser.blood`](parser.blood) | Top-level Blood definition, `needs`/`fails`, body hash, and manifest `caps` parser |
| [`git.blood`](git.blood) | Git ref/index/working-tree file reader |
| [`diff.blood`](diff.blood) | Semantic definition matcher, move detector, effect/error/cap drift analyzer |
| [`report.blood`](report.blood) | ANSI terminal, Markdown, and structured JSON report formatters |
| [`mcp.blood`](mcp.blood) | Newline-delimited JSON-RPC 2.0 MCP stdio server (`vein_diff`) |
| [`main.blood`](main.blood) | CLI parser and entrypoint |
| [`vein_tests.blood`](vein_tests.blood) | Unit tests for parser, semantic diff, manifest caps, reports, and MCP |

---

## Development

```sh
blood test
blood check
blood lint
blood build -o vein
```

## Blood DevTools Suite

Part of a pure-Blood, zero-dependency developer tooling suite:

| Tool | Role | Links |
|---|---|---|
| **[lancet](https://jrh89.github.io/lancet/)** | Incremental mutation testing, interactive TUI & MCP server | [Website](https://jrh89.github.io/lancet/) · [GitHub](https://github.com/JRH89/lancet) · [blood.so](https://blood.so/project/jrh89--lancet/) |
| **[vein](https://jrh89.github.io/vein/)** *(this repo)* | Semantic Git diff, effect-drift auditor, CI gate & MCP server | [Website](https://jrh89.github.io/vein/) · [GitHub](https://github.com/JRH89/vein) · [blood.so](https://blood.so/project/jrh89--vein/) |
| **[serum](https://jrh89.github.io/serum/)** | Static API docs, effect-map & `llms.txt` generator | [Website](https://jrh89.github.io/serum/) · [GitHub](https://github.com/JRH89/serum) · [blood.so](https://blood.so/project/jrh89--serum/) |
| **[bloodbank](https://jrh89.github.io/bloodbank/)** | Zero-recipe CLI tool installer & manager (`cargo install` for Blood) | [Website](https://jrh89.github.io/bloodbank/) · [GitHub](https://github.com/JRH89/bloodbank) |
| **[ekg](https://jrh89.github.io/ekg/)** | Pure-Blood SVG & terminal charting library + CLI + MCP server | [Website](https://jrh89.github.io/ekg/) · [GitHub](https://github.com/JRH89/ekg) |
| **[aorta](https://jrh89.github.io/aorta/)** | Pure-Blood HTTP router, middleware & OpenAPI 3.1 framework + CLI | [Website](https://jrh89.github.io/aorta/) · [GitHub](https://github.com/JRH89/aorta) |
| **[coagulate](https://jrh89.github.io/coagulate/)** | Zod-style runtime schema validator & JSON Schema 2020-12 generator | [Website](https://jrh89.github.io/coagulate/) · [GitHub](https://github.com/JRH89/coagulate) |
| **[plasma](https://jrh89.github.io/plasma/)** | Pure-Blood UI component kit & design system (`shadcn/ui` for Blood) | [Website](https://jrh89.github.io/plasma/) · [GitHub](https://github.com/JRH89/plasma) |

---

## License

[MIT](LICENSE) © 2026 Jared Hooker
