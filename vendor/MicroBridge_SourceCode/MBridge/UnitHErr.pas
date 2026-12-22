unit UnitHErr;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, StdCtrls, Buttons, MBglob;

type
  TDilgHErr = class(TForm)
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    BitBtn1: TBitBtn;
    Label1: TLabel;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    procedure FormShow(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgHErr: TDilgHErr;

implementation

{$R *.dfm}

procedure TDilgHErr.BitBtn1Click(Sender: TObject);
begin
  Close;
end;

procedure TDilgHErr.FormShow(Sender: TObject);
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
 Label4.Font.Name  :=StandardFontName;
 Label4.Font.Style :=StandardFontStyle;
 Label4.Font.Height:=StandardFontHeight;
 Label5.Font.Name  :=StandardFontName;
 Label5.Font.Style :=StandardFontStyle;
 Label5.Font.Height:=StandardFontHeight;
 Label6.Font.Name  :=StandardFontName;
 Label6.Font.Style :=StandardFontStyle;
 Label6.Font.Height:=StandardFontHeight;
 Label7.Font.Name  :=StandardFontName;
 Label7.Font.Style :=StandardFontStyle;
 Label7.Font.Height:=StandardFontHeight;
 Label8.Font.Name  :=StandardFontName;
 Label8.Font.Style :=StandardFontStyle;
 Label8.Font.Height:=StandardFontHeight;

 DilgHErr.Caption:=v38i;
 Label1.Caption:=v905;
 Label2.Caption:=v906;
 Label3.Caption:=v907;
 Label4.Caption:=v908;
 Label5.Caption:=v909;
 Label6.Caption:=v910;
 Label7.Caption:=v911;
 Label8.Caption:=v912;
end;

end.
