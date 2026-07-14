#!/bin/bash
set -e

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

echo "Creating App Registration / Service Principal with Reader access..."
az ad sp create-for-rbac \
  --name "SelaGuardScanner" \
  --role "Reader" \
  --scopes "/subscriptions/$SUBSCRIPTION_ID"

echo "Azure Onboarding complete! Please copy the credentials output above and configure Sela Guard."
