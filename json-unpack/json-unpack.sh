#!/bin/sh
input=""
output=""
sv_type=""
if_json="False"
invalid_files=0                             

exit_abnormal() {                         
  echo "hw2.sh -i INPUT -o OUTPUT [-c csv|tsv] [-j]
Available Options:
-i: Input file to be decoded
-o: Output directory
-c csv|tsv: Output files.[ct]sv
-j: Output info.json" 1>&2
  exit 1
}
while getopts "i:o:c:j" op; do         
  case "${op}" in                    
    i)                                    
      input=${OPTARG}                      
      ;;
    o)                                    
      output=${OPTARG}    
      ;;
	c)
	  sv_type=${OPTARG}
	  ;;
	j)
	  if_json="True"
	  ;;
    :)                                    
      echo "Error: -${OPTARG} requires an argument."
      exit_abnormal                       
      ;;
    *)                                   
      exit_abnormal                      
      ;;
  esac
done
if [ "$input" = "" ] || [ "$output" = "" ]; then               
	exit_abnormal  
elif ! [ -e "$input" ]; then
	exit_abnormal
else         
	n=$(jq ".files|length" "$input")
	for i in $(seq "$n"); do
		name=$(jq ".files[$i-1].name" "$input" | tr -d "\"")
		output_dir_path="$output/$(dirname $name)"
		mkdir -p "$output_dir_path"
		jq ".files[$i-1].data" "$input" | tr -d "\"" | base64 -d > "$output/$name"
		md5=$(jq ".files[$i-1].hash.md5" "$input" | tr -d "\"")
		tmp=".files[$i-1]"
		tmp="${tmp}.hash.\"sha-1\""
		sha1=$(jq "$tmp" "$input" | tr -d "\"")
		md5_checksum=$(md5sum "$output/$name" | cut -d" " -f1)
		sha1_checksum=$(sha1sum "$output/$name" | cut -d" " -f1)
		if [ "$md5_checksum" != "$md5" ] || [ "$sha1_checksum" != "$sha1" ]; then
			invalid_files=$((invalid_files+1))
		fi
	done
	if [ "$sv_type" = "csv" ]; then
		echo 'filename,size,md5,sha1' > "$output/files.csv"
		for i in $(seq "$n"); do
			filename=$(jq ".files[$i-1].name" "$input" | tr -d "\"")
			size=$(stat -f %z "$output/$filename")
			md5=$(jq ".files[$i-1].hash.md5" "$input" | tr -d "\"")
			tmp=".files[$i-1]"
			tmp="${tmp}.hash.\"sha-1\""
			sha1=$(jq "$tmp" "$input" | tr -d "\"")
			echo "$filename,$size,$md5,$sha1" >> "$output/files.csv"		
		done
	elif [ "$sv_type" = "tsv" ]; then
		echo -e "filename\tsize\tmd5\tsha1" > "$output/files.tsv"
		for i in $(seq "$n"); do
			filename=$(jq ".files[$i-1].name" "$input" | tr -d "\"")
			size=$(stat -f %z "$output/$filename")
			md5=$(jq ".files[$i-1].hash.md5" "$input" | tr -d "\"")
			tmp=".files[$i-1]"
			tmp="${tmp}.hash.\"sha-1\""
			sha1=$(jq "$tmp" "$input" | tr -d "\"")
			echo -e "$filename\t$size\t$md5\t$sha1" >> "$output/files.tsv"
		done
	elif ! [ "$sv_type" = "" ]; then
		exit_abnormal
	fi
	if [ "$if_json" = "True" ]; then
		name=$(jq ".name" "$input")
		author=$(jq ".author" "$input")
		date=$(jq ".date" "$input")
		date=$(TZ=Asia/Taipei date -Iseconds -r "$date")
		echo "{\"name\": $name,\"author\": $author,\"date\": \"$date\"}" > "$output/info.json"
	fi
fi



exit "$invalid_files"                                  
