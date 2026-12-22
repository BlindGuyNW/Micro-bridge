unit Unitsco1;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Printers, Dialogs, StdCtrls, Buttons, Grids, ExtCtrls,
  MBglob, MButil;
type
  TFormScO1 = class(TForm)
    ModeLabel: TLabel;
    Label1: TLabel;
    TopBevel: TBevel;
    LabelA: TLabel;
    LabelB: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label9: TLabel;
    Label4: TLabel;
    Label10: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    Label15: TLabel;
    Label16: TLabel;
    Label17: TLabel;
    LabelIMP: TLabel;
    ScoreGrid1: TStringGrid;
    LabelTotal: TLabel;
    LabelTotalIMP: TLabel;
    PrintDialog1: TPrintDialog;
    PrintButton: TBitBtn;
    CloseButton: TBitBtn;
    FileButton: TBitBtn;
    SideLabel1: TLabel;
    SideLabel2: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure ScoreGrid1Click(Sender: TObject);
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
  FormScO1: TFormScO1;

implementation

{$R *.DFM}

procedure TFormScO1.FormCreate(Sender: TObject);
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

  ScoreGrid1.ColWidths[15]:=59;  {3+2.5, 2.5-char for ScrollBar}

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
     ScoreGrid1.ColWidths[15]+20;

  h:=ScoreGrid1.DefaultRowHeight*16+17;

  ScoreGrid1.Width :=w;
  ScoreGrid1.Height:=h;

  if w>TopBevel.Width
    then  ClientWidth:=2*TopBevel.Left+w
    else  ClientWidth:=2*TopBevel.Left+TopBevel.Width;

  ClientHeight:=ScoreGrid1.Top+h
                  +LabelTotal.Height+7;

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
  LabelA.Left    :=Label4.Left;

  Label12.Left   :=Label8.Left +ScoreGrid1.ColWidths[7]
                               +ScoreGrid1.ColWidths[8]+3;
  Label13.Left   :=Label8.Left +ScoreGrid1.ColWidths[7]
                               +ScoreGrid1.ColWidths[8]+3;
  Label14.Left   :=Label13.Left+ScoreGrid1.ColWidths[9]-2;
  Label15.Left   :=Label14.Left+ScoreGrid1.ColWidths[10]+5;
  Label16.Left   :=Label15.Left+ScoreGrid1.ColWidths[11]+1;
  Label17.Left   :=Label16.Left+ScoreGrid1.ColWidths[12]-1;
  SideLabel2.Left:=Label16.Left+ScoreGrid1.ColWidths[12]-1;
  LabelB.Left    :=Label12.Left;

  LabelIMP.Left  :=Label17.Left+ScoreGrid1.ColWidths[13]
                               +ScoreGrid1.ColWidths[14]+3;

  LabelTotal.Top   :=ScoreGrid1.Top+h+2;
  LabelTotalIMP.Top:=ScoreGrid1.Top+h+2;
end;

procedure TFormScO1.CloseButtonClick(Sender: TObject);
begin
 Close;
end;

procedure TFormScO1.FormResize(Sender: TObject);
var
 h:         integer;
begin
  if ScoreGrid1.Width>TopBevel.Width
    then  ClientWidth:=2*ScoreGrid1.Left+ScoreGrid1.Width
    else  ClientWidth:=2*TopBevel.Left+TopBevel.Width;

  h:=ClientHeight-ScoreGrid1.Top
                      -LabelTotal.Height-7;

  if h>=70  then
  begin
    ScoreGrid1.Height:=h;
  end else
  begin
    h:=70;
    ScoreGrid1.Height:=h;
    ClientHeight:=ScoreGrid1.Top+h+LabelTotal.Height+7;
  end;

  LabelTotal.Top   :=ScoreGrid1.Top+h+2;
  LabelTotalIMP.Top:=ScoreGrid1.Top+h+2;

end;

procedure TFormScO1.ScoreGrid1Click(Sender: TObject);
begin
  ScoreGrid1.LeftCol:=0;
end;

procedure TFormScO1.PrintButtonClick(Sender: TObject);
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
 if LocalizationCode=2  then  HeaderOfPrint(PrintText,indent,'Feuille de marque')
                        else  HeaderOfPrint(PrintText,indent,'Original Score');
 headeroflist(PrintText,indent);
 write  (PrintText,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(PrintText,z379);
 Printer.Canvas.Font.Style:=[];
 writeln(PrintText);

 if LocalizationCode=2  then
 begin
   writeln(PrintText,indent,'           <Table de l''équipe A>   <Table de l''équipe B>');
   writeln(PrintText,indent,'      Etui  Con-           Score     Con-           Score');
   writeln(PrintText,indent,' Vuln  n°   trat par  F C  ',SideLabel1.Caption,
                                   '     trat par  F C  ',SideLabel2.Caption,'    IMPs');
 end else
 begin
   writeln(PrintText,indent,'           <Home table of team A>   <Home table of team B>');
   writeln(PrintText,indent,'       Bd.  Con-           Score     Con-           Score');
   writeln(PrintText,indent,' Vul.  No.  tract By  M D  ',SideLabel1.Caption,
                                   '     tract By  M D  ',SideLabel2.Caption,'    IMPs');
 end;

 write(PrintText,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(PrintText,'                                                                  ');
 Printer.Canvas.Font.Style:=[];

 for  i := 1 to 32 do
 begin
   if FormScO1.ScoreGrid1.Cells[0,i-1]<>''  then
   begin
     writeln(PrintText, indent, ' ',
             FormScO1.ScoreGrid1.Cells[0,i-1],' ',
             FormScO1.ScoreGrid1.Cells[1,i-1],'  ',
             FormScO1.ScoreGrid1.Cells[3,i-1],'  ',
             FormScO1.ScoreGrid1.Cells[4,i-1],'  ',
             FormScO1.ScoreGrid1.Cells[5,i-1],
             FormScO1.ScoreGrid1.Cells[6,i-1],'  ',
             FormScO1.ScoreGrid1.Cells[7,i-1],'    ',

             FormScO1.ScoreGrid1.Cells[9,i-1],'  ',
             FormScO1.ScoreGrid1.Cells[10,i-1],'  ',
             FormScO1.ScoreGrid1.Cells[11,i-1],
             FormScO1.ScoreGrid1.Cells[12,i-1],'  ',
             FormScO1.ScoreGrid1.Cells[13,i-1],'     ',

             FormScO1.ScoreGrid1.Cells[15,i-1]);
   end;
 end;

 write(PrintText,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(PrintText,'                                                                  ');
 Printer.Canvas.Font.Style:=[];
 writeln(PrintText,indent,' ',LabelTotal.Caption,'  ',LabelTotalIMP.Caption);

 CloseFile(PrintText);
 Screen.Cursor:=crDefault;

 EXIT:
end;

procedure TFormScO1.FileButtonClick(Sender: TObject);
var
  i:         integer;

begin
  if Open3File(tfile, ListFileName, 1)<>0  then
  begin
    if LocalizationCode=2  then  writeln(tfile,'<Feuille de marque>')
                           else  writeln(tfile,'<Original Score>');
    headeroflist(tfile,'');
    writeln(tfile);

    if LocalizationCode=2  then
    begin
      writeln(tfile,'           <Table de l''équipe A>   <Table de l''équipe B>');
      writeln(tfile,'      Etui  Con-           Score     Con-           Score');
      writeln(tfile,' Vuln  n°   trat par  F C  ',SideLabel1.Caption,
                           '     trat par  F C  ',SideLabel2.Caption,'    IMPs');
    end else
    begin
      writeln(tfile,'           <Home table of team A>   <Home table of team B>');
      writeln(tfile,'       Bd.  Con-           Score     Con-           Score');
      writeln(tfile,' Vul.  No.  tract By  M D  ',SideLabel1.Caption,
                           '     tract By  M D  ',SideLabel2.Caption,'    IMPs');
    end;

    writeln(tfile);

    for  i := 1 to 32 do
    begin
      if FormScO1.ScoreGrid1.Cells[0,i-1]<>''  then
      begin
        writeln(tfile, ' ',
                FormScO1.ScoreGrid1.Cells[0,i-1],' ',
                FormScO1.ScoreGrid1.Cells[1,i-1],'  ',
                FormScO1.ScoreGrid1.Cells[3,i-1],'  ',
                FormScO1.ScoreGrid1.Cells[4,i-1],'  ',
                FormScO1.ScoreGrid1.Cells[5,i-1],
                FormScO1.ScoreGrid1.Cells[6,i-1],'  ',
                FormScO1.ScoreGrid1.Cells[7,i-1],'    ',

                FormScO1.ScoreGrid1.Cells[9,i-1],'  ',
                FormScO1.ScoreGrid1.Cells[10,i-1],'  ',
                FormScO1.ScoreGrid1.Cells[11,i-1],
                FormScO1.ScoreGrid1.Cells[12,i-1],'  ',
                FormScO1.ScoreGrid1.Cells[13,i-1],'     ',

                FormScO1.ScoreGrid1.Cells[15,i-1]);
      end;
    end;
    writeln(tfile);
    writeln(tfile,' ',LabelTotal.Caption,'  ',LabelTotalIMP.Caption);
    writeln(tfile);
    writeln(tfile);
    CloseFile(tfile);
  end;
end;

procedure TFormScO1.FormShow(Sender: TObject);
begin
  if ScreenSize>=1  then
  begin
    Left:=FormMainPtr^.Left+215;
    Top :=FormMainPtr^.Top+130;
  end else
  begin
    Left:=FormMainPtr^.Left+165;
    Top :=FormMainPtr^.Top+55;
  end;
end;

procedure TFormScO1.ScoreGrid1DrawCell(Sender: TObject; Col, Row: Longint;
  Rect: TRect; State: TGridDrawState);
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
