program day4(input, output);

{$mode objfpc}{$H+} 

uses Classes, SysUtils;

var
    i: integer;
    data: TStringList;
    part1: integer;
    part2: integer;
    longBarcode: string;

procedure die(errMsg: string);
begin
    writeln(stderr, paramStr(0), ': ', errMsg);
    halt(1)
end;

function readFile(filename: string): TStringList;
begin
    readFile := TStringList.create;
    readFile.loadFromFile(filename);
end;

function shortestProgram(barcode: string): integer;
var
    i, j, min, max, size: integer;
    colors: set of char;
    prog: string;
    bc, pc: char;
    found: boolean;
begin
    shortestProgram := 0;
    max := Length(barcode);
    colors := [];
    min := 0;
    for i := 1 to max do begin
        bc := barcode[i];
        if (bc <> '?') and not (bc in colors) then begin
            include(colors, bc);
            min := min + 1;
        end
    end;
    if min = 0 then min := 1;
    for size := min to max do begin
        prog := '';

        for i := 1 to size do
            prog := prog + '?';

        { fill in the must-haves }
        for i := 1 to size do begin
            for j := 1 to max do begin
                if (j mod size) = (i mod size) then begin
                    bc := barcode[j];
                    if (bc <> '?') and (prog[i] = '?') then begin
                        prog[i] := bc
                    end
                end
            end
        end;

        { now fix the wildcards }
        for i := 1 to size do
            if prog[i] = '?' then 
                for j := 1 to size do begin
                    if ((j mod size) = (i mod size)) and (prog[j] <> '?') and (prog[j] <> prog[i]) then 
                        prog[i] := prog[j];
                end;

        found := true;
        for i := 1 to max do begin
            bc := barcode[i];
            pc := prog[((i + size - 1) mod size) + 1];
            if (bc <> '?') and (pc <> '?') and (bc <> pc) then begin
                found := false;
                break
            end
        end;
        if found then begin
            Exit(size)
        end
    end;
    writeln(stderr, 'unable to determine code');
    halt(1);
end;

begin
    if paramCount <> 1 then begin
        writeln(stderr, 'Usage: ', paramStr(0), ' filename');
        halt(1)
    end;

    longBarcode := '';
    part1 := 0;
    try
        data := readFile(paramStr(1));

        for i := 0 to data.count - 1 do begin
            longBarcode := longBarcode + data[i];
            part1 := part1 + shortestProgram(data[i]);
        end;

    finally
        data.free
    end;
    writeln(part1);

    part2 := shortestProgram(longBarcode);
    writeln(part2);
end.
