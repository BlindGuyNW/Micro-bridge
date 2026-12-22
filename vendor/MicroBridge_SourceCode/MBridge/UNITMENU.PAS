unit Unitmenu;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, StdCtrls, Buttons, MBglob, MBmenu, MButil, MBdisp;

type
  TDilgMenu = class(TForm)
    ComboBox1: TComboBox;
    Label1: TLabel;
    ListBox1: TListBox;
    Label2: TLabel;
    BitBtn1: TBitBtn;
    BitBtn2: TBitBtn;
    BitBtn3: TBitBtn;
    procedure ListBox1Click(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure ComboBox1Change(Sender: TObject);
    procedure ListBox1DblClick(Sender: TObject);
    procedure BitBtn3Click(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  DilgMenu: TDilgMenu;
  ItemIndexOld:  integer;

implementation

{$R *.DFM}

procedure CreateListItems(fname: string);
var
 i, err:    integer;
begin
 GetFileFromMenu(fname, DilgMenuExtName, err);
 DilgMenu.ListBox1.Items.Clear;
 ItemIndexOld:=0;
 if err=1  then
 begin
   SoundEffect(6);
   StrPCopy(Mes,fname+v4);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end else
 if err=2  then
 begin
   SoundEffect(6);
   StrPCopy(Mes,fname+v6);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end else
 begin
   for i:=1 to nMenuList do
   begin
     DilgMenu.ListBox1.Items.Add(MenuList[i].title);
    if MenuList[i].flag=' ' then
       DilgMenu.ListBox1.Items.Add('          '+v387+svtitle[i])  else
    if MenuList[i].flag='!' then
       DilgMenu.ListBox1.Items.Add('          '+v388+svtitle[i])  else
       DilgMenu.ListBox1.Items.Add(' ');
   end;
 end;
end;

procedure TDilgMenu.ListBox1Click(Sender: TObject);
begin
  if (ListBox1.ItemIndex mod 2) = 1  then
    if (ItemIndexOld<ListBox1.ItemIndex) then  {For keyboard operation}
    begin
      if (2*nMenuList-1)>ListBox1.ItemIndex
        then  ListBox1.ItemIndex:=ListBox1.ItemIndex+1
        else  ListBox1.ItemIndex:=ListBox1.ItemIndex-1;
    end else  ListBox1.ItemIndex:=ListBox1.ItemIndex-1;

 ItemIndexOld:=ListBox1.ItemIndex;
end;

procedure TDilgMenu.BitBtn2Click(Sender: TObject);
begin
 Close;
end;

procedure TDilgMenu.BitBtn1Click(Sender: TObject);
begin
 if (ComboBox1.ItemIndex>=0) and (ListBox1.ItemIndex>=0)  then
 begin
   Dialog1OK:=True;
   DilgMenuFileName:=
         InstallDir+ExtractFilePath(MenuFileName[ComboBox1.ItemIndex+1])+
         MenuList[(ListBox1.ItemIndex div 2)+1].fname;
   GroupName     :=MenuFileTitle[ComboBox1.ItemIndex+1];
   TournamentName:=MenuList[(ListBox1.ItemIndex div 2)+1].title;
 end;
 Close;
end;

procedure TDilgMenu.ComboBox1Change(Sender: TObject);
begin
  CreateListItems(InstallDir+MenuFileName[ComboBox1.ItemIndex+1]);
  ListBox1.ItemIndex:=0;
end;

procedure TDilgMenu.ListBox1DblClick(Sender: TObject);
begin
 BitBtn1Click(Sender);
end;

procedure TDilgMenu.BitBtn3Click(Sender: TObject);
var
 dirpathw, fnamew:   char255;
 ip:                 integer;
begin
 if MenuList[(ListBox1.ItemIndex div 2)+1].flag<>''  then
 begin
   SoundEffect(5);
   StrPCopy(Mes,v170+chr(13)+v171);
   if Application.MessageBox(Mes,zConf,
                             MB_YESNO+MB_ICONQUESTION) = IDYES  then
   begin
     ip:=ListBox1.ItemIndex;
     dirpathw:=ExtractFilePath(InstallDir+MenuFileName[ComboBox1.ItemIndex+1]);
     fnamew  :=ExtractFileBody(char255(MenuList[(ListBox1.ItemIndex div 2)+1].fname));
     if DilgMenuExtName='.TRS' then  fnamew:=dirpathw+fnamew+'.TLG'  else
     if DilgMenuExtName='.PRS' then  fnamew:=dirpathw+fnamew+'.PLG';

     if DeleteFile(fnamew)  then
     begin
       MenuList[(ListBox1.ItemIndex div 2)+1].flag:='';
       CreateListItems(InstallDir+MenuFileName[ComboBox1.ItemIndex+1]);
       ListBox1.ItemIndex:=ip;
     end;
   end;
 end;

end;

procedure TDilgMenu.FormShow(Sender: TObject);
var
 i:   integer;
begin

 ComboBox1.Font.Name  :=StandardFontName;
 ComboBox1.Font.Style :=StandardFontStyle;
 ComboBox1.Font.Height:=StandardFontHeight;
 ListBox1.Font.Name  :=StandardFontName;
 ListBox1.Font.Style :=StandardFontStyle;
 ListBox1.Font.Height:=StandardFontHeight;

 if (ScreenSize=0) and (Width>640)  then
 begin
 { Resizing Dialog Window }
   BitBtn1.Left:=640-16-16-16-BitBtn3.Width-BitBtn2.Width-BitBtn1.Width;
   BitBtn2.Left:=640-16-16-   BitBtn3.Width-BitBtn2.Width;
   BitBtn3.Left:=640-16-      BitBtn3.Width;
   ComboBox1.Width:=608;
   ListBox1.Width:=608;
   Width:=640;
 end;


 Dialog1OK:=False;
 GetMenuFile(DilgMenuExtName);
 ComboBox1.Items.Clear;
 ListBox1.Items.Clear;
 ItemIndexOld:=0;

 if nMenuFile=0 then
 begin
   SoundEffect(6);
   StrPCopy(Mes,v7);
   Application.MessageBox(Mes,zError,MB_OK+MB_ICONSTOP);
 end else
 begin
   for i:=1 to nMenuFile do
   begin
     ComboBox1.Items.Add(MenuFileTitle[i]);
   end;
   ComboBox1.ItemIndex:=0;
   CreateListItems(InstallDir+MenuFileName[1]);
   if nMenuList>0  then  ListBox1.ItemIndex:=0;
 end;

 ComboBox1.SelLength:=0;
 ListBox1.SetFocus;
end;

end.



