# Test-only stand-in for FHEM's GPUtils.pm: GP_Import aliases the named
# functions/variables of package main into the calling package.
package GPUtils;
use strict;
use warnings;
use Exporter 'import';
our @EXPORT_OK   = qw(GP_Import);
our %EXPORT_TAGS = (all => [qw(GP_Import)]);

sub GP_Import {
    my $pkg = caller(0);
    no strict 'refs';
    for my $name (@_) {
        if (defined &{"main::$name"}) { *{"${pkg}::$name"} = \&{"main::$name"}; }
        else                          { *{"${pkg}::$name"} = *{"main::$name"}; }
    }
    return;
}
1;
