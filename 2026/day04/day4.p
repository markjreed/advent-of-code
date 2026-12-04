program day4(input, output);

{$mode objfpc}{$H+} 

uses Classes, SysUtils;

var
    i: integer;
    data: TStringList;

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

begin
    if paramCount <> 1 then begin
        writeln(stderr, 'Usage: ', paramStr(0), ' filename');
        halt(1)
    end;
    try
        data := readFile(paramStr(1));
        for i := 0 to data.count - 1 do
            writeln(data[i]);
    finally
        data.free
    end
end.
