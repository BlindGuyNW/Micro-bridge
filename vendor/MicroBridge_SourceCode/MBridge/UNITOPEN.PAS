unit Unitopen;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, ExtCtrls, Gauges, MBglob, StdCtrls, jpeg;

type
  TFormOpen = class(TForm)
    Panel1: TPanel;
    Gauge1: TGauge;
    Image1: TImage;
    Image2: TImage;
    Image7: TImage;
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormOpen: TFormOpen;

implementation

{$R *.DFM}

procedure TFormOpen.FormShow(Sender: TObject);
var
  i, j:         integer;

begin
 {** Opening Bitmap Size:  350x150 **}

  for i:=0 to 110  do
    for j:=0 to 20 do
        if Image1.Canvas.Pixels[i,j]=Image1.Canvas.Pixels[110,20]
           then  Image1.Canvas.Pixels[i,j]:=clBtnFace;

  for i:=0 to 133  do
    for j:=0 to 26 do
        if Image2.Canvas.Pixels[i,j]=Image2.Canvas.Pixels[133,26]
           then  Image2.Canvas.Pixels[i,j]:=clBtnFace;

  Gauge1.Progress:=0;

end;

end.
