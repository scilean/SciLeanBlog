#!/usr/bin/env bash
# Build one post and put its page into `_out/blog/<number>/`, where `<number>` is the name of the post's
# directory. That is the address of the post on the website, /blog/<number>/. The page gets its own copy
# of Verso's assets, so posts built with different versions of Verso never share a file.
#
#   scripts/build_post.sh posts/<post>             a post, into _out/blog/
#   scripts/build_post.sh posts/<post> --drafts    also a draft, into _out/drafts/. The website's
#                                                  preview shows drafts, its update never copies them.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
post=$(cd "$1" && pwd)
shift
number=$(basename "$post")
[[ $number =~ ^[0-9]{3}$ ]] || { echo "the directory of a post is its number, like 001: $post" >&2; exit 1; }
section=blog
[ "${1:-}" != --drafts ] || section=drafts

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
cd "$post"
lake build
# In the interpreter: a compiled generator would compile and link the native code of all imports.
lake lean BlogMain.lean -- --run BlogMain.lean --output "$tmp" "$@"

slugs=$(find "$tmp/blog" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' 2>/dev/null || true)
if [ "$(printf '%s' "$slugs" | grep -c .)" != 1 ]; then
  echo "expected the page of one post, found: ${slugs:-none} (a draft needs --drafts)" >&2
  exit 1
fi
slug=$slugs # Verso's own name for the page: the date and the title
[[ $slug =~ ^([0-9]+-[0-9]+-[0-9]+)- ]] || { echo "no date at the start of $slug" >&2; exit 1; }
date=${BASH_REMATCH[1]}

out=$root/_out/$section/$number
rm -rf "$out"
mkdir -p "$out"
cp -r "$tmp/blog/$slug/." "$out/"
# Verso's assets (`-verso-data/`, `-verso-docs.json`), only written when the post needs them.
for f in "$tmp"/-verso*; do
  [ ! -e "$f" ] || cp -r "$f" "$out/"
done
# The page has `<base href>` at the root of the site, so its links to the assets start at the root.
# A draft gets the links of a published post, so the website's preview can show it at its final URL.
sed -i -e "s#\"-verso-#\"blog/$number/-verso-#g" -e "s#'-verso-#'blog/$number/-verso-#g" "$out/index.html"
# The date of the post, for the blog index (scripts/blog_index.py of the website).
echo "$date" > "$out/.date"
if [ "$section" = drafts ]; then
  touch "$out/.draft"
else
  rm -rf "$root/_out/drafts/$number" # the preview would show the old draft in place of the post
fi
echo "$section/$number"
