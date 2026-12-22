unit Unitalt;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, ExtCtrls, StdCtrls, Buttons, MBglob;

type
  TDilgAlt = class(TForm)
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    BitBtn1: TBitBtn;
    BidPanel1: TPanel;
    Bid: TImage;
    procedure BitBtn1Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgAlt: TDilgAlt;

implementation

{$R *.DFM}

procedure TDilgAlt.BitBtn1Click(Sender: TObject);
begin
  Close;
end;

procedure TDilgAlt.FormShow(Sender: TObject);
begin
  if ScreenSize=3  then
  begin
    Top :=FormMainPtr^.Top+444;
    Left:=FormMainPtr^.Left+618;
    BidPanel1.Width:=49;
    BidPanel1.Height:=28;
  end else
  if ScreenSize=2  then
  begin
    Top :=FormMainPtr^.Top+316;
    Left:=FormMainPtr^.Left+490;
    BidPanel1.Width:=49;
    BidPanel1.Height:=28;
  end else
  if ScreenSize=1  then
  begin
    Top :=FormMainPtr^.Top+250;
    Left:=FormMainPtr^.Left+420;
    BidPanel1.Width:=45;
    BidPanel1.Height:=26;
  end else
  begin
    Top :=FormMainPtr^.Top+180;
    Left:=FormMainPtr^.Left+320;
    BidPanel1.Width:=45;
    BidPanel1.Height:=26;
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
 Label4.Font.Name  :=StandardFontName;
 Label4.Font.Style :=StandardFontStyle;
 Label4.Font.Height:=StandardFontHeight;

end;

end.
