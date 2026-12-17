
# Collect your liked songs from youtube in pdf form

## Why?

I like to ask people about "their last song they listened to that starts with an 'm'!"
and inspired by this I wanted a way to sort the songs I stream by name.

And because the thumbnail is important to me, I wanted to display all songs in a pdf!

## Requirements

You need **Google API Access**:
1. Get a google developer account. I forgot how.
2. Go to https://console.cloud.google.com and create a new project (call it `My_YT_Project` or something)
3. Go to `APIs & Services > Enabled APIs & Services`
    - `+ Enable APIs and services` and enable the `Youtube Data API`
4. Go to [`APIs > Credentials`](https://console.cloud.google.com/apis/credentials)
    - Add new `OAuth` credentials:
    - Pick `TV` as the device type
    - Download the file into the `./query_yt_playlist/` folder and name it `client_secret.json`
5. Go to [Auth > Audience](https://console.cloud.google.com/auth/audience) and add your user mail to the test users
6. Run `uv run main.py` once inside the python script directory
    - Complete the authentication flow. If it asks for the code, its the same one as it displayed before (you can still see it in the CLI)
    - Press ENTER in the CLI and then you should be set and an `oauth.json` file should exist

## Usage

1. Clone this repo and `cd` into it
2. Run `make thumbs` to download all thumbnails into the `_thumbs` directory
3. Run `make` to create a single pdf with all songs listed
4. Run `LETTER=a make` to filter by song name (this tries to use the title of the video so it might not be really accurate)
5. Run `make allletters` to create a pdf for all 26 letters (change the Makefile if you only want to add more)

## Troubleshooting

- Run `uv lock --upgrade` to upgrade the dependencies. Chances are high that the library needs to be updated if the Google/Youtube API changed
