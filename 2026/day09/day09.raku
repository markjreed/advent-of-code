#!/usr/bin/env raku
unit sub MAIN($filename);

my @board = $filename.IO.lines».comb».Array;

my $height = +@board; my $width = +@board[0];

fill-in(False);
fill-in(True);
say '';
.join.say for @board;

sub fill-in($ignore-dots) {
    my %directions = {
        up    => { di => -1, dj =>  0, back => 'down'  },
        right => { di =>  0, dj =>  1, back => 'left'  },
        down  => { di =>  1, dj =>  0, back => 'up'    },
        left  => { di =>  0, dj => -1, back => 'right' },
    };

    my %connections = {
        '#' => [],
        '.' => «up right down left»,
        '|' => «up down»,
        '-' => «left right»,
        'F' => «right down»,
        '7' => «down left»,
        'L' => «up right»,
        'J' => «up left»
    }

    my $found-new = True;
    while $found-new {
        $found-new = False;
        for @board.kv -> $i, @row {
            for @row.kv -> $j, $cell {
                next unless $cell eq '.';
                my @connections;
                for %directions.kv -> $name, $data {
                    my ($ni,$nj) = $i + $data«di», $j+$data«dj»;
                    next if $ni < 0 || $nj < 0 || $ni >= $height || $nj >= $width;
                    my $neighbor = @board[$ni][$nj];
                    next if $ignore-dots && $neighbor eq '.';
                    next if $data«back» ∉ %connections{$neighbor};
                    @connections.push: $name;
                }
                if +@connections == 2 {
                    $found-new = True;
                    if !%connections.pairs.grep: -> (:$key, :$value) { Set($value) eqv Set(@connections) } {
                        die "no match!"
                    }
                    for %connections.pairs.grep: -> (:$key, :$value) { Set($value) eqv Set(@connections) } {
                        my ($key, $value) = .kv;
                        # say "setting to '$key'";
                        @board[$i][$j] = $key;
                    }
                 }
            }
        }
    }
}
