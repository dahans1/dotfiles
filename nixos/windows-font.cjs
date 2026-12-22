const { execFileSync } = require("node:child_process");
const fs = require("node:fs");
const path = require("node:path");
const jsonc = require("jsonc-parser");

const family = process.argv[2];
if (!family?.trim()) throw new Error("Expected a font family");

const system32 = "/mnt/c/Windows/System32";
const powershell = path.join(system32, "WindowsPowerShell/v1.0/powershell.exe");

// WSL processes inherit a snapshot. Read the persisted Windows value instead.
const [appData, current] = execFileSync(powershell, [
  "-NoProfile", "-NonInteractive", "-Command",
  `
    [Console]::OutputEncoding = [Text.Encoding]::UTF8
    $env:APPDATA
    [Environment]::GetEnvironmentVariable("DEFAULT_MONOSPACE_FONT", "User")
  `,
], { cwd: system32, encoding: "utf8" }).trim().split(/\r?\n/);

const profile = execFileSync("/sbin/wslpath", ["-u", appData], { encoding: "utf8" }).trim();
const settings = path.join(profile, "Zed", "settings.json");
const original = fs.existsSync(settings) ? fs.readFileSync(settings, "utf8") : "{}\n";
const errors = [];
const config = jsonc.parse(original, errors, { allowTrailingComma: true });
if (errors.length || !config || typeof config !== "object" || Array.isArray(config)) {
  throw new Error(`Cannot update the font in invalid Zed settings: ${settings}`);
}

// Zed inherits the editor font in its terminal. Preserve comments and other preferences.
if (config.buffer_font_family !== family) {
  const edits = jsonc.modify(original, ["buffer_font_family"], family, {
    formattingOptions: { insertSpaces: true, tabSize: 2 },
  });
  fs.mkdirSync(path.dirname(settings), { recursive: true });
  const temp = `${settings}.${process.pid}.tmp`;
  fs.writeFileSync(temp, jsonc.applyEdits(original, edits), { flag: "wx" });
  try {
    fs.renameSync(temp, settings);
  } finally {
    fs.rmSync(temp, { force: true });
  }
}

if (current !== family) {
  execFileSync(path.join(system32, "setx.exe"), ["DEFAULT_MONOSPACE_FONT", family], { cwd: system32 });
}
