#!/bin/bash

gcloud config set compute/region us-west3

gcloud iam service-accounts create my-sa-123 --display-name "my service account"

gcloud projects add-iam-policy-binding $DEVSHELL_PROJECT_ID \
    --member serviceAccount:my-sa-123@$DEVSHELL_PROJECT_ID.iam.gserviceaccount.com \
    --role roles/storage.admin \
    --condition=None

gcloud iam service-accounts create bigquery-qwiklab

gcloud projects add-iam-policy-binding $DEVSHELL_PROJECT_ID \
    --member serviceAccount:bigquery-qwiklab@$DEVSHELL_PROJECT_ID.iam.gserviceaccount.com \
    --role roles/bigquery.dataViewer \
    --condition=None

gcloud projects add-iam-policy-binding $DEVSHELL_PROJECT_ID \
    --member serviceAccount:bigquery-qwiklab@$DEVSHELL_PROJECT_ID.iam.gserviceaccount.com \
    --role roles/bigquery.user \
    --condition=None

gcloud compute instances create bigquery-instance \
  --project=$(gcloud config get-value project) \
  --zone=us-west3-b \
  --machine-type=e2-medium \
  --image-family=debian-12 \
  --image-project=debian-cloud \
  --service-account=bigquery-qwiklab@$(gcloud config get-value project).iam.gserviceaccount.com \
  --scopes=https://www.googleapis.com/auth/bigquery


gcloud compute ssh bigquery-instance \
  --zone=us-west3-b \
  --command='
    set -e

    sudo apt-get update
    sudo apt-get install -y python3 python3-pip python3-venv git

    python3 -m venv myvenv
    source myvenv/bin/activate

    pip install --upgrade pip
    pip install google-cloud-bigquery pyarrow pandas db-dtypes

    PROJECT_ID=$(curl -s -H "Metadata-Flavor: Google" \
      http://metadata.google.internal/computeMetadata/v1/project/project-id)

    SERVICE_ACCOUNT=$(curl -s -H "Metadata-Flavor: Google" \
      http://metadata.google.internal/computeMetadata/v1/instance/service-accounts/default/email)

    cat > query.py <<EOF
from google.auth import compute_engine
from google.cloud import bigquery

credentials = compute_engine.Credentials(
    service_account_email="$SERVICE_ACCOUNT"
)

query = """
SELECT year, COUNT(1) as num_babies
FROM publicdata.samples.natality
WHERE year > 2000
GROUP BY year
"""

client = bigquery.Client(
    project="$PROJECT_ID",
    credentials=credentials
)

print(client.query(query).to_dataframe())
EOF

sed -i -e "s/YOUR_SERVICE_ACCOUNT/bigquery-qwiklab@$(gcloud config get-value project).iam.gserviceaccount.com/g" query.py

sed -i -e "s/YOUR_SERVICE_ACCOUNT/bigquery-qwiklab@$(gcloud config get-value project).iam.gserviceaccount.com/g" query.py


echo "Python environment and query.py created successfully."
python3 query.py
'
