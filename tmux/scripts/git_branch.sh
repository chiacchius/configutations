#!/bin/sh
# Prints " <branch>" for the pane's directory, nothing outside a git repo.
cd "${1:-.}" 2>/dev/null || exit 0
b=$(git branch --show-current 2>/dev/null) || exit 0
[ -z "$b" ] && b=$(git rev-parse --short HEAD 2>/dev/null)
[ -n "$b" ] && printf '\356\202\240 %s  ' "$b"
