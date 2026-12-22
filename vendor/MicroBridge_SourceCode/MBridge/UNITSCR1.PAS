unit Unitscr1;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Printers, Dialogs, Grids, ExtCtrls, StdCtrls, Buttons,
  MBglob, MButil;

type
  TFormScR1 = class(TForm)
    ModeLabel: TLabel;
    Label1: TLabel;
    FileButton: TBitBtn;
    PrintButton: TBitBtn;
    CloseButton: TBitBtn;
    TopBevel: TBevel;
    ScoreGrid1: TStringGrid;
    LabelTotal: TLabel;
    LabelRank: TLabel;
    PrintDialog1: TPrintDialog;
    LabelEstimate: TLabel;
    procedure CloseButtonClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure ScoreGrid1Click(Sender: TObject);
    procedure FileButtonClick(Sender: TObject);
    procedure PrintButtonClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure ScoreGrid1DrawCell(Sender: TObject; Col, Row: Longint;
      Rect: TRect; State: TGridDrawState);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormScR1: TFormScR1;

implementation

{$R *.DFM}

procedure TFormScR1.CloseButtonClick(Sender: TObject);
begin
 Close;
end;

procedure TFormScR1.FormCreate(Sender: TObject);
var
 i,h,w:       integer;
begin
  ScoreGrid1.DefaultRowHeight:=17;

 {Cell Width = 10*n+4,   n:characters}

  ScoreGrid1.ColWidths[0]:=44; {4}

  for i:=1 to 4 do
    ScoreGrid1.ColWidths[i]:=74; {7}

  ScoreGrid1.ColWidths[5]:=99; {7+2.5, 2.5-char for ScrollBar}

  w:=7;
  for i:=0 to 5 do w:=w+ScoreGrid1.ColWidths[i];

  h:=ScoreGrid1.DefaultRowHeight*15+14;

  ScoreGrid1.Width :=w;
  ScoreGrid1.Height:=h;

  with ScoreGrid1 do
  begin
   Cells[0,0] :='  1-';
   Cells[0,1] :='  6-';
   Cells[0,2] :=' 11-';
   Cells[0,3] :=' 16-';
   Cells[0,4] :=' 21-';
   Cells[0,5] :=' 26-';
   Cells[0,6] :=' 31-';
   Cells[0,7] :=' 36-';
   Cells[0,8] :=' 41-';
   Cells[0,9] :=' 46-';
   Cells[0,10]:=' 51-';
   Cells[0,11]:=' 56-';
   Cells[0,12]:=' 61-';
   Cells[0,13]:=' 66-';
   Cells[0,14]:=' 71-';
   Cells[0,15]:=' 76-';
   Cells[0,16]:=' 81-';
   Cells[0,17]:=' 86-';
   Cells[0,18]:=' 91-';
   Cells[0,19]:=' 96-';
   Cells[0,20]:='101-';
   Cells[0,21]:='106-';
   Cells[0,22]:='111-';
   Cells[0,23]:='116-';
   Cells[0,24]:='121-';
   Cells[0,25]:='126-';
   Cells[0,26]:='131-';
   Cells[0,27]:='136-';
   Cells[0,28]:='141-';
   Cells[0,29]:='146-';
   Cells[0,30]:='151-';
   Cells[0,31]:='156-';
   Cells[0,32]:='161-';
   Cells[0,33]:='166-';
   Cells[0,34]:='171-';
   Cells[0,35]:='176-';
   Cells[0,36]:='181-';
   Cells[0,37]:='186-';
   Cells[0,38]:='191-';
   Cells[0,39]:='196-';
   Cells[0,40]:='201-';
   Cells[0,41]:='206-';
   Cells[0,42]:='211-';
   Cells[0,43]:='216-';
   Cells[0,44]:='221-';
   Cells[0,45]:='226-';
   Cells[0,46]:='231-';
   Cells[0,47]:='236-';
   Cells[0,48]:='241-';
   Cells[0,49]:='246-';
   Cells[0,50]:='251-';
   Cells[0,51]:='256-';
   Cells[0,52]:='261-';
   Cells[0,53]:='266-';
   Cells[0,54]:='271-';
   Cells[0,55]:='276-';
   Cells[0,56]:='281-';
   Cells[0,57]:='286-';
   Cells[0,58]:='291-';
   Cells[0,59]:='296-';

   Cells[0,60]:='301-';
   Cells[0,61]:='306-';
   Cells[0,62]:='311-';
   Cells[0,63]:='316-';
   Cells[0,64]:='321-';
   Cells[0,65]:='326-';
   Cells[0,66]:='331-';
   Cells[0,67]:='336-';
   Cells[0,68]:='341-';
   Cells[0,69]:='346-';
   Cells[0,70]:='351-';
   Cells[0,71]:='356-';
   Cells[0,72]:='361-';
   Cells[0,73]:='366-';
   Cells[0,74]:='371-';
   Cells[0,75]:='376-';
   Cells[0,76]:='381-';
   Cells[0,77]:='386-';
   Cells[0,78]:='391-';
   Cells[0,79]:='396-';
   Cells[0,80]:='401-';
   Cells[0,81]:='406-';
   Cells[0,82]:='411-';
   Cells[0,83]:='416-';
   Cells[0,84]:='421-';
   Cells[0,85]:='426-';
   Cells[0,86]:='431-';
   Cells[0,87]:='436-';
   Cells[0,88]:='441-';
   Cells[0,89]:='446-';
   Cells[0,90]:='451-';
   Cells[0,91]:='456-';
   Cells[0,92]:='461-';
   Cells[0,93]:='466-';
   Cells[0,94]:='471-';
   Cells[0,95]:='476-';
   Cells[0,96]:='481-';
   Cells[0,97]:='486-';
   Cells[0,98]:='491-';
   Cells[0,99]:='496-';

   Cells[0,100]:='501-';
   Cells[0,101]:='506-';
   Cells[0,102]:='511-';
   Cells[0,103]:='516-';
   Cells[0,104]:='521-';
   Cells[0,105]:='526-';
   Cells[0,106]:='531-';
   Cells[0,107]:='536-';
   Cells[0,108]:='541-';
   Cells[0,109]:='546-';
   Cells[0,110]:='551-';
   Cells[0,111]:='556-';
   Cells[0,112]:='561-';
   Cells[0,113]:='566-';
   Cells[0,114]:='571-';
   Cells[0,115]:='576-';
   Cells[0,116]:='581-';
   Cells[0,117]:='586-';
   Cells[0,118]:='591-';
   Cells[0,119]:='596-';
   Cells[0,120]:='601-';
   Cells[0,121]:='606-';
   Cells[0,122]:='611-';
   Cells[0,123]:='616-';
   Cells[0,124]:='621-';
   Cells[0,125]:='626-';
   Cells[0,126]:='631-';
   Cells[0,127]:='636-';
   Cells[0,128]:='641-';
   Cells[0,129]:='646-';
   Cells[0,130]:='651-';
   Cells[0,131]:='656-';
   Cells[0,132]:='661-';
   Cells[0,133]:='666-';
   Cells[0,134]:='671-';
   Cells[0,135]:='676-';
   Cells[0,136]:='681-';
   Cells[0,137]:='686-';
   Cells[0,138]:='691-';
   Cells[0,139]:='696-';
   Cells[0,140]:='701-';
   Cells[0,141]:='706-';
   Cells[0,142]:='711-';
   Cells[0,143]:='716-';
   Cells[0,144]:='721-';
   Cells[0,145]:='726-';
   Cells[0,146]:='731-';
   Cells[0,147]:='736-';
   Cells[0,148]:='741-';
   Cells[0,149]:='746-';
   Cells[0,150]:='751-';
   Cells[0,151]:='756-';
   Cells[0,152]:='761-';
   Cells[0,153]:='766-';
   Cells[0,154]:='771-';
   Cells[0,155]:='776-';
   Cells[0,156]:='781-';
   Cells[0,157]:='786-';
   Cells[0,158]:='791-';
   Cells[0,159]:='796-';
  end;

  if w>TopBevel.Width
    then  ClientWidth:=2*TopBevel.Left+w
    else  ClientWidth:=2*TopBevel.Left+TopBevel.Width;

  ClientHeight:=ScoreGrid1.Top+h
                  +LabelTotal.Height*2+7;

  LabelTotal.Top:=ScoreGrid1.Top+h+2;
  LabelEstimate.Top :=ScoreGrid1.Top+h+LabelTotal.Height+2;

end;

procedure TFormScR1.FormResize(Sender: TObject);
var
 h:         integer;
begin
  if ScoreGrid1.Width>TopBevel.Width
    then  ClientWidth:=2*ScoreGrid1.Left+ScoreGrid1.Width
    else  ClientWidth:=2*TopBevel.Left+TopBevel.Width;

  h:=ClientHeight-ScoreGrid1.Top
                      -LabelTotal.Height*2-7;

  if h>=50  then
  begin
    ScoreGrid1.Height:=h;
  end else
  begin
    h:=50;
    ScoreGrid1.Height:=h;
    ClientHeight:=ScoreGrid1.Top+h+LabelTotal.Height*2+7;
  end;

  LabelTotal.Top:=ScoreGrid1.Top+h+2;
  LabelEstimate.Top :=ScoreGrid1.Top+h+LabelTotal.Height+2;
end;

procedure TFormScR1.ScoreGrid1Click(Sender: TObject);
begin
 ScoreGrid1.LeftCol:=1;
end;

procedure TFormScR1.FileButtonClick(Sender: TObject);
var
  i, j:         integer;

begin
  if Open3File(tfile, ListFileName, 1)<>0  then
  begin
    if LocalizationCode=2
      then  writeln(tfile,'<Classement>')
      else  writeln(tfile,'<Ranking Sheet>');
    headeroflist(tfile,'');
    writeln(tfile);
    if LabelRank.Visible  then  writeln(tfile,' ',LabelRank.Caption);
    writeln(tfile);

    for  j := 0 to (nPairMax div 5)-1 do
    begin
      if FormScR1.ScoreGrid1.Cells[1,j]<>''  then
      begin
        for i:= 0 to 5 do
        begin
          if (dup.board<>0) and (i=YourRankX) and (j=YourRankY)
             then  write(tfile,'<',copy(FormScR1.ScoreGrid1.Cells[i,j]+'       ',1,7),'>')
             else  write(tfile,' ',copy(FormScR1.ScoreGrid1.Cells[i,j]+'       ',1,7),' ');
        end;
        writeln(tfile);
      end;
    end;
    writeln(tfile);
    if LabelTotal.Visible     then  writeln(tfile,' '+LabelTotal.Caption);
    if LabelEstimate.Visible  then  writeln(tfile,' '+LabelEstimate.Caption);
    writeln(tfile);
    writeln(tfile);
    CloseFile(tfile);
  end;
end;

procedure TFormScR1.PrintButtonClick(Sender: TObject);
var
  PrintText: TextFile;
  indent:    string;
  i, j:         integer;
label  EXIT;

begin
 if not PrintDialog1.Execute  then  goto EXIT;

 Screen.Cursor:=crHourglass;
 AssignPrn(PrintText);
 Rewrite(PrintText);

 indent:='          ';
 if LocalizationCode=2
   then  HeaderOfPrint(PrintText,indent,'Classement')
   else  HeaderOfPrint(PrintText,indent,'Ranking Sheet');
 headeroflist(PrintText,indent);
 write  (PrintText,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(PrintText,z379);
 Printer.Canvas.Font.Style:=[];

 writeln(PrintText);
 if LabelRank.Visible  then  writeln(PrintText,indent,' ',LabelRank.Caption);
 write(PrintText,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(PrintText,'                                                      ');
 Printer.Canvas.Font.Style:=[];

 for  j := 0 to (nPairMax div 5)-1 do
 begin
   if FormScR1.ScoreGrid1.Cells[1,j]<>''  then
   begin
     write(PrintText,indent);
     for i:= 0 to 5 do
     begin
       if (dup.board<>0) and (i=YourRankX) and (j=YourRankY)
          then  write(PrintText,'<',copy(FormScR1.ScoreGrid1.Cells[i,j]+'       ',1,7),'>')
          else  write(PrintText,' ',copy(FormScR1.ScoreGrid1.Cells[i,j]+'       ',1,7),' ');
     end;
     writeln(PrintText);
   end;
 end;

 write(PrintText,indent);
 Printer.Canvas.Font.Style:=[fsStrikeOut];
 writeln(PrintText,'                                                      ');
 Printer.Canvas.Font.Style:=[];

 if LabelTotal.Visible     then  writeln(PrintText,indent,' '+LabelTotal.Caption);
 if LabelEstimate.Visible  then  writeln(PrintText,indent,' '+LabelEstimate.Caption);

 CloseFile(PrintText);
 Screen.Cursor:=crDefault;

 EXIT:
end;

procedure TFormScR1.FormShow(Sender: TObject);
begin
  if ScreenSize>=1  then
  begin
    Left:=FormMainPtr^.Left+215;
    Top :=FormMainPtr^.Top+130;
  end else
  begin
    Left:=FormMainPtr^.Left+185;
    Top :=FormMainPtr^.Top+55;
  end;
end;

procedure TFormScR1.ScoreGrid1DrawCell(Sender: TObject; Col, Row: Longint;
  Rect: TRect; State: TGridDrawState);
begin
  with ScoreGrid1.Canvas do
  begin
    if (dup.board<>0) and (Row=YourRankY) and (Col=YourRankX) then
    begin
      Brush.Color:=clTeal;
      Font.Color :=clWhite;
      TextRect(Rect, Rect.Left+2, Rect.Top+2, ScoreGrid1.Cells[Col,Row]);
    end else
    if gdSelected in State  then
    begin
      Brush.Color:=clWindow;
      Font.Color :=clTeal;
      TextRect(Rect, Rect.Left+2, Rect.Top+2, ScoreGrid1.Cells[Col,Row]);
    end;
  end;
end;

end.
