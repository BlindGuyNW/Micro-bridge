unit PipeObjs;

interface

uses
  Windows, Classes, SysUtils;

type
  EPipe = class(Exception);

  TPipe = class(TObject)
    pipeHandle: THandle;
    rc        : Boolean;

    destructor  Destroy; override;

    procedure Peek(var BytesAvailable: dword);
    procedure Read(var buf; bufsize: Integer; var BytesRead: dword);
    procedure Write(var buf; bufsize: Integer; var BytesWritten: dword);
    procedure ReadStr(var buf: AnsiString);
    procedure WriteStr(ToSend: AnsiString);
  end;

  TPipeServer = class(TPipe)
    constructor Create(AName: String; var sa: TSecurityAttributes); virtual;

    function Connect: Boolean;
  end;

  TPipeClient = class(TPipe)
    constructor Create(AName: String); virtual;
  end;

{==============================================================================
Keep in mind that for a server side implementation of named pipes, you must
run Windows NT. Windows 95 does not support named pipe servers.

Also when testing this, beware of NT security issues. If you pass NIL as a
security descriptor the only person that can connect to the server will be
the one that started the server.

The server example is quite simple and allows only one client connection.
If several clients must be serviced at the same time, the server should
spawn a new thread or process for each client connect.

-- Jan Holst Jensen, Denmark

TPipe.Peek method is added by T.Uchida.
===============================================================================}

implementation

procedure TPipe.Peek(var BytesAvailable: dword);
var
  BytesRead, BytesLeft: dword;
begin
  rc:= PeekNamedPipe(pipeHandle, nil, 0, @BytesRead, @BytesAvailable, @BytesLeft);
  if not rc then
    raise EPipe.Create('TPipe.Peek : Broken pipe, error = ' + IntToStr(GetLastError));
end;

procedure TPipe.Read(var buf; bufsize: Integer; var BytesRead: dword);
begin
  rc:= ReadFile(pipeHandle, buf, bufsize, BytesRead, nil);
  if not rc then
    raise EPipe.Create('TPipe.Read : Broken pipe, error = ' + IntToStr(GetLastError));
end;

procedure TPipe.Write(var buf; bufsize: Integer; var BytesWritten: dword);
begin
  rc:= WriteFile(pipeHandle, buf, bufsize, BytesWritten, nil);
  if not rc then
    raise EPipe.Create('TPipe.Write : Broken pipe, error = ' + IntToStr(GetLastError));
end;

procedure TPipe.ReadStr(var buf: AnsiString);
var
  BytesRead: dword;
begin
  SetLength(buf, 255);
  Read(buf[1], length(buf), BytesRead);
  SetLength(buf, BytesRead);
end;

procedure TPipe.WriteStr(ToSend: AnsiString);
var
  buf: AnsiString;
  BytesWritten: dword;
begin
  buf:= ToSend;
  Write(buf[1], length(buf), BytesWritten);
end;


destructor TPipe.Destroy;
begin
  if pipeHandle <> 0 then CloseHandle(pipeHandle);
  Inherited Destroy;
end;

constructor TPipeServer.Create(AName: String; var sa: TSecurityAttributes);
begin
  Inherited Create;
  pipeHandle:= CreateNamedPipe(PChar(AName), PIPE_ACCESS_DUPLEX, PIPE_TYPE_MESSAGE +
                               PIPE_WAIT, 1, 0, 0, 150, @sa);
  if pipeHandle = INVALID_HANDLE_VALUE then
    raise EPipe.Create('TPipeServer.Create, error = ' + IntToStr(GetLastError));
end;

function TPipeServer.Connect: Boolean;
begin
  Result:= ConnectNamedPipe(pipeHandle, nil);
end;

constructor TPipeClient.Create(AName: String);
begin
  Inherited Create;
  pipeHandle:= CreateFile(PChar(AName), GENERIC_READ + GENERIC_WRITE,
                          FILE_SHARE_READ, nil, OPEN_EXISTING,
                          FILE_ATTRIBUTE_NORMAL, 0);
  if pipeHandle = INVALID_HANDLE_VALUE then
    raise EPipe.Create('TPipeClient.Create, error = ' + IntToStr(GetLastError));
end;

end.
