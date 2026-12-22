unit Unitpmod;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, ExtCtrls, MBglob;

type
  TDilgPmod = class(TForm)
    RadioBtnNormal: TRadioButton;
    RadioBtnBeginner: TRadioButton;
    RadioBtnMulti: TRadioButton;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    Panel1: TPanel;
    CheckBoxN: TCheckBox;
    CheckBoxS: TCheckBox;
    CheckBoxE: TCheckBox;
    CheckBoxW: TCheckBox;
    Label1: TLabel;
    BitBtn3: TBitBtn;
    BitBtn4: TBitBtn;
    BitBtn5: TBitBtn;
    Shape1: TShape;
    Shape2: TShape;
    Label3: TLabel;
    Label2: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    procedure BitBtn3Click(Sender: TObject);
    procedure BitBtn4Click(Sender: TObject);
    procedure RadioBtnMultiClick(Sender: TObject);
    procedure RadioBtnBeginnerClick(Sender: TObject);
    procedure RadioBtnNormalClick(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure Panel1Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BitBtn5Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgPmod: TDilgPmod;

implementation

{$R *.DFM}

procedure TDilgPmod.BitBtn3Click(Sender: TObject);
begin
 Dialog1OK:=True;
 if RadioBtnNormal.Checked   then  pmode:=1  else
 if RadioBtnBeginner.Checked then  pmode:=4  else
 begin  {RadioBtnMulti.Checked=True}
   pmode:=3;
   if CheckBoxN.Checked  then player[0]:=1
                         else player[0]:=0;
   if CheckBoxS.Checked  then player[1]:=1
                         else player[1]:=0;
   if CheckBoxE.Checked  then player[2]:=1
                         else player[2]:=0;
   if CheckBoxW.Checked  then player[3]:=1
                         else player[3]:=0;

   if (player[0]=0) and (player[1]=0) and
      (player[2]=0) and (player[3]=0) then  pmode:=0;
 end;

 Close;
end;

procedure TDilgPmod.BitBtn4Click(Sender: TObject);
begin
 Close;
end;

procedure TDilgPmod.RadioBtnMultiClick(Sender: TObject);
begin
   CheckBoxN.Enabled:=True;
   CheckBoxS.Enabled:=True;
   CheckBoxE.Enabled:=True;
   CheckBoxW.Enabled:=True;
end;

procedure TDilgPmod.RadioBtnBeginnerClick(Sender: TObject);
begin
   CheckBoxN.Enabled:=False;
   CheckBoxS.Enabled:=False;
   CheckBoxE.Enabled:=False;
   CheckBoxW.Enabled:=False;
end;

procedure TDilgPmod.RadioBtnNormalClick(Sender: TObject);
begin
   CheckBoxN.Enabled:=False;
   CheckBoxS.Enabled:=False;
   CheckBoxE.Enabled:=False;
   CheckBoxW.Enabled:=False;
end;

procedure TDilgPmod.BitBtn1Click(Sender: TObject);
begin
   RadioBtnNormal.Checked:=True;
   CheckBoxN.Enabled:=False;
   CheckBoxS.Enabled:=False;
   CheckBoxE.Enabled:=False;
   CheckBoxW.Enabled:=False;
end;

procedure TDilgPmod.BitBtn2Click(Sender: TObject);
begin
   RadioBtnBeginner.Checked:=True;
   CheckBoxN.Enabled:=False;
   CheckBoxS.Enabled:=False;
   CheckBoxE.Enabled:=False;
   CheckBoxW.Enabled:=False;
end;

procedure TDilgPmod.Panel1Click(Sender: TObject);
begin
   RadioBtnMulti.Checked:=True;
   CheckBoxN.Enabled:=True;
   CheckBoxS.Enabled:=True;
   CheckBoxE.Enabled:=True;
   CheckBoxW.Enabled:=True;
end;

procedure TDilgPmod.FormShow(Sender: TObject);
begin
 Left:=FormMainPtr^.Left+10;
 Top:=FormMainPtr^.Top+65;

 Dialog1OK:=False;
 if pmode=1  then
 begin
   RadioBtnNormal.Checked:=True;
   RadioBtnBeginner.Checked:=False;
   RadioBtnMulti.Checked:=False;
   CheckBoxN.Enabled:=False;
   CheckBoxS.Enabled:=False;
   CheckBoxE.Enabled:=False;
   CheckBoxW.Enabled:=False;
 end else
 if pmode=4  then
 begin
   RadioBtnNormal.Checked:=False;
   RadioBtnBeginner.Checked:=True;
   RadioBtnMulti.Checked:=False;
   CheckBoxN.Enabled:=False;
   CheckBoxS.Enabled:=False;
   CheckBoxE.Enabled:=False;
   CheckBoxW.Enabled:=False;
 end else  {pmode=0 or 3}
 begin
   RadioBtnNormal.Checked:=False;
   RadioBtnBeginner.Checked:=False;
   RadioBtnMulti.Checked:=True;
   CheckBoxN.Enabled:=True;
   CheckBoxS.Enabled:=True;
   CheckBoxE.Enabled:=True;
   CheckBoxW.Enabled:=True;
   if player[0]=1  then  CheckBoxN.Checked:=True
                   else  CheckBoxN.Checked:=False;
   if player[1]=1  then  CheckBoxS.Checked:=True
                   else  CheckBoxS.Checked:=False;
   if player[2]=1  then  CheckBoxE.Checked:=True
                   else  CheckBoxE.Checked:=False;
   if player[3]=1  then  CheckBoxW.Checked:=True
                   else  CheckBoxW.Checked:=False;
 end;

 CheckBoxN.Caption:=StringReplace(CheckBoxN.Caption,'North',SymSidechr[SymbolNo,0],[]);
 CheckBoxS.Caption:=StringReplace(CheckBoxS.Caption,'South',SymSidechr[SymbolNo,1],[]);
 CheckBoxE.Caption:=StringReplace(CheckBoxE.Caption,'East',SymSidechr[SymbolNo,2],[]);
 CheckBoxW.Caption:=StringReplace(CheckBoxW.Caption,'West',SymSidechr[SymbolNo,3],[]);

 Label2.Font.Name  :=StandardFontName;
 Label2.Font.Height:=StandardFontHeight;
 Label2.Caption    :=v162;
 Label3.Font.Name  :=StandardFontName;
 Label3.Font.Height:=StandardFontHeight;
 Label3.Caption    :=v163;
 Label4.Font.Name  :=StandardFontName;
 Label4.Font.Height:=StandardFontHeight;
 Label4.Caption    :=v164;
 Label5.Font.Name  :=StandardFontName;
 Label5.Font.Height:=StandardFontHeight;
 Label5.Caption    :=v165;
 Label6.Font.Name  :=StandardFontName;
 Label6.Font.Height:=StandardFontHeight;
 Label6.Caption    :=v166;
 Label7.Font.Name  :=StandardFontName;
 Label7.Font.Height:=StandardFontHeight;
 Label7.Caption    :=v167;

end;

procedure TDilgPmod.BitBtn5Click(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/mb0110.html'),HH_DISPLAY_TOPIC,0);
end;

end.
 