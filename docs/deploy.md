# Deploying the website

The site is hosted in the `onespherelabs-website-prod` bucket (`ap-southeast-2`), behind the CloudFront distribution `E2399YECC1V2JZ` (`d33w2pb8t9tsmz.cloudfront.net`).

To deploy, open **Actions > Deploy website > Run workflow** on `main`. Tick **Show what would change without deploying** to see the list of files first. Merging does not deploy.

To go back to an earlier version, revert the change on `main` and deploy again. Only the paths listed in `scripts/deploy.sh` are uploaded, so add new top-level files or folders there. Anything else in the bucket is removed.

GitHub signs in with a short-lived token through the role `onespherelabs-website-deploy`, which only this repository's `main` branch can use. No AWS keys are stored.

## Moving the domain from Amplify

Until this is done, onespherelabs.com.au is served by the Amplify app `dub8fg1x2iiml` (`us-east-1`). The DNS records already point at the CloudFront distribution, and its certificate covers both names.

1. Run `infra/setup.sh` once.
2. Deploy, then check every page on https://d33w2pb8t9tsmz.cloudfront.net.
3. Prove ownership with two TXT records in the Route 53 zone, both with the value `"d33w2pb8t9tsmz.cloudfront.net"`: `_.onespherelabs.com.au` and `_www.onespherelabs.com.au`.
4. Move each name, starting with www. This is the step that changes the live site:

   ```sh
   for name in www.onespherelabs.com.au onespherelabs.com.au; do
     etag=$(aws cloudfront get-distribution --id E2399YECC1V2JZ --query ETag --output text)
     aws cloudfront update-domain-association --domain "$name" \
       --target-resource DistributionId=E2399YECC1V2JZ --if-match "$etag"
     aws cloudfront wait distribution-deployed --id E2399YECC1V2JZ
   done
   ```

   AWS documents this as moving a name while the old distribution stays on, so no outage is expected. If AWS refuses because Amplify manages the old distribution, the other way is to remove the domain from the Amplify app and then add both names to the distribution. The site is down between those two steps.
5. Check the live site, and that www goes to the main domain.
6. After a few days without problems, delete the two TXT records and the Amplify app.
