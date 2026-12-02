NR == FNR {
    key = "Lcom/android/server/wm/" $2 "; " $3
    rules[key] = $4
    name[key] = $2 "." $3
    next
}
/^[[:space:]]*\.class[[:space:]]/ { owner = $NF }
/^[[:space:]]*\.method[[:space:]]/ {
    if (body) { invalid = 1; exit }
    key = owner " " $NF
    body = rules[key]
    if ($0 ~ /[[:space:]](native|abstract)[[:space:]]/) body = ""
    if (body) {
        changes++
        ops = ""
        metadata = ""
        if (!verify) {
            print
            print (body == "void" ? "    .locals 0" : "    .locals 1")
        }
        next
    }
}
body {
    line = $0
    sub(/^[[:space:]]+/, "", line)
    sub(/[[:space:]]+$/, "", line)
    if (line ~ /^\.annotation[[:space:]]/) annotation = 1
    if (annotation || line ~ /^\.param[[:space:]]/ || line == ".end param") {
        if (line != "") metadata = metadata line "\n"
        if (!verify) print
        if (line == ".end annotation") annotation = 0
        next
    }
    if (line == ".end method") {
        if (verify) {
            expected = (body == "void" ? "return-void" : "const/4 v0, 0x0\nreturn v0")
            if (ops != expected) { invalid = 1; exit }
        } else {
            if (body == "void") print "    return-void"
            else print "    const/4 v0, 0x0\n    return v0"
            print
        }
        print name[key] >> matches
        printf "%s\n%s.end method\n", name[key], metadata >> manifest
        body = ""
        next
    }
    if (verify && line != "" && line !~ /^(#|\.locals[[:space:]]|\.registers[[:space:]])/) {
        ops = ops (ops == "" ? "" : "\n") line
    }
    next
}
!verify { print }
END {
    if (invalid || body || annotation) exit 2
    if (!changes) exit 3
}
