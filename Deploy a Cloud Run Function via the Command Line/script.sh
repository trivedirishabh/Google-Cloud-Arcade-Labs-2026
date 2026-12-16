gcloud config set run/region us-east4
mkdir gcf_hello_world && cd $_

cat > index.js << EOF
const functions = require('@google-cloud/functions-framework');

// Register a CloudEvent callback with the Functions Framework that will
// be executed when the Pub/Sub trigger topic receives a message.
functions.cloudEvent('helloPubSub', cloudEvent => {
  // The Pub/Sub message is passed as the CloudEvent's data payload.
  const base64name = cloudEvent.data.message.data;

  const name = base64name
    ? Buffer.from(base64name, 'base64').toString()
    : 'World';

  console.log(`Hello, ${name}!`);
});
EOF
cat > package.json << EOF
{
  "name": "gcf_hello_world",
  "version": "1.0.0",
  "main": "index.js",
  "scripts": {
    "start": "node index.js",
    "test": "echo \"Error: no test specified\" && exit 1"
  },
  "dependencies": {
    "@google-cloud/functions-framework": "^3.0.0"
  }
}
EOF
npm install

gcloud functions deploy nodejs-pubsub-function \
  --gen2 \
  --runtime=nodejs22 \
  --region=us-east4 \
  --source=. \
  --entry-point=helloPubSub \
  --trigger-topic cf-demo \
  --stage-bucket qwiklabs-gcp-02-4c960ee3f040-bucket \
  --service-account cloudfunctionsa@qwiklabs-gcp-02-4c960ee3f040.iam.gserviceaccount.com \
  --allow-unauthenticated

gcloud functions describe nodejs-pubsub-function \
  --region=us-east4

gcloud pubsub topics publish cf-demo --message="Cloud Function Gen2"

