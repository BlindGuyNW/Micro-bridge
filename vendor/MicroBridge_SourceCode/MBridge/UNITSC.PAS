unit Unitsc;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, ExtCtrls, Buttons,
  UnitscP1, UnitHrec,
  MBglob, MBdisp, MButil, MBscP1, MBscP2, MBscP3, MBscP4,
  MBscT1, MBscR1, MBclos;

type
  TFormSc = class(TForm)
    Panel2: TPanel;
    Contract: TLabel;
    Label3: TLabel;
    MadeDown: TLabel;
    Bevel1: TBevel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    Bevel2: TBevel;
    Label9: TLabel;
    Label10: TLabel;
    BoardNo: TLabel;
    TrickPt: TLabel;
    Overtrick: TLabel;
    PartScore: TLabel;
    Game: TLabel;
    Slam: TLabel;
    Dbl: TLabel;
    Undertrick: TLabel;
    Total: TLabel;
    Bevel3: TBevel;
    ImpPanel: TPanel;
    ImpLine0: TLabel;
    ImpLine3: TLabel;
    ImpLine2: TLabel;
    ImpLine1: TLabel;
    ImpLine4: TLabel;
    Bevel4: TBevel;
    ImpLine0C: TLabel;
    ImpLine1c: TLabel;
    ImpLine2c: TLabel;
    ImpLine3c: TLabel;
    ImpLine4c: TLabel;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    TravellingScoreBtn: TBitBtn;
    RankingTableBtn: TBitBtn;
    ClosedRoomBtn: TBitBtn;
    ContinuationMsg: TPanel;
    Shape1: TShape;
    Label1: TLabel;
    Label2: TLabel;
    procedure FormResize(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure TBtnClick(Sender: TObject);
    procedure RBtnClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure ClosedRoomBtnClick(Sender: TObject);
    procedure FormActivate(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormSc: TFormSc;

implementation

{$R *.DFM}

procedure TFormSc.FormResize(Sender: TObject);
begin
 ClientHeight:=281;
 ClientWidth :=465;
end;

procedure TFormSc.BitBtn2Click(Sender: TObject);
begin
 if (teammatch=1) or (PBNmode=2)  then
 begin
  PrivateScore2(1);
 end else
 if (teamfilemode=1) or (PBNmode=3)  then
 begin
  if ScreenSizeReal=0  then
  begin
    PrivateScore2(1);
    PrivateScore3(1);
  end else
  begin
    PrivateScore4(1);
  end;
 end else
 begin
  PrivateScore1(1);
 end;
end;

procedure TFormSc.TBtnClick(Sender: TObject);
var
  dealno_save:    integer;
begin
  dealno_save:=dealno;
  dealno:=LastDealNo;
  if  sby[dealno]=4  then
  begin
    SoundEffect(5);
    StrPCopy(Mes,v355);
    Application.MessageBox(Mes,zWarn,MB_OK+MB_ICONEXCLAMATION);
  end else
  begin
    TravelingScore(1);
  end;
  dealno:=dealno_save;
end;

procedure TFormSc.RBtnClick(Sender: TObject);
begin
  RankingSheet(1);
end;

procedure TFormSc.FormShow(Sender: TObject);
begin
 if ScreenSize>=3 then
 begin
   Left:=FormMainPtr^.Left+250;
   Top:=FormMainPtr^.Top+
        FormMainPtr^.Height-FormMainPtr^.ClientHeight+105;
 end else
 if ScreenSize=2 then
 begin
   Left:=FormMainPtr^.Left+122;
   Top:=FormMainPtr^.Top+
        FormMainPtr^.Height-FormMainPtr^.ClientHeight+105;
 end else
 if ScreenSize=1 then
 begin
   Left:=FormMainPtr^.Left+65;
   Top:=FormMainPtr^.Top+
        FormMainPtr^.Height-FormMainPtr^.ClientHeight+87;
 end else
 begin
   Left:=FormMainPtr^.Left+15;
   Top:=FormMainPtr^.Top+
        FormMainPtr^.Height-FormMainPtr^.ClientHeight+17;
 end;

 ClosedRoomBtn.Top :=TravellingScoreBtn.Top;
 ClosedRoomBtn.Left:=TravellingScoreBtn.Left;
end;

procedure TFormSc.BitBtn1Click(Sender: TObject);
begin
 Close;
end;

procedure TFormSc.ClosedRoomBtnClick(Sender: TObject);
begin
  ViewDealNo:=LastDealNo;
  ViewClosedRoomPlay;
end;

procedure TFormSc.FormActivate(Sender: TObject);
begin
 if dealno>0  then
   if sby[dealno]=4 then  TravellingScoreBtn.Enabled:=False
                    else  TravellingScoreBtn.Enabled:=True;
end;

procedure TFormSc.FormCreate(Sender: TObject);
begin
  Label1.Font.Name  :=StandardFontName;
  Label1.Font.Style :=StandardFontStyle;
  Label1.Font.Height:=StandardFontHeight;
  Label1.Caption:=v365;

  Label2.Font.Name  :=StandardFontName;
  Label2.Font.Style :=StandardFontStyle;
  Label2.Font.Height:=StandardFontHeight;
  Label2.Caption:=v365a;
end;

end.
