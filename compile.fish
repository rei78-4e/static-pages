#!/usr/bin/env fish

for i in **/*.typ
    set src $i
    set out (path change-extension 'html' $i)
    typst compile --features html $src $out
end
