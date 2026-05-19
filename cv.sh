cv () {
	local input="$1"
	[[ -f "$input" ]] || {
		echo "File not found"
		return 1
	}
	local max_size=$((10 * 1024 * 1024))
	local base="${input%.wav}"
	local output="${base}.mp3"
	for q in {1..9}
	do
		echo
		echo "▶ Encoding with quality q=$q"
		ffmpeg -y -i "$input" -codec:a libmp3lame -q:a "$q" -stats -loglevel error "$output"
		local size
		size=$(stat -c %s "$output" 2>/dev/null || stat -f %z "$output")
		printf "   Output size: %.2f MB\n" "$(echo "$size / 1048576" | bc -l)"
		if (( size <= max_size ))
		then
			echo "✔ Success: file is under 10 MB (q=$q)"
			return 0
		fi
	done
	echo "✖ Could not reach 10 MB even at lowest quality"
	return 1
}
