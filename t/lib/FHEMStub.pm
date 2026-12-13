# Minimal stand-in for the parts of fhem.pl that 24_Iluminize.pm needs,
# so the module can be loaded by the test suite without FHEM.
package main;
use strict;
use warnings;

use vars qw(%defs %attr %modules $readingFnAttributes $init_done %READINGS @LOG);
$readingFnAttributes = "";
%READINGS = ();
@LOG = ();

sub Log3                 { my ($h, $level, $text) = @_; push @LOG, [$level, $text]; return }
sub AttrVal              { my ($d, $n, $default) = @_; return $attr{$d}{$n} // $default }
sub ReadingsVal          { my ($d, $r, $default) = @_; return $READINGS{$d}{$r} // $default }
sub readingsSingleUpdate { my ($hash, $r, $v) = @_; $READINGS{$hash->{NAME}}{$r} = $v; return }
sub readingsBulkUpdate   { my ($hash, $r, $v) = @_; $READINGS{$hash->{NAME}}{$r} = $v; return }
sub readingsBulkUpdateIfChanged { return readingsBulkUpdate(@_) }
sub readingsBeginUpdate  { return }
sub readingsEndUpdate    { return }
sub InternalTimer        { return }
sub RemoveInternalTimer  { return }
sub gettimeofday         { return time }
sub CommandAttr          { return }
sub CommandDefMod        { return }
sub setKeyValue          { return }
sub getKeyValue          { return }
sub getUniqueId          { return 'test' }
sub IsDisabled           { return 0 }
sub deviceEvents         { return }
sub HttpUtils_NonblockingGet { return }
sub Dispatch             { return }

1;
