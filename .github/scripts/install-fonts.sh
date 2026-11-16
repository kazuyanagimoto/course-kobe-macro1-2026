#!/usr/bin/env bash
# Install the fonts the Typst PDF needs on a Linux CI runner.
#
#   Fonts go to ~/.local/share/fonts, so no sudo or apt is needed.
#
# Only the Japanese fonts are installed here. The code font (Fira Code) comes
# from _brand.yml: Quarto downloads it from Google Fonts during the render.
set -euo pipefail

# CJK: "Noto Serif JP" / "Noto Sans JP" (see _quarto.yml). Take the static
# Japanese-subset OTFs from the official noto-cjk releases (~60 MB) rather than
# apt's fonts-noto-cjk, which ships every CJK language. Google Fonts only ships
# variable fonts, from which Typst cannot pick weights.
dir="$HOME/.local/share/fonts/NotoJP"
tmp=$(mktemp -d)
mkdir -p "$dir"
curl -fsSL -o "$tmp/serif.zip" \
  https://github.com/notofonts/noto-cjk/releases/download/Serif2.003/12_NotoSerifJP.zip
curl -fsSL -o "$tmp/sans.zip" \
  https://github.com/notofonts/noto-cjk/releases/download/Sans2.004/16_NotoSansJP.zip
unzip -q -o -j "$tmp/serif.zip" '*.otf' -d "$dir"
unzip -q -o -j "$tmp/sans.zip" '*.otf' -d "$dir"
rm -rf "$tmp"

fc-cache -f > /dev/null
fc-list : family | tr ',' '\n' | grep -iE 'noto (serif|sans) jp' | sort -u
