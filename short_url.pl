#!/usr/bin/env perl
#
# Bitly URL shortening script.
# author: kageyama
# date: 2026-12-18
#

use strict;
use warnings;
use Getopt::Std qw(getopts);
use JSON::PP qw(encode_json decode_json);
use HTTP::Request;
use LWP::UserAgent;

if (grep { $_ eq '-h' || $_ eq '--help' || $_ eq '-?' } @ARGV) {
    print <<'HELP';
Usage:
    short_url.pl -t <token_file> -u <url> [-v]
    short_url.pl -h
    short_url.pl --help
    short_url.pl -?

    -t  Read the Bitly access token from a JSON file.
    -u  Shorten the specified HTTP or HTTPS URL.
    -v  Show progress on standard error.
    -h, --help, -?  Show this help and exit.

Some shells expand an unquoted -? as a wildcard.
Use -h or --help, or quote the option as '-?'.
HELP
    exit 0;
}

my %options;
my $token;

# Print a progress message when verbose mode is enabled. Returns nothing.
sub progress {
    my ($message) = @_;
    print STDERR "$message\n" if $options{v};
    return;
}

# Mask the loaded token in a diagnostic and write it to stderr. Returns nothing.
sub report_error {
    my ($message) = @_;
    $message =~ s/\Q$token\E/[REDACTED]/g if defined $token;
    $message =~ s/\s+\z//;
    print STDERR "$message\n";
    return;
}

# Read a JSON file by path and return its access token.
sub read_token {
    my ($path) = @_;
    open my $file, '<:raw', $path or die "Cannot open $path: $!\n";
    local $/;
    $! = 0;
    my $json = <$file>;
    die "Cannot read $path: $!\n" if $!;
    close $file or die "Cannot close $path: $!\n";

    # JSON parser diagnostics can include fragments of the secret.
    my $data = eval { decode_json($json) };
    die "Invalid JSON in token file.\n" if $@;
    die "Expected a non-empty token string in token file.\n"
        unless ref($data) eq 'HASH' && defined $data->{token}
            && encode_json([$data->{token}]) =~ /^\["/
            && $data->{token} =~ /\A[!-~]+\z/;
    return $data->{token};
}

# Send a URL and access token to Bitly and return the shortened URL.
sub shorten_url {
    my ($url, $access_token) = @_;
    my $request = HTTP::Request->new('POST', 'https://api-ssl.bitly.com/v4/shorten');
    $request->header(Authorization => "Bearer $access_token");
    $request->content_type('application/json');
    $request->content(encode_json({ long_url => $url }));

    progress('Sending request to Bitly.');
    my $ua = LWP::UserAgent->new(timeout => 30);
    my $response = $ua->request($request);
    progress('Checking HTTP status.');
    die $response->status_line . "\n" . $response->content . "\n"
        unless $response->is_success;

    progress('Reading Bitly response.');
    my $data = eval { decode_json($response->content) };
    die "Invalid JSON from Bitly: $@" if $@;
    my $link = ref($data) eq 'HASH' ? $data->{link} : undef;
    die "Missing or invalid short URL in Bitly response.\n"
        unless defined $link && !ref($link) && $link =~ m{\Ahttps?://[^/\s?#][^\s]*\z}i
            && index($link, $access_token) < 0;
    return $link;
}

local $SIG{__WARN__} = \&report_error;
my $ok = eval {
    getopts('t:u:v', \%options) && !@ARGV && length($options{t}) && length($options{u})
        or die "Usage: short_url.pl -t <token_file> -u <url> [-v]\n";
    progress('Checking URL.');
    die "Invalid HTTP or HTTPS URL.\n"
        unless $options{u} =~ m{\Ahttps?://[^/\s?#][^\s]*\z}i;
    progress('Reading token file.');
    $token = read_token($options{t});
    my $link = shorten_url($options{u}, $token);
    progress('Writing short URL.');
    print "$link\n" or die "Cannot write short URL: $!\n";
    close STDOUT or die "Cannot flush standard output: $!\n";
    1;
};
unless ($ok) {
    report_error($@ || 'URL shortening failed.');
    exit 1;
}
exit 0;
