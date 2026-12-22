unit Unitagrs;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, ExtCtrls, MBglob, asmGlob, MBdisp;

type
  TDilgAgrs = class(TForm)
    RadioGroup1: TRadioGroup;
    RadioGroup2: TRadioGroup;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    CheckBox1: TCheckBox;
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgAgrs: TDilgAgrs;

implementation

{$R *.DFM}

procedure TDilgAgrs.BitBtn1Click(Sender: TObject);
begin
  blevelns:=RadioGroup1.ItemIndex+1;
  blevelew:=RadioGroup2.ItemIndex+1;
  DisplayMode;

  if Checkbox1.Checked   then LightPenaltyDouble:=1
                         else LightPenaltyDouble:=0;
  LIGHTDBL_:=LightPenaltyDouble;
  Close;
end;

procedure TDilgAgrs.BitBtn2Click(Sender: TObject);
begin
  Close;
end;

procedure TDilgAgrs.FormShow(Sender: TObject);
begin
 Left:=FormMainPtr^.Left+140;
 Top:=FormMainPtr^.Top+70;
 RadioGroup1.ItemIndex:=blevelns-1;
 RadioGroup2.ItemIndex:=blevelew-1;
 if LightPenaltyDouble=1  then Checkbox1.Checked:=True
                           else Checkbox1.Checked:=False;

 RadioGroup1.Caption:=StringReplace(RadioGroup1.Caption,'NS',SymNS[SymbolNo],[]);
 RadioGroup2.Caption:=StringReplace(RadioGroup2.Caption,'EW',SymEW[SymbolNo],[]);

 if ExtendedSignals=1 then Checkbox1.Visible:=True
                      else Checkbox1.Visible:=False;
end;

end.
