#!/usr/bin/env bash
# Regenera as miniaturas (.thumbs/) e a galeria do README.md.
# Uso: nix shell nixpkgs#imagemagick nixpkgs#ffmpeg -c ./scripts/gallery.sh
set -euo pipefail
cd "$(dirname "$0")/.."
shopt -s nullglob

mkdir -p .thumbs
rm -f .thumbs/*.jpg

images=(*.png *.jpg)
videos=(*.mp4)

for f in "${images[@]}"; do
  magick "$f[0]" -resize 480x270^ -gravity center -extent 480x270 -quality 82 ".thumbs/${f%.*}.jpg"
done
for f in "${videos[@]}"; do
  ffmpeg -loglevel error -y -ss 2 -i "$f" -frames:v 1 \
    -vf "scale=480:270:force_original_aspect_ratio=increase,crop=480:270" -q:v 4 ".thumbs/${f%.*}.jpg"
done

# tabela de 3 colunas; vídeos marcados com ▶
table() {
  local cols=3 i=0 row="" f name
  printf '| | | |\n|:-:|:-:|:-:|\n'
  for f in "$@"; do
    name="${f%.*}"
    row+="| [![${name}](.thumbs/${name}.jpg)](${f})<br><sub>${name}</sub> "
    i=$((i + 1))
    if (( i % cols == 0 )); then printf '%s|\n' "$row"; row=""; fi
  done
  if [[ -n "$row" ]]; then
    while (( i % cols != 0 )); do row+="| "; i=$((i + 1)); done
    printf '%s|\n' "$row"
  fi
}

sorted_images=$(printf '%s\n' "${images[@]}" | sort)
mapfile -t sorted_images <<<"$sorted_images"

{
  cat <<EOF
# wallpapers

Os wallpapers que eu uso no desktop (NixOS + niri, trocados pelo Pulsar).
${#images[@]} imagens e ${#videos[@]} vídeos. Clique na miniatura para abrir o original.

## Imagens

EOF
  table "${sorted_images[@]}"
  cat <<EOF

## Vídeos ▶

EOF
  table "${videos[@]}"
  cat <<'EOF'

---

Nomes em inglês, minúsculas e kebab-case, descrevendo a cena (`train-among-cherry-blossoms.jpg`).
Depois de adicionar ou renomear um wallpaper, rode:

```bash
nix shell nixpkgs#imagemagick nixpkgs#ffmpeg -c ./scripts/gallery.sh
```
EOF
} >README.md
