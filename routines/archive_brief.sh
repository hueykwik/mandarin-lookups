#!/usr/bin/env bash
# Archive today's brief for Huey's local reading page. Run AFTER the email is sent:
#   bash <mandarin-lookups>/routines/archive_brief.sh
# Pushes to whatever branch the sandbox checked out (claude/briefs or claude/briefs-xxxx);
# the Mac merges every claude/briefs* branch. Never fails the run (always exits 0).
D=$(TZ=Pacific/Honolulu date +%F)
A=$(find / -type d -name mandarin-reading-archive -not -path '*/node_modules/*' 2>/dev/null | head -1)
[ -n "$A" ] || { echo "ARCHIVE SKIPPED: mandarin-reading-archive not found"; exit 0; }
[ -s /tmp/brief_final.md ] || { echo "ARCHIVE SKIPPED: /tmp/brief_final.md missing"; exit 0; }
mkdir -p "$A/briefs/$D"
cp /tmp/brief_final.md "$A/briefs/$D/brief.md"
[ -s /tmp/article.txt ] && cp /tmp/article.txt "$A/briefs/$D/article.txt"
for f in /tmp/img/*; do [ -f "$f" ] && cp "$f" "$A/briefs/$D/"; done
cd "$A" || exit 0
BR=$(git rev-parse --abbrev-ref HEAD)
git add briefs
git -c user.name="reading-brief" -c user.email="noreply@anthropic.com" commit -qm "Brief $D" || true
if git push -q -u origin "$BR" 2>/tmp/archive_push.err; then
  echo "ARCHIVED briefs/$D on $BR: $(ls "briefs/$D" | tr '\n' ' ')"
else
  echo "ARCHIVE PUSH FAILED on $BR: $(tail -3 /tmp/archive_push.err)"
fi
exit 0
