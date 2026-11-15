
#!/bin/bash
set -euo pipefail

REPO="dockerfile"

echo "WARNING: This will delete ALL images in $REPO."
read -r -p "Type DELETE to continue: " confirm

if [ "$confirm" != "DELETE" ]; then
  echo "Cancelled."
  exit 0
fi

while true; do
  JSON=$(vercel vcr image ls "$REPO" --limit 100 --json)

  IDS=$(printf '%s' "$JSON" | node -e '
    let s = "";
    process.stdin.on("data", d => s += d);
    process.stdin.on("end", () => {
      const data = JSON.parse(s);
      const images = data.images || [];
      console.log(images.map(i => i.id).join("\n"));
    });
  ')

  if [ -z "$IDS" ]; then
    echo "No more images. Repository is empty!"
    break
  fi

  while IFS= read -r id; do
    [ -z "$id" ] && continue
    echo "Deleting $id..."
    vercel vcr image delete "$REPO" "$id"
  done <<< "$IDS"
done

echo "Cleanup complete!"
