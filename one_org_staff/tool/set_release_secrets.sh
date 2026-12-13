#!/bin/bash
# Gives GitHub the four secrets the Android release workflow needs.
# Usage: tool/set_release_secrets.sh path/to/service-account-key.json
# Prints no secret values. Needs `gh auth login` first.
set -euo pipefail

key="${1:?Give the path to the service account JSON key}"
root="$(cd "$(dirname "$0")/.." && pwd)"
repo=khamid2202/oneOrg_App
props="$root/android/key.properties"
google="$root/android/app/google-services.json"

[ -s "$props" ] || { echo "Missing file: $props" >&2; exit 1; }
keystore="$(sed -n 's/^storeFile=//p' "$props")"
for file in "$key" "$google" "$keystore"; do
  [ -s "$file" ] || { echo "Missing file: $file" >&2; exit 1; }
done
grep -q '"type": *"service_account"' "$key" || { echo "$key is not a service account key" >&2; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "Run gh auth login first" >&2; exit 1; }

gh secret set ANDROID_KEY_PROPERTIES --repo "$repo" < "$props"
base64 -i "$keystore" | gh secret set ANDROID_KEYSTORE_BASE64 --repo "$repo"
gh secret set ANDROID_GOOGLE_SERVICES_JSON --repo "$repo" < "$google"
gh secret set PLAY_SERVICE_ACCOUNT_JSON --repo "$repo" < "$key"
echo "Done. Now delete the key file or move it to your password manager: $key"
