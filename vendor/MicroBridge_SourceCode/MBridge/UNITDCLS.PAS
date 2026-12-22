unit Unitdcls;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, MBGlob, ExtCtrls;

type
  TDilgDcls = class(TForm)
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Image1: TImage;
    procedure FormShow(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgDcls: TDilgDcls;

implementation

{$R *.DFM}

procedure TDilgDcls.FormShow(Sender: TObject);
begin
  if ScreenSize=3  then
  begin
    Top :=FormMainPtr^.Top+386;
    Left:=FormMainPtr^.Left+361;
  end else
  if ScreenSize=2  then
  begin
    Top :=FormMainPtr^.Top+258;
    Left:=FormMainPtr^.Left+233;
  end else
  if ScreenSize=1  then
  begin
    Top :=FormMainPtr^.Top+192;
    Left:=FormMainPtr^.Left+179;
  end else
  begin
    Top :=FormMainPtr^.Top+160;
    Left:=FormMainPtr^.Left+105;
  end;

 Label1.Font.Name  :=StandardFontName;
 Label1.Font.Style :=StandardFontStyle;
 Label1.Font.Height:=StandardFontHeight;
 Label2.Font.Name  :=StandardFontName;
 Label2.Font.Style :=StandardFontStyle;
 Label2.Font.Height:=StandardFontHeight;
 Label3.Font.Name  :=StandardFontName;
 Label3.Font.Style :=StandardFontStyle;
 Label3.Font.Height:=StandardFontHeight;

 if MonotoneColor=1 then  Image1.Visible:=False;

end;

procedure TDilgDcls.BitBtn1Click(Sender: TObject);
begin
  Dialog1OK:=True;
  Close;
end;

procedure TDilgDcls.BitBtn2Click(Sender: TObject);
begin
  Dialog1OK:=False;
  Close;
end;

end.
