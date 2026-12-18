# short_url.pl

[日本語](README.ja.md)

Shorten an HTTP or HTTPS URL with Bitly API v4 from the command line.

## Setup

Use Perl 5 with JSON::PP and install the dependencies in [cpanfile](cpanfile)
with cpanminus. Copy the example and replace the placeholder in
`token.json` with your Bitly access token. Keep this file private.
Only the root-level `token.json` is ignored by default for credentials.

```sh
cpanm --installdeps .
cp token.json.example token.json
chmod 600 token.json
```

## Usage

```sh
./short_url.pl -t token.json -u 'https://example.org/?a=1&b=2' -v
./short_url.pl -h
./short_url.pl --help
```

Pass the JSON file with `-t` and the URL with `-u`. Quote the URL to protect
shell metacharacters. Optional `-v` writes progress to stderr.
`-h` or `--help` shows help without reading credentials or contacting Bitly.

Success writes only the short URL and a newline to stdout and exits with 0.
Errors go to stderr with a nonzero exit status and empty stdout.

Run `prove t` for offline tests using a mock HTTP client.
