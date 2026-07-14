#!/bin/bash
set -e

# Auto-detect Project ID from gcloud if not set
if [ -z "$PROJECT_ID" ]; then
    PROJECT_ID=$(gcloud config get-value project 2>/dev/null)
fi

# Prompt for Project ID if not set, or confirm auto-detected project
if [ -z "$PROJECT_ID" ]; then
    read -p "Enter Google Cloud Project ID: " PROJECT_ID < /dev/tty
else
    read -p "Use auto-detected Project ID '$PROJECT_ID'? [Y/n]: " CONFIRM < /dev/tty
    if [[ "$CONFIRM" =~ ^[Nn] ]]; then
        read -p "Enter Google Cloud Project ID: " PROJECT_ID < /dev/tty
    fi
fi

if [ -z "$PROJECT_ID" ]; then
    echo "Error: Project ID is required."
    exit 1
fi

echo "Setting active project to $PROJECT_ID..."
gcloud config set project "$PROJECT_ID"

echo "Creating Custom Role 'SelaGuardScannerRole'..."
gcloud iam roles create SelaGuardScannerRole \
    --project="$PROJECT_ID" \
    --title="Sela Guard Security Scanner Role" \
    --description="Fine-grained read permissions for Sela Guard compliance scanning" \
    --stage=GA \
    --permissions="resourcemanager.projects.get,\
resourcemanager.projects.getIamPolicy,\
compute.instances.list,\
compute.instances.get,\
compute.firewalls.list,\
compute.networks.list,\
compute.subnetworks.list,\
compute.disks.list,\
compute.addresses.list,\
compute.backendServices.list,\
compute.backendServices.get,\
compute.regionBackendServices.list,\
compute.regionBackendServices.get,\
compute.urlMaps.list,\
compute.regionUrlMaps.list,\
compute.targetHttpProxies.list,\
compute.targetHttpsProxies.list,\
compute.forwardingRules.list,\
compute.zones.list,\
compute.regions.list,\
compute.projects.get,\
compute.machineTypes.list,\
iam.serviceAccounts.list,\
iam.serviceAccountKeys.list,\
iam.roles.list,\
storage.buckets.list,\
storage.buckets.get,\
storage.buckets.getIamPolicy,\
storage.hmacKeys.list,\
cloudsql.instances.list,\
cloudsql.instances.get,\
cloudsql.users.list,\
cloudkms.keyRings.list,\
cloudkms.cryptoKeys.list,\
cloudkms.cryptoKeys.getIamPolicy,\
cloudkms.locations.list,\
logging.sinks.list,\
logging.sinks.get,\
logging.logMetrics.list,\
logging.logMetrics.get,\
run.services.list,\
run.services.get,\
run.services.getIamPolicy,\
run.locations.list,\
cloudfunctions.functions.list,\
cloudfunctions.functions.get,\
cloudfunctions.functions.getIamPolicy,\
cloudfunctions.locations.list,\
container.clusters.list,\
container.clusters.get,\
dns.managedZones.list,\
dns.managedZones.get,\
dns.policies.list,\
serviceusage.services.list,\
serviceusage.services.get,\
apikeys.keys.list,\
apikeys.keys.get,\
alloydb.clusters.list,\
alloydb.instances.list,\
alloydb.locations.list,\
bigquery.datasets.get,\
bigquery.tables.get,\
bigquery.tables.list,\
dataproc.clusters.list,\
essentialcontacts.contacts.list,\
monitoring.timeSeries.list,\
modelarmor.templates.list,\
modelarmor.templates.get,\
modelarmor.locations.list"

echo "Binding Custom Role to Sela Guard service account..."
gcloud projects add-iam-policy-binding "$PROJECT_ID" \
    --member="serviceAccount:gcp-audit-bot@sela-india-sandbox.iam.gserviceaccount.com" \
    --role="projects/$PROJECT_ID/roles/SelaGuardScannerRole"

echo "GCP Onboarding complete!"
