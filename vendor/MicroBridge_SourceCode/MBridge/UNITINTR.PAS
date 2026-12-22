unit Unitintr;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, MBGlob, ExtCtrls, StdCtrls, Buttons;

type
  TDilgIntr = class(TForm)
    Label1: TLabel;
    Image1: TImage;
    Label2: TLabel;
    BitBtn1: TBitBtn;
    Label3: TLabel;
    procedure FormShow(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgIntr: TDilgIntr;

implementation

{$R *.DFM}

procedure TDilgIntr.FormShow(Sender: TObject);
begin
  Label1.Font.Name  :=StandardFontName;
  Label1.Font.Style :=StandardFontStyle;
  Label1.Font.Height:=StandardFontHeight;
  Label2.Font.Name  :=StandardFontName;
  Label2.Font.Style :=StandardFontStyle;
  Label2.Font.Height:=StandardFontHeight;
  Label3.Font.Name  :=StandardFontName;
  Label3.Font.Style :=StandardFontStyle;
  Label3.Font.Height:=StandardFontHeight;
  Label1.Caption:=v360;
  Label2.Caption:=v361;
  Label3.Caption:=v362;
  DialogCancel:=False;
end;

procedure TDilgIntr.BitBtn1Click(Sender: TObject);
begin
  DialogCancel:=True;
end;

end.
