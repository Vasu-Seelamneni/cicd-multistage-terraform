#!/usr/bin/env bash
set -euo pipefail

# Stop Git Bash on Windows from rewriting "/subscriptions/..." into a file path.
export MSYS_NO_PATHCONV=1

resource_group="${TF_STATE_RESOURCE_GROUP:-stgrg}"
location="${TF_STATE_LOCATION:-canadacentral}"
storage_account="${TF_STATE_STORAGE_ACCOUNT:-stgrgvs}"
container="${TF_STATE_CONTAINER:-devtfstate}"
subscription_id="${AZURE_SUBSCRIPTION_ID:-}"

if ! command -v az >/dev/null 2>&1; then
  echo "Azure CLI (az) is required. Install it before running this script." >&2
  exit 1
fi

if ! az account show --output none >/dev/null 2>&1; then
  echo "Not logged in to Azure. Run 'az login' first." >&2
  exit 1
fi

if [[ -n "$subscription_id" ]]; then
  az account set --subscription "$subscription_id"
fi

az group create \
  --name "$resource_group" \
  --location "$location" \
  --output none

az storage account create \
  --name "$storage_account" \
  --resource-group "$resource_group" \
  --location "$location" \
  --sku Standard_LRS \
  --kind StorageV2 \
  --https-only true \
  --min-tls-version TLS1_2 \
  --allow-blob-public-access false \
  --output none

storage_account_id="$(az storage account show \
  --name "$storage_account" \
  --resource-group "$resource_group" \
  --query id \
  --output tsv)"

# Use the object ID: guest and personal accounts can't be looked up by email.
principal="$(az account show --query user.name --output tsv)"
account_type="$(az account show --query user.type --output tsv)"
if [[ "$account_type" == "servicePrincipal" ]]; then
  principal_type="ServicePrincipal"
  principal_id="$(az ad sp show --id "$principal" --query id --output tsv)"
else
  principal_type="User"
  principal_id="$(az ad signed-in-user show --query id --output tsv)"
fi
role_name="Storage Blob Data Contributor"

existing_assignment="$(az role assignment list \
  --assignee "$principal_id" \
  --role "$role_name" \
  --scope "$storage_account_id" \
  --include-inherited \
  --query "[0].id" \
  --output tsv)"

if [[ -z "$existing_assignment" ]]; then
  az role assignment create \
    --assignee-object-id "$principal_id" \
    --assignee-principal-type "$principal_type" \
    --role "$role_name" \
    --scope "$storage_account_id" \
    --output none

  printf 'Granted %s to %s on storage account %s\n' \
    "$role_name" "$principal" "$storage_account"
else
  printf '%s already granted to %s on storage account %s\n' \
    "$role_name" "$principal" "$storage_account"
fi

# A new role assignment can take a few minutes to take effect, so retry.
max_attempts=20
for ((attempt = 1; attempt <= max_attempts; attempt++)); do
  if az storage container create \
    --name "$container" \
    --account-name "$storage_account" \
    --auth-mode login \
    --public-access off \
    --output none; then
    break
  fi

  if ((attempt == max_attempts)); then
    echo "Could not create container $container after $max_attempts attempts. See the error above." >&2
    exit 1
  fi

  echo "Container not created yet (attempt $attempt/$max_attempts). Retrying in 15 seconds..." >&2
  sleep 15
done

printf 'Terraform backend ready: resource group %s, storage account %s, container %s\n' \
  "$resource_group" "$storage_account" "$container"
