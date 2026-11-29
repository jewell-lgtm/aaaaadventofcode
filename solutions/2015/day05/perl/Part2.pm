package Part2;
use strict;
use warnings;
use Aoc qw(example arg);

sub has_double_pair { my ($s) = @_; return $s =~ /(..).*\1/; }    # a pair appearing twice, no overlap
sub has_gap_repeat  { my ($s) = @_; return $s =~ /(.).\1/; }      # a letter, any letter, that letter again

sub solve {
    my ($input) = @_;
    my $nice = 0;

    for my $s ( split /\n/, $input ) {
        next unless has_double_pair($s);
        next unless has_gap_repeat($s);
        $nice++;
    }

    return $nice;
}

1;
