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
