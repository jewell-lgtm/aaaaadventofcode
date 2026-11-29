package Part1;
use strict;
use warnings;
use Aoc qw(example arg);

# TODO: each rule is one regex match: return ($s =~ /.../);
sub has_three_vowels { my ($s) = @_; return $s =~ /[aeiou].*[aeiou].*[aeiou]/; }
sub has_double_letter  { my ($s) = @_; return $s =~ /(.)\1/; }
sub has_forbidden_pair { my ($s) = @_; return $s =~ /ab|cd|pq|xy/; }

sub solve {
    my ($input) = @_;
    my $nice = 0;

    for my $s ( split /\n/, $input ) {
        next unless has_three_vowels($s);
        next unless has_double_letter($s);
        next if has_forbidden_pair($s);
        $nice++;
    }

    return $nice;
}

1;
