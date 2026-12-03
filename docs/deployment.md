# Azure Storage Static Website Deployment

## Blueprint deployment

Copy `inputs-AZURE-STATIC-ENV.yaml` into the environment's application configuration. The existing provider-specific Blueprint job selects this module and supplies `release_name`, `settings`, and the prepared `artifact`.

Pin the repository root, for example `git::https://github.com/cloudopsworks/terraform-module-azurerm-storage-static-site-deploy.git?ref=<approved-release>`. Use the existing target directory, backend key, release identity, and provider configuration when switching from the earlier application-deploy repository. This source move does not add a Terraform module nesting level or rename existing resources.

The caller must stage absolute application artifact paths, configure the backend and providers, and give the deployment identity only the needed permissions. Do not commit credentials or sensitive settings.

## Prerequisites and ownership

Use `storage_account_name` and `resource_group` to look up the dedicated storage account. Alternatively use a full `storage_account_id`; with an ID the account name is derived automatically, and any explicit name must match. Name lookup requires read access to ARM resource metadata in the selected group but does not list storage account keys.

Static Website enables the native Azure Storage website and manages all files from the prepared directory as individual blobs in `$web`. Files removed from the build are removed on the next apply. The deployment principal needs permission for the account-level website configuration and the Blob data plane. Do not point at an existing `$web` with content you don't want this stack to own. Static assets on this endpoint are public; do not include secrets. A CDN, custom domain, or authenticated site belongs outside this module.

## Standalone Terragrunt

Blueprint consumers should not scaffold a second deployment. To generate a separate Terragrunt unit in an existing platform hierarchy, run:

```sh
terragrunt scaffold 'github.com/cloudopsworks/terraform-module-azurerm-storage-static-site-deploy?ref=<approved-release>'
```
