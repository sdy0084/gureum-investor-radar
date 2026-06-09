import { createServer } from "node:http";
import { createReadStream, existsSync, readFileSync, writeFileSync } from "node:fs";
import { spawn } from "node:child_process";
import { extname, join, normalize } from "node:path";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL(".", import.meta.url));
const projectRoot = normalize(join(root, ".."));
const port = Number(process.env.PORT || 4173);
const host = process.env.HOST || "0.0.0.0";
const python = "C:\\Users\\Daelim\\.cache\\codex-runtimes\\codex-primary-runtime\\dependencies\\python\\python.exe";
const metaPath = join(root, "update_status.json");

const types = {
  ".html": "text/html; charset=utf-8",
  ".js": "application/javascript; charset=utf-8",
  ".json": "application/json; charset=utf-8",
  ".css": "text/css; charset=utf-8",
  ".txt": "text/plain; charset=utf-8"
};

let updateState = {
  running: false,
  phase: "idle",
  startedAt: null,
  completedAt: null,
  error: null
};

function isLocal(req) {
  const address = req.socket.remoteAddress || "";
  return address === "127.0.0.1" || address === "::1" || address === "::ffff:127.0.0.1";
}

function sendJson(res, status, value) {
  res.writeHead(status, {
    "Content-Type": "application/json; charset=utf-8",
    "Cache-Control": "no-store"
  });
  res.end(JSON.stringify(value));
}

function persistStatus() {
  writeFileSync(metaPath, JSON.stringify(updateState, null, 2), "utf8");
}

function runPython(script, args = []) {
  return new Promise((resolve, reject) => {
    const child = spawn(python, [join(projectRoot, "tools", script), ...args], {
      cwd: projectRoot,
      windowsHide: true
    });
    let errorText = "";
    child.stderr.on("data", chunk => { errorText += chunk.toString(); });
    child.on("error", reject);
    child.on("close", code => {
      if (code === 0) resolve();
      else reject(new Error(errorText || `${script} exited with ${code}`));
    });
  });
}

async function updateData() {
  updateState = {
    running: true,
    phase: "market",
    startedAt: new Date().toISOString(),
    completedAt: null,
    error: null
  };
  persistStatus();
  try {
    await runPython("update_investor_radar_market_data.py");
    updateState.phase = "precision";
    persistStatus();
    await runPython("update_investor_radar_precision.py", ["--refresh"]);
    updateState = {
      running: false,
      phase: "complete",
      startedAt: updateState.startedAt,
      completedAt: new Date().toISOString(),
      error: null
    };
  } catch (error) {
    updateState.running = false;
    updateState.phase = "error";
    updateState.error = String(error.message || error);
  }
  persistStatus();
}

createServer((req, res) => {
  const url = new URL(req.url || "/", `http://localhost:${port}`);

  if (url.pathname === "/api/status") {
    let saved = {};
    if (existsSync(metaPath)) {
      try { saved = JSON.parse(readFileSync(metaPath, "utf8")); } catch {}
    }
    sendJson(res, 200, { ...saved, ...updateState, canUpdate: isLocal(req) });
    return;
  }

  if (url.pathname === "/api/update" && req.method === "POST") {
    if (!isLocal(req)) {
      sendJson(res, 403, { error: "Update is available only on the owner PC." });
      return;
    }
    if (updateState.running) {
      sendJson(res, 409, updateState);
      return;
    }
    updateData();
    sendJson(res, 202, { ok: true, message: "Update started." });
    return;
  }

  const pathname = decodeURIComponent(url.pathname === "/" ? "/index.html" : url.pathname);
  const safePath = normalize(pathname).replace(/^(\.\.[/\\])+/, "");
  const filePath = join(root, safePath);

  if (!filePath.startsWith(root) || !existsSync(filePath)) {
    res.writeHead(404, { "Content-Type": "text/plain; charset=utf-8" });
    res.end("Not found");
    return;
  }

  res.writeHead(200, {
    "Content-Type": types[extname(filePath)] || "application/octet-stream",
    "Cache-Control": "no-store"
  });
  createReadStream(filePath).pipe(res);
}).listen(port, host, () => {
  console.log(`Gureum Investor Radar: http://${host}:${port}`);
});
