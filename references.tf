##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#     Distributed Under Apache v2.0 License

# Read ARM metadata without calling the storage account's ListKeys operation.
data "azurerm_resources" "storage" {
  count = var.settings.storage_account_id == null && can(regex("^[a-z0-9]{3,24}$", var.settings.storage_account_name)) && try(trimspace(var.settings.resource_group) != "", false) ? 1 : 0

  name                = var.settings.storage_account_name
  resource_group_name = var.settings.resource_group
  type                = "Microsoft.Storage/storageAccounts"

  lifecycle {
    postcondition {
      condition     = length(self.resources) == 1
      error_message = "Expected exactly one storage account with the configured name in the configured resource group."
    }
  }
}

locals {
  storage_account_id   = var.settings.storage_account_id != null ? var.settings.storage_account_id : try(one(data.azurerm_resources.storage[0].resources).id, null)
  storage_account_name = var.settings.storage_account_name != null ? var.settings.storage_account_name : try(basename(var.settings.storage_account_id), null)
}
