#!/bin/sh
# UTD writes the document directly, even when a table of contents is requested.
set -eu
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp "${srcdir:-.}"/boxline.test/* "$work/"
cd "$work"
echo 'contentsheader &xpath(//toc)' >> semantics.sem
echo 'style contentsheader' >> styles.cfg

translate() {
    file2brl -f ./styles.cfg -CformatFor=utd -CpaperWidth=11 -CpaperHeight=11 \
        -Ccontents="$1" input.xml output.xml
    grep -q 'paragraph' output.xml
    grep -q '<brl' output.xml
}

translate no
cp output.xml reference.xml
translate yes
cmp reference.xml output.xml

echo '<?xml version="1.0" encoding="UTF-8"?><doc><toc>Contents</toc><p>paragraph</p></doc>' > input.xml
translate no
translate yes
