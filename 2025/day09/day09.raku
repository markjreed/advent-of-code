#!/usr/bin/env raku
my @vertices = lines()».&{.split(',')».Int};

my @edges = (^(@vertices-1)).map: { @vertices[$_..$_+1] };

my @pairs = @vertices.combinations(2);

# Part 1
say @pairs.map(-> (@p, @q) { rect-area(@p, @q); }).max;

# Part 2
say @pairs.grep(-> (@p, @q) { rect-in-poly(@p, @q, @edges) }).map(-> (@p, @q) { rect-area(@p, @q); }).max;

sub rect-area(@p,@q) { 
    state %area;
    my $key = "{@p},{@q}";
    if %area{$key}:!exists {
        %area{$key} = [*] (^2).map: { 1 + abs(@p[$_] - @q[$_]) }; 
    }
    return %area{$key};
}

sub rect-in-poly(@p, @q, @poly) {
    my @corners = (@p, [@q[0],@p[1]], @q, [@p[0],@q[1]]);
    my @rect-edges = (^(@corners-1)).map: { @corners[$_..$_+1] };
    my @center = (@p Z+ @q) »/» 2;
    return False 
        if (@rect-edges X @poly).grep(-> ($r,$p) { $r.Str lt $p.Str }).grep: ->(@r,@p) {
            segs-cross(@r,@p);
        };
    return point-in-poly(@center, @poly);
}

sub segs-cross(@s1, @s2) {
    my :(($ax,$ay), ($bx,$by)) := @s1;
    my :(($cx,$cy), ($dx,$dy)) := @s2;

    sub term:<|AB|> { determinant($ax, $ay, $bx, $by) }
    sub term:<|CD|> { determinant($cx, $cy, $dx, $dy) }

    my $ΔxAB = $ax - $bx;
    my $ΔyAB = $ay - $by;
    my $ΔxCD = $cx - $dx;
    my $ΔyCD = $cy - $dy;

    my $x-numerator = determinant( |AB|, $ΔxAB, |CD|, $ΔxCD );
    my $y-numerator = determinant( |AB|, $ΔyAB, |CD|, $ΔyCD );
    my $denominator = determinant( $ΔxAB, $ΔyAB, $ΔxCD, $ΔyCD );

    return False if $denominator = 0;
    my ($ix,$iy) = ($x-numerator/$denominator, $y-numerator/$denominator);

    ($ax <= $ix <= $bx || $bx <= $ix <= $ax) && 
    ($ay <= $iy <= $by || $by <= $iy <= $ay) && 
    ($cx <= $ix <= $dx || $dx <= $ix <= $cx) && 
    ($cy <= $iy <= $dy || $dy <= $iy <= $cy)
}

sub determinant ( Real $a, Real $b, Real $c, Real $d ) { $a * $d - $b * $c }

constant ε = 0.0001;

sub ray-hits-seg([\Px,\Py], [[\Ax,\Ay], [\Bx,\By]] --> Bool) {
    Py += ε if Py == Ay | By;
 
    if Py < Ay or Py > By or Px > (Ax max Bx) {
	False;
    }
    elsif Px < (Ax min Bx) {
	True;
    }
    else {
	my \red  = Ax == Bx ?? Inf !! (By - Ay) / (Bx - Ax);
	my \blue = Ax == Px ?? Inf !! (Py - Ay) / (Px - Ax);
	blue >= red;
    }
}

sub point-in-poly(@point, @polygon --> Bool) {
    so 2 R% [+] gather for @polygon -> @side {
	take ray-hits-seg @point, @side.sort(*.[1]);
    }
}
