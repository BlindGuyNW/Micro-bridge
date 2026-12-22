unit UnitNbid;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms, Dialogs,
  StdCtrls, Buttons, Math, MBglob;

type
  TFormNbid = class(TForm)
    Memo1: TMemo;
    CloseBtn: TBitBtn;
    BitBtn1: TBitBtn;
    Label1: TLabel;
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure CloseBtnClick(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormNbid: TFormNbid;

implementation

{$R *.DFM}

procedure TFormNbid.BitBtn1Click(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/mb0095.html'),HH_DISPLAY_TOPIC,0);
end;

procedure TFormNbid.CloseBtnClick(Sender: TObject);
begin
 Close;
end;

procedure TFormNbid.FormCreate(Sender: TObject);
var
  DesktopWnd:   HWnd;
  Rect:         TRect;
begin
 DesktopWnd:=GetDesktopWindow;
 GetWindowRect(DesktopWnd,Rect);
 Height:=min(Rect.bottom-Rect.top-80,500);
 Width :=min(Rect.right-Rect.left-80,1000);

 Memo1.Font.Height:=FixedPitchFontHeight;
 Memo1.Font.Name :=FixedPitchFontName;
 Memo1.Font.Style:=[];

 FormResize(Sender);
end;

procedure TFormNbid.FormResize(Sender: TObject);
var
 margin:  integer;
begin
 margin:=Memo1.Left;
 Memo1.Width     :=ClientWidth-2*margin;
 Memo1.Height    :=ClientHeight-2*margin-35;
 Memo1.Top       :=margin+34;

 CloseBtn.Left  :=ClientWidth-margin-185;
 BitBtn1.Left   :=ClientWidth-margin-90;
end;

procedure TFormNbid.FormShow(Sender: TObject);
begin
 Memo1.Perform(EM_LINESCROLL, 0, Memo1.Lines.Count);
end;

end.
