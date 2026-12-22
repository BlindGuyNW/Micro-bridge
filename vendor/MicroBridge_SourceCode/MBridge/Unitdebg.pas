unit Unitdebg;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, MBglob;

type
  TFormdebg = class(TForm)
    Label1: TLabel;
    BitBtn3: TBitBtn;
    Memo1: TMemo;
    BitBtn1: TBitBtn;
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  Formdebg: TFormdebg;

implementation

{$R *.DFM}

procedure TFormdebg.FormCreate(Sender: TObject);
begin
 if ScreenSize=0 then
 begin
  Height:=440;
  Width :=636;
  Memo1.Font.Height:=14;
 end else
 begin
  Height:=500;
  Width :=720;
  Memo1.Font.Height:=16;
 end;
 Memo1.Font.Name :=FixedPitchFontName;
 Memo1.Font.Style:=[];

 FormResize(Sender);
end;

procedure TFormdebg.FormResize(Sender: TObject);
var
 margin:  integer;
begin
 margin:=Memo1.Left;
 BitBtn3.Left    :=ClientWidth-BitBtn3.Width-margin;
 BitBtn1.Left    :=ClientWidth-BitBtn1.Width-BitBtn3.Width-2*margin;
 Memo1.Width     :=ClientWidth-2*margin;
 Memo1.Height    :=ClientHeight-BitBtn3.Height-3*margin;
 Memo1.Top       :=BitBtn3.Top+BitBtn3.Height+margin;
end;

procedure TFormdebg.BitBtn1Click(Sender: TObject);
begin
  Memo1.Lines.Clear;
end;

procedure TFormdebg.BitBtn3Click(Sender: TObject);
begin
  Close;
end;

end.
