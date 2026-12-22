{ mbvclstub -- headless stand-ins for the Windows/VCL names that Micro Bridge's
  robot-mode units refer to.

  A robot has no window, so nothing here draws. Every control is a TControlStub:
  it keeps the values written to it (Caption, Visible, ...) and does nothing
  else. Message boxes write their text to stderr and answer a fixed button. }
unit mbvclstub;

{$mode delphi}

interface

uses
  Classes, SysUtils;

const
  { Windows message-box flags and answers }
  MB_OK = $0; MB_OKCANCEL = $1; MB_ABORTRETRYIGNORE = $2; MB_YESNOCANCEL = $3; MB_YESNO = $4; MB_RETRYCANCEL = $5;
  MB_ICONSTOP = $10; MB_ICONERROR = $10; MB_ICONQUESTION = $20;
  MB_ICONEXCLAMATION = $30; MB_ICONWARNING = $30; MB_ICONINFORMATION = $40;
  MB_DEFBUTTON2 = $100;
  IDOK = 1; IDCANCEL = 2; IDABORT = 3; IDRETRY = 4; IDIGNORE = 5; IDYES = 6; IDNO = 7;
  mrNone = 0; mrOk = 1; mrCancel = 2; mrYes = 6; mrNo = 7;
  { GDI and error-mode names used by the printing code (never run headless) }
  LOGPIXELSY = 90; DEFAULT_CHARSET = 1; SHIFTJIS_CHARSET = 128;
  GMEM_FIXED = 0; GMEM_MOVEABLE = 2; GMEM_ZEROINIT = $40; GHND = $42; GPTR = $40;
  SEM_FAILCRITICALERRORS = 1; SEM_NOOPENFILEERRORBOX = $8000;
  crDefault = 0; crHourGlass = -11;
  clBlack = $000000; clWhite = $FFFFFF; clGreen = $008000; clRed = $0000FF;
  clBlue = $FF0000; clNavy = $800000; clMaroon = $000080; clGray = $808080;
  clYellow = $00FFFF; clBtnFace = $F0F0F0; clBtnShadow = $A0A0A0; clBtnHighlight = $FFFFFF; clSilver = $C0C0C0; clLime = $00FF00; clAqua = $FFFF00; clFuchsia = $FF00FF; clPurple = $800080; clTeal = $808000; clOlive = $008080; clWindow = $FFFFFF; clWindowText = $000000;

type
  TColor = LongInt;
  TFontStyle = (fsBold, fsItalic, fsUnderline, fsStrikeOut);
  TFontStyles = set of TFontStyle;
  TFarProc = Pointer;
  TCursor = Integer;
  TModalResult = Integer;
  TProcessInformation = record
    hProcess, hThread: THandle;
    dwProcessId, dwThreadId: LongWord;
  end;

  TPixelFormat = (pfDevice, pf1bit, pf4bit, pf8bit, pf15bit, pf16bit, pf24bit, pf32bit, pfCustom);

  TPenStub = class
  public
    Color: TColor;
    Width, Style, Mode: Integer;
  end;

  TFontStub = class
  public
    Name: string;
    Size, Charset, PixelsPerInch, Height: Integer;
    Color: TColor;
    Style: TFontStyles;
  end;

  TCanvasStub = class
  private
    FFont: TFontStub;
  public
    constructor Create;
    destructor Destroy; override;
    procedure TextOut(X, Y: Integer; const S: string);
    function TextWidth(const S: string): Integer;
    function TextHeight(const S: string): Integer;
    property Font: TFontStub read FFont;
  end;

  TBitmapStub = class
  private
    FCanvas: TCanvasStub;
  public
    PixelFormat: TPixelFormat;
    Width, Height: Integer;
    Transparent: Boolean;
    constructor Create;
    destructor Destroy; override;
    property Canvas: TCanvasStub read FCanvas;
  end;

  TBitmap = TBitmapStub;

  TPictureStub = class
  public
    Bitmap: TBitmapStub;       { a field: code hands a card-back bitmap to a picture }
    constructor Create;
    procedure Assign(Source: TObject);
  end;

  { One class for every control, form and dialog. }
  TControlStub = class
  private
    FFont: TFontStub;
    FLines: TStringList;
    FCanvas: TCanvasStub;
    FCells: array of array of string;
    function GetCell(ACol, ARow: Integer): string;
    procedure SetCell(ACol, ARow: Integer; const Value: string);
  public
    Caption, Text, Hint, Filter, FileName, Title, InitialDir: string;
    Visible, Enabled, Checked, Down, Active, Default, Cancel, ReadOnly, AutoSize: Boolean;
    Left, Top, Width, Height, Tag, Interval, Progress, FilterIndex,
    ItemIndex, Position, Max, Min, MaxValue, MinValue, ColCount, RowCount: Integer;
    Color: TColor;
    Handle: THandle;
    ModalResult: TModalResult;
    Picture, Glyph: TPictureStub;  { fields: code copies one control's picture to another }
    TopRow, LeftCol, DefaultRowHeight, DefaultColWidth, Row, Col: Integer;
    Pen, Brush: TPenStub;
    constructor Create(AOwner: TObject = nil); virtual;
    destructor Destroy; override;
    procedure Update; procedure Repaint; procedure Refresh; procedure Invalidate;
    procedure Show; procedure Hide; procedure Clear; procedure Release; procedure Close;
    procedure SetFocus; procedure BringToFront; procedure SendToBack;
    function ShowModal: TModalResult;
    function Execute: Boolean;
    function GetBitmap(Index: Integer; Image: TBitmapStub): Boolean;
    procedure ScrollInView(Control: TControlStub);
    property Font: TFontStub read FFont;
    property Lines: TStringList read FLines;
    property Items: TStringList read FLines;
    property Canvas: TCanvasStub read FCanvas;
    property Cells[ACol, ARow: Integer]: string read GetCell write SetCell;
  end;

  TBitBtn = class(TControlStub); TSpeedButton = class(TControlStub); TButton = class(TControlStub);
  TPanel = class(TControlStub); TLabel = class(TControlStub); TShape = class(TControlStub);
  TImage = class(TControlStub); TImageList = class(TControlStub);
  TForm = class(TControlStub); TTimer = class(TControlStub); TScrollBox = class(TControlStub);
  TOpenDialog = class(TControlStub); TSaveDialog = class(TControlStub); TMenuItem = class(TControlStub);
  TMainMenu = class(TControlStub); TPopupMenu = class(TControlStub);
  TClientSocket = class(TControlStub); TServerSocket = class(TControlStub);
  { The named pipe of Windows robot mode; headless, stdin/stdout take its place. }
  TPipeClient = class
  public
    constructor Create(const AName: string);
  end;
  TEdit = class(TControlStub); TMemo = class(TControlStub); TCheckBox = class(TControlStub);
  TRadioButton = class(TControlStub); TRadioGroup = class(TControlStub); TComboBox = class(TControlStub);
  TListBox = class(TControlStub); TGroupBox = class(TControlStub); TBevel = class(TControlStub);
  TPaintBox = class(TControlStub); TStringGrid = class(TControlStub); TGauge = class(TControlStub);
  TMediaPlayer = class(TControlStub); TOpenPictureDialog = class(TControlStub); TColorDialog = class(TControlStub); TFontDialog = class(TControlStub); TPrintDialog = class(TControlStub); TUpDown = class(TControlStub); TSpinEdit = class(TControlStub); TPageControl = class(TControlStub); TTabSheet = class(TControlStub); TListView = class(TControlStub); TTreeView = class(TControlStub); TRichEdit = class(TControlStub); TProgressBar = class(TControlStub); TAnimate = class(TControlStub); TDrawGrid = class(TControlStub); TSplitter = class(TControlStub); TApplicationEvents = class(TControlStub); THeaderControl = class(TControlStub); TCheckListBox = class(TControlStub); TMaskEdit = class(TControlStub); TStaticText = class(TControlStub); TLabeledEdit = class(TControlStub); TColorBox = class(TControlStub); TSpinButton = class(TControlStub); TFindDialog = class(TControlStub); THotKey = class(TControlStub); TDateTimePicker = class(TControlStub); TToolBar = class(TControlStub); TToolButton = class(TControlStub); TCoolBar = class(TControlStub); TControlBar = class(TControlStub);
  TOutline = class(TControlStub); TStatusBar = class(TControlStub); TTrackBar = class(TControlStub);

  TApplicationStub = class
  public
    Title: string;
    function ExeName: string;
    procedure ProcessMessages;
    procedure Terminate;
    function MessageBox(Text, Caption: PChar; Flags: LongInt): Integer;
  end;

  TScreenStub = class
  private
    FFonts: TStringList;
  public
    Cursor: TCursor;
    Width, Height: Integer;
    constructor Create;
    destructor Destroy; override;
    property Fonts: TStringList read FFonts;
  end;

var
  Application: TApplicationStub;
  Screen: TScreenStub;
  Printer: TControlStub;

function SetErrorMode(Mode: LongWord): LongWord;
function GetDeviceCaps(DC: THandle; Index: Integer): Integer;
procedure MessageBeep(Kind: LongWord);
{ Win32 global memory: a fixed, zeroed block; the "handle" is its address. }
function GlobalAlloc(Flags: LongWord; Bytes: PtrUInt): THandle;
function GlobalLock(Mem: THandle): Pointer;
function GlobalUnlock(Mem: THandle): LongBool;
function GlobalFree(Mem: THandle): THandle;
function FindWindow(ClassName, WindowName: PChar): THandle;
function SetForegroundWindow(Wnd: THandle): LongBool;

implementation

constructor TPipeClient.Create(const AName: string); begin inherited Create; end;

function GlobalAlloc(Flags: LongWord; Bytes: PtrUInt): THandle;
var P: Pointer;
begin
  P := AllocMem(Bytes);
  Result := THandle(PtrUInt(P));
end;
function GlobalLock(Mem: THandle): Pointer; begin Result := Pointer(PtrUInt(Mem)); end;
function GlobalUnlock(Mem: THandle): LongBool; begin Result := True; end;
function GlobalFree(Mem: THandle): THandle;
begin
  FreeMem(Pointer(PtrUInt(Mem)));
  Result := 0;
end;
function FindWindow(ClassName, WindowName: PChar): THandle; begin Result := 0; end;
function SetForegroundWindow(Wnd: THandle): LongBool; begin Result := False; end;

{ TCanvasStub }

constructor TCanvasStub.Create;
begin
  inherited Create;
  FFont := TFontStub.Create;
end;

destructor TCanvasStub.Destroy;
begin
  FFont.Free;
  inherited Destroy;
end;

procedure TCanvasStub.TextOut(X, Y: Integer; const S: string); begin end;
function TCanvasStub.TextWidth(const S: string): Integer; begin Result := 8 * Length(S); end;
function TCanvasStub.TextHeight(const S: string): Integer; begin Result := 16; end;

{ TBitmapStub, TPictureStub }

constructor TBitmapStub.Create; begin inherited Create; FCanvas := TCanvasStub.Create; end;
destructor TBitmapStub.Destroy; begin FCanvas.Free; inherited Destroy; end;
constructor TPictureStub.Create; begin inherited Create; Bitmap := TBitmapStub.Create; end;
procedure TPictureStub.Assign(Source: TObject); begin end;

{ TControlStub }

constructor TControlStub.Create(AOwner: TObject);
begin
  inherited Create;
  FFont := TFontStub.Create;
  FLines := TStringList.Create;
  FCanvas := TCanvasStub.Create;
  Picture := TPictureStub.Create;
  Glyph := TPictureStub.Create;
  Pen := TPenStub.Create;
  Brush := TPenStub.Create;
end;

destructor TControlStub.Destroy;
begin
  FFont.Free;
  FLines.Free;
  FCanvas.Free;
  inherited Destroy;
end;

function TControlStub.GetCell(ACol, ARow: Integer): string;
begin
  if (ACol < Length(FCells)) and (ARow < Length(FCells[ACol])) then
    Result := FCells[ACol][ARow]
  else
    Result := '';
end;

procedure TControlStub.SetCell(ACol, ARow: Integer; const Value: string);
begin
  if ACol >= Length(FCells) then SetLength(FCells, ACol + 1);
  if ARow >= Length(FCells[ACol]) then SetLength(FCells[ACol], ARow + 1);
  FCells[ACol][ARow] := Value;
end;

procedure TControlStub.Update; begin end;
procedure TControlStub.Repaint; begin end;
procedure TControlStub.Refresh; begin end;
procedure TControlStub.Invalidate; begin end;
procedure TControlStub.Show; begin Visible := True; end;
procedure TControlStub.Hide; begin Visible := False; end;
procedure TControlStub.Clear; begin FLines.Clear; end;
procedure TControlStub.Release; begin end;   { forms are kept: other code still holds them }
procedure TControlStub.Close; begin Visible := False; end;
procedure TControlStub.SetFocus; begin end;
procedure TControlStub.BringToFront; begin end;
procedure TControlStub.SendToBack; begin end;

{ A modal dialog is answered at once with its default: nothing chosen. }
function TControlStub.ShowModal: TModalResult;
begin
  Result := mrCancel;
end;

procedure TControlStub.ScrollInView(Control: TControlStub); begin end;

function TControlStub.GetBitmap(Index: Integer; Image: TBitmapStub): Boolean;
begin
  Result := True;
end;

function TControlStub.Execute: Boolean;
begin
  Result := False;
end;

{ TApplicationStub }

{ StartUp reads MB.INI from this file's folder, and the bidding systems from ../bidsys.
  MB_BIN_DIR names another folder, so one installed binary can run with a separate
  MB.INI per process (ParamStr(0) follows symbolic links, so a link would not do). }
function TApplicationStub.ExeName: string;
begin
  if GetEnvironmentVariable('MB_BIN_DIR') <> '' then
    Result := IncludeTrailingPathDelimiter(ExpandFileName(GetEnvironmentVariable('MB_BIN_DIR'))) + 'mbrobot'
  else
    Result := ExpandFileName(ParamStr(0));
end;

procedure TApplicationStub.ProcessMessages; begin end;

procedure TApplicationStub.Terminate;
begin
  Halt(0);
end;

{ No one can press a button: the text goes to stderr and the box answers
  OK / Yes. The robot protocol has no dialogs. }
function TApplicationStub.MessageBox(Text, Caption: PChar; Flags: LongInt): Integer;
begin
  WriteLn(StdErr, 'mbrobot: message box "', string(Caption), '": ',
          StringReplace(string(Text), #13, ' / ', [rfReplaceAll]));
  Flush(StdErr);
  case Flags and $F of
    MB_YESNO, MB_YESNOCANCEL: Result := IDYES;
    MB_RETRYCANCEL: Result := IDCANCEL;      { never retry in a loop nobody watches }
    MB_ABORTRETRYIGNORE: Result := IDABORT;
  else
    Result := IDOK;
  end;
end;

{ TScreenStub }

constructor TScreenStub.Create;
begin
  inherited Create;
  FFonts := TStringList.Create;
  Width := 1920;
  Height := 1080;
end;

destructor TScreenStub.Destroy;
begin
  FFonts.Free;
  inherited Destroy;
end;

function SetErrorMode(Mode: LongWord): LongWord; begin Result := 0; end;
function GetDeviceCaps(DC: THandle; Index: Integer): Integer; begin Result := 96; end;
procedure MessageBeep(Kind: LongWord); begin end;

initialization
  Application := TApplicationStub.Create;
  Screen := TScreenStub.Create;
  Printer := TControlStub.Create;
end.
