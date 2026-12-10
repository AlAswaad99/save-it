#!/usr/bin/env bash
# Upload the design sample photos used by supabase/seed.sql.
# Dev Storage only. The app does not bundle these files.
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
src="$root/docs/save-it-design-handoff/assets/photos"
ref="${1:-oswcdirurugdiespwqcp}"
stage="$(mktemp -d)"

cleanup() { rm -rf "$stage"; }
trap cleanup EXIT

if [[ ! -d "$src" ]]; then
  echo "Missing design photos at $src" >&2
  exit 1
fi

logo() {
  cp "$src/$2" "$stage/restaurant-logos/$1.jpg"
}

photo() {
  mkdir -p "$stage/listing-photos/$1"
  cp "$src/$3" "$stage/listing-photos/$1/$2.jpg"
}

mkdir -p "$stage/restaurant-logos"

logo b0000000-0000-4000-8000-000000000011 grilled-fish.jpg
logo b0000000-0000-4000-8000-000000000012 mezze.jpg
logo b0000000-0000-4000-8000-000000000013 bakery-display.jpg
logo b0000000-0000-4000-8000-000000000014 grilled-fish.jpg
logo b0000000-0000-4000-8000-000000000015 cinnamon-rolls.jpg
logo b0000000-0000-4000-8000-000000000016 cafe-dessert.jpg
logo b0000000-0000-4000-8000-000000000017 saffron-rice.jpg
logo b0000000-0000-4000-8000-000000000018 fruit-tart.jpg

photo b0000000-0000-4000-8000-000000000011 c0000000-0000-4000-8000-000000000011 grilled-fish.jpg
photo b0000000-0000-4000-8000-000000000011 c0000000-0000-4000-8000-000000000111 mezze.jpg
photo b0000000-0000-4000-8000-000000000012 c0000000-0000-4000-8000-000000000012 mezze.jpg
photo b0000000-0000-4000-8000-000000000012 c0000000-0000-4000-8000-000000000112 saffron-rice.jpg
photo b0000000-0000-4000-8000-000000000013 c0000000-0000-4000-8000-000000000013 croissant-box.jpg
photo b0000000-0000-4000-8000-000000000013 c0000000-0000-4000-8000-000000000113 walnut-cake.jpg
photo b0000000-0000-4000-8000-000000000014 c0000000-0000-4000-8000-000000000014 grilled-fish.jpg
photo b0000000-0000-4000-8000-000000000014 c0000000-0000-4000-8000-000000000114 cafe-dessert.jpg
photo b0000000-0000-4000-8000-000000000015 c0000000-0000-4000-8000-000000000015 cinnamon-rolls.jpg
photo b0000000-0000-4000-8000-000000000015 c0000000-0000-4000-8000-000000000115 bakery-display.jpg
photo b0000000-0000-4000-8000-000000000016 c0000000-0000-4000-8000-000000000016 walnut-cake.jpg
photo b0000000-0000-4000-8000-000000000016 c0000000-0000-4000-8000-000000000116 cafe-dessert.jpg
photo b0000000-0000-4000-8000-000000000017 c0000000-0000-4000-8000-000000000017 saffron-rice.jpg
photo b0000000-0000-4000-8000-000000000017 c0000000-0000-4000-8000-000000000117 mezze.jpg
photo b0000000-0000-4000-8000-000000000018 c0000000-0000-4000-8000-000000000018 croissant-box.jpg
photo b0000000-0000-4000-8000-000000000018 c0000000-0000-4000-8000-000000000118 fruit-tart.jpg

python - "$ref" "$stage" <<'PY'
import json, sys, urllib.error, urllib.request
from pathlib import Path

ref, stage = sys.argv[1], Path(sys.argv[2])
env_path = Path("admin/.env.local")
token = ""
for line in env_path.read_text(encoding="utf-8").splitlines():
    if line.startswith("SUPABASE_ACCESS_TOKEN="):
        token = line.split("=", 1)[1].strip()
if not token:
    sys.exit("SUPABASE_ACCESS_TOKEN is missing from admin/.env.local")

request = urllib.request.Request(
    f"https://api.supabase.com/v1/projects/{ref}/api-keys",
    headers={"Authorization": f"Bearer {token}"},
)
with urllib.request.urlopen(request) as response:
    keys = json.load(response)

secret = ""
for key in keys:
    name = (key.get("name") or "").lower()
    kind = (key.get("type") or "").lower()
    if name == "service_role" or kind == "secret":
        secret = key.get("api_key") or key.get("key") or ""
        break
if not secret:
    sys.exit("No service role key was returned")

base = f"https://{ref}.supabase.co/storage/v1/object"
failures = 0
for bucket in ("restaurant-logos", "listing-photos"):
    folder = stage / bucket
    for path in folder.rglob("*.jpg"):
        object_name = path.relative_to(folder).as_posix()
        data = path.read_bytes()
        upload = urllib.request.Request(
            f"{base}/{bucket}/{object_name}",
            data=data,
            method="POST",
            headers={
                "Authorization": f"Bearer {secret}",
                "apikey": secret,
                "Content-Type": "image/jpeg",
                "x-upsert": "true",
            },
        )
        try:
            with urllib.request.urlopen(upload) as response:
                print(f"{response.status} {bucket}/{object_name}")
        except urllib.error.HTTPError as error:
            failures += 1
            detail = error.read().decode("utf-8", "replace")[:180]
            print(f"{error.code} {bucket}/{object_name} {detail}")

if failures:
    sys.exit(1)
PY
