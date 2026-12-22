unit Unitabou;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, ExtCtrls, UrlMon, MBglob;

type
  TDilgAbou = class(TForm)
    Panel1: TPanel;
    Image1: TImage;
    Bevel1: TBevel;
    BitBtn1: TBitBtn;
    Label1: TLabel;
    Label2: TLabel;
    Label4: TLabel;
    Label10: TLabel;
    Label5: TLabel;
    Label11: TLabel;
    Label3: TLabel;
    procedure BitBtn1Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure Label10Click(Sender: TObject);
    procedure Label11Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgAbou: TDilgAbou;

implementation

{$R *.DFM}

procedure TDilgAbou.BitBtn1Click(Sender: TObject);
begin
 Close;
end;

procedure TDilgAbou.FormShow(Sender: TObject);
var
 a:      string;
begin
 Label3.Font.Name  :=StandardFontName;
 Label3.Font.Style :=StandardFontStyle;
 Label3.Font.Height:=StandardFontHeight;
 Label4.Font.Name  :=StandardFontName;
 Label4.Font.Style :=StandardFontStyle;
 Label4.Font.Height:=StandardFontHeight;
 Label5.Font.Name  :=StandardFontName;
 Label5.Font.Style :=StandardFontStyle;
 Label5.Font.Height:=StandardFontHeight;

 if LocalizationCode=2  then  Caption:='A propos de '+PGname
                        else  Caption:='About '+PGname;
 Label1.Caption:=PGname;
 Label2.Caption:='Version  '+version;

 Label3.Caption:=z43;
 Label4.Caption:=z44;
 Label5.Caption:=z45;
end;

procedure TDilgAbou.Label10Click(Sender: TObject);
begin
  HlinkNavigateString(nil, 'https://www.jcbl.or.jp/');
end;

procedure TDilgAbou.Label11Click(Sender: TObject);
begin
  HlinkNavigateString(nil, 'https://opensource.org/license/mit');
end;

end.
