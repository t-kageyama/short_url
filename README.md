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
./short_url.pl -?
```

Use `-t` to specify the JSON file and `-u` to specify the URL to shorten. Quote the URL to prevent the shell from interpreting special characters.
Use `-v` to show progress on standard error.

Use `-?`, `-h`, or `--help` to show help without reading the token or contacting Bitly.
Some shells may expand `-?` as a wildcard. If that happens, use `-h` or `--help`.

Success writes only the short URL and a newline to stdout and exits with 0.
Errors go to stderr with a nonzero exit status and empty stdout.

Run `prove t` for offline tests using a mock HTTP client.
