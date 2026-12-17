from ytmusicapi import YTMusic, OAuthCredentials
from ytmusicapi.mixins.uploads import json


def load_client_secret() -> tuple[str, str]:
    with open("client_secret.json") as f:
        d = json.load(f)
        c_id = d["installed"]["client_id"]
        c_secret = d["installed"]["client_id"]
        return (c_id, c_secret)


def query_liked_songs(output: str):
    print("===== PlayListQuery =====")

    client_id, client_secret = load_client_secret()
    creds = OAuthCredentials(client_id=client_id, client_secret=client_secret)
    ytmusic = YTMusic("oauth.json", oauth_credentials=creds)

    liked_songs = ytmusic.get_liked_songs(limit=4000)
    with open(output, "w") as f:
        json.dump(liked_songs, f)


if __name__ == "__main__":
    query_liked_songs(output="output/liked_songs.json")
