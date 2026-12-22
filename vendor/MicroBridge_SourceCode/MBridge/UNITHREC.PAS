unit Unithrec;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Printers, Forms, Dialogs, StdCtrls, Buttons, ExtCtrls,
  MBglob, MbUtil, MBdisp, ComCtrls;

type
  TFormHrec = class(TForm)
    BitBtn3: TBitBtn;
    Label1: TLabel;
    SmallBtn: TSpeedButton;
    MediumBtn: TSpeedButton;
    LargeBtn: TSpeedButton;
    LabelHrec: TLabel;
    FileButton: TBitBtn;
    PrintButton: TBitBtn;
    PrintDialog1: TPrintDialog;
    Memo1: TMemo;
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure SmallBtnClick(Sender: TObject);
    procedure MediumBtnClick(Sender: TObject);
    procedure LargeBtnClick(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
    procedure FileButtonClick(Sender: TObject);
    procedure PrintButtonClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormHrec: TFormHrec;

implementation

{$R *.DFM}

procedure TFormHrec.FormCreate(Sender: TObject);
begin
 if ScreenSize=0 then
 begin
  Height:=400;
  Width :=636;
  SmallBtn.Down :=True;
 end else
 begin
  Height:=500;
  Width :=720;
  MediumBtn.Down:=True;
 end;

 FormResize(Sender);
end;

procedure TFormHrec.FormResize(Sender: TObject);
var
 margin:  integer;
begin
 margin:=Memo1.Left;
 BitBtn3.Left    :=ClientWidth-BitBtn3.Width-margin;
 SmallBtn.Left   :=ClientWidth-3*SmallBtn.Width-BitBtn3.Width-3*margin;
 MediumBtn.Left  :=ClientWidth-2*SmallBtn.Width-BitBtn3.Width-3*margin;
 LargeBtn.Left   :=ClientWidth-  SmallBtn.Width-BitBtn3.Width-3*margin;
 PrintButton.Left:=ClientWidth-3*SmallBtn.Width-BitBtn3.Width-  FileButton.Width-5*margin;
 FileButton.Left :=ClientWidth-3*SmallBtn.Width-BitBtn3.Width-2*FileButton.Width-5*margin;
 Memo1.Width     :=ClientWidth-2*margin;
 Memo1.Top       :=BitBtn3.Top+BitBtn3.Height+margin;

 if (teammatch=1) and (reviewmode3=0) then
 begin
   Memo1.Height:=ClientHeight-Memo1.Top-margin-LabelHrec.Height-3;
   LabelHrec.Top   :=ClientHeight-LabelHrec.Height-margin;
 end else
 begin
   Memo1.Height :=ClientHeight-Memo1.Top-margin;
 end;
end;

procedure TFormHrec.FormShow(Sender: TObject);
begin
 if SmallBtn.Down  then  Memo1.Font.Height :=14  else
 if MediumBtn.Down then  Memo1.Font.Height :=16  else
                         Memo1.Font.Height :=18;
 Memo1.Font.Name :=FixedPitchFontName;
 Memo1.Font.Style:=[];
 Memo1.SetFocus;

 if (teammatch=1) and (reviewmode3=0) and (ViewDealNo<>0) then
 begin
   LabelHrec.Font.Name  :=StandardFontName;
   LabelHrec.Font.Style :=[];
   LabelHrec.Font.Height:=StandardFontHeight-3;
   LabelHrec.Caption    :=z110+bidpath+'closed.rec';
   LabelHrec.Visible:=True;
   FileButton.Visible:=True;
   PrintButton.Visible:=True;
 end else
 if (teammatch=1) and (reviewmode3=1) and (ViewDealNo<>0) then
 begin
   LabelHrec.Visible:=False;
   FileButton.Visible:=True;
   PrintButton.Visible:=True;
 end else
 begin
   LabelHrec.Visible:=False;
   FileButton.Visible:=False;
   PrintButton.Visible:=False;
 end;
 FormResize(Sender);
end;

procedure TFormHrec.SmallBtnClick(Sender: TObject);
begin
 Memo1.Font.Height:=14;
 SmallBtn.Down :=True;
end;

procedure TFormHrec.MediumBtnClick(Sender: TObject);
begin
 Memo1.Font.Height:=16;
 MediumBtn.Down:=True;
end;

procedure TFormHrec.LargeBtnClick(Sender: TObject);
begin
 Memo1.Font.Height:=18;
 LargeBtn.Down :=True;
end;

procedure TFormHrec.BitBtn3Click(Sender: TObject);
begin
 Close;
end;

procedure TFormHrec.FileButtonClick(Sender: TObject);
var
  line:                 string;
  i, j, err, OpenType:  integer;
  b:                    string;

label EXIT;

begin
  OpenType:=Open3File(tfile, HandRecordsFileName, 3);
  if OpenType=0  then  goto EXIT
                 else  CloseFile(tfile);

  if OpenType=1  then   {Append}
  begin  { Copy and Count boards in the specified file }
    AssignFile(tfile, HandRecordsFileName);
    Reset(tfile);
    AssignFile(wfile, ExecDir+'SAVEHREC.BAK');
    Rewrite(wfile);

    j:=0;
    while not eof(tfile) do
    begin
      readln(tfile,line);
      writeln(wfile,line);
      if (line='<Hand Record>') or (line='<Enregistrement de donne>') then
      begin
        j:=j+1;
      end;
    end;
    CloseFile(tfile);
    CloseFile(wfile);
    if j>=32  then
    begin
      SoundEffect(6);
      StrPCopy(Mes,v269);
      Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
      goto EXIT;
    end;
  end;

  AssignFile(tfile, HandRecordsFileName);
  WaitNmsec(IODelay);
  Rewrite(tfile);
  if OpenType=1  then   {Append}
  begin
    AssignFile(wfile, ExecDir+'SAVEHREC.BAK');
    Reset(wfile);
    while not eof(wfile) do
    begin
      readln(wfile,line);
      writeln(tfile,line);
    end;
    CloseFile(wfile);
  end;

  if reviewmode3=0  then  {2-Team Match}
  begin
    b:=IntToStr(ViewDealNo);
    {$I-}
    AssignFile(wfile,bidpath+'autorslt.b'+b);
    Reset(wfile);
    {$I+}
    err:=ioresult;
    if err<>0     then  goto EXIT;
    readln(wfile, line);
    if eof(wfile) then  goto EXIT;
    readln(wfile, line);

    while not eof(wfile)  do
    begin
      readln(wfile, line);
      writeln(tfile, line);
    end;
  end else                 {Play Hand Record}
  begin
    AssignFile(wfile,handfile);
    Reset(wfile);
    i:=0;

    while (i<>ViewDealNo) and (not eof(wfile)) do
    begin
      readln(wfile,line);
      if (copy(line,1,13)='<Hand Record>') or
         (copy(line,1,25)='<Enregistrement de donne>')  then  i:=i+1;
    end;

    Repeat
      writeln(tfile,line);
      readln(wfile,line);
    until  (copy(line,1,13)='<Hand Record>') or
           (copy(line,1,25)='<Enregistrement de donne>') or eof(wfile);
    if eof(wfile)  then  writeln(tfile,line);
  end;

  CloseFile(tfile);
  CloseFile(wfile);

  EXIT:
end;

procedure TFormHrec.PrintButtonClick(Sender: TObject);
var
  PrintText:   TextFile;
  indent:      string;
  i, err:      integer;
  line:        string;
  b:           string;
label  EXIT1, EXIT;

begin
  if not PrintDialog1.Execute  then  goto EXIT;

  Screen.Cursor:=crHourglass;
  AssignPrn(PrintText);
  Rewrite(PrintText);

  indent:='          ';
  if LocalizationCode=2
    then  HeaderOfPrint(PrintText,indent,'Enregistrement de donne (Salle fermée)')
    else  HeaderOfPrint(PrintText,indent,'Hand Record (Closed Room)');
  Printer.Canvas.Font.Style:=[];

  if reviewmode3=0  then  {2-Team Match}
  begin
    b:=IntToStr(ViewDealNo);
    {$I-}
    AssignFile(wfile,bidpath+'autorslt.b'+b);
    Reset(wfile);
    {$I+}
    err:=ioresult;

    if err<>0     then  goto EXIT;
    if eof(wfile) then  goto EXIT;

    Repeat
      readln(wfile, line);
    until (copy(line,1,13)='<Hand Record>') or (copy(line,1,25)='<Enregistrement de donne>');

    while not eof(wfile)  do
    begin
      readln(wfile, line);
      writeln(PrintText,indent,line);
    end;
  end else                 {Play Hand Record}
  begin
    AssignFile(wfile,handfile);
    Reset(wfile);
    i:=0;

    while (i<>ViewDealNo) and (not eof(wfile)) do
    begin
      readln(wfile,line);
      if (copy(line,1,13)='<Hand Record>') or
         (copy(line,1,25)='<Enregistrement de donne>')  then  i:=i+1;
    end;

    while not eof(wfile) do
    begin
      readln(wfile, line);
      if (copy(line,1,13)='<Hand Record>') or
         (copy(line,1,25)='<Enregistrement de donne>')  then  goto  EXIT1;
      writeln(PrintText,indent,line);
    end;
  end;

  EXIT1:
  CloseFile(wfile);
  CloseFile(PrintText);
  Screen.Cursor:=crDefault;

 EXIT:
end;

end.
