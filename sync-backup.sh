#!/bin/bash
# Meditrust GitHub backup: ONE folder "videos" with headline filenames (public repo)
set -e
REPO=~/workspace/social/meditrust/backup-repo
SRC=~/workspace/social/meditrust
export GIT_SSH_COMMAND="ssh -i ~/.ssh/id_ed25519_github -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o ProxyCommand=$REPO/proxy-connect.py\ %h\ %p"
cd "$REPO"
rm -rf videos && mkdir -p videos
while IFS=$'\t' read -r date src name; do
  [ -z "$date" ] && continue
  cp -f "$SRC/$src" "videos/$date - $name"
done < manifest.tsv
# images (posts) in same folder, headline-ish names from filename
for img in "$SRC"/posts/*/meditrust-image-*.jpg "$SRC"/posts/*/image-*.png; do
  [ -f "$img" ] || continue
  d=$(basename "$(dirname "$img")"); b=$(basename "$img")
  cp -f "$img" "videos/$d - Image - $b"
done
cat > README.md << 'R'
# Meditrust Pathlab — Videos
Saari videos ek hi folder mein hain: **videos** folder kholein, headline dekh kar video download karein.
Book karein: WhatsApp +91-9555568889 · www.meditrustpathlab.com
R
git add -A
if git diff --cached --quiet; then echo "no changes"; exit 0; fi
git -c user.name="Meditrust Backup" -c user.email="meditrust360health@gmail.com" commit -q -m "Backup $(TZ=Asia/Kolkata date '+%Y-%m-%d %H:%M IST')"
git push -q origin main
echo "pushed $(git rev-parse --short HEAD)"
