#!/bin/bash
BUCKET_NAME="qwiklabs-gcp-01-ce7f9b435c5d"
gcloud storage buckets create gs://${BUCKET_NAME}
gcloud storage cp -r gs://spls/gsp087/* gs://${BUCKET_NAME}
gcloud compute instance-templates create autoscaling-instance01 \
    --machine-type=e2-medium \
    --metadata=startup-script-url=gs://${BUCKET_NAME}/startup.sh,gcs-bucket=gs://${BUCKET_NAME}


gcloud compute instance-groups managed create autoscaling-instance-group-1 \
    --template=autoscaling-instance01 \
    --zone=us-west1-b \
    --size=1

gcloud compute instance-groups managed set-autoscaling autoscaling-instance-group-1 \
    --zone=us-west1-b \
    --mode=on \
    --min-num-replicas=1 \
    --max-num-replicas=3 \
    --update-stackdriver-metric=custom.googleapis.com/appdemo_queue_depth_01 \
    --stackdriver-metric-utilization-target=150 \
    --stackdriver-metric-utilization-target-type=gauge

