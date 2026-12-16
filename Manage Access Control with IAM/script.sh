#!/bin/bash
PROJECT_ID=$(gcloud config get-value project)
BUCKET_NAME="${PROJECT_ID}"

gcloud storage buckets create gs://${BUCKET_NAME} \
    --location=US \
    --default-storage-class=STANDARD \
    --uniform-bucket-level-access \
    --public-access-prevention

cat > sample.txt << EOF
This is a sample file.

EOF
gcloud storage cp sample.txt gs://${BUCKET_NAME}/

gcloud projects remove-iam-policy-binding $(gcloud config get-value project) \
    --member="user:student-03-0acaf9ed7689@qwiklabs.net" \
    --role="roles/viewer"

echo " Check task in skills lab before moving forward"
read move

gcloud projects add-iam-policy-binding $(gcloud config get-value project) \
    --member="user:student-03-0acaf9ed7689@qwiklabs.net" \
    --role="roles/storage.objectViewer"