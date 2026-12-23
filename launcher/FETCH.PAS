unit FETCH;
{ Downloads one file with the system's own HTTPS. }

interface

type
  { Total is 0 if the server does not say. False stops the download. }
  TFetchProgress = function(Done, Total: Int64): Boolean of object;

{ Writes to Target.part and renames it when complete, so Target is never half a file. Raises Exception on failure and
  EAbort if stopped. }
procedure Download(const Url, Target: string; Progress: TFetchProgress);

implementation

uses Windows, SysUtils, Classes, WinInet;

procedure Download(const Url, Target: string; Progress: TFetchProgress);
const
  TimeoutMs = 20000;
var
  Session, Request: HINTERNET;
  Buffer: array[0..65535] of Char;
  Count, Timeout: DWORD;
  Done, Total: Int64;
  Output: TFileStream;
  Part: string;

  procedure Need(Success: Boolean);
  var
    Code: DWORD;
  begin
    if Success then Exit;
    Code := GetLastError;
    raise Exception.CreateFmt('The download failed (error %d). Check the internet connection.', [Code]);
  end;

  function Header(Query: DWORD): string;
  var
    Bytes, Index: DWORD;
  begin
    Bytes := SizeOf(Buffer);
    Index := 0;
    if HttpQueryInfo(Request, Query, @Buffer, Bytes, Index) then SetString(Result, Buffer, Bytes) else Result := '';
  end;

begin
  Part := Target + '.part';
  Session := InternetOpen('HolidayLauncher', INTERNET_OPEN_TYPE_PRECONFIG, nil, nil, 0);
  Need(Session <> nil);
  try
    Timeout := TimeoutMs;
    InternetSetOption(Session, INTERNET_OPTION_CONNECT_TIMEOUT, @Timeout, SizeOf(Timeout));
    InternetSetOption(Session, INTERNET_OPTION_RECEIVE_TIMEOUT, @Timeout, SizeOf(Timeout));
    Request := InternetOpenUrl(Session, PChar(Url), nil, 0, INTERNET_FLAG_NO_CACHE_WRITE or INTERNET_FLAG_NO_COOKIES or
      INTERNET_FLAG_NO_UI, 0);
    Need(Request <> nil);
    try
      if Header(HTTP_QUERY_STATUS_CODE) <> '200' then
        raise Exception.Create('The download is not available (HTTP ' + Header(HTTP_QUERY_STATUS_CODE) + ').');
      Total := StrToInt64Def(Header(HTTP_QUERY_CONTENT_LENGTH), 0);
      Done := 0;
      Output := TFileStream.Create(Part, fmCreate);
      try
        try
          repeat
            if not Progress(Done, Total) then Abort;
            Need(InternetReadFile(Request, @Buffer, SizeOf(Buffer), Count));
            Output.WriteBuffer(Buffer, Count);
            Inc(Done, Count);
          until Count = 0;
        finally
          Output.Free;
        end;
        if (Total > 0) and (Done <> Total) then raise Exception.Create('The download stopped early. Try again.');
        if not RenameFile(Part, Target) then raise Exception.Create('Cannot write ' + Target + '.');
      except
        SysUtils.DeleteFile(Part);
        raise;
      end;
    finally
      InternetCloseHandle(Request);
    end;
  finally
    InternetCloseHandle(Session);
  end;
end;

end.
