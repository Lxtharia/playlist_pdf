
liked_songs.pdf: liked_songs.typ
	typst compile $< $@

.ONESHELL:
liked_songs_compact.json: ./query_yt_playlist/output/liked_songs.json
	# Picks specific fields to reduce the data a bit
	cat $< | jq '[ .tracks[] | {
					title,
					thumbnail: .thumbnails[0].url,
					id: .videoId,
					url: "https://music.youtube.com/watch?v=" + .videoId,
					artists: [.artists[].name]
				}
			  ]' > $@

.PHONY: thumbs
thumbs: liked_songs.typ
	# Scans the typst document and returns a list of all urls and their destinations thanks to the prequery package
	# jq then transforms it to a curl command, one per line, zero delimited
	# which is then executed by xargs
	typst query $< '<web-resource>' --field value --input prequery-fallback=true \
		| jq -c --raw-output0 '.[] | "curl --skip-existing \"" + .url + "\" -o \"" + .path + "\""' \
		| xargs -0 -i{} bash -c '{}'

letter: liked_songs_compact.json
	typst compile --input letter=$(LETTER) liked_songs.typ letters/songs_with_letter_$(LETTER).pdf


.ONESHELL:
allletters: letters/
	for c in a b c d e f g h i j k l m n o p q r s t u v w x y z ; do
		echo "Creating pdf for letter $$c"		
		LETTER=$$c make letter
	done


