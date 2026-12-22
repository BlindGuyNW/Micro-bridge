unit UnitLang;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, MMSystem, Buttons, MBGlob, MBnet,
  MButil, ExtCtrls;

type
  TDilgLang = class(TForm)
    Label1: TLabel;
    BitBtn1: TBitBtn;
    Label2: TLabel;
    Label6: TLabel;
    RadioGroup1: TRadioGroup;
    procedure BitBtn1Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgLang: TDilgLang;

implementation

{$R *.DFM}


procedure TDilgLang.BitBtn1Click(Sender: TObject);
begin
  if RadioGroup1.ItemIndex=1  then  language:=1
                              else  language:=0;
  Close;
end;

procedure TDilgLang.FormShow(Sender: TObject);
begin
  { Show window TOPMOST }
  SetWindowPos(Handle, HWND_TOPMOST,0,0,0,0,SWP_NOMOVE or SWP_NOSIZE);
end;

end.
