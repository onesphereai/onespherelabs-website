#!/usr/bin/env bash
# Copy the public site to S3 and clear the CloudFront cache.
# Usage: S3_BUCKET=... CLOUDFRONT_DISTRIBUTION_ID=... scripts/deploy.sh [--preview]
set -euo pipefail
cd "$(dirname "$0")/.."

# Only these paths are ever deployed, so documents and scripts stay private.
public=(./*.html products css js img brand favicon.ico logo.png robots.txt sitemap.xml)

site=$(mktemp -d)
trap 'rm -rf "$site"' EXIT
cp -R "${public[@]}" "$site/"

# Browsers always check for a new version. CloudFront keeps files until the
# cache is cleared below.
sync=(aws s3 sync "$site" "s3://$S3_BUCKET" --cache-control 'public, max-age=0, s-maxage=31536000')

if [[ ${1:-} == --preview ]]; then
  "${sync[@]}" --delete --dryrun
  exit 0
fi

# Upload everything before removing old files, so no page loses its styles
# or images part-way through.
"${sync[@]}"
aws s3 cp "$site/brand/icons/site.webmanifest" "s3://$S3_BUCKET/brand/icons/site.webmanifest" \
  --content-type application/manifest+json --cache-control 'public, max-age=0, s-maxage=31536000'
"${sync[@]}" --delete --size-only

id=$(aws cloudfront create-invalidation --distribution-id "$CLOUDFRONT_DISTRIBUTION_ID" --paths '/*' \
  --query Invalidation.Id --output text)
aws cloudfront wait invalidation-completed --distribution-id "$CLOUDFRONT_DISTRIBUTION_ID" --id "$id"
echo "Deployed. CloudFront cache cleared ($id)."
