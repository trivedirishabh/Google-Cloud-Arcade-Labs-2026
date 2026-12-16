python3 -m venv venv

source venv/bin/activate
pip install --upgrade google-cloud-pubsub
git clone https://github.com/googleapis/python-pubsub.git

cd python-pubsub/samples/snippets

python publisher.py $GOOGLE_CLOUD_PROJECT create MyTopic

python subscriber.py $GOOGLE_CLOUD_PROJECT create MyTopic MySub

gcloud pubsub topics publish MyTopic --message "Hello"

gcloud pubsub topics publish MyTopic --message "Publisher's name is Adam"

gcloud pubsub topics publish MyTopic --message "Publisher likes to eat Pizza"

gcloud pubsub topics publish MyTopic --message "Publisher thinks Pub/Sub is awesome"


