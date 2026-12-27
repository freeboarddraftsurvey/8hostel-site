#!/usr/bin/env bash
# Copies the public Staylo website + booking pages from freeboarddraftsurvey.github.io/staylo
# into ./site for book.8hostel.com. No secrets needed (public files only).
set -euo pipefail
SRC="${SRC:-https://raw.githubusercontent.com/freeboarddraftsurvey/freeboarddraftsurvey.github.io/main/staylo}"
DOMAIN="${DOMAIN:-book.8hostel.com}"
OUT="${1:-site}"
rm -rf "$OUT.new"; mkdir -p "$OUT.new/assets" "$OUT.new/staylock"
for f in index.html assets/staylo-logo.svg assets/staylo-icon-192.png assets/staylo-icon-512.png site.html book.html checkin.html howto.html short.html short-qr.html review.html manage.html assets/8hostel-logo-email.png assets/contact-rule.js assets/vision-check.js assets/pay-list.js assets/8-icon-64.png assets/8-icon-192.png assets/8-icon-512.png ../staylock/guest.html ../staylock/guest-sw.js ../staylock/guest.webmanifest ../staylock/guest-icon-192.png ../staylock/guest-icon-512.png ../staylock/admin.html ../staylock/staff.html ../staylock/staff.webmanifest ../staylock/staylock-logo.svg ../staylock/staylock-icon-192.png ../staylock/staylock-icon-512.png ../staylock/doors-setup.html; do
  q=""; case "$SRC" in http*) q="?$(date +%s)";; esac; curl -fsSL --retry 3 "$SRC/$f$q" -o "$OUT.new/${f#../}"
done
# The apps for download from this site (book.8hostel.com/app/...), copied from the latest build.
mkdir -p "$OUT.new/app"
for a in StayLock-Key.apk StayLock-admin.apk; do
  curl -fsSL --retry 3 "https://github.com/freeboarddraftsurvey/freeboarddraftsurvey.github.io/releases/latest/download/$a" -o "$OUT.new/app/$a" || rm -f "$OUT.new/app/$a"
done
# The guest key page lives at /staylock/ here too; its link back to the booking page goes to the root.
sed -i 's#\.\./staylo/#../#g' "$OUT.new"/staylock/*.html
# Staylo (the PMS for staff) at book.8hostel.com/staylo.html; the home page is the hostel website
mv "$OUT.new/index.html" "$OUT.new/staylo.html"
cp "$OUT.new/site.html" "$OUT.new/index.html"
cat > "$OUT.new/sitemap.xml" <<XML
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url><loc>https://$DOMAIN/</loc><changefreq>weekly</changefreq><priority>1.0</priority></url>
  <url><loc>https://$DOMAIN/book.html</loc><changefreq>daily</changefreq><priority>0.8</priority></url>
</urlset>
XML
printf 'User-agent: *\nAllow: /\nDisallow: /staylo.html\nSitemap: https://%s/sitemap.xml\n' "$DOMAIN" > "$OUT.new/robots.txt"
echo "$DOMAIN" > "$OUT.new/CNAME"
touch "$OUT.new/.nojekyll"
rm -rf "$OUT"; mv "$OUT.new" "$OUT"
