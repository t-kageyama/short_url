use strict;
use warnings;
use Test::More;
use File::Temp qw(tempdir);
use FindBin;
use IPC::Open3;
use Symbol qw(gensym);

my $dir = tempdir(CLEANUP => 1);
my $file = "$dir/token.json";
my @args = ('-t', $file, '-u', 'https://example.org/?a=1&b=2');

# Write the supplied token file contents. Returns nothing.
sub fixture {
    my ($json) = @_;
    open my $fh, '>', $file or die $!;
    print {$fh} $json;
    close $fh or die $!;
    return;
}

# Run the CLI with a simulated response and arguments. Return status and streams.
sub run_cli {
    my ($mode, @argv) = @_;
    local $ENV{MOCK_BITLY} = $mode;
    my $err = gensym;
    my $pid = open3(undef, my $out, $err, $^X, "-I$FindBin::Bin/lib",
        '-MMockBitly', "$FindBin::Bin/../short_url.pl", @argv);
    local $/;
    my $stdout = <$out> // '';
    my $stderr = <$err> // '';
    waitpid($pid, 0);
    my $status = $?;
    unlike($stdout . $stderr, qr/dummy-secret/, "$mode hides token");
    return ($status, $stdout, $stderr);
}

# Check failure status and streams for a mode, expected diagnostic and arguments.
sub failure {
    my ($mode, $pattern, @argv) = @_;
    my ($status, $stdout, $stderr) = run_cli($mode, @argv);
    isnt($status >> 8, 0, "$mode exits with error");
    is($stdout, '', "$mode leaves stdout empty");
    like($stderr, $pattern, "$mode diagnostic");
}

for my $flag ('-h', '--help') {
    my ($status, $out, $err) = run_cli('none', '-x', '-t', $flag, '-v');
    is($status, 0, "$flag takes priority");
    like($out, qr/Usage:.*-t.*-u.*-v.*-h, --help/s, "$flag lists options");
    is($err, '', "$flag has no diagnostics");
}
failure('none', qr/Usage/);
failure('none', qr/Usage/, '-t', $file);
failure('none', qr/Usage/, '-u', 'https://example.org');
failure('none', qr/Usage/, @args, 'extra');
failure('none', qr/Invalid HTTP/, '-t', $file, '-u', 'invalid');
failure('none', qr/Cannot open/, @args);
for my $json ('{"token":"dummy-secret"', '{}', 'null', '{"token":""}', '{"token":123}', '{"token":true}') {
    fixture($json);
    failure('none', qr/token file/, @args);
}
fixture('{"token":"dummy-secret"}');
my @normal = run_cli('success', @args);
is_deeply(\@normal, [0, "https://bit.ly/example\n", ''], 'normal output');
my @verbose = run_cli('success', @args, '-v');
is($verbose[0], 0, 'verbose success');
is($verbose[1], $normal[1], 'verbose preserves stdout');
like($verbose[2], qr/Reading token.*Sending request.*Checking HTTP.*Writing short URL/s, 'progress');
failure('http', qr/401 Unauthorized\nRejected \[REDACTED\]/, @args, '-v');
failure('network', qr/Connection failed: \[REDACTED\]/, @args);
failure('invalid', qr/Invalid JSON from Bitly/, @args);
failure('missing', qr/invalid short URL/, @args);
failure('leak', qr/invalid short URL/, @args);
done_testing();
