class Graph {
    has $.start;
    has $.goal;
    has %.states;

    method solve() {
        my $Q = SetHash.new(%.states.keys);
        my %dist = $Q.keys.map: * => Inf;
        my %prev = $Q.keys.map: * => Nil;

        %dist{$.start} = 0;
        while $Q {
           my $u = $Q.keys.sort({ %dist{$_} })[0];
           $Q.unset($u);
           for %.states{$u}.values -> $v {
                my $alt = %dist{$u} + 1;
                if $alt < %dist{$v} {
                    %dist{$v} = $alt;
                    %prev{$v} = $u;
                }
            }
        }
        my $goal = $.goal;
        my @path = [$goal];
        while %prev{$goal} {
            @path.unshift(%prev{$goal});
            $goal = %prev{$goal};
        }
        return @path;
    }
}

class Machine {
    has int $.light-count;
    has int $.light-goal;
    has @.buttons of int;
    has Str $.joltage;

    has @.joltage-goal;

    submethod TWEAK {
        @!joltage-goal = counters($!joltage);
    }
    
    method build-light-graph() {    
        my $graph = Graph.new(start => 0, goal => $.light-goal);
        self.populate-light-states($graph, 0);
        return $graph;
    }

    method build-joltage-graph() {    
        my $start = $.joltage.subst(/\d+/, 0, :g);
        say "building joltage graph - goal is {@.joltage-goal}";
        my $graph = Graph.new(start => $start, goal => $.joltage);
        self.populate-joltage-states($graph, $start);
        return $graph;
    }

    method populate-light-states(Graph $g, $state) {
        if $g.states{$state}:!exists {
            $g.states{$state} = {};
            for self.buttons -> $move {
                my $new = ($state +^ $move) +& ((1 +< $.light-count) - 1);
                $g.states{$state}{$move} = $new;
                self.populate-light-states($g, $new);
            }
        }
    }

    sub counters(Str $s) { $s.substr(1,*-1).split(',')».Int; }

    method populate-joltage-states(Graph $g, $state) {
        if $g.states{$state}:!exists {
            $g.states{$state} = {};
            my @counters = counters($state);
            for self.buttons -> $move {
                my @new = @counters;
                my $ok = True;
                for $move.base(2).flip.comb.kv.grep(-> $i,$bit { $bit == 1 })»[0] {
                    $ok = False if ++@new[$_] > @.joltage-goal[$_];
                }
                if $ok {
                    my $new = "\{{@new.join(',')}}";
                    $g.states{$state}{$move} = $new;
                    self.populate-joltage-states($g, $new);
                } 
            }
        }
    }
}

my @machines = gather for lines() { 
    my ($lights, @buttons) = .words;
    my $joltage = @buttons.pop;
    my $light-count = $lights.chars - 2;
    my $light-goal = $lights.substr(1,*-1).flip.trans(<. #> Z=> <0 1>).parse-base(2);
    @buttons .= map: { [+] .substr(1,*-1).split(',').map: 2 ** * };
    take Machine.new(:$light-goal, :$light-count, :@buttons, :$joltage);
}

#for <light joltage> -> $part {
for <joltage> -> $part {
    my $build = Machine.^find_method("build-{$part}-graph");
    say [+] gather for @machines.kv -> $i, $m {   
        $*ERR.say: "working on machine #$i";
        my $g = $build.($m);
        take +$g.solve - 1;
    }
}
