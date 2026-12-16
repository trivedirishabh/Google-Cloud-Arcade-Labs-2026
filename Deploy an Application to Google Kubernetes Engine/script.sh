#!/bin/sh

gcloud config set compute/region us-west1

gcloud config set compute/zone us-west1-b

gcloud container clusters create --machine-type=e2-medium --zone=us-west1-b lab-cluster
gcloud container clusters get-credentials lab-cluster

kubectl create deployment hello-server --image=gcr.io/google-samples/hello-app:1.0

kubectl expose deployment hello-server --type=LoadBalancer --port 8080

kubectl get service

echo "Hit Enter once other tasks are done"
read enter

gcloud container clusters delete lab-cluster