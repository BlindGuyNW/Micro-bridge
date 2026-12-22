unit Unitinfo;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, Grids, MBGlob, UnitBinf, UnitBin2;

type
  TFormInfo = class(TForm)
    Grid1: TStringGrid;
    CloseBtn: TBitBtn;
    Label1: TLabel;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    Memo1: TMemo;
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure CloseBtnClick(Sender: TObject);
    procedure Grid1Click(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure Grid1DrawCell(Sender: TObject; Col, Row: Longint;
      Rect: TRect; State: TGridDrawState);
    procedure BitBtn2Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormInfo: TFormInfo;

implementation

{$R *.DFM}

procedure TFormInfo.FormResize(Sender: TObject);
var
 Margin, h:       integer;
begin
 Margin:=Grid1.Left;
 ClientWidth:=617;
 if ClientHeight<250  then  ClientHeight:=250;
 h:=ClientHeight;
 Grid1.Height:=(4*h div 5)-Grid1.Top-Margin;
 Memo1.Height:=(h div 5)-Margin;
 Memo1.Top   :=(4*h div 5);
end;

procedure TFormInfo.FormCreate(Sender: TObject);
var
 NullRect:  TGridRect;
 ScaleFact: real;
begin
 FormResize(Sender);
 if BidInfoManualSetting=0  then  BitBtn2.Visible:=False;

 ScaleFact:=0.85; {0.85=17/20; 20-pixel is height of 10 points font}

{Cell Width = 9*n+6,   n:characters}

 Grid1.DefaultRowHeight:=Round(20*ScaleFact);

 Grid1.ColWidths[ 0]:=Round( 20*ScaleFact); {1}
 Grid1.ColWidths[ 1]:=Round( 42*ScaleFact); {4}
 Grid1.ColWidths[ 2]:=Round( 34*ScaleFact); {3}

 Grid1.ColWidths[ 3]:=Round( 91*ScaleFact); {9}
 Grid1.ColWidths[ 4]:=Round( 34*ScaleFact); {3}
 Grid1.ColWidths[ 5]:=Round( 91*ScaleFact); {9}

 Grid1.ColWidths[ 6]:=Round( 78*ScaleFact); {8}
 Grid1.ColWidths[ 7]:=Round( 78*ScaleFact); {8}

 Grid1.ColWidths[ 8]:=Round( 78*ScaleFact); {8}
 Grid1.ColWidths[ 9]:=Round( 78*ScaleFact); {8}
 Grid1.ColWidths[10]:=Round( 60*ScaleFact); {3+3}

 if LocalizationCode=2  then
 begin
   Grid1.Cells[ 0,0]:='';
   Grid1.Cells[ 1,0]:='Enchère';
   Grid1.Cells[ 2,0]:='A/F';
   Grid1.Cells[ 3,0]:='      H';
   Grid1.Cells[ 4,0]:='D';
   Grid1.Cells[ 5,0]:='    Total';
   Grid1.Cells[ 6,0]:='Trèfle';
   Grid1.Cells[ 7,0]:='Carreau';
   Grid1.Cells[ 8,0]:='Coeur';
   Grid1.Cells[ 9,0]:='Pique';
   Grid1.Cells[10,0]:='As';
 end else
 begin
   Grid1.Cells[ 0,0]:='';
   Grid1.Cells[ 1,0]:='Call';
   Grid1.Cells[ 2,0]:='A/F';
   Grid1.Cells[ 3,0]:='    HCP';
   Grid1.Cells[ 4,0]:='DP';
   Grid1.Cells[ 5,0]:='    Total';
   Grid1.Cells[ 6,0]:='Club';
   Grid1.Cells[ 7,0]:='Diamond';
   Grid1.Cells[ 8,0]:='Heart';
   Grid1.Cells[ 9,0]:='Spade';
   Grid1.Cells[10,0]:='Ace';
 end;
{
 Grid1.Cells[ 0,1]:='N';
 Grid1.Cells[ 1,1]:='1NT';
 Grid1.Cells[ 2,1]:='!F';
 Grid1.Cells[ 3,1]:='( 9)10-15';
 Grid1.Cells[ 4,1]:=' -3';
 Grid1.Cells[ 5,1]:='(11)12-18';
 Grid1.Cells[ 6,1]:='2- (2- )';
 Grid1.Cells[ 7,1]:='5- (4- )';
 Grid1.Cells[ 8,1]:='2- (2- )';
 Grid1.Cells[ 9,1]:='2- (2- )';
 Grid1.Cells[10,1]:='1';
}
 NullRect.Top:=1;
 NullRect.Left:=0;
 NullRect.Bottom:=1;
 NullRect.Right:=0;
 Grid1.Selection:=NullRect;
end;

procedure TFormInfo.CloseBtnClick(Sender: TObject);
begin
 Close;
end;

procedure TFormInfo.Grid1Click(Sender: TObject);
begin
 Grid1.LeftCol:=0;
end;

procedure TFormInfo.BitBtn1Click(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/mb0090.html'),HH_DISPLAY_TOPIC,0);
end;

procedure TFormInfo.Grid1DrawCell(Sender: TObject; Col, Row: Longint;
  Rect: TRect; State: TGridDrawState);
begin
  with Grid1.Canvas do
  begin
    if gdSelected in State  then
    begin
      Brush.Color:=clWindow;
      Font.Color :=clTeal;
      TextRect(Rect, Rect.Left+2, Rect.Top+2, Grid1.Cells[Col,Row]);
    end;
  end;

end;

procedure TFormInfo.BitBtn2Click(Sender: TObject);
begin
 TMAlertString:='';
 if BidInfoSimpleDialog=0  then
 begin
   DilgBinf:=TDilgBinf.Create(Application);
   DilgBinf.ShowModal;
   DilgBinf.Release;
 end else
 begin
   DilgBin2:=TDilgBin2.Create(Application);
   DilgBin2.ShowModal;
   DilgBin2.Release;
 end;
end;

end.
