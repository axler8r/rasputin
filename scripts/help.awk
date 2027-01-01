# Prints `make help` from the Makefile's comments. See docs/makefile.md.
#
#   ##@ Stage                             starts a group
#   target: prerequisites ## [who] Text   lists a target; who is both, bods
#                                         or bods → bots ("?" if missing)

BEGIN {
    print "Usage: make <target>"
}

/^##@ / {
    printf "\n%s\n", substr($0, 5)
}

/^[a-zA-Z0-9_-]+:.*## / {
    target = substr($0, 1, index($0, ":") - 1)
    text = substr($0, index($0, "## ") + 3)
    who = "?"
    if (match(text, /^\[[^]]+\] /)) {
        who = substr(text, 2, RLENGTH - 3)
        text = substr(text, RLENGTH + 1)
    }
    printf "  %-10s %-12s %s\n", target, who, text
}
