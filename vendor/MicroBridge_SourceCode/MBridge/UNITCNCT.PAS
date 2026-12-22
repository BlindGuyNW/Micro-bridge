unit Unitcnct;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, MBglob;

type
  TDilgCnct = class(TForm)
    GroupBox1: TGroupBox;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    RadioButton3: TRadioButton;
    RadioButton4: TRadioButton;
    procedure BitBtn1Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgCnct: TDilgCnct;

implementation

{$R *.DFM}

procedure TDilgCnct.BitBtn1Click(Sender: TObject);
begin
 Dialog1OK:=True;
 if RadioButton1.Checked then SeatNo:=0;
 if RadioButton2.Checked then SeatNo:=1;
 if RadioButton3.Checked then SeatNo:=2;
 if RadioButton4.Checked then SeatNo:=3;
 Close;
end;

procedure TDilgCnct.FormShow(Sender: TObject);
begin
 Left:=FormMainPtr^.Left+190;
 Top:=FormMainPtr^.Top+70;
 Dialog1OK:=False;
end;

procedure TDilgCnct.BitBtn2Click(Sender: TObject);
begin
 Close;
end;

end.
 