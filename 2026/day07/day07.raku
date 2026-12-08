#!/usr/bin/env raku
unit sub MAIN($filename);

my %locations;
sub resolve($key) {
    my $value = %locations{$key};
    while $value ~~ Sub {
        $value = $value();
    }
    my ($i, $j) = $value;
    ($i, $j);
}
        
for $filename.IO.lines {
    (my $name) = @(m/^(<[A..Z]>+)/);
    when /'at' \s+ (\d+)','(\d+)/ {
        my ($i, $j) = +$0,+$1;
        %locations{$name} = sub { ($i, $j) };
    } 
    when /(<[+-]>\d+)','(<[+-]>\d+) \s+ 'from' \s+ (<[A..Z]>+)/ {
        my ($di, $dj, $from) = +$0, +$1, ~$2;
        %locations{$name} = sub { my ($i, $j) = resolve($from); ($i + $di, $j + $dj) };
    }
    when /'between' \s+ (<[A..Z]>+) \s+ 'and' \s+ (<[A..Z]>+) / {
        my ($left, $right) = ~$0, ~$1;
        %locations{$name} = sub { 
            my ($i1, $j1) = resolve($left); 
            my ($i2, $j2) = resolve($right); 
            (($i1 + $i2)/2, ($j1 + $j2)/2);
        }
    }
}

say resolve("SHOVEL").join(',');
