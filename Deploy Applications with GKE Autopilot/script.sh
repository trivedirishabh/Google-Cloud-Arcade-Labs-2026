mkdir -p ~/voting-demo
gcloud storage cp gs://qwiklabs-gcp-04-30a36b6a1d7d-assets/voting-demo.tar.gz ~/voting-demo/
tar -xzf ~/voting-demo/voting-demo.tar.gz -C ~/voting-demo

cd ~/voting-demo/v2
ls kubernetes src

gcloud config set compute/region us-east1
gcloud container clusters get-credentials dev-cluster --region us-east1

cd ~/voting-demo/v2
export REPO=us-east1-docker.pkg.dev/qwiklabs-gcp-04-30a36b6a1d7d/voting-app

gcloud builds submit src/web --tag="${REPO}/web:v1"
gcloud builds submit src/vote --tag="${REPO}/vote:v1"

sed -i "s|gcr.io/voting-app/web|${REPO}/web:v1|g" kubernetes/web.yaml
sed -i "s|gcr.io/voting-app/vote|${REPO}/vote:v1|g" kubernetes/vote.yaml

kubectl apply -f kubernetes/
kubectl rollout status deployment/database --timeout=5m
kubectl rollout status deployment/vote --timeout=5m
kubectl rollout status deployment/web --timeout=5m

EXTERNAL_IP=$(kubectl get svc web-external -o jsonpath='{.status.loadBalancer.ingress[0].ip}')
echo "http://${EXTERNAL_IP}"

echo " wait before deletion"
read input

cd ~/voting-demo/v2
kubectl delete -f kubernetes/