unit Unitscp1;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Printers, Dialogs, Grids, StdCtrls, Buttons, MbGlob, ExtCtrls,
  MButil;

type
  TFormScP1 = class(TForm)
    ScoreGrid1: TStringGrid;
    Label1: TLabel;
    ModeLabel: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    TopBevel: TBevel;
    Label7: TLabel;
    Label8: TLabel;
    Label9: TLabel;
    Label10: TLabel;
    CloseButton: TBitBtn;
    FileButton: TBitBtn;
    PrintButton: TBitBtn;
    LabelMP1: TLabel;
    LabelIMP: TLabel;
    LabelMP2: TLabel;
    LabelTotal: TLabel;
    LabelRank: TLabel;
    PrintDialog1: TPrintDialog;
    SideLabel: TLabel;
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
  FormScP1: TFormScP1;

implementation

{$R *.DFM}

procedure TFormScP1.FormCreate(Sender: TObject);
var
 NullRect:  TGridRect;
 h,w:       integer;
begin

  ScoreGrid1.DefaultRowHeight:=17;

 {Cell Width = 10*n+4,   n:characters}

  ScoreGrid1.ColWidths[0]:=49;  {5, usually 4}
  ScoreGrid1.ColWidths[1]:=24;  {2}
  ScoreGrid1.ColWidths[2]:=1;   {0}
  ScoreGrid1.ColWidths[3]:=54;  {5}
  ScoreGrid1.ColWidths[4]:=14;  {1}
  ScoreGrid1.ColWidths[5]:=24;  {2}
  ScoreGrid1.ColWidths[6]:=24;  {2}
  ScoreGrid1.ColWidths[7]:=54;  {5}
  ScoreGrid1.ColWidths[8]:=1;   {0}
  ScoreGrid1.ColWidths[9]:=89;  {6+2.5, 2.5-char for ScrollBar}

  w:=ScoreGrid1.ColWidths[0]+
     ScoreGrid1.ColWidths[1]+
     ScoreGrid1.ColWidths[2]+
     ScoreGrid1.ColWidths[3]+
     ScoreGrid1.ColWidths[4]+
     ScoreGrid1.ColWidths[5]+
     ScoreGrid1.ColWidths[6]+
     ScoreGrid1.ColWidths[7]+
     ScoreGrid1.ColWidths[8]+
     ScoreGrid1.ColWidths[9]+11;

  h:=ScoreGrid1.DefaultRowHeight*16+17;

  ScoreGrid1.Width :=w;
  ScoreGrid1.Height:=h;

  if w>TopBevel.Width
    then  ClientWidth:=2*TopBevel.Left+w
    else  ClientWidth:=2*TopBevel.Left+TopBevel.Width;

  ClientHeight:=ScoreGrid1.Top+h
                  +LabelTotal.Height*2+7;

  NullRect.Top:=33;
  NullRect.Left:=0;
  NullRect.Bottom:=33;
  NullRect.Right:=0;
  ScoreGrid1.Selection:=NullRect;

  Label2.Left   :=ScoreGrid1.Left+3;
  Label3.Left   :=Label2.Left+ScoreGrid1.ColWidths[0]+1;
  Label9.Left   :=Label2.Left+ScoreGrid1.ColWidths[0]+1;
  Label4.Left   :=Label3.Left+ScoreGrid1.ColWidths[1]
                             +ScoreGrid1.ColWidths[2]+1;                {0}
  Label10.Left  :=Label3.Left+ScoreGrid1.ColWidths[1]
                             +ScoreGrid1.ColWidths[2]+1;                {0}
  Label5.Left   :=Label4.Left+ScoreGrid1.ColWidths[3]-2;
  Label6.Left   :=Label5.Left+ScoreGrid1.ColWidths[4]+5;
  Label7.Left   :=Label6.Left+ScoreGrid1.ColWidths[5]+1;
  Label8.Left   :=Label7.Left+ScoreGrid1.ColWidths[6]-1;
  SideLabel.Left:=Label7.Left+ScoreGrid1.ColWidths[6]-1;
  LabelIMP.Left :=Label8.Left+ScoreGrid1.ColWidths[7]
                             +ScoreGrid1.ColWidths[8]+3;                {0}
  LabelMP1.Left :=Label8.Left+ScoreGrid1.ColWidths[7]
                             +ScoreGrid1.ColWidths[8]+3;                {0}
  LabelMP2.Left :=Label8.Left+ScoreGrid1.ColWidths[7]
                             +ScoreGrid1.ColWidths[8]+3;                {0}

  LabelTotal.Top:=ScoreGrid1.Top+h+2;
  LabelRank.Top :=ScoreGrid1.Top+h+LabelTotal.Height+2;

end;
procedure TFormScP1.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TFormScP1.FormResize(Sender: TObject);
var
 h:         integer;
begin
  if ScoreGrid1.Width>TopBevel.Width
    then  ClientWidth:=2*ScoreGrid1.Left+ScoreGrid1.Width
    else  ClientWidth:=2*TopBevel.Left+TopBevel.Width;

  if LabelTotal.Visible
     then  h:=ClientHeight-ScoreGrid1.Top-LabelTotal.Height*2-7
     else  h:=ClientHeight-ScoreGrid1.Top-7;

  if h>=50  then
  begin
    ScoreGrid1.Height:=h;
  end else
  begin
    h:=50;
    ScoreGrid1.Height:=h;
    if LabelTotal.Visible
       then  ClientHeight:=ScoreGrid1.Top+h+LabelTotal.Height*2+7
       else  ClientHeight:=ScoreGrid1.Top+h+7;
  end;

  LabelTotal.Top:=ScoreGrid1.Top+h+2;
  LabelRank.Top :=ScoreGrid1.Top+h+LabelTotal.Height+2;

end;

procedure TFormScP1.ScoreGrid1Click(Sender: TObject);
begin
  ScoreGrid1.LeftCol:=0;
end;

procedure TFormScP1.PrintButtonClick(Sender: TObject);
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
 if LocalizationCode=2  then
 begin
   if (reviewmode1=1) or (reviewmode2=1)
     then  HeaderOfPrint(PrintText,indent,'Score enregistrÅE')
     else  HeaderOfPrint(PrintText,indent,'Score personnel');
 end else
 begin
   if (reviewmode1=1) or (reviewmode2=1)
     then  HeaderOfPrint(PrintText,indent,'Recorded Score')
     else  HeaderOfPrint(PrintText,indent,'Private Score');
 end;
 headeroflist(PrintText,indent);
 write  (PrintText,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(PrintText,z379);
 Printer.Canvas.Font.Style:=[];
 writeln(PrintText);

 if LocalizationCode=2  then
 begin
   write(PrintText,indent,'      Etui  Con-           Score');
   if (pairfilemode<>0) and
      (pairmatchtype=0) then writeln(PrintText,'        ')
                        else writeln(PrintText);
   write(PrintText,indent,' Vuln  n∞   trat par  F C  ',SideLabel.Caption);

   if (pairfilemode<>0) and
      (pairmatchtype=0) then writeln(PrintText,'  Topage') else
   if (pairfilemode<>0) and
      (pairmatchtype=1) then writeln(PrintText,'    IMPs') else
   if (pairfilemode<>0) and
      (pairmatchtype=2) then writeln(PrintText,'    IMPs') else writeln(PrintText);
 end else
 begin
   write(PrintText,indent,'       Bd.  Con-           Score');
   if (pairfilemode<>0) and
      (pairmatchtype=0) then writeln(PrintText,'  Match ')
                        else writeln(PrintText);
   write(PrintText,indent,' Vul.  No.  tract By  M D  ',SideLabel.Caption);

   if (pairfilemode<>0) and
      (pairmatchtype=0) then writeln(PrintText,'  Points') else
   if (pairfilemode<>0) and
      (pairmatchtype=1) then writeln(PrintText,'    IMPs') else
   if (pairfilemode<>0) and
      (pairmatchtype=2) then writeln(PrintText,'    IMPs') else writeln(PrintText);
 end;

 write(PrintText,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 if pairfilemode=0    then writeln(PrintText,'                                  ')
                      else writeln(PrintText,'                                         ');
 Printer.Canvas.Font.Style:=[];

 for  i := 1 to 32 do
 begin
   if FormScP1.ScoreGrid1.Cells[0,i-1]<>''  then
   begin
     write(PrintText, indent, ' ',
           FormScP1.ScoreGrid1.Cells[0,i-1],' ',
           FormScP1.ScoreGrid1.Cells[1,i-1],'  ',
           FormScP1.ScoreGrid1.Cells[3,i-1],'  ',
           FormScP1.ScoreGrid1.Cells[4,i-1],'  ',
           FormScP1.ScoreGrid1.Cells[5,i-1],
           FormScP1.ScoreGrid1.Cells[6,i-1],'  ',
           FormScP1.ScoreGrid1.Cells[7,i-1]);
     if pairfilemode=0  then writeln(PrintText)
                        else writeln(PrintText,'  ',FormScP1.ScoreGrid1.Cells[9,i-1]);
   end;
 end;

 write(PrintText,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 if pairfilemode=0    then writeln(PrintText,'                                  ')
                      else writeln(PrintText,'                                         ');
 Printer.Canvas.Font.Style:=[];
 if LabelTotal.Visible  then  writeln(PrintText,indent,' '+LabelTotal.Caption);
 if LabelRank.Visible   then  writeln(PrintText,indent,' '+LabelRank.Caption);

 CloseFile(PrintText);
 Screen.Cursor:=crDefault;

 EXIT:
end;

procedure TFormScP1.FileButtonClick(Sender: TObject);
var
  i:         integer;

begin
  if Open3File(tfile, ListFileName, 1)<>0  then
  begin
    if LocalizationCode=2  then
    begin
      if (reviewmode1=1) or (reviewmode2=1)
        then  writeln(tfile,'<Score enregistrÅE')
        else  writeln(tfile,'<Score Personnel>');
    end else
    begin
      if (reviewmode1=1) or (reviewmode2=1)
        then  writeln(tfile,'<Recorded Score>')
        else  writeln(tfile,'<Private Score>');
    end;
    headeroflist(tfile,'');
    writeln(tfile);

    if LocalizationCode=2  then
    begin
      write(tfile,'      Etui  Con-           Score');
      if (pairfilemode<>0) and
         (pairmatchtype=0) then writeln(tfile,'  Topage')
                           else writeln(tfile);
      write(tfile,' Vuln  n∞   trat par  F C  ',SideLabel.Caption);

      if (pairfilemode<>0) and
         (pairmatchtype=0) then writeln(tfile,'        ') else
      if (pairfilemode<>0) and
         (pairmatchtype=1) then writeln(tfile,'    IMPs') else
      if (pairfilemode<>0) and
         (pairmatchtype=2) then writeln(tfile,'    IMPs') else writeln(tfile);
    end else
    begin
      write(tfile,'       Bd.  Con-           Score');
      if (pairfilemode<>0) and
         (pairmatchtype=0) then writeln(tfile,'  Match ')
                           else writeln(tfile);
      write(tfile,' Vul.  No.  tract By  M D  ',SideLabel.Caption);

      if (pairfilemode<>0) and
         (pairmatchtype=0) then writeln(tfile,'  Points') else
      if (pairfilemode<>0) and
         (pairmatchtype=1) then writeln(tfile,'    IMPs') else
      if (pairfilemode<>0) and
         (pairmatchtype=2) then writeln(tfile,'    IMPs') else writeln(tfile);
    end;

    writeln(tfile);

    for  i := 1 to 32 do
    begin
      if FormScP1.ScoreGrid1.Cells[0,i-1]<>''  then
      begin
        write(tfile, ' ',
              FormScP1.ScoreGrid1.Cells[0,i-1],' ',
              FormScP1.ScoreGrid1.Cells[1,i-1],'  ',
              FormScP1.ScoreGrid1.Cells[3,i-1],'  ',
              FormScP1.ScoreGrid1.Cells[4,i-1],'  ',
              FormScP1.ScoreGrid1.Cells[5,i-1],
              FormScP1.ScoreGrid1.Cells[6,i-1],'  ',
              FormScP1.ScoreGrid1.Cells[7,i-1]);
        if pairfilemode=0  then writeln(tfile)
                           else writeln(tfile,'  ',FormScP1.ScoreGrid1.Cells[9,i-1]);
      end;
    end;
    writeln(tfile);
    if LabelTotal.Visible  then  writeln(tfile,' '+LabelTotal.Caption);
    if LabelRank.Visible   then  writeln(tfile,' '+LabelRank.Caption);
    writeln(tfile);
    writeln(tfile);
    CloseFile(tfile);
  end;
end;

procedure TFormScP1.FormShow(Sender: TObject);
begin
  if ScreenSize>=1  then
  begin
    Left:=FormMainPtr^.Left+75;
    Top :=FormMainPtr^.Top+80;
  end else
  begin
    Left:=FormMainPtr^.Left+55;
    Top :=FormMainPtr^.Top+15;
  end;
  FormResize(Sender);
end;

procedure TFormScP1.ScoreGrid1DrawCell(Sender: TObject; Col, Row: Longint;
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
