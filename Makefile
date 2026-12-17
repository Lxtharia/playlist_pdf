
COMPACT_FILE=./liked_songs_compact.json

liked_songs.pdf: liked_songs.typ
	typst compile $< $@

letter: ${COMPACT_FILE} liked_songs.typ
	typst compile --input letter=$(LETTER) liked_songs.typ letters/songs_with_letter_$(LETTER).pdf

.ONESHELL:
allletters: ${COMPACT_FILE} liked_songs.typ
	for c in a b c d e f g h i j k l m n o p q r s t u v w x y z ; do
		LETTER=$$c make letter
	done

.ONESHELL:
${COMPACT_FILE}: ./query_yt_playlist/output/liked_songs.json
	# Picks specific fields to reduce the data a bit
	cat $< | jq '[ .tracks[] | {
					title,
					thumbnail: .thumbnails[0].url,
					id: .videoId,
					url: "https://music.youtube.com/watch?v=" + .videoId,
					artists: [.artists[].name]
				}
			  ]' > $@

query_yt_playlist/output/liked_songs.json:
	make fetch

fetch:
	cd query_yt_playlist && uv run main.py


.PHONY: _thumbs
_thumbs: liked_songs.typ
	# Scans the typst document and returns a list of all urls and their destinations thanks to the prequery package
	# jq then transforms it to a curl command, one per line, zero delimited
	# which is then executed by xargs
	typst query $< '<web-resource>' --field value --input prequery-fallback=true \
		| jq -c --raw-output0 '.[] | "curl --skip-existing \"" + .url + "\" -o \"" + .path + "\""' \
		| xargs -0 -i{} bash -c '{}'


