unit Unitdeal;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, MbGlob;

type
  TDilgDeal = class(TForm)
    LbTitle: TLabel;
    Label2: TLabel;
    LbSatisfy1: TLabel;
    LbSatisfy2: TLabel;
    OKbutton: TButton;
    Label1: TLabel;
    CancelButton: TButton;
    procedure OKbuttonClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure CancelButtonClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgDeal: TDilgDeal;

implementation

{$R *.DFM}

procedure TDilgDeal.OKbuttonClick(Sender: TObject);
begin
  Close;
end;

procedure TDilgDeal.CancelButtonClick(Sender: TObject);
begin
  DealCancel:=True;
  Close;
end;

procedure TDilgDeal.FormShow(Sender: TObject);
begin
  Label2.Font.Name  :=StandardFontName;
  Label2.Font.Height:=StandardFontHeight;
  Label2.Caption    :=v122;
end;

end.
