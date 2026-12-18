package MockBitly;
use strict;
use warnings;
use LWP::UserAgent;
use HTTP::Response;
use JSON::PP qw(decode_json);

# Replace the HTTP request method before the CLI runs. Returns nothing.
sub import {
    no warnings 'redefine';
    *LWP::UserAgent::request = \&mock_request;
    return;
}

# Accept a user agent and request, then simulate a response or transport error.
sub mock_request {
    my ($ua, $request) = @_;
    die "Unexpected request\n" unless $request->method eq 'POST'
        && $request->uri eq 'https://api-ssl.bitly.com/v4/shorten'
        && $request->content_type eq 'application/json'
        && $request->header('Authorization') eq 'Bearer dummy-secret'
        && decode_json($request->content)->{long_url} eq 'https://example.org/?a=1&b=2';
    my $mode = $ENV{MOCK_BITLY};
    die "Connection failed: dummy-secret\n" if $mode eq 'network';
    return HTTP::Response->new(401, 'Unauthorized', [], 'Rejected dummy-secret')
        if $mode eq 'http';
    my %body = (
        success => '{"link":"https://bit.ly/example"}',
        invalid => '{',
        missing => '{}',
        leak => '{"link":"https://bit.ly/dummy-secret"}',
    );
    die "Unexpected API call\n" unless exists $body{$mode};
    return HTTP::Response->new(201, 'Created', [], $body{$mode});
}
1;
