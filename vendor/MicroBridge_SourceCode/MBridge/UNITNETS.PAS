unit Unitnets;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls, ShlObj,
  Forms, Dialogs, StdCtrls, ExtCtrls, Buttons, Shellapi,
  MBglob, MButil, MBdisp;

type
  TDilgNets = class(TForm)
    RadioGroup2: TRadioGroup;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    Label1: TLabel;
    Edit1: TEdit;
    Label3: TLabel;
    Label4: TLabel;
    BitBtn3: TBitBtn;
    BitBtn4: TBitBtn;
    Label7: TLabel;
    Label8: TLabel;
    BitBtn5: TBitBtn;
    procedure BitBtn2Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
    procedure BitBtn4Click(Sender: TObject);
    procedure BitBtn5Click(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgNets: TDilgNets;

implementation

{$R *.DFM}

procedure TDilgNets.BitBtn2Click(Sender: TObject);
begin
 Close;
end;

procedure TDilgNets.BitBtn5Click(Sender: TObject);
begin
{  ŠÇ—ŽÒŒ ŒÀ‚ÅŽÀs‚·‚é‚½‚ß CreateProcess ‚ÍŽg‚¦‚È‚¢B}
   ShellExecute(Handle, nil, PChar('"'+ExecDir+'SmbFix.EXE'+'"'), nil, nil, SW_NORMAL);
end;

procedure TDilgNets.FormShow(Sender: TObject);
begin
  Label3.Font.Name  :=StandardFontName;
  Label3.Font.Style :=StandardFontStyle;
  Label3.Font.Height:=StandardFontHeight;
  Label4.Font.Name  :=StandardFontName;
  Label4.Font.Style :=StandardFontStyle;
  Label4.Font.Height:=StandardFontHeight;
  Edit1.Font.Name   :=StandardFontName;
  Edit1.Font.Style  :=StandardFontStyle;
  Edit1.Font.Height :=StandardFontHeight;

  Label3.Caption:=v532;
  Label4.Caption:=v533;

{ *** Special Attention for slow LAN play on Windows 7 and 8 *** }
  Label7.Font.Name  :=StandardFontName;
  Label7.Font.Style :=StandardFontStyle;
  Label7.Font.Height:=StandardFontHeight;
  Label8.Font.Name  :=StandardFontName;
  Label8.Font.Style :=StandardFontStyle;
  Label8.Font.Height:=StandardFontHeight;
  Label7.Caption:=v900;
  Label8.Caption:=v901;

{ *** End of Special Attention *** }

  RadioGroup2.ItemIndex:=NetPlayerType;
  Edit1.Text:=NetDir;

  if  NetConnected or NetPlayOpened then  BitBtn1.Enabled:=False
                                    else  BitBtn1.Enabled:=True;
end;

procedure TDilgNets.BitBtn1Click(Sender: TObject);
begin
  NetPlayerType:=RadioGroup2.ItemIndex;
  NetDir:=Edit1.Text;
  if Length(NetDir)>0 then
    if NetDir[Length(NetDir)]<>'\'  then  NetDir:=NetDir+'\';
  Close;
  MainMenuEnabled;
end;

procedure TDilgNets.BitBtn3Click(Sender: TObject);
begin
 if po <> nil then
   HtmlHelp(0,PChar(HTMLHelpFile+'::/mb0130.html'),HH_DISPLAY_TOPIC,0);
end;

procedure TDilgNets.BitBtn4Click(Sender: TObject);
var
 Browse: TBrowseInfo;
 IDList: PItemIDlist;
 Buf:    PChar;
begin
 GetMem(Buf, MAX_PATH);
 try
   with Browse do
   begin
     hwndOwner:=Handle;
     pidlRoot:=nil;
     pszDisplayName:=Buf;
     lpszTitle:='Select Network Folder';
     ulFlags:=BIF_RETURNONLYFSDIRS;
     lpfn:=nil;
     lParam:=0;
   end;
   IDList:=SHBrowseForFolder(Browse);
   if IDList<>nil  then
   begin
     SHGetPathFromIDList(IDList, Buf);
     Edit1.Text:=Buf;
   end;
 finally
   FreeMem(Buf, MAXWORD);
 end;
end;

end.
