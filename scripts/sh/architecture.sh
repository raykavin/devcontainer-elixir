#!/bin/sh
set -eu

set -- graph --format plain
if [ -d apps ]; then set -- "$@" --include-siblings; fi
graph=$(mix xref "$@")
# Xref lists each file followed by its direct dependencies. Apply the context
# rule only when both public modules exist.
printf '%s\n' "$graph" | awk '
function web(p) { return p ~ /(^|\/)lib\/[^/]+_web([.\/]|$)/ }
function context(p, a) {
    sub(/^.*lib\//, "", p)
    split(p, a, "/")
    sub(/\.ex$/, "", a[2])
    return "lib/" a[1] "/" a[2]
}
/^(apps\/[^/]+\/)?lib\/.*\.ex$/ {
    source = $0
    if (source ~ /(^|\/)lib\/[^/]+\/[^/]+\.ex$/) public[context(source)] = 1
    next
}
source && /^[^[:alnum:]]/ && $2 ~ /^(apps\/[^/]+\/)?lib\/.*\.ex$/ {
    target = $2
    if (!web(source) && web(target) && source !~ /\/application\.ex$/) {
        print source " imports " target ". Move the web call to the web layer."
        failed = 1
    }
    if (!web(source) && !web(target) && target ~ /lib\/[^/]+\/[^/]+\/.+\.ex$/ && context(source) != context(target)) {
        from[++n] = source
        to[n] = target
    }
}
END {
    for (i = 1; i <= n; i++) {
        api = context(to[i])
        if (public[context(from[i])] && public[api]) {
            print from[i] " imports " to[i] ". Use the context API in " api ".ex."
            failed = 1
        }
    }
    exit failed + 0
}
'
