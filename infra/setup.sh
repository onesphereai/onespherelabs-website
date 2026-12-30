#!/usr/bin/env bash
# One-time setup for hosting on S3 and CloudFront. Does not touch the live
# domain. Needs jq, and an AWS sign-in with administrator access.
set -euo pipefail
cd "$(dirname "$0")"
bucket=onespherelabs-website-prod
distribution=E2399YECC1V2JZ
role=onespherelabs-website-deploy
function=onespherelabs-website-viewer-request

echo "Turning on versioning, so replaced or deleted files can be recovered"
aws s3api put-bucket-versioning --bucket "$bucket" --versioning-configuration Status=Enabled

echo "Creating the role that GitHub deploys with"
aws iam create-role --role-name "$role" --assume-role-policy-document file://trust-policy.json --query Role.Arn --output text
aws iam put-role-policy --role-name "$role" --policy-name deploy-website --policy-document file://deploy-policy.json

echo "Publishing the function that handles www and addresses without .html"
aws cloudfront create-function --name "$function" --function-code fileb://viewer-request.js \
  --function-config 'Comment=onespherelabs.com.au addresses,Runtime=cloudfront-js-2.0' > /dev/null
etag=$(aws cloudfront describe-function --name "$function" --query ETag --output text)
function_arn=$(aws cloudfront publish-function --name "$function" --if-match "$etag" \
  --query FunctionSummary.FunctionMetadata.FunctionARN --output text)

echo "Attaching it to the distribution, and returning a real 404 for missing pages"
config=$(aws cloudfront get-distribution-config --id "$distribution")
jq --arg arn "$function_arn" '.DistributionConfig
  | .DefaultCacheBehavior.FunctionAssociations = {Quantity: 1, Items: [{EventType: "viewer-request", FunctionARN: $arn}]}
  | .CustomErrorResponses = {Quantity: 1, Items: [{ErrorCode: 403, ResponsePagePath: "/404.html", ResponseCode: "404", ErrorCachingMinTTL: 10}]}
' <<< "$config" > /tmp/distribution-config.json
aws cloudfront update-distribution --id "$distribution" --if-match "$(jq -r .ETag <<< "$config")" \
  --distribution-config file:///tmp/distribution-config.json --query Distribution.Status --output text
aws cloudfront wait distribution-deployed --id "$distribution"
echo "Done"
