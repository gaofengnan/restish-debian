<div align="center">

# Restish

> Fork of [dariogriffo/restish-debian](https://github.com/dariogriffo/restish-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

**A CLI for REST-ish HTTP APIs, with commands generated from OpenAPI.**

![GitHub Release](https://img.shields.io/github/v/release/rest-sh/restish?display_name=tag)
![GitHub License](https://img.shields.io/github/license/rest-sh/restish)

</div>

## About

Restish makes HTTP requests with good defaults for headers, content types,
retries, caching and TLS, and turns an OpenAPI description into a named
command per API operation, with help, auth profiles and shell completion.
Responses can be filtered with shorthand or jq and printed as JSON, YAML,
tables, NDJSON, gron and more.

Try it:

- `restish api.rest.sh/types`
- `restish api.rest.sh/images -o table --rsh-columns name,format,self`
- `restish api connect demo https://api.example.com`, then `restish demo --help`
- `restish doctor`

Configuration lives in `~/.config/restish` and the HTTP cache in
`~/.cache/restish`.

Bash, zsh and fish completions are included. The optional plugins
(`restish-bulk`, `restish-csv`, `restish-mcp`, `restish-pkcs11`) are not part
of this package; install them with:

    restish plugin install rest-sh/restish csv

**[Read the documentation](https://rest.sh/)**
