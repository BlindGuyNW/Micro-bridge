unit Unitsvpr;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Printers, Dialogs, StdCtrls, Buttons, MBglob,
  UnitHrec, MButil, MBdisp, MBpbn;

type
  TDilgSvPr = class(TForm)
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    GroupBox1: TGroupBox;
    CheckBox1: TCheckBox;
    CheckBox2: TCheckBox;
    CheckBox3: TCheckBox;
    CheckBox4: TCheckBox;
    CheckBox5: TCheckBox;
    CheckBox6: TCheckBox;
    CheckBox7: TCheckBox;
    CheckBox8: TCheckBox;
    CheckBox9: TCheckBox;
    CheckBox10: TCheckBox;
    CheckBox11: TCheckBox;
    CheckBox12: TCheckBox;
    CheckBox13: TCheckBox;
    CheckBox14: TCheckBox;
    CheckBox15: TCheckBox;
    CheckBox16: TCheckBox;
    CheckBox17: TCheckBox;
    CheckBox18: TCheckBox;
    CheckBox19: TCheckBox;
    CheckBox20: TCheckBox;
    CheckBox21: TCheckBox;
    CheckBox22: TCheckBox;
    CheckBox23: TCheckBox;
    CheckBox24: TCheckBox;
    CheckBox25: TCheckBox;
    CheckBox26: TCheckBox;
    CheckBox27: TCheckBox;
    CheckBox28: TCheckBox;
    CheckBox29: TCheckBox;
    CheckBox30: TCheckBox;
    CheckBox31: TCheckBox;
    CheckBox32: TCheckBox;
    BitBtn3: TBitBtn;
    BitBtn4: TBitBtn;
    BitBtn5: TBitBtn;
    PrintDialog1: TPrintDialog;
    BitBtn6: TBitBtn;
    CheckBox34: TCheckBox;
    procedure FormCreate(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
    procedure BitBtn4Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn5Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BitBtn6Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgSvPr: TDilgSvPr;
  SaveHrecPtr:  array[1..32] of ^TCheckBox;

implementation

{$R *.DFM}

procedure TDilgSvPr.FormCreate(Sender: TObject);
begin
 BitBtn5.Top:=BitBtn1.Top;    {Set [Print...] position equal to [Save...]}
 BitBtn6.Top:=BitBtn1.Top;    {Set [View...]  position equal to [Save...]}

 SaveHrecPtr[1] :=@CheckBox1;
 SaveHrecPtr[2] :=@CheckBox2;
 SaveHrecPtr[3] :=@CheckBox3;
 SaveHrecPtr[4] :=@CheckBox4;
 SaveHrecPtr[5] :=@CheckBox5;
 SaveHrecPtr[6] :=@CheckBox6;
 SaveHrecPtr[7] :=@CheckBox7;
 SaveHrecPtr[8] :=@CheckBox8;
 SaveHrecPtr[9] :=@CheckBox9;
 SaveHrecPtr[10]:=@CheckBox10;
 SaveHrecPtr[11]:=@CheckBox11;
 SaveHrecPtr[12]:=@CheckBox12;
 SaveHrecPtr[13]:=@CheckBox13;
 SaveHrecPtr[14]:=@CheckBox14;
 SaveHrecPtr[15]:=@CheckBox15;
 SaveHrecPtr[16]:=@CheckBox16;
 SaveHrecPtr[17]:=@CheckBox17;
 SaveHrecPtr[18]:=@CheckBox18;
 SaveHrecPtr[19]:=@CheckBox19;
 SaveHrecPtr[20]:=@CheckBox20;
 SaveHrecPtr[21]:=@CheckBox21;
 SaveHrecPtr[22]:=@CheckBox22;
 SaveHrecPtr[23]:=@CheckBox23;
 SaveHrecPtr[24]:=@CheckBox24;
 SaveHrecPtr[25]:=@CheckBox25;
 SaveHrecPtr[26]:=@CheckBox26;
 SaveHrecPtr[27]:=@CheckBox27;
 SaveHrecPtr[28]:=@CheckBox28;
 SaveHrecPtr[29]:=@CheckBox29;
 SaveHrecPtr[30]:=@CheckBox30;
 SaveHrecPtr[31]:=@CheckBox31;
 SaveHrecPtr[32]:=@CheckBox32;
end;

procedure TDilgSvPr.BitBtn3Click(Sender: TObject);
var i:integer;
begin
 for i:=1 to ndeal do  SaveHrecPtr[i]^.Checked:=False;
end;

procedure TDilgSvPr.BitBtn4Click(Sender: TObject);
var i:integer;
begin
 for i:=1 to ndeal do
   if SaveHrecPtr[i]^.Enabled then  SaveHrecPtr[i]^.Checked:=True;
end;

procedure TDilgSvPr.BitBtn2Click(Sender: TObject);
begin
 Close;
end;

procedure TDilgSvPr.BitBtn1Click(Sender: TObject);
var
  b:                   string;
  c:                   string;
  extension:           string;
  line:                string;
  i, j, nsave, OpenType:  integer;

label SAVE, SAVE_PBN, EXIT;

begin
  nsave:=0;
  for i:=1 to 32 do markboard[i]:=0;

  for i:=1 to ndeal do
    if SaveHrecPtr[i]^.Checked  then
    begin
      nsave:=nsave+1;
      markboard[i]:=1;
    end;

  for i:=1 to ndeal do
    if markboard[i]=1  then  goto SAVE;
  goto EXIT;

  SAVE:

  OpenType:=Open3File(tfile, HandRecordsFileName, 4);
  if OpenType=0  then  goto EXIT
                 else  CloseFile(tfile);

  fileextension(HandRecordsFileName,b,c,extension);
  if UpperCase(extension)='.PBN'  then  goto SAVE_PBN;

{********** Save as Hand Record Format **********}

  if OpenType=1  then   {Append}
  begin  { Copy and Count boards in the specified file }
    AssignFile(tfile, HandRecordsFileName);
    Reset(tfile);
    AssignFile(wfile, ExecDir+'SAVEHREC.BAK');
    Rewrite(wfile);

    for i:=1 to nTitleLine do    {Replace the comments}
      writeln(wfile, '*',titlebuf[i]);
    if nTitleLine<>0  then  writeln(wfile);

    j:=0;
    while not eof(tfile) do
    begin
      readln(tfile,line);
      if (line='<Hand Record>') or (line='<Enregistrement de donne>')  then
      begin
        j:=j+1;
        nsave:=nsave+1;
      end;
      if j<>0  then  writeln(wfile,line);
    end;
    CloseFile(tfile);
    CloseFile(wfile);
    if nsave>32  then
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
  end else
  begin
    for i:=1 to nTitleLine do
      writeln(tfile, '*',titlebuf[i]);
    if nTitleLine<>0  then  writeln(tfile);
  end;

  for i:=1 to ndeal do
    if  markboard[i]=1  then
    begin
      if LocalizationCode=2
        then  writeln(tfile,'<Enregistrement de donne>')
        else  writeln(tfile,'<Hand Record>');
      headeroflist(tfile,'');
      writeln(tfile);
      SaveHandRecords(tfile,'',i);
    end;

  CloseFile(tfile);
  goto EXIT;

{********** Save as PBN Format **********}

  SAVE_PBN:
  if OpenType=1  then   {Append}
  begin  { Copy and Count boards in the specified file }
    AssignFile(tfile, HandRecordsFileName);
    Reset(tfile);
    AssignFile(wfile, ExecDir+'SAVEHREC.BAK');
    Rewrite(wfile);

    writeln(wfile, '% PBN 1.0');
    writeln(wfile, '% EXPORT');
    writeln(wfile, '%');
    for i:=1 to nTitleLine do    {Replace the comments}
      writeln(wfile, ';',titlebuf[i]);
    if nTitleLine<>0  then  writeln(wfile,';');

    j:=0;
    while not eof(tfile) do
    begin
      readln(tfile,line);
      if (line<>'') and (copy(line,1,1)<>'%') and (copy(line,1,1)<>';')  then j:=1;
      if j<>0  then  writeln(wfile,line);
    end;
    CloseFile(tfile);
    CloseFile(wfile);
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
  end else
  begin
    writeln(tfile, '% PBN 1.0');
    writeln(tfile, '% EXPORT');
    writeln(tfile, '%');
    for i:=1 to nTitleLine do
      writeln(tfile, ';',titlebuf[i]);
    if nTitleLine<>0  then  writeln(tfile,';');
  end;

  for i:=1 to ndeal do
    if  markboard[i]=1  then
    begin
      PBNSaveHandRecords(tfile,i);
    end;

  CloseFile(tfile);

  EXIT:
  Close;
end;

procedure TDilgSvPr.BitBtn5Click(Sender: TObject);
var
  PrintText: TextFile;
  indent:    string;
  FirstPage: Boolean;
  a:         string;
  i:         integer;
label  EXIT;

begin
 if not PrintDialog1.Execute  then  goto EXIT;

 Screen.Cursor:=crHourglass;
 AssignPrn(PrintText);
 Rewrite(PrintText);

 indent:='          ';
 FirstPage:=True;

 if CheckBox34.Checked and (nTitleLine>0) then
 begin
   FirstPage:=False;
   if LocalizationCode=2
     then  HeaderOfPrint(PrintText,indent,'Commentaires')
     else  HeaderOfPrint(PrintText,indent,'Comments');
   for i:=1 to nTitleLine do
     writeln(PrintText,indent,titlebuf[i]);
 end;

 if (CheckBox34.Checked) and                 {** Print comment of each board **}
   ((reviewmode1=1) or (reviewmode2=1)) then {** Review H.R. or Follow H.R.  **}
 begin
    AssignFile(wfile,handfile);  {Read comment from original file.}
    Reset(wfile);
    Repeat
      readln(wfile,a);
    until  (copy(a,1,13)='<Hand Record>') or
           (copy(a,1,25)='<Enregistrement de donne>') or eof(wfile);
 end;

 for i:=1 to ndeal do
 begin
   if SaveHrecPtr[i]^.Checked  then
   begin
     if FirstPage  then  FirstPage:=False
                   else  writeln(PrintText,chr($C));
     if LocalizationCode=2
       then  HeaderOfPrint(PrintText,indent,'Enregistrement de donne')
       else  HeaderOfPrint(PrintText,indent,'Hand Record');
     headeroflist(PrintText,indent);
     write  (PrintText,indent);
     Printer.Canvas.Font.Style:=[fsStrikeOut];
     writeln(PrintText,z379);
     Printer.Canvas.Font.Style:=[];
     SaveHandRecords(PrintText,indent,i);
   end;

   if (CheckBox34.Checked) and    {** Print Comment from original file **}
      ( not eof(wfile) )   and
     ((reviewmode1=1) or (reviewmode2=1)) then
   begin
      Repeat
        readln(wfile,a);
        if (copy(a,1,1)='*') and SaveHrecPtr[i]^.Checked  then
        begin
          a:=copy(a,2,Length(a)-1);
          writeln(PrintText,indent,a);
        end;
      until  (copy(a,1,13)='<Hand Record>') or
             (copy(a,1,25)='<Enregistrement de donne>') or eof(wfile);
     end;

 end;
 CloseFile(PrintText);
 if (CheckBox34.Checked) and
   ((reviewmode1=1) or (reviewmode2=1)) then  CloseFile(wfile);
 Screen.Cursor:=crDefault;

 EXIT:
 Close;
end;

procedure TDilgSvPr.FormShow(Sender: TObject);
var
  n1: string;
  i:  integer;
begin
 Left:=FormMainPtr^.Left+30;
 Top:=FormMainPtr^.Top+100;
 for i:=1 to 32 do
 begin
   if i>ndeal  then  SaveHrecPtr[i]^.Visible:=False  else
   begin
     n1:=IntToStr(BoardNo[i]);
     if LocalizationCode=2
       then  SaveHrecPtr[i]^.Caption:='n° '+n1
       else  SaveHrecPtr[i]^.Caption:='No. '+n1;
     SaveHrecPtr[i]^.Visible:=True;
     SaveHrecPtr[i]^.Checked:=False;
     if (PlayedMark[i]=0) or
       ((BitBtn1.Visible) and  {After Set Contract, can not save hand records}
        (bidsave[0,0,i]='   ') and (bidsave[0,1,i]='   ') and
        (bidsave[0,2,i]='   ') and (bidsave[0,3,i]='   '))
        then  SaveHrecPtr[i]^.Enabled:=False
        else  SaveHrecPtr[i]^.Enabled:=True;
   end;
 end;

end;

procedure TDilgSvPr.BitBtn6Click(Sender: TObject);
var
  a, b:     string;
  i, j:      integer;
const
  blank:    array[0..7] of string =
            ( '', ' ','  ','   ','    ','     ','      ','       ' );

label VIEW, EXIT;

begin
            {If the text over 32KB, this dialog still be displayed.
             So, must initialize here.}
  for i:=1 to 32 do markboard[i]:=0;

  for i:=1 to ndeal do
    if SaveHrecPtr[i]^.Checked  then
    begin
      markboard[i]:=1;
    end;

  for i:=1 to ndeal do
    if markboard[i]=1  then  goto VIEW;
  goto EXIT;

  VIEW:

  AssignFile(tfile, ExecDir+'DBP_WORK.REC');
  Rewrite(tfile);

  if (reviewmode1=1) or (reviewmode2=1)  then  {** Review H.R. or Follow H.R. **}
  begin
    AssignFile(wfile,handfile);  {Read hand record and comment from original file.}
    Reset(wfile);
    i:=0;

    Repeat
      while (i=0) or ((markboard[i]=0) and (not eof(wfile))) do
      begin
        readln(wfile,a);
        if (copy(a,1,13)='<Hand Record>') or
           (copy(a,1,25)='<Enregistrement de donne>')  then  i:=i+1;
      end;

      while (markboard[i]<>0) and (not eof(wfile)) do
      begin
        Repeat
          writeln(tfile,a);
          readln(wfile,a);
        until  (copy(a,1,13)='<Hand Record>') or
               (copy(a,1,25)='<Enregistrement de donne>') or eof(wfile);
        if eof(wfile)  then  writeln(tfile,a);
        i:=i+1;
      end;
    until (i>32) or eof(wfile);
    CloseFile(wfile);
  end else
  begin                                        {** Other game mode **}
    for i:=1 to ndeal do
      if  markboard[i]=1  then
      begin
        if LocalizationCode=2  then  writeln(tfile,'<Enregistrement de donne>')
                               else  writeln(tfile,'<Hand Record>');
        headeroflist(tfile,'');
        writeln(tfile);
        SaveHandRecords(tfile,'',i);
      end;
  end;

  CloseFile(tfile);

{ Purpose:
     FormHrec.Memo1.Lines.LoadFromFile(ExecDir+'DBP_WORK.REC');
  Method:
     Convert blank to TAB code not to over 32KB text
}
  AssignFile(tfile, ExecDir+'DBP_WORK.REC');
  Reset(tfile);
  FormHrec.Memo1.Lines.Clear;

  while not eof(tfile)  do
  begin
    readln(tfile, a);
    b:='';
    j:=0;
    for i:=1 to Length(a)  do   {Convert blank to TAB}
    begin
      if a[i]=' '  then
      begin
        j:=j+1;
        if (i mod 8) = 0  then
        begin
          b:=b+chr(9);
          j:=0;
        end;
      end  else
      begin
        b:=b+blank[j]+a[i];
        j:=0;
      end;
    end;
    FormHrec.Memo1.Lines.Add(b);
  end;
  CloseFile(tfile);

  if StayBottom=1  then  FormHrec.FormStyle:=fsStayOnTop
                   else  FormHrec.FormStyle:=fsNormal;
  if LocalizationCode=2
    then  FormHrec.Label1.Caption:='Enregistrement de donne'
    else  FormHrec.Label1.Caption:='Hand Records';
  FormHrec.WindowState:=wsNormal;
  FormHrec.Position:=poMainFormCenter;
  ViewDealNo:=0;
  FormHrec.Show;

  EXIT:
  Close;
end;

end.
