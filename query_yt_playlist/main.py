import os

from ytmusicapi import YTMusic, OAuthCredentials
import ytmusicapi
from ytmusicapi.mixins.uploads import json


CLIENT_SECRET_FILE = "client_secret.json" 
BEARER_TOKEN_FILE = "oauth.json"

def load_client_secret() -> tuple[str, str]:
    with open(CLIENT_SECRET_FILE) as f:
        d = json.load(f)
        c_id = d["installed"]["client_id"]
        c_secret = d["installed"]["client_secret"]
        return (c_id, c_secret)

# Creates the oauth.json file
def authorize():
    client_id, client_secret = load_client_secret()
    return ytmusicapi.setup_oauth(
        client_id=client_id, client_secret=client_secret, filepath=BEARER_TOKEN_FILE, open_browser=True
    )

def query_liked_songs(output: str):
    print("===== PlayListQuery =====")

    client_id, client_secret = load_client_secret()
    creds = OAuthCredentials(client_id=client_id, client_secret=client_secret)
    ytmusic = YTMusic(BEARER_TOKEN_FILE, oauth_credentials=creds)

    liked_songs = ytmusic.get_liked_songs(limit=100)
    with open(output, "w") as f:
        json.dump(liked_songs, f)


if __name__ == "__main__":
    if not os.path.exists(BEARER_TOKEN_FILE):
        print(authorize())
    query_liked_songs(output="output/liked_songs.json")
