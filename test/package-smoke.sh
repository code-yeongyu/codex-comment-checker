#!/usr/bin/env bash
set -euo pipefail

consumer=$(mktemp -d)
trap 'rm -rf -- "$consumer"' EXIT
archive=$(npm pack --silent --pack-destination "$consumer")
cp test/fixtures/post-tool-use.json "$consumer/input.json"
cd "$consumer"
npm install --ignore-scripts --no-audit --no-fund "./$archive"

node --input-type=module <<'JS'
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const cli = "node_modules/@code-yeongyu/codex-comment-checker/dist/cli.js";
const fixture = JSON.parse(readFileSync("input.json", "utf8"));
const hook = () => execFileSync(process.execPath, [cli, "hook", "post-tool-use"], {
	input: JSON.stringify(fixture), encoding: "utf8",
});
assert.equal(hook(), "");
fixture.tool_input.command = fixture.tool_input.command.replace("+export", "+// redundant comment\n+export");
assert.equal(JSON.parse(hook()).decision, "block");
JS
