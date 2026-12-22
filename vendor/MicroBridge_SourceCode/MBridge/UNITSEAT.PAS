unit Unitseat;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, ExtCtrls, MBglob;

type
  TDilgSeat = class(TForm)
    RadioGroup1: TRadioGroup;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgSeat: TDilgSeat;

implementation

{$R *.DFM}

procedure TDilgSeat.BitBtn1Click(Sender: TObject);
begin
 Dialog1OK:=True;
 SeatNo:=RadioGroup1.ItemIndex;
 Close;
end;

procedure TDilgSeat.BitBtn2Click(Sender: TObject);
begin
 Close;
end;

procedure TDilgSeat.FormShow(Sender: TObject);
begin
 Left:=FormMainPtr^.Left+200;
 Top:=FormMainPtr^.Top+65;
 RadioGroup1.ItemIndex:=person1;
 Dialog1OK:=False;

 RadioGroup1.Items[0]:=StringReplace(RadioGroup1.Items[0],'North',SymSidechr[SymbolNo,0],[]);
 RadioGroup1.Items[1]:=StringReplace(RadioGroup1.Items[1],'South',SymSidechr[SymbolNo,1],[]);
 RadioGroup1.Items[2]:=StringReplace(RadioGroup1.Items[2],'East',SymSidechr[SymbolNo,2],[]);
 RadioGroup1.Items[3]:=StringReplace(RadioGroup1.Items[3],'West',SymSidechr[SymbolNo,3],[]);
end;

end.
 