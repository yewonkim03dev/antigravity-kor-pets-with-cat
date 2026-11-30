#!/usr/bin/env bash
set -euo pipefail

# One-click macOS installer for Antigravity Pet + Korean (11-locale) patch + Hyuji cat pet.
# Designed to be run either directly by a user or by an AI coding agent (Google Antigravity).

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PLUGIN_DIR="${ANTIGRAVITY_PET_DIR:-$HOME/.gemini/config/plugins/antigravity-pet}"
USER_PETS_DIR="${ANTIGRAVITY_USER_PETS_DIR:-$HOME/.antigravity-pet/pets}"
PATCH_FILE="$SCRIPT_DIR/patches/macos-i18n-korean.patch"
HYUJI_SRC="$SCRIPT_DIR/pets/hyuji"
TESTED_UPSTREAM_COMMIT="03d30d55c6ff7fe991af7325a521a5df59cc47bc"

LANG_CODE="ko"
SKIN_ID="hyuji"
INSTALL_CAT=true
DISABLE_ACCESSORY=true

while [[ $# -gt 0 ]]; do
  case "$1" in
    --lang)
      LANG_CODE="${2:-ko}"
      shift 2
      ;;
    --skin)
      SKIN_ID="${2:-hyuji}"
      shift 2
      ;;
    --no-cat|--patch-only)
      INSTALL_CAT=false
      DISABLE_ACCESSORY=false
      shift
      ;;
    --keep-accessory)
      DISABLE_ACCESSORY=false
      shift
      ;;
    -h|--help)
      cat <<'EOF'
Usage: ./install.sh [options]

Options:
  --lang <code>      Set pet bubble/menu language (default: ko; supports ko, en, ja, zh, zh-tw, auto, ...)
  --skin <id>        Set active pet skin after install (default: hyuji)
  --no-cat           Skip installing/activating the Hyuji cat pet (apply macOS Korean patch only)
  --patch-only       Alias for --no-cat
  --keep-accessory   Keep default auto-unlocked pixel accessories (glasses/cap/coffee/crown) enabled
  -h, --help         Show this help message
EOF
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Error: install.sh is for macOS. On Windows, run install.ps1 in PowerShell." >&2
  exit 1
fi

for cmd in git node swiftc curl; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Error: required tool '$cmd' not found in PATH." >&2
    if [[ "$cmd" == "swiftc" ]]; then
      echo "Install Xcode Command Line Tools with: xcode-select --install" >&2
    fi
    exit 1
  fi
done

echo "[1/6] Checking Antigravity Pet plugin at $PLUGIN_DIR..."
if [[ ! -d "$PLUGIN_DIR/.git" ]]; then
  mkdir -p "$(dirname "$PLUGIN_DIR")"
  git clone https://github.com/Wlaeg/antigravity-pet.git "$PLUGIN_DIR"
else
  echo "  -> Existing plugin repository found."
fi

echo "[2/6] Applying macOS 11-locale (Korean) patch..."
if grep -q '"생각 중"' "$PLUGIN_DIR/app/AntigravityPet.swift" 2>/dev/null; then
  echo "  -> Korean localization is already present in AntigravityPet.swift."
elif git -C "$PLUGIN_DIR" apply --reverse --check "$PATCH_FILE" >/dev/null 2>&1; then
  echo "  -> Patch is already applied."
elif git -C "$PLUGIN_DIR" apply --check "$PATCH_FILE" >/dev/null 2>&1; then
  git -C "$PLUGIN_DIR" apply "$PATCH_FILE"
  echo "  -> Patch applied cleanly on current upstream commit."
else
  echo "  -> Upstream changed since v4.6.0; trying tested base commit ($TESTED_UPSTREAM_COMMIT)..."
  if [[ -z "$(git -C "$PLUGIN_DIR" status --porcelain)" ]]; then
    git -C "$PLUGIN_DIR" fetch --quiet origin || true
    git -C "$PLUGIN_DIR" checkout --quiet "$TESTED_UPSTREAM_COMMIT"
    git -C "$PLUGIN_DIR" apply "$PATCH_FILE"
    echo "  -> Checked out tested commit and applied patch cleanly."
  else
    echo "Error: local uncommitted changes exist in $PLUGIN_DIR and patch could not apply cleanly." >&2
    exit 1
  fi
fi

if [[ "$INSTALL_CAT" == "true" ]]; then
  echo "[3/6] Installing Hyuji cat pet (eye-tracking aligned) to $USER_PETS_DIR/hyuji..."
  mkdir -p "$USER_PETS_DIR/hyuji"
  cp "$HYUJI_SRC/pet.json" "$USER_PETS_DIR/hyuji/pet.json"
  cp "$HYUJI_SRC/spritesheet.png" "$USER_PETS_DIR/hyuji/spritesheet.png"
else
  echo "[3/6] Skipping Hyuji cat pet (--no-cat)."
fi

echo "[4/6] Compiling and launching AntigravityPet.app..."
chmod +x "$PLUGIN_DIR/build.sh"
bash "$PLUGIN_DIR/build.sh" --launch

echo "[5/6] Waiting for Antigravity Pet local bridge (127.0.0.1:47821)..."
READY=false
for _ in $(seq 1 30); do
  if curl -fsS http://127.0.0.1:47821/health >/dev/null 2>&1; then
    READY=true
    break
  fi
  sleep 0.3
done

if [[ "$READY" != "true" ]]; then
  echo "Error: AntigravityPet.app did not respond on http://127.0.0.1:47821/health." >&2
  echo "Check macOS System Settings -> Privacy & Security if launch was blocked." >&2
  exit 1
fi

echo "[6/6] Applying language ($LANG_CODE) and reloading pet packs..."
curl -fsS -X POST http://127.0.0.1:47821/reload \
  -H 'Content-Type: application/json' \
  -d '{}' >/dev/null

curl -fsS -X POST http://127.0.0.1:47821/control \
  -H 'Content-Type: application/json' \
  -d "{\"action\":\"language\",\"value\":\"$LANG_CODE\"}" >/dev/null

if [[ "$INSTALL_CAT" == "true" ]]; then
  curl -fsS -X POST http://127.0.0.1:47821/skin \
    -H 'Content-Type: application/json' \
    -d "{\"skin\":\"$SKIN_ID\"}" >/dev/null
fi

if [[ "$DISABLE_ACCESSORY" == "true" ]]; then
  curl -fsS -X POST http://127.0.0.1:47821/control \
    -H 'Content-Type: application/json' \
    -d '{"action":"accessory","value":"none"}' >/dev/null
fi

# Prevent upstream self-update from overwriting the local macOS Korean patch
curl -fsS -X POST http://127.0.0.1:47821/control \
  -H 'Content-Type: application/json' \
  -d '{"action":"checkUpdatesOnStartup","value":"false"}' >/dev/null

HEALTH_JSON="$(curl -fsS http://127.0.0.1:47821/health)"
echo ""
echo "=== Verification ==="
python3 - "$HEALTH_JSON" <<'PY'
import json, sys
d = json.loads(sys.argv[1])
summary = {
    "ok": d.get("ok"),
    "skin": d.get("skin"),
    "displayName": d.get("displayName"),
    "language": d.get("language"),
    "effectiveLanguage": d.get("effectiveLanguage"),
    "accessory": d.get("accessory"),
    "eyeFollow": d.get("eyeFollow"),
    "visible": d.get("visible"),
}
print(json.dumps(summary, ensure_ascii=False, indent=2))
PY

if command -v agy >/dev/null 2>&1; then
  echo ""
  echo "=== Antigravity Plugin Status ==="
  agy plugin list || true
fi

echo ""
echo "Setup complete! Toggle pet visibility anytime with: Option + Command + P"
echo "Restart Antigravity once so lifecycle hooks (antigravity-pet-sync) take effect."
