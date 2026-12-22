unit UnitCinf;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, MbGlob, ExtCtrls;

type
  TDilgCinf = class(TForm)
    Label1: TLabel;
    CheckBox1: TCheckBox;
    Label2: TLabel;
    Button1: TButton;
    Button2: TButton;
    Bevel1: TBevel;
    procedure FormShow(Sender: TObject);
    procedure Button1Click(Sender: TObject);
    procedure Button2Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgCinf: TDilgCinf;

implementation

{$R *.DFM}

procedure TDilgCinf.FormShow(Sender: TObject);
begin
 Label1.Caption:=v356;
 Label1.Font.Name  :=StandardFontName;
 Label1.Font.Style :=StandardFontStyle;
 Label1.Font.Height:=StandardFontHeight;
 Label2.Caption:=v357;
 Label2.Font.Name  :=StandardFontName;
 Label2.Font.Style :=StandardFontStyle;
 Label2.Font.Height:=StandardFontHeight;
 CheckBox1.Caption:=v814;
 CheckBox1.Font.Name  :=StandardFontName;
 CheckBox1.Font.Style :=StandardFontStyle;
 CheckBox1.Font.Height:=StandardFontHeight;
end;

procedure TDilgCinf.Button1Click(Sender: TObject);
begin
 ShowClosedYesNo:=1;
 if not CheckBox1.Checked then ShowClosedInfo:=0;
 Close;
end;

procedure TDilgCinf.Button2Click(Sender: TObject);
begin
 ShowClosedYesNo:=0;
 if not CheckBox1.Checked then ShowClosedInfo:=0;
 Close;
end;

end.
