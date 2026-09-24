#!/bin/bash
set -e

# Sela Guard's multi-tenant app registration (SelaGuardPlatform).
# This is a public identifier, not a secret.
SELAGUARD_CLIENT_ID="53b53a0b-d36b-497b-b5e9-665df1b2e015"

# Auto-detect Subscription ID from az CLI if not set
if [ -z "$SUBSCRIPTION_ID" ]; then
    SUBSCRIPTION_ID=$(az account show --query id -o tsv 2>/dev/null)
fi

# Prompt for Subscription ID if not set, or confirm auto-detected subscription
if [ -z "$SUBSCRIPTION_ID" ]; then
    read -p "Enter Microsoft Azure Subscription ID: " SUBSCRIPTION_ID < /dev/tty
else
    read -p "Use auto-detected Subscription ID '$SUBSCRIPTION_ID'? [Y/n]: " CONFIRM < /dev/tty
    if [[ "$CONFIRM" =~ ^[Nn] ]]; then
        read -p "Enter Microsoft Azure Subscription ID: " SUBSCRIPTION_ID < /dev/tty
    fi
fi

if [ -z "$SUBSCRIPTION_ID" ]; then
    echo "Error: Subscription ID is required."
    exit 1
fi

echo "Setting active Azure subscription to $SUBSCRIPTION_ID..."
az account set --subscription "$SUBSCRIPTION_ID"

# Add Sela Guard to this tenant (creates its service principal).
# Requires an Entra role that can add enterprise applications, e.g.
# Application Administrator or Global Administrator.
if az ad sp show --id "$SELAGUARD_CLIENT_ID" >/dev/null 2>&1; then
    echo "Sela Guard is already added to this tenant."
else
    echo "Adding Sela Guard to your tenant..."
    if ! SP_ERR=$(az ad sp create --id "$SELAGUARD_CLIENT_ID" 2>&1 >/dev/null); then
        echo "$SP_ERR"
        echo ""
        echo "Could not add Sela Guard to your tenant. This step needs one of these Entra roles:"
        echo "  Cloud Application Administrator, Application Administrator or Global Administrator."
        echo "Ask an admin in your tenant to run this script, or to run:"
        echo "  az ad sp create --id $SELAGUARD_CLIENT_ID"
        exit 1
    fi
fi

# Grant read-only access to the subscription.
# Requires Owner or User Access Administrator on the subscription.
echo "Granting Sela Guard Reader access on subscription $SUBSCRIPTION_ID..."
if ! RA_ERR=$(az role assignment create \
  --assignee "$SELAGUARD_CLIENT_ID" \
  --role "Reader" \
  --scope "/subscriptions/$SUBSCRIPTION_ID" 2>&1 >/dev/null); then
    echo "$RA_ERR"
    echo ""
    echo "Could not grant Reader. This step needs Owner or User Access Administrator"
    echo "on subscription $SUBSCRIPTION_ID."
    exit 1
fi

echo ""
echo "Azure onboarding complete. No credentials to copy."
echo "Open Sela Guard and run an Azure audit on subscription: $SUBSCRIPTION_ID"
