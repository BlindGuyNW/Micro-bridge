unit Unitsct1;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Printers, Dialogs, StdCtrls, Buttons, Grids, ExtCtrls,
  MBglob, MButil;
type
  TFormScT1 = class(TForm)
    Label1: TLabel;
    ModeLabel: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    TopBevel: TBevel;
    Label7: TLabel;
    Label8: TLabel;
    Label10: TLabel;
    LabelMP1: TLabel;
    LabelIMP: TLabel;
    LabelMP2: TLabel;
    LabelTotal: TLabel;
    SideLabel: TLabel;
    ScoreGrid1: TStringGrid;
    CloseButton: TBitBtn;
    FileButton: TBitBtn;
    PrintButton: TBitBtn;
    PrintDialog1: TPrintDialog;
    Label2: TLabel;
    Label3: TLabel;
    DatumLabel: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure ScoreGrid1Click(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure PrintButtonClick(Sender: TObject);
    procedure FileButtonClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure ScoreGrid1DrawCell(Sender: TObject; Col, Row: Longint;
      Rect: TRect; State: TGridDrawState);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormScT1: TFormScT1;

implementation

{$R *.DFM}

procedure TFormScT1.FormCreate(Sender: TObject);
var
 h,w:       integer;

begin
  ScoreGrid1.DefaultRowHeight:=17;

 {Cell Width = 10*n+4,   n:characters}

  ScoreGrid1.ColWidths[0]:=54;  {5}
  ScoreGrid1.ColWidths[1]:=14;  {1}
  ScoreGrid1.ColWidths[2]:=24;  {2}
  ScoreGrid1.ColWidths[3]:=24;  {2}
  ScoreGrid1.ColWidths[4]:=54;  {5}
  ScoreGrid1.ColWidths[5]:=1;   {0}
  ScoreGrid1.ColWidths[6]:=64;  {6}
  ScoreGrid1.ColWidths[7]:=79;  {5+2.5, 2.5-char for ScrollBar}

  w:=ScoreGrid1.ColWidths[0]+
     ScoreGrid1.ColWidths[1]+
     ScoreGrid1.ColWidths[2]+
     ScoreGrid1.ColWidths[3]+
     ScoreGrid1.ColWidths[4]+
     ScoreGrid1.ColWidths[5]+
     ScoreGrid1.ColWidths[6]+
     ScoreGrid1.ColWidths[7]+9;

  h:=ScoreGrid1.DefaultRowHeight*16+17;

  ScoreGrid1.Width :=w;
  Label8.Left   :=Label7.Left+ScoreGrid1.ColWidths[3]+1;
  ScoreGrid1.Height:=h;

  if w>TopBevel.Width
    then  ClientWidth:=2*TopBevel.Left+w
    else  ClientWidth:=2*TopBevel.Left+TopBevel.Width;

  ClientHeight:=ScoreGrid1.Top+h+7;

  Label4.Left   :=ScoreGrid1.Left+3;
  Label10.Left  :=ScoreGrid1.Left+3;
  Label5.Left   :=Label4.Left+ScoreGrid1.ColWidths[0]-2;
  Label6.Left   :=Label5.Left+ScoreGrid1.ColWidths[1]+5;
  Label7.Left   :=Label6.Left+ScoreGrid1.ColWidths[2]+1;
  Label8.Left   :=Label7.Left+ScoreGrid1.ColWidths[3]-1;
  SideLabel.Left:=Label7.Left+ScoreGrid1.ColWidths[3]-1;
  LabelIMP.Left :=Label8.Left+ScoreGrid1.ColWidths[4]
                             +ScoreGrid1.ColWidths[5]+3;      {0}
  LabelMP1.Left :=Label8.Left+ScoreGrid1.ColWidths[4]
                             +ScoreGrid1.ColWidths[5]+3;      {0}
  LabelMP2.Left :=Label8.Left+ScoreGrid1.ColWidths[4]
                             +ScoreGrid1.ColWidths[5]+3;      {0}
  Label2.Left   :=LabelIMP.Left+ScoreGrid1.ColWidths[6]+1;

end;

procedure TFormScT1.ScoreGrid1Click(Sender: TObject);
begin
 ScoreGrid1.LeftCol:=0;
end;

procedure TFormScT1.FormResize(Sender: TObject);
var
 h:         integer;
begin
  if ScoreGrid1.Width>TopBevel.Width
    then  ClientWidth:=2*ScoreGrid1.Left+ScoreGrid1.Width
    else  ClientWidth:=2*TopBevel.Left+TopBevel.Width;

  if pairmatchtype=2    {Butler Scoring}
  then  h:=ClientHeight-ScoreGrid1.Top-DatumLabel.Height-7
  else  h:=ClientHeight-ScoreGrid1.Top-7;

  if h>=50  then
  begin
    ScoreGrid1.Height:=h;
  end else
  begin
    h:=50;
    ScoreGrid1.Height:=h;
    if pairmatchtype=2    {Butler Scoring}
    then  ClientHeight:=ScoreGrid1.Top+h+DatumLabel.Height+7
    else  ClientHeight:=ScoreGrid1.Top+h+7;
  end;
  DatumLabel.Top   :=ScoreGrid1.Top+h+2;
end;

procedure TFormScT1.CloseButtonClick(Sender: TObject);
begin
 Close;
end;

procedure TFormScT1.PrintButtonClick(Sender: TObject);
var
  PrintText: TextFile;
  n1:        string;
  indent:    string;
  handw :    HandType;
  i,j,k,kk:  integer;
label  NEXT, EXIT;

procedure scline(ii:integer);
begin
  if FormScT1.ScoreGrid1.Cells[0,ii-1]<>''  then
  begin
    if ii>=14  then  write(PrintText,indent,z384,z384,z384,z384,'   ');
    writeln(PrintText,
            FormScT1.ScoreGrid1.Cells[0,ii-1],'  ',
            FormScT1.ScoreGrid1.Cells[1,ii-1],'  ',
            FormScT1.ScoreGrid1.Cells[2,ii-1],
            FormScT1.ScoreGrid1.Cells[3,ii-1],'  ',
            FormScT1.ScoreGrid1.Cells[4,ii-1],'  ',
            FormScT1.ScoreGrid1.Cells[6,ii-1],'  ',
            FormScT1.ScoreGrid1.Cells[7,ii-1]);
  end else
  begin
    if ii<14  then  writeln(PrintText);
  end;
end; {scline}

begin
 if not PrintDialog1.Execute  then  goto EXIT;

 Screen.Cursor:=crHourglass;
 AssignPrn(PrintText);
 Rewrite(PrintText);

 indent:='          ';
 if LocalizationCode=2  then  HeaderOfPrint(PrintText,indent,'Feuille de route')
                        else  HeaderOfPrint(PrintText,indent,'Traveling Score');

 headeroflist(PrintText,indent);
 write  (PrintText,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(PrintText,z379);
 Printer.Canvas.Font.Style:=[];

 for  i := 0 to 3 do
   for  j := 0 to 3 do
     handw[i,j] := hand[i,j];

 for  i := 0 to 3 do
   for  j := 0 to 3 do
     for  k := 1 to 14 do
     begin
       for  kk := 0 to 4 do
         if handw[i,j,k] = SymCard[0,kk]  then
         begin
           handw[i,j,k] := SymCard[SymbolNo,kk,1];
           goto NEXT;
         end;
       NEXT:
     end;

 if LocalizationCode=2
   then  write(PrintText,indent,' Etui nｰ', BoardNo[dealno]:2)
   else  write(PrintText,indent,' Board No.', BoardNo[dealno]:2);
 if pairmatchtype=2  then    {Butler Scoring}
 begin
   if (person1 div 2)=0  then  begin
                                 n1:=IntToStr(totalpoint[dealno]);
                                 if Length(n1)=1  then  n1:='     '+n1 else
                                 if Length(n1)=2  then  n1:='    ' +n1 else
                                 if Length(n1)=3  then  n1:='   '  +n1 else
                                 if Length(n1)=4  then  n1:='  '   +n1 else
                                 if Length(n1)=5  then  n1:=' '    +n1;
                               end
                         else  begin
                                 n1:=IntToStr(-totalpoint[dealno]);
                                 if Length(n1)=1  then  n1:='     '+n1 else
                                 if Length(n1)=2  then  n1:='    ' +n1 else
                                 if Length(n1)=3  then  n1:='   '  +n1 else
                                 if Length(n1)=4  then  n1:='  '   +n1 else
                                 if Length(n1)=5  then  n1:=' '    +n1;
                               end;
   if LocalizationCode=2  then
   begin
     if (person1 div 2)=0  then  writeln(PrintText,'    Multiduplicate  '+SymNS[SymbolNo]+':'+n1)
                           else  writeln(PrintText,'    Multiduplicate  '+SymEW[SymbolNo]+':'+n1);
   end else
   begin
     if (person1 div 2)=0  then  writeln(PrintText,'      Datum   '+SymNS[SymbolNo]+':'+n1)
                           else  writeln(PrintText,'      Datum   '+SymEW[SymbolNo]+':'+n1);
   end;
 end else
 begin
   writeln(PrintText);
 end;

 if LocalizationCode=2  then
 begin
   write  (PrintText,indent,' Donneur ', SymSidechr[SymbolNo,dealer],
             z384,z384,z384);
   write(PrintText,'Con-           Score');
   if pairmatchtype=0 then writeln(PrintText,'        ')
                      else writeln(PrintText);

   write(PrintText,indent,' ', SymVulchr[SymbolNo,vul],
                          '  '+SymSidechr[SymbolNo,0]+'          ',z384);
   write(PrintText,' trat Par  F C  ',SideLabel.Caption);
   if pairmatchtype=0 then writeln(PrintText,'  Topage Egalit・')
                      else writeln(PrintText,'    IMPs Egalit・');
 end else
 begin
   write  (PrintText,indent,' Dealer ', SymSidechr[SymbolNo,dealer],
             z384,z384,z384);
   write(PrintText,' Con-           Score');
   if pairmatchtype=0 then writeln(PrintText,'  Match ')
                      else writeln(PrintText);

   write(PrintText,indent,' ', SymVulchr[SymbolNo,vul],
                          '  '+SymSidechr[SymbolNo,0]+'          ',z384);
   write(PrintText,' tract By  M D  ',SideLabel.Caption);
   if pairmatchtype=0 then writeln(PrintText,'  Points   Tie')
                      else writeln(PrintText,'    IMPs   Tie');
 end;

 write(PrintText, indent,z384, '      ',SymSuit[SymbolNo,3], handw[0,3], z384,' ');
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(PrintText,'                                    ');
 Printer.Canvas.Font.Style:=[];

 write(PrintText, indent,z384, '      ',SymSuit[SymbolNo,2], handw[0,2], z384,' ');
 scline(1);
 write(PrintText, indent,z384, '      ',SymSuit[SymbolNo,1], handw[0,1], z384,' ');
 scline(2);
 write(PrintText, indent,z384, '      ',SymSuit[SymbolNo,0], handw[0,0], z384,' ');
 scline(3);
 write(PrintText, indent,'       '+SymSidechr[SymbolNo,3]+'                 '
                                  +SymSidechr[SymbolNo,2]+'         ');
 scline(4);

 write(PrintText, indent,'     ',SymSuit[SymbolNo,3], handw[3,3], '      ',
                                 SymSuit[SymbolNo,3], handw[2,3]);
 scline(5);
 write(PrintText, indent,'     ',SymSuit[SymbolNo,2], handw[3,2], '      ',
                                 SymSuit[SymbolNo,2], handw[2,2]);
 scline(6);
 write(PrintText, indent,'     ',SymSuit[SymbolNo,1], handw[3,1], '      ',
                                 SymSuit[SymbolNo,1], handw[2,1]);
 scline(7);
 write(PrintText, indent,'     ',SymSuit[SymbolNo,0], handw[3,0], '      ',
                                 SymSuit[SymbolNo,0], handw[2,0]);
 scline(8);
 write(PrintText, indent,z384,'        '+SymSidechr[SymbolNo,1]+'          ',z384);
 scline(9);

 write(PrintText, indent,z384,'      ',SymSuit[SymbolNo,3], handw[1,3], z384,' ');
 scline(10);
 write(PrintText, indent,z384,'      ',SymSuit[SymbolNo,2], handw[1,2], z384,' ');
 scline(11);
 write(PrintText, indent,z384,'      ',SymSuit[SymbolNo,1], handw[1,1], z384,' ');
 scline(12);
 write(PrintText, indent,z384,'      ',SymSuit[SymbolNo,0], handw[1,0], z384,' ');
 scline(13);

 for  i := 14 to nScoreMax do
 begin
   scline(i);
 end;
 write(PrintText,indent,z384,z384,z384,z384,'   ');
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(PrintText,'                                    ');
 Printer.Canvas.Font.Style:=[];

 CloseFile(PrintText);
 Screen.Cursor:=crDefault;

 EXIT:
end;

procedure TFormScT1.FileButtonClick(Sender: TObject);
var
  handw :    HandType;
  i,j,k,kk:  integer;
  n1:  string;

label  NEXT, EXIT;

procedure scline(ii:integer);
begin
  if FormScT1.ScoreGrid1.Cells[0,ii-1]<>''  then
  begin
    if ii>=14  then  write(tfile,z384,z384,z384,z384,'   ');
    writeln(tfile,
            FormScT1.ScoreGrid1.Cells[0,ii-1],'  ',
            FormScT1.ScoreGrid1.Cells[1,ii-1],'  ',
            FormScT1.ScoreGrid1.Cells[2,ii-1],
            FormScT1.ScoreGrid1.Cells[3,ii-1],'  ',
            FormScT1.ScoreGrid1.Cells[4,ii-1],'  ',
            FormScT1.ScoreGrid1.Cells[6,ii-1],'  ',
            FormScT1.ScoreGrid1.Cells[7,ii-1]);
  end else
  begin
    if ii<14  then  writeln(tfile);
  end;
end;

begin
 if Open3File(tfile, ListFileName, 1)=0  then goto EXIT;

 if LocalizationCode=2  then  writeln(tfile,'<Feuille de route>')
                        else  writeln(tfile,'<Traveling Score>');
 headeroflist(tfile,'');
 writeln(tfile);

 for  i := 0 to 3 do
   for  j := 0 to 3 do
     handw[i,j] := hand[i,j];

 for  i := 0 to 3 do
   for  j := 0 to 3 do
     for  k := 1 to 14 do
     begin
       for  kk := 0 to 4 do
         if handw[i,j,k] = SymCard[0,kk]  then
         begin
           handw[i,j,k] := SymCard[SymbolNo,kk,1];
           goto NEXT;
         end;
       NEXT:
     end;

 if LocalizationCode=2
   then  write(tfile,' Etui nｰ', BoardNo[dealno]:2)
   else  write(tfile,' Board No.', BoardNo[dealno]:2);
 if pairmatchtype=2  then    {Butler Scoring}
 begin
   if (person1 div 2)=0  then  begin
                                 n1:=IntToStr(totalpoint[dealno]);
                                 if Length(n1)=1  then  n1:='     '+n1 else
                                 if Length(n1)=2  then  n1:='    ' +n1 else
                                 if Length(n1)=3  then  n1:='   '  +n1 else
                                 if Length(n1)=4  then  n1:='  '   +n1 else
                                 if Length(n1)=5  then  n1:=' '    +n1;
                               end
                         else  begin
                                 n1:=IntToStr(-totalpoint[dealno]);
                                 if Length(n1)=1  then  n1:='     '+n1 else
                                 if Length(n1)=2  then  n1:='    ' +n1 else
                                 if Length(n1)=3  then  n1:='   '  +n1 else
                                 if Length(n1)=4  then  n1:='  '   +n1 else
                                 if Length(n1)=5  then  n1:=' '    +n1;
                               end;
   if LocalizationCode=2  then
   begin
     if (person1 div 2)=0  then  writeln(tfile,'    Multiduplicate  '+SymNS[SymbolNo]+':'+n1)
                           else  writeln(tfile,'    Multiduplicate  '+SymEW[SymbolNo]+':'+n1);
   end else
   begin
     if (person1 div 2)=0  then  writeln(tfile,'      Datum   '+SymNS[SymbolNo]+':'+n1)
                           else  writeln(tfile,'      Datum   '+SymEW[SymbolNo]+':'+n1);
   end;
 end else
 begin
   writeln(tfile);
 end;

 if LocalizationCode=2  then
 begin
   write  (tfile,' Donneur ', SymSidechr[SymbolNo,dealer],
             z384,z384,z384);
   write(tfile,'Con-           Score');
   if pairmatchtype=0 then writeln(tfile,'        ')
                      else writeln(tfile);

   write(tfile,' ', SymVulchr[SymbolNo,vul],
                          '  '+SymSidechr[SymbolNo,0]+'          ',z384);
   write(tfile,' trat Par  F C  ',SideLabel.Caption);
   if pairmatchtype=0 then writeln(tfile,'  Topage Egalit・')
                      else writeln(tfile,'    IMPs Egalit・');
 end else
 begin
   write  (tfile,' Dealer ', SymSidechr[SymbolNo,dealer],
             z384,z384,z384);
   write(tfile,' Con-           Score');
   if pairmatchtype=0 then writeln(tfile,'  Match ')
                      else writeln(tfile);

   write(tfile,' ', SymVulchr[SymbolNo,vul],
                          '  '+SymSidechr[SymbolNo,0]+'          ',z384);
   write(tfile,' tract By  M D  ',SideLabel.Caption);
   if pairmatchtype=0 then writeln(tfile,'  Points   Tie')
                      else writeln(tfile,'    IMPs   Tie');
 end;

 writeln(tfile, z384, '      ',SymSuit[SymbolNo,3], handw[0,3], z384,' ');

 write(tfile, z384, '      ',SymSuit[SymbolNo,2], handw[0,2], z384,' ');
 scline(1);
 write(tfile, z384, '      ',SymSuit[SymbolNo,1], handw[0,1], z384,' ');
 scline(2);
 write(tfile, z384, '      ',SymSuit[SymbolNo,0], handw[0,0], z384,' ');
 scline(3);
 write(tfile, '       '+SymSidechr[SymbolNo,3]+'                 '
                       +SymSidechr[SymbolNo,2]+'         ');
 scline(4);

 write(tfile, '     ',SymSuit[SymbolNo,3], handw[3,3], '      ',
                      SymSuit[SymbolNo,3], handw[2,3]);
 scline(5);
 write(tfile, '     ',SymSuit[SymbolNo,2], handw[3,2], '      ',
                      SymSuit[SymbolNo,2], handw[2,2]);
 scline(6);
 write(tfile, '     ',SymSuit[SymbolNo,1], handw[3,1], '      ',
                      SymSuit[SymbolNo,1], handw[2,1]);
 scline(7);
 write(tfile, '     ',SymSuit[SymbolNo,0], handw[3,0], '      ',
                      SymSuit[SymbolNo,0], handw[2,0]);
 scline(8);
 write(tfile, z384,'        '+SymSidechr[SymbolNo,1]+'          ',z384);
 scline(9);

 write(tfile, z384,'      ',SymSuit[SymbolNo,3], handw[1,3], z384,' ');
 scline(10);
 write(tfile, z384,'      ',SymSuit[SymbolNo,2], handw[1,2], z384,' ');
 scline(11);
 write(tfile, z384,'      ',SymSuit[SymbolNo,1], handw[1,1], z384,' ');
 scline(12);
 write(tfile, z384,'      ',SymSuit[SymbolNo,0], handw[1,0], z384,' ');
 scline(13);

 for  i := 14 to nScoreMax do
 begin
   scline(i);
 end;
   writeln(tfile);
   writeln(tfile);
   CloseFile(tfile);

 EXIT:
end;

procedure TFormScT1.FormShow(Sender: TObject);
begin
  if ScreenSize>=1  then
  begin
    Left:=FormMainPtr^.Left+145;
    Top :=FormMainPtr^.Top+105;
  end else
  begin
    Left:=FormMainPtr^.Left+120;
    Top :=FormMainPtr^.Top+35;
  end;
  FormResize(Sender);
end;

procedure TFormScT1.ScoreGrid1DrawCell(Sender: TObject; Col, Row: Longint;
  Rect: TRect; State: TGridDrawState);
begin
  with ScoreGrid1.Canvas do
  begin
    if Row=(PairYourScore-1)  then
    begin
      Brush.Color:=clTeal;
      Font.Color :=clWhite;
      TextRect(Rect, Rect.Left+2, Rect.Top+2, ScoreGrid1.Cells[Col,Row]);
    end  else
    if gdSelected in State  then
    begin
      Brush.Color:=clWindow;
      Font.Color :=clTeal;
      TextRect(Rect, Rect.Left+2, Rect.Top+2, ScoreGrid1.Cells[Col,Row]);
    end;
  end;
end;

end.
