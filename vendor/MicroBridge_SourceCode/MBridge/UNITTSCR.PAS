unit Unittscr;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, ExtCtrls, Buttons, MbGlob;

type
  TDilgTscr = class(TForm)
    OkBtn: TBitBtn;
    GroupBox1: TGroupBox;
    RadioButton1: TRadioButton;
    RadioButton2: TRadioButton;
    RadioButton3: TRadioButton;
    procedure OkBtnClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgTscr: TDilgTscr;

implementation

{$R *.DFM}

procedure TDilgTscr.OkBtnClick(Sender: TObject);
begin
  if RadioButton1.Checked  then  teammatchscore:=0  else
  if RadioButton2.Checked  then  teammatchscore:=1  else
  if RadioButton3.Checked  then  teammatchscore:=2;
  Close;
end;

procedure TDilgTscr.FormShow(Sender: TObject);
begin
  if teammatchscore=0  then  RadioButton1.Checked:=True else
  if teammatchscore=1  then  RadioButton2.Checked:=True
                       else  RadioButton3.Checked:=True;

  if NetConnected  then
  begin
    if teammatchscore=0  then
    begin
      RadioButton1.Enabled:=True;
      RadioButton2.Enabled:=False;
      RadioButton3.Enabled:=False;
    end else
    if teammatchscore=1  then
    begin
      RadioButton1.Enabled:=False;
      RadioButton2.Enabled:=True;
      RadioButton3.Enabled:=False;
    end else
    begin
      RadioButton1.Enabled:=False;
      RadioButton2.Enabled:=False;
      RadioButton3.Enabled:=True;
    end;
  end else
  begin
    RadioButton1.Enabled:=True;
    RadioButton2.Enabled:=True;
    RadioButton3.Enabled:=True;
  end;
end;

end.
