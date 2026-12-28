# Vein

**Semantic Git Diff & Effect-Drift Auditor for [Blood](https://github.com/anomalyco/blood) — written in pure, dependency-free Blood.**

Instead of noisy line-by-line `git diff`, `vein` diffs Blood repositories **by definition** (`fn`, `struct`, `enum`, `trait`, `service`, `layer`, `bundle`, `const`, `type`, `test`) and immediately highlights **typed effect & error drift** (`needs { +std.sys.Net }`, `fails { +IoError }`), **breaking public API changes**, **moved functions**, and **`package.blood` capability drift**.

*Directly addresses [`anomalyco/blood#2821`](https://github.com/anomalyco/blood/issues/2821) ("Show Git changes by Blood definition").*

## Install

Requires [Blood](https://github.com/anomalyco/blood) `v0.0.25+`.

```sh
git clone https://github.com/JRH89/vein.git
cd vein
blood build -o vein
install -m 0755 vein "$HOME/.local/bin/vein"
```

## Quick Start

```sh
# Diff working tree against HEAD by Blood definition
vein

# Diff staged changes before committing
vein --staged

# Diff a PR / commit range
vein main..HEAD

# Show ONLY functions/manifests with effect, error, or capability drift
vein main..HEAD --effects-only

# Gate CI on breaking public API changes or newly added capabilities
vein main..HEAD --breaking --markdown >> "$GITHUB_STEP_SUMMARY"

# Machine-readable JSON output
vein HEAD~1..HEAD --json
```

## MCP Server (`vein mcp`)

Give coding agents semantic diff & effect-drift visibility before they commit:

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

Exposes **`vein_diff`** (`path`, `base_ref`, `head_ref`, `staged`, `effects_only`).

## Development

```sh
blood test
blood check
blood lint
blood build -o vein
```

## License

[MIT](LICENSE) © 2026 Jared Hooker
