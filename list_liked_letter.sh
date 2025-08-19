#!/usr/bin/env bash

LETTER=$1
# The file that the ytmusic python library fetches
FETCHED_JSON=query_yt_playlist/output/liked_songs.json
# A stripped down json file
COMPACT_INPUTFILE=liked_songs_compact.json

if [[ -z "$LETTER" ]]; then
    LETTER=a
fi
LETTER=$(expr substr ${LETTER,,} 1 1)

# Generate the liked_songs_compact if it doesn't exist yet
if ! [[ -e "$COMPACT_INPUTFILE" ]] ; then
    cat "$FETCHED_JSON" \
        | jq '[ .tracks[]
                | { title,
                    id: .videoId,
                    url: "https://music.youtube.com/watch?v=" + .videoId,
                    artists: [.artists[].name]
                  }
              ]' > "$liked_songs_compact"
fi


cat "$COMPACT_INPUTFILE" \
    | jq '[ .[] | select(.title | ascii_downcase | test("(^'$LETTER'.*)|(- '$LETTER'.*)"))
                | { "title": .title,
                    "artist": .artists[0],
                    "link": "https://youtube.com/watch?v=" + .id
                  } ]'


