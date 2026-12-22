unit Unitmsg;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, MBglob, MBdisp, MButil;

type
  TFormMsg = class(TForm)
    Memo1: TMemo;
    Memo2: TMemo;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    Label1: TLabel;
    Label2: TLabel;
    BitBtn3: TBitBtn;
    procedure FormCreate(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormMsg: TFormMsg;

implementation

{$R *.DFM}

procedure TFormMsg.FormResize(Sender: TObject);
var
 margin:       integer;
begin
 margin:=Memo1.Left;

 Memo2.Height:=(ClientHeight-2*BitBtn1.Height-5*margin) div 3;
 Memo2.Width :=ClientWidth-2*margin;
 Memo1.Height:=2*Memo2.Height;
 Memo1.Width :=ClientWidth-2*margin;

 Label1.Top:=BitBtn1.Height+margin-Label1.Height;
 Memo1.Top :=BitBtn1.Height+2*margin;
 Label2.Top:=2*BitBtn1.Height+Memo1.Height+3*margin-Label2.Height;
 Memo2.Top :=2*BitBtn1.Height+Memo1.Height+4*margin;

 BitBtn2.Top :=margin;
 BitBtn3.Top :=margin;
 BitBtn1.Top :=BitBtn1.Height+Memo1.Height+3*margin;

 BitBtn3.Left:=ClientWidth-BitBtn2.Width-BitBtn3.Width-3*margin;
 BitBtn2.Left:=ClientWidth-BitBtn2.Width-margin;
 BitBtn1.Left:=ClientWidth-BitBtn1.Width-margin;
end;

procedure TFormMsg.FormCreate(Sender: TObject);
begin
 FormResize(Sender);
end;

procedure TFormMsg.BitBtn2Click(Sender: TObject);
begin
 Close;
end;

procedure TFormMsg.BitBtn3Click(Sender: TObject);
begin
  Memo1.Lines.Clear;
end;

procedure TFormMsg.BitBtn1Click(Sender: TObject);
var
 i, j, LastLine:  integer;
label
 LAN1, LAN2, EXIT;

begin
 Memo2.SelStart:=Memo2.GetTextLen-1;
 LastLine:=SendMessage(Memo2.Handle, EM_LINEFROMCHAR, Memo2.SelStart, 0);

 if not (NetPlayOpened or NetConnected) then  goto EXIT;
 for i:=0 to 3 do if (i<>NetYourSide) then
 begin
   AssignFile(NetFile,NetDir+'DBP_MES'+schr[NetYourSide]+'.'+schr[i]);
   WaitNmsec(IODelay);
   {$I-}
   Rewrite(NetFile);
   {$I+}
   if ioresult<>0  then
   begin
     SoundEffect(6);
     StrPCopy(Mes,v703);
     Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
     goto EXIT;
   end;

   for j:=0 to LastLine do  writeln(NetFile,Memo2.Lines[j]);
   CloseFile(NetFile);

 end;
 if LocalizationCode=2  then  Memo1.Lines.Add('<Vous>')
                        else  Memo1.Lines.Add('<You>');
 for j:=0 to LastLine do  Memo1.Lines.Add(Memo2.Lines[j]);
 Memo2.Lines.Clear;
 Memo2.SetFocus;

 EXIT:
end;

procedure TFormMsg.FormShow(Sender: TObject);
begin
 Memo1.Font.Name  :=StandardFontName;
 Memo1.Font.Style :=StandardFontStyle;
 Memo1.Font.Height:=StandardFontHeight;
 Memo2.Font.Name  :=StandardFontName;
 Memo2.Font.Style :=StandardFontStyle;
 Memo2.Font.Height:=StandardFontHeight;
 Memo2.SetFocus;
end;

end.
