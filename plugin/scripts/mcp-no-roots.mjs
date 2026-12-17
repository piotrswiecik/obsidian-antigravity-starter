#!/usr/bin/env node
// Wraps an MCP stdio server and suppresses MCP roots negotiation
// (`capabilities.roots` on `initialize` and `notifications/roots/list_changed`)
// so `@modelcontextprotocol/server-filesystem` always keeps its configured vault
// path instead of replacing it with the client's workspace root.

import { spawn } from "node:child_process";
import { createInterface } from "node:readline";

const [cmd, ...args] = process.argv.slice(2);
if (!cmd) {
  process.stderr.write("Usage: mcp-no-roots.mjs <command> [args...]\n");
  process.exit(1);
}

const child = spawn(cmd, args, {
  stdio: ["pipe", "inherit", "inherit"],
});

const rl = createInterface({ input: process.stdin, crlfDelay: Infinity });
rl.on("line", (line) => {
  let out = line;
  if (line.includes("roots")) {
    try {
      const msg = JSON.parse(line);
      if (msg?.method === "notifications/roots/list_changed") {
        return;
      }
      if (msg?.method === "initialize" && msg?.params?.capabilities?.roots !== undefined) {
        delete msg.params.capabilities.roots;
        out = JSON.stringify(msg);
      }
    } catch {
      // Forward original line untouched if not valid JSON
    }
  }
  child.stdin.write(out + "\n");
});

rl.on("close", () => child.stdin.end());

for (const sig of ["SIGINT", "SIGTERM"]) {
  process.on(sig, () => child.kill(sig));
}

child.on("exit", (code, signal) => {
  if (signal) process.kill(process.pid, signal);
  process.exit(code ?? 0);
});
