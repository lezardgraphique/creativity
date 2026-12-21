#!/usr/bin/env bash
# Installe le SDK Flutter (archive officielle, sans git clone) puis compile la version Web.
set -euo pipefail

INSTALL_ROOT="${NETLIFY_CACHE_DIR:-$HOME}"
FLUTTER_DIR="$INSTALL_ROOT/flutter"
RELEASES_URL="https://storage.googleapis.com/flutter_infra_release/releases/releases_linux.json"
RELEASE_JSON="$(mktemp)"

# Métadonnées de la dernière version stable.
curl -fsSL "$RELEASES_URL" | node -e '
  let s = ""; process.stdin.on("data", d => s += d).on("end", () => {
    const r = JSON.parse(s);
    const rel = r.releases.find(e => e.hash === r.current_release.stable);
    rel.archive_url = r.base_url + "/" + rel.archive;
    process.stdout.write(JSON.stringify(rel));
  });' > "$RELEASE_JSON"
ARCHIVE_URL="$(node -p 'JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")).archive_url' "$RELEASE_JSON")"

if [ ! -x "$FLUTTER_DIR/bin/flutter" ] || [ "$(cat "$FLUTTER_DIR/.archive-url" 2>/dev/null)" != "$ARCHIVE_URL" ]; then
  echo "Installing Flutter from $ARCHIVE_URL"
  rm -rf "$FLUTTER_DIR"
  mkdir -p "$INSTALL_ROOT"
  curl -fsSL "$ARCHIVE_URL" | tar -xJ -C "$INSTALL_ROOT"
  echo "$ARCHIVE_URL" > "$FLUTTER_DIR/.archive-url"
fi

# Flutter lit normalement sa version via git (`git -c ... log`), ce que certains
# environnements de build interdisent. On écrit donc le fichier de version à partir
# des métadonnées officielles : Flutter l'utilise directement, sans appeler git.
mkdir -p "$FLUTTER_DIR/bin/cache"
node - "$RELEASE_JSON" "$FLUTTER_DIR" <<'JS'
const fs = require("fs");
const path = require("path");
const [rel, root] = [JSON.parse(fs.readFileSync(process.argv[2], "utf8")), process.argv[3]];
const read = (p) => { try { return fs.readFileSync(path.join(root, p), "utf8").trim(); } catch { return null; } };
let devTools = "unknown";
try { devTools = JSON.parse(read("bin/cache/dart-sdk/bin/resources/devtools/version.json")).version || devTools; } catch {}
const commitDate = new Date(rel.release_date).toISOString().replace("T", " ").replace(/\.\d+Z$/, " +0000");
const version = {
  frameworkVersion: rel.version,
  channel: rel.channel,
  repositoryUrl: "https://github.com/flutter/flutter.git",
  frameworkRevision: rel.hash,
  frameworkCommitDate: commitDate,
  engineRevision: read("bin/internal/engine.version") || rel.hash,
  dartSdkVersion: rel.dart_sdk_version,
  devToolsVersion: devTools,
  flutterVersion: rel.version,
};
fs.writeFileSync(path.join(root, "bin/cache/flutter.version.json"), JSON.stringify(version, null, 2));
console.log(`Flutter ${version.frameworkVersion} (${version.channel}), Dart ${version.dartSdkVersion}`);
JS
rm -f "$RELEASE_JSON"

export PATH="$FLUTTER_DIR/bin:$PATH"

flutter --version
flutter config --enable-web --no-analytics
flutter pub get
flutter build web --release
