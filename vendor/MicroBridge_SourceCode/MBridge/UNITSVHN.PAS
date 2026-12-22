unit Unitsvhn;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Printers, Dialogs, StdCtrls, Buttons, MBglob, MButil, MBpbn;

type
  TDilgSvHn = class(TForm)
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
    CheckBox33: TCheckBox;
    BitBtn3: TBitBtn;
    BitBtn4: TBitBtn;
    BitBtn5: TBitBtn;
    PrintDialog1: TPrintDialog;
    CheckBox34: TCheckBox;
    procedure FormCreate(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
    procedure BitBtn4Click(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn5Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgSvHn: TDilgSvHn;
  SaveBoardPtr:  array[1..32] of ^TCheckBox;

implementation

{$R *.DFM}

procedure TDilgSvHn.FormCreate(Sender: TObject);
begin
 BitBtn5.Top:=BitBtn1.Top;    {Set [Print...] position equal to [Save...]}
 CheckBox34.Left:=CheckBox33.Left;

 SaveBoardPtr[1] :=@CheckBox1;
 SaveBoardPtr[2] :=@CheckBox2;
 SaveBoardPtr[3] :=@CheckBox3;
 SaveBoardPtr[4] :=@CheckBox4;
 SaveBoardPtr[5] :=@CheckBox5;
 SaveBoardPtr[6] :=@CheckBox6;
 SaveBoardPtr[7] :=@CheckBox7;
 SaveBoardPtr[8] :=@CheckBox8;
 SaveBoardPtr[9] :=@CheckBox9;
 SaveBoardPtr[10]:=@CheckBox10;
 SaveBoardPtr[11]:=@CheckBox11;
 SaveBoardPtr[12]:=@CheckBox12;
 SaveBoardPtr[13]:=@CheckBox13;
 SaveBoardPtr[14]:=@CheckBox14;
 SaveBoardPtr[15]:=@CheckBox15;
 SaveBoardPtr[16]:=@CheckBox16;
 SaveBoardPtr[17]:=@CheckBox17;
 SaveBoardPtr[18]:=@CheckBox18;
 SaveBoardPtr[19]:=@CheckBox19;
 SaveBoardPtr[20]:=@CheckBox20;
 SaveBoardPtr[21]:=@CheckBox21;
 SaveBoardPtr[22]:=@CheckBox22;
 SaveBoardPtr[23]:=@CheckBox23;
 SaveBoardPtr[24]:=@CheckBox24;
 SaveBoardPtr[25]:=@CheckBox25;
 SaveBoardPtr[26]:=@CheckBox26;
 SaveBoardPtr[27]:=@CheckBox27;
 SaveBoardPtr[28]:=@CheckBox28;
 SaveBoardPtr[29]:=@CheckBox29;
 SaveBoardPtr[30]:=@CheckBox30;
 SaveBoardPtr[31]:=@CheckBox31;
 SaveBoardPtr[32]:=@CheckBox32;
end;

procedure TDilgSvHn.BitBtn2Click(Sender: TObject);
begin
  Close;
end;

procedure TDilgSvHn.BitBtn3Click(Sender: TObject);
var i:integer;
begin
 for i:=1 to ndeal do  SaveBoardPtr[i]^.Checked:=False;
end;

procedure TDilgSvHn.BitBtn4Click(Sender: TObject);
var i:integer;
begin
 for i:=1 to ndeal do  SaveBoardPtr[i]^.Checked:=True;
end;

procedure TDilgSvHn.BitBtn1Click(Sender: TObject);
var
 b:          string;
 c:          string;
 extension:  string;
 i, base, renum, OpenType:  integer;

label SAVE, EXIT;

begin
  if CheckBox33.Checked  then  renum:=1
                         else  renum:=0;
  for i:=1 to ndeal do
    if SaveBoardPtr[i]^.Checked  then  markboard[i]:=1;

  for i:=1 to ndeal do
    if markboard[i]=1  then  goto SAVE;
  goto EXIT;

  SAVE:

  OpenType:=Open3File(tfile, HandFileName, 2);
  if OpenType=0  then  goto EXIT
                 else  CloseFile(tfile);

  fileextension(HandFileName,b,c,extension);

  if OpenType=1  then   {Append}
  begin
    if Uppercase(extension)='.PBN'
       then  PBNhandload(HandFileName, BoardNoBase, 0, 1)
       else  handload(HandFileName, BoardNoBase, 0, 1);  { Load to work area }
    if cmerr<>0  then goto EXIT;
    base := ndealtw;
  end else
  begin
    base := 0;
  end;

  if Uppercase(extension)='.PBN'
    then  PBNsavehand(HandFileName, markboard, BoardNo, BoardNoBase, base, renum)
    else  savehand(HandFileName, markboard, BoardNo, BoardNoBase, base, renum);

  EXIT:
  Close;
end;

procedure TDilgSvHn.BitBtn5Click(Sender: TObject);
var
  PrintText:   TextFile;
  indent:      string;
  FirstPage:   Boolean;
  i, j,
  j1, j2, j3:  integer;
  nComment:    integer;
label  NEXTPAGE, B1, B2, B3, B4, B5, B6,
       B7, B8, B9, B10, B11, B12, ENDPRINT, EXIT;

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
     then  HeaderOfHandPrint(PrintText,indent,'Commentaires')
     else  HeaderOfHandPrint(PrintText,indent,'Comments');
   for i:=1 to nTitleLine do
     writeln(PrintText,indent,titlebuf[i]);
 end;

 i:=1;

 NEXTPAGE:
 for j1:=i to ndeal do
   if SaveBoardPtr[j1]^.Checked  then  goto B1;
 goto ENDPRINT;

 B1:    {Print New Page}
 if FirstPage  then  FirstPage:=False
               else  writeln(PrintText,chr($C));
 if LocalizationCode=2
   then  HeaderOfHandPrint(PrintText,indent,'Enregistrement de donne')
   else  HeaderOfHandPrint(PrintText,indent,'Hand Record');

 nComment:=0;
 for j:=1 to nTitleLine do                 { Print top 4 lines of comments }
   if (nComment<4) and not ((nComment=0) and (titlebuf[j]='')) then
   begin
     writeln(PrintText,indent,titlebuf[j]);
     nComment:=nComment+1;
   end;
 if nComment=0  then  headeroflist(PrintText,indent);

 write  (PrintText,indent);
 Printer.Canvas.Font.Style:=[fsBold,fsStrikeOut];
 writeln(PrintText,z379+'                      ');
 Printer.Canvas.Font.Style:=[fsBold];

 { Board 1-3 }
 for j2:=j1+1 to ndeal do
   if SaveBoardPtr[j2]^.Checked  then  goto B2;
 PrintHands(PrintText,indent,j1,0,0);
 goto ENDPRINT;

 B2:
 for j3:=j2+1 to ndeal do
   if SaveBoardPtr[j3]^.Checked  then  goto B3;
 PrintHands(PrintText,indent,j1,j2,0);
 goto ENDPRINT;

 B3:
 i:=j3;
 PrintHands(PrintText,indent,j1,j2,j3);

 { Board 4-6 }
 for j1:=i+1 to ndeal do
   if SaveBoardPtr[j1]^.Checked  then  goto B4;
 goto ENDPRINT;

 B4:
 for j2:=j1+1 to ndeal do
   if SaveBoardPtr[j2]^.Checked  then  goto B5;
 PrintHands(PrintText,indent,j1,0,0);
 goto ENDPRINT;

 B5:
 for j3:=j2+1 to ndeal do
   if SaveBoardPtr[j3]^.Checked  then  goto B6;
 PrintHands(PrintText,indent,j1,j2,0);
 goto ENDPRINT;

 B6:
 i:=j3;
 PrintHands(PrintText,indent,j1,j2,j3);

 { Board 7-9 }
 for j1:=i+1 to ndeal do
   if SaveBoardPtr[j1]^.Checked  then  goto B7;
 goto ENDPRINT;

 B7:
 for j2:=j1+1 to ndeal do
   if SaveBoardPtr[j2]^.Checked  then  goto B8;
 PrintHands(PrintText,indent,j1,0,0);
 goto ENDPRINT;

 B8:
 for j3:=j2+1 to ndeal do
   if SaveBoardPtr[j3]^.Checked  then  goto B9;
 PrintHands(PrintText,indent,j1,j2,0);
 goto ENDPRINT;

 B9:
 i:=j3;
 PrintHands(PrintText,indent,j1,j2,j3);

 { Board 10-12 }
 for j1:=i+1 to ndeal do
   if SaveBoardPtr[j1]^.Checked  then  goto B10;
 goto ENDPRINT;

 B10:
 for j2:=j1+1 to ndeal do
   if SaveBoardPtr[j2]^.Checked  then  goto B11;
 PrintHands(PrintText,indent,j1,0,0);
 goto ENDPRINT;

 B11:
 for j3:=j2+1 to ndeal do
   if SaveBoardPtr[j3]^.Checked  then  goto B12;
 PrintHands(PrintText,indent,j1,j2,0);
 goto ENDPRINT;

 B12:
 i:=j3+1;
 PrintHands(PrintText,indent,j1,j2,j3);
 goto NEXTPAGE;


 ENDPRINT:
 CloseFile(PrintText);
 Screen.Cursor:=crDefault;

 EXIT:
 Close;
end;

procedure TDilgSvHn.FormShow(Sender: TObject);
var
  n1: string;
  i:  integer;
begin
 Left:=FormMainPtr^.Left+30;
 Top:=FormMainPtr^.Top+90;
 for i:=1 to 32 do
 begin
   markboard[i]:=0;
   if i>ndeal  then  SaveBoardPtr[i]^.Visible:=False  else
   begin
     n1:=IntToStr(BoardNo[i]);
     if LocalizationCode=2
       then  SaveBoardPtr[i]^.Caption:='n° '+n1
       else  SaveBoardPtr[i]^.Caption:='No. '+n1;
     SaveBoardPtr[i]^.Visible:=True;
     SaveBoardPtr[i]^.Checked:=False;
   end;
 end;


end;

end.
 