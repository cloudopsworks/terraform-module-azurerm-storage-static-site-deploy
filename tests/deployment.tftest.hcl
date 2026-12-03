##
# (c) 2021-2026
#     Cloud Ops Works LLC - https://cloudops.works/
#     Find us on:
#       GitHub: https://github.com/cloudopsworks
#     Distributed Under Apache v2.0 License

mock_provider "azurerm" {}

run "static_site" {
  command = plan

  variables {
    release_name = "example-release"
    settings = {
      storage_account_name = "examplesite"
      storage_account_id   = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/deploy-rg/providers/Microsoft.Storage/storageAccounts/examplesite"
    }
    artifact = { static_dir = abspath("tests/fixtures/site") }
  }

  assert {
    condition     = toset(keys(azurerm_storage_blob.asset)) == toset(["index.html", "assets/script.js"])
    error_message = "The managed asset inventory must preserve paths."
  }

  assert {
    condition     = azurerm_storage_blob.asset["assets/script.js"].content_type == "text/javascript" && azurerm_storage_blob.asset["assets/script.js"].storage_container_name == "$web"
    error_message = "Site files must have the correct MIME type in the web container."
  }
}

run "static_missing_directory" {
  command = plan

  variables {
    release_name = "example-release"
    settings = {
      storage_account_name = "examplesite"
      storage_account_id   = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/deploy-rg/providers/Microsoft.Storage/storageAccounts/examplesite"
    }
  }

  expect_failures = [azurerm_storage_account_static_website.this]
}

run "static_site_named_account" {
  command = plan

  variables {
    release_name = "example-release"
    settings = {
      storage_account_name = "examplesite"
      resource_group       = "deploy-rg"
    }
    artifact = { static_dir = abspath("tests/fixtures/site") }
  }

  override_data {
    target = data.azurerm_resources.storage
    values = { resources = [{ id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/deploy-rg/providers/Microsoft.Storage/storageAccounts/examplesite", name = "examplesite", resource_group_name = "deploy-rg", type = "Microsoft.Storage/storageAccounts", location = "eastus", tags = {} }] }
  }

  assert {
    condition     = data.azurerm_resources.storage[0].resource_group_name == "deploy-rg" && data.azurerm_resources.storage[0].name == "examplesite" && azurerm_storage_account_static_website.this.storage_account_id == "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/deploy-rg/providers/Microsoft.Storage/storageAccounts/examplesite" && azurerm_storage_blob.asset["index.html"].storage_account_name == "examplesite"
    error_message = "Use the same scoped account for website configuration and content."
  }
}

run "static_site_id_only" {
  command = plan

  variables {
    release_name = "example-release"
    settings = {

      storage_account_id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/deploy-rg/providers/Microsoft.Storage/storageAccounts/examplesite"
    }
    artifact = { static_dir = abspath("tests/fixtures/site") }
  }

  assert {
    condition     = length(data.azurerm_resources.storage) == 0 && azurerm_storage_blob.asset["index.html"].storage_account_name == "examplesite"
    error_message = "Use the account name derived from the ARM ID without an Azure lookup."
  }
}

run "static_site_rejects_missing_account" {
  command = plan

  variables {
    release_name = "example-release"
    settings = {
      storage_account_name = "examplesite"
      resource_group       = "deploy-rg"
    }
    artifact = { static_dir = abspath("tests/fixtures/site") }
  }

  override_data {
    target = data.azurerm_resources.storage
    values = { resources = [] }
  }

  expect_failures = [data.azurerm_resources.storage]
}

run "static_site_rejects_ambiguous_account" {
  command = plan

  variables {
    release_name = "example-release"
    settings = {
      storage_account_name = "examplesite"
      resource_group       = "deploy-rg"
    }
    artifact = { static_dir = abspath("tests/fixtures/site") }
  }

  override_data {
    target = data.azurerm_resources.storage
    values = { resources = [
      { id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/deploy-rg/providers/Microsoft.Storage/storageAccounts/examplesite", name = "examplesite", resource_group_name = "deploy-rg", type = "Microsoft.Storage/storageAccounts", location = "eastus", tags = {} },
      { id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/other-rg/providers/Microsoft.Storage/storageAccounts/examplesite", name = "examplesite", resource_group_name = "other-rg", type = "Microsoft.Storage/storageAccounts", location = "eastus", tags = {} },
    ] }
  }

  expect_failures = [data.azurerm_resources.storage]
}
