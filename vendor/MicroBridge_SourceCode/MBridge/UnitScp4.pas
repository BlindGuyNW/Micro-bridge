unit UnitScp4;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Printers, Dialogs, Grids, StdCtrls, Buttons, ExtCtrls,
  MBglob, MButil;

type
  TFormScP4 = class(TForm)
    ModeLabel: TLabel;
    Label1: TLabel;
    PrintDialog1: TPrintDialog;
    FileButton: TBitBtn;
    PrintButton: TBitBtn;
    CloseButton: TBitBtn;
    TopBevel: TBevel;
    LabelA: TLabel;
    LabelYou: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label9: TLabel;
    Label4: TLabel;
    Label10: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    SideLabel1: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    Label15: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    SideLabel2: TLabel;
    LabelIMPA: TLabel;
    ScoreGrid1: TStringGrid;
    LabelTotalIMPA: TLabel;
    LabelTotalA: TLabel;
    LabelB: TLabel;
    Label18: TLabel;
    Label19: TLabel;
    Label20: TLabel;
    Label21: TLabel;
    Label22: TLabel;
    Label23: TLabel;
    SideLabel3: TLabel;
    LabelIMPB: TLabel;
    LabelTotalB: TLabel;
    LabelTotalIMPB: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure ScoreGrid1Click(Sender: TObject);
    procedure PrintButtonClick(Sender: TObject);
    procedure FileButtonClick(Sender: TObject);
    procedure ScoreGrid1DrawCell(Sender: TObject; Col, Row: Integer;
      Rect: TRect; State: TGridDrawState);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormScP4: TFormScP4;

implementation

{$R *.DFM}

procedure TFormScP4.FormCreate(Sender: TObject);
var
 NullRect:  TGridRect;
 h,w:       integer;
begin
  ScoreGrid1.DefaultRowHeight:=17;

 {Cell Width = 10*n+4,   n:characters}

  ScoreGrid1.ColWidths[0] :=49;  {5, usually 4}
  ScoreGrid1.ColWidths[1] :=24;  {2}
  ScoreGrid1.ColWidths[2] :=1;   {0}
  ScoreGrid1.ColWidths[3] :=54;  {5}
  ScoreGrid1.ColWidths[4] :=14;  {1}
  ScoreGrid1.ColWidths[5] :=24;  {2}
  ScoreGrid1.ColWidths[6] :=24;  {2}
  ScoreGrid1.ColWidths[7] :=54;  {5}

  ScoreGrid1.ColWidths[8] :=1;   {0}
  ScoreGrid1.ColWidths[9] :=54;  {5}
  ScoreGrid1.ColWidths[10]:=14;  {1}
  ScoreGrid1.ColWidths[11]:=24;  {2}
  ScoreGrid1.ColWidths[12]:=24;  {2}
  ScoreGrid1.ColWidths[13]:=54;  {5}
  ScoreGrid1.ColWidths[14]:=1;   {0}

  ScoreGrid1.ColWidths[15]:=34;  {3}

  ScoreGrid1.ColWidths[16]:=1;   {0}
  ScoreGrid1.ColWidths[17]:=54;  {5}
  ScoreGrid1.ColWidths[18]:=14;  {1}
  ScoreGrid1.ColWidths[19]:=24;  {2}
  ScoreGrid1.ColWidths[20]:=24;  {2}
  ScoreGrid1.ColWidths[21]:=54;  {5}
  ScoreGrid1.ColWidths[22]:=1;   {0}

  ScoreGrid1.ColWidths[23]:=59;  {3+2.5, 2.5-char for ScrollBar}

  w:=ScoreGrid1.ColWidths[0]+
     ScoreGrid1.ColWidths[1]+
     ScoreGrid1.ColWidths[2]+
     ScoreGrid1.ColWidths[3]+
     ScoreGrid1.ColWidths[4]+
     ScoreGrid1.ColWidths[5]+
     ScoreGrid1.ColWidths[6]+
     ScoreGrid1.ColWidths[7]+
     ScoreGrid1.ColWidths[8]+
     ScoreGrid1.ColWidths[9]+
     ScoreGrid1.ColWidths[10]+
     ScoreGrid1.ColWidths[11]+
     ScoreGrid1.ColWidths[12]+
     ScoreGrid1.ColWidths[13]+
     ScoreGrid1.ColWidths[14]+
     ScoreGrid1.ColWidths[15]+
     ScoreGrid1.ColWidths[16]+
     ScoreGrid1.ColWidths[17]+
     ScoreGrid1.ColWidths[18]+
     ScoreGrid1.ColWidths[19]+
     ScoreGrid1.ColWidths[20]+
     ScoreGrid1.ColWidths[21]+
     ScoreGrid1.ColWidths[22]+
     ScoreGrid1.ColWidths[23]+28;

  h:=ScoreGrid1.DefaultRowHeight*16+17;
  ScoreGrid1.Width :=w;
  ScoreGrid1.Height:=h;

  if w>TopBevel.Width
    then  ClientWidth:=2*TopBevel.Left+w
    else  ClientWidth:=2*TopBevel.Left+TopBevel.Width;

  ClientHeight:=ScoreGrid1.Top+h
                  +LabelTotalA.Height+7;

  NullRect.Top:=33;
  NullRect.Left:=0;
  NullRect.Bottom:=33;
  NullRect.Right:=0;
  ScoreGrid1.Selection:=NullRect;

  Label2.Left    :=ScoreGrid1.Left+3;
  Label3.Left    :=Label2.Left +ScoreGrid1.ColWidths[0]+1;
  Label9.Left    :=Label2.Left +ScoreGrid1.ColWidths[0]+1;
  Label4.Left    :=Label3.Left +ScoreGrid1.ColWidths[1]
                               +ScoreGrid1.ColWidths[2]+1;
  Label10.Left   :=Label3.Left +ScoreGrid1.ColWidths[1]
                               +ScoreGrid1.ColWidths[2]+1;
  Label5.Left    :=Label4.Left +ScoreGrid1.ColWidths[3]-2;
  Label6.Left    :=Label5.Left +ScoreGrid1.ColWidths[4]+5;
  Label7.Left    :=Label6.Left +ScoreGrid1.ColWidths[5]+1;
  Label8.Left    :=Label7.Left +ScoreGrid1.ColWidths[6]-1;
  SideLabel1.Left:=Label7.Left +ScoreGrid1.ColWidths[6]-1;
  LabelYou.Left  :=Label4.Left;

  Label12.Left   :=Label8.Left +ScoreGrid1.ColWidths[7]
                               +ScoreGrid1.ColWidths[8]+3;
  Label13.Left   :=Label8.Left +ScoreGrid1.ColWidths[7]
                               +ScoreGrid1.ColWidths[8]+3;
  Label14.Left   :=Label13.Left+ScoreGrid1.ColWidths[9]-2;
  Label15.Left   :=Label14.Left+ScoreGrid1.ColWidths[10]+5;
  Label16.Left   :=Label15.Left+ScoreGrid1.ColWidths[11]+1;
  Label17.Left   :=Label16.Left+ScoreGrid1.ColWidths[12]-1;
  SideLabel2.Left:=Label16.Left+ScoreGrid1.ColWidths[12]-1;
  LabelA.Left    :=Label12.Left;

  LabelIMPA.Left :=Label17.Left+ScoreGrid1.ColWidths[13]
                             +ScoreGrid1.ColWidths[14]+3;

  Label18.Left   :=LabelIMPA.Left +ScoreGrid1.ColWidths[15]
                                  +ScoreGrid1.ColWidths[16]+3;
  Label19.Left   :=LabelIMPA.Left +ScoreGrid1.ColWidths[15]
                                  +ScoreGrid1.ColWidths[16]+3;
  Label20.Left   :=Label19.Left+ScoreGrid1.ColWidths[17]-2;
  Label21.Left   :=Label20.Left+ScoreGrid1.ColWidths[18]+5;
  Label22.Left   :=Label21.Left+ScoreGrid1.ColWidths[19]+1;
  Label23.Left   :=Label22.Left+ScoreGrid1.ColWidths[20]-1;
  SideLabel3.Left:=Label22.Left+ScoreGrid1.ColWidths[20]-1;
  LabelB.Left    :=Label18.Left;

  LabelIMPB.Left :=Label23.Left+ScoreGrid1.ColWidths[21]
                             +ScoreGrid1.ColWidths[22]+3;

  LabelTotalA.Top   :=ScoreGrid1.Top+h+2;
  LabelTotalIMPA.Top:=ScoreGrid1.Top+h+2;
  LabelTotalB.Top   :=ScoreGrid1.Top+h+2;
  LabelTotalIMPB.Top:=ScoreGrid1.Top+h+2;
end;

procedure TFormScP4.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TFormScP4.FormResize(Sender: TObject);
var
 h:         integer;
begin
  if ScoreGrid1.Width>TopBevel.Width
    then  ClientWidth:=2*ScoreGrid1.Left+ScoreGrid1.Width
    else  ClientWidth:=2*TopBevel.Left+TopBevel.Width;

  h:=ClientHeight-ScoreGrid1.Top
                      -LabelTotalA.Height-7;

  if h>=70  then
  begin
    ScoreGrid1.Height:=h;
  end else
  begin
    h:=70;
    ScoreGrid1.Height:=h;
    ClientHeight:=ScoreGrid1.Top+h+LabelTotalA.Height+7;
  end;

  LabelTotalA.Top:=ScoreGrid1.Top+h+2;
  LabelTotalIMPA.Top:=ScoreGrid1.Top+h+2;
  LabelTotalB.Top:=ScoreGrid1.Top+h+2;
  LabelTotalIMPB.Top:=ScoreGrid1.Top+h+2;

end;

procedure TFormScP4.ScoreGrid1Click(Sender: TObject);
begin
  ScoreGrid1.LeftCol:=0;
end;

procedure TFormScP4.PrintButtonClick(Sender: TObject);
var
  PrintText: TextFile;
  indent:    string;
  i:         integer;
label  EXIT;

begin
 if not PrintDialog1.Execute  then  goto EXIT;

 Screen.Cursor:=crHourglass;
 AssignPrn(PrintText);
 Rewrite(PrintText);

 indent:='          ';
 if LocalizationCode=2
   then  HeaderOfPrint(PrintText,indent,'Score Personnel')
   else  HeaderOfPrint(PrintText,indent,'Private Score');
 headeroflist(PrintText,indent);
 write  (PrintText,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(PrintText,z379);
 Printer.Canvas.Font.Style:=[];
 writeln(PrintText);

 if LocalizationCode=2  then
 begin
   writeln(PrintText,indent,'       <Table de votre équipe>  <Table de l''équipe A>   <Table de l''équipe B>');
   writeln(PrintText,indent,'      Etui Con-         Score   Con-         Score       Con-         Score');
   writeln(PrintText,indent,' Vuln  n°  trat par F C ',SideLabel1.Caption,
                                    '   trat par F C ',SideLabel2.Caption,' IMPs',
                                     '  trat par F C ',SideLabel3.Caption,' IMPs');
 end else
 begin
   writeln(PrintText,indent,'           <Your Home Table>    <Home Table of Team A>   <Home Table of Team B>');
   writeln(PrintText,indent,'       Bd. Con-         Score   Con-         Score       Con-         Score');
   writeln(PrintText,indent,' Vul.  No. tract By M D ',SideLabel1.Caption,
                                    '   tract By M D ',SideLabel2.Caption,' IMPs',
                                     '  tract By M D ',SideLabel3.Caption,' IMPs');
 end;

 write(PrintText,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(PrintText,'                                                                                ');
 Printer.Canvas.Font.Style:=[];

 for  i := 1 to 32 do
 begin
   if FormScP4.ScoreGrid1.Cells[0,i-1]<>''  then
   begin
     writeln(PrintText, indent, ' ',
             FormScP4.ScoreGrid1.Cells[0,i-1],' ',
             FormScP4.ScoreGrid1.Cells[1,i-1],' ',
             FormScP4.ScoreGrid1.Cells[3,i-1],'  ',
             FormScP4.ScoreGrid1.Cells[4,i-1],' ',
             FormScP4.ScoreGrid1.Cells[5,i-1],
             FormScP4.ScoreGrid1.Cells[6,i-1],' ',
             FormScP4.ScoreGrid1.Cells[7,i-1],'  ',

             FormScP4.ScoreGrid1.Cells[9,i-1],'  ',
             FormScP4.ScoreGrid1.Cells[10,i-1],' ',
             FormScP4.ScoreGrid1.Cells[11,i-1],
             FormScP4.ScoreGrid1.Cells[12,i-1],' ',
             FormScP4.ScoreGrid1.Cells[13,i-1],' ',
             FormScP4.ScoreGrid1.Cells[15,i-1],'  ',

             FormScP4.ScoreGrid1.Cells[17,i-1],'  ',
             FormScP4.ScoreGrid1.Cells[18,i-1],' ',
             FormScP4.ScoreGrid1.Cells[19,i-1],
             FormScP4.ScoreGrid1.Cells[20,i-1],' ',
             FormScP4.ScoreGrid1.Cells[21,i-1],' ',
             FormScP4.ScoreGrid1.Cells[23,i-1]);
   end;
 end;

 write(PrintText,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(PrintText,'                                                                                ');
 Printer.Canvas.Font.Style:=[];
 writeln(PrintText,indent,' ',LabelTotalA.Caption,'  ',LabelTotalIMPA.Caption,
                       '    ',LabelTotalB.Caption,'  ',LabelTotalIMPB.Caption);

 CloseFile(PrintText);
 Screen.Cursor:=crDefault;

 EXIT:
end;

procedure TFormScP4.FileButtonClick(Sender: TObject);
var
  i:         integer;

begin
  if Open3File(tfile, ListFileName, 1)<>0  then
  begin
    if LocalizationCode=2
      then  writeln(tfile,'<Score Personnel>')
      else  writeln(tfile,'<Private Score>');
    headeroflist(tfile,'');
    writeln(tfile);

    if LocalizationCode=2  then
    begin
      writeln(tfile,'       <Table de votre équipe>  <Table de l''équipe A>   <Table de l''équipe B>');
      writeln(tfile,'      Etui Con-         Score   Con-         Score       Con-         Score');
      writeln(tfile,' Vuln  n°  trat par F C ',SideLabel1.Caption,
                            '   trat par F C ',SideLabel2.Caption,' IMPs',
                             '  trat par F C ',SideLabel3.Caption,' IMPs');
    end else
    begin
      writeln(tfile,'           <Your Home Table>    <Home Table of Team A>   <Home Table of Team B>');
      writeln(tfile,'       Bd. Con-         Score   Con-         Score       Con-         Score');
      writeln(tfile,' Vul.  No. tract By M D ',SideLabel1.Caption,
                            '   tract By M D ',SideLabel2.Caption,' IMPs',
                             '  tract By M D ',SideLabel3.Caption,' IMPs');
    end;

    writeln(tfile);

    for  i := 1 to 32 do
    begin
      if FormScP4.ScoreGrid1.Cells[0,i-1]<>''  then
      begin
        writeln(tfile, ' ',
                FormScP4.ScoreGrid1.Cells[0,i-1],' ',
                FormScP4.ScoreGrid1.Cells[1,i-1],' ',
                FormScP4.ScoreGrid1.Cells[3,i-1],'  ',
                FormScP4.ScoreGrid1.Cells[4,i-1],' ',
                FormScP4.ScoreGrid1.Cells[5,i-1],
                FormScP4.ScoreGrid1.Cells[6,i-1],' ',
                FormScP4.ScoreGrid1.Cells[7,i-1],'  ',

                FormScP4.ScoreGrid1.Cells[9,i-1],'  ',
                FormScP4.ScoreGrid1.Cells[10,i-1],' ',
                FormScP4.ScoreGrid1.Cells[11,i-1],
                FormScP4.ScoreGrid1.Cells[12,i-1],' ',
                FormScP4.ScoreGrid1.Cells[13,i-1],' ',
                FormScP4.ScoreGrid1.Cells[15,i-1],'  ',

                FormScP4.ScoreGrid1.Cells[17,i-1],'  ',
                FormScP4.ScoreGrid1.Cells[18,i-1],' ',
                FormScP4.ScoreGrid1.Cells[19,i-1],
                FormScP4.ScoreGrid1.Cells[20,i-1],' ',
                FormScP4.ScoreGrid1.Cells[21,i-1],' ',
                FormScP4.ScoreGrid1.Cells[23,i-1]);
      end;
    end;
    writeln(tfile);
    writeln(tfile,' ', LabelTotalA.Caption,'  ',LabelTotalIMPA.Caption,
               '    ', LabelTotalB.Caption,'  ',LabelTotalIMPB.Caption);
    writeln(tfile);
    writeln(tfile);
    CloseFile(tfile);
  end;
end;

procedure TFormScP4.ScoreGrid1DrawCell(Sender: TObject; Col,
  Row: Integer; Rect: TRect; State: TGridDrawState);
begin
  with ScoreGrid1.Canvas do
  begin
    if gdSelected in State  then
    begin
      Brush.Color:=clWindow;
      Font.Color :=clTeal;
      TextRect(Rect, Rect.Left+2, Rect.Top+2, ScoreGrid1.Cells[Col,Row]);
    end;
  end;
end;

end.
