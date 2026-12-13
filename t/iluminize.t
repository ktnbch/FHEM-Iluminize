#!/usr/bin/perl
# Tests for 24_Iluminize.pm without a running FHEM and without a controller.
#
#   prove -I t/lib t/

use strict;
use warnings;
use FindBin;
use lib "$FindBin::Bin/lib";
use Test::More;

use FHEMStub;
require "$FindBin::Bin/../24_Iluminize.pm";

# Fake socket: records connection parameters and written bytes
my (@connects, $written, $fail);
{
    package FakeSocket;
    sub write { $written .= $_[1]; return length $_[1] }
    sub close { return 1 }
}
{
    no warnings qw(redefine once);
    *IO::Socket::INET::new = sub {
        my ($class, %args) = @_;
        push @connects, \%args;
        if ($fail) { $@ = "connection refused"; return undef }
        return bless {}, 'FakeSocket';
    };
}

my $hash = { NAME => "led", TYPE => "Iluminize" };
$main::defs{led} = $hash;

# ---------------------------------------------------------------------------
subtest "Define" => sub {
    like(Iluminize::Define($hash, "led Iluminize"), qr/Wrong syntax/, "host is required");
    ok(!defined Iluminize::Define($hash, "led Iluminize 192.0.2.10"), "define with host");
    is($hash->{HOST}, "192.0.2.10", "HOST internal set");
    ok(!grep({ $_->[0] == 0 } @main::LOG), "no log entries at level 0");
};

# ---------------------------------------------------------------------------
subtest "set on / off sends the 12-byte frames to port 8899" => sub {
    my %frame = (
        on  => "55995ebb01020212abc2aaaa",
        off => "55995ebb01020212a9c0aaaa",
    );
    for my $cmd (qw(on off)) {
        ($written, @connects) = ("");
        ok(!defined Iluminize::Set($hash, "led", $cmd), "set $cmd succeeds");
        is(unpack("H*", $written), $frame{$cmd}, "$cmd frame");
        is($connects[0]{PeerAddr}, "192.0.2.10", "connects to HOST");
        is($connects[0]{PeerPort}, 8899, "port 8899");
        is($main::READINGS{led}{state}, $cmd, "state = $cmd");
    }
};

# ---------------------------------------------------------------------------
subtest "state is unchanged if the controller is unreachable" => sub {
    $main::READINGS{led}{state} = "off";
    ($written, @connects) = ("");
    $fail = 1;
    my $ret = Iluminize::Set($hash, "led", "on");
    like($ret, qr/Couldn't connect to 192\.0\.2\.10:8899/, "error returned");
    is($main::READINGS{led}{state}, "off", "state still off");
    is($written, "", "nothing written");
    $fail = 0;
};

# ---------------------------------------------------------------------------
subtest "other commands go to SetExtensions" => sub {
    @connects = ();
    ok(!defined Iluminize::Set($hash, "led", "on-for-timer", 10), "on-for-timer handled by SetExtensions");
    is(scalar(@connects), 0, "no direct connection");
};

done_testing();
