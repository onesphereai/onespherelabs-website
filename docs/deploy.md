# Deploying the website

The site is hosted in the `onespherelabs-website-prod` bucket (`ap-southeast-2`), behind the CloudFront distribution `E2399YECC1V2JZ` (`d33w2pb8t9tsmz.cloudfront.net`).

To deploy, open **Actions > Deploy website > Run workflow** on `main`. Tick **Show what would change without deploying** to see the list of files first. Merging does not deploy.

To go back to an earlier version, revert the change on `main` and deploy again. Only the paths listed in `scripts/deploy.sh` are uploaded, so add new top-level files or folders there. Anything else in the bucket is removed.

GitHub signs in with a short-lived token through the role `onespherelabs-website-deploy`, which only this repository's `main` branch can use. No AWS keys are stored.

Deploying changes the live site straight away.

## History

The site moved here from the Amplify app `dub8fg1x2iiml` (`us-east-1`) on 30 December 2026. `infra/setup.sh` set up the bucket, role and function, and has already been run. The TXT records `_.onespherelabs.com.au` and `_www.onespherelabs.com.au` were only needed for the move, and can be deleted together with the Amplify app. Keep the certificate validation records in Route 53, because the certificate needs them to renew.
