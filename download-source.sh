# Source this helper from a checkout script. Only retry Git downloads.
download_source() {
    for backoff in 2 5 10 20 30; do
        if git "$@"; then
            return 0
        fi
        printf 'Git download failed. Retrying in %s seconds.\n' "$backoff" >&2
        sleep "$backoff"
    done
    git "$@"
}
