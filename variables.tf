##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#     Distributed Under Apache v2.0 License

variable "release_name" {
  description = "Stable release name scoped to this Terraform state."
  type        = string
  validation {
    condition     = length(trimspace(var.release_name)) > 0
    error_message = "release_name must not be empty."
  }
}

variable "artifact" {
  description = "Prepared deployment inputs. Paths are absolute, and image references use a sha256 digest. Set destroy only for a destroy plan."
  type = object({
    image        = optional(string)
    package_path = optional(string)
    static_dir   = optional(string)
    openapi_path = optional(string)
    version      = optional(string)
    destroy      = optional(bool, false)
  })
  default = {}
}

variable "settings" {
  description = "Dedicated, existing public static-website storage account. No shared $web account."
  type = object({
    resource_group       = optional(string)
    storage_account_name = optional(string)
    storage_account_id   = optional(string)
    index_document       = optional(string, "index.html")
    error_404_document   = optional(string)
    cache_control        = optional(string, "max-age=300")
  })

  validation {
    condition     = var.settings.storage_account_id == null ? (can(regex("^[a-z0-9]{3,24}$", var.settings.storage_account_name)) && try(trimspace(var.settings.resource_group) != "", false)) : can(regex("(?i)^/subscriptions/[^/]+/resourceGroups/[^/]+/providers/Microsoft[.]Storage/storageAccounts/[^/]+$", var.settings.storage_account_id))
    error_message = "Set settings.storage_account_name and settings.resource_group, or a full settings.storage_account_id."
  }

  validation {
    condition     = var.settings.storage_account_id == null || var.settings.storage_account_name == null ? true : endswith(lower(var.settings.storage_account_id), "/storageaccounts/${lower(var.settings.storage_account_name)}")
    error_message = "storage_account_id and storage_account_name must identify the same account."
  }
}