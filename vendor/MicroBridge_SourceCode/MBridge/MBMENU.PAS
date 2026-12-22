unit MBmenu;

interface

uses
  Windows, SysUtils, Messages, Classes, Graphics, Controls,
  Forms, Dialogs, Printers, MBglob, MButil;

procedure GetMenuFile( var extname: char4 );
procedure GetFileFromMenu(menufile, extname: string; var err: integer);


implementation

{$WARN SYMBOL_PLATFORM OFF}

{****** Get Menu File Title and Type *******}

procedure getmenutype( menufile: char255; var mTitle: char255;
                       var menutype: char4; var err: integer);

var
 mfile:               TextFile;
 flag:                char1;
 ntbl:                integer;

label
  EXIT, EXIT2;

begin {getmenutype}

 err:=0;
 menutype:='';

 {$I-}

 AssignFile(mfile,menufile);
 reset(mfile);
 if ioresult<>0  then  begin err:=1; goto EXIT2; end;

 {$I+}

 if eof(mfile)  then  begin err:=2; goto EXIT; end;
 readtextfile(flag, tbuff, mfile);
 mTitle:=copy(tbuff,1,72);
 if eof(mfile)  then  begin err:=2; goto EXIT; end;
 readtextfile(flag, tbuff, mfile);
 val(copy(tbuff,1,2),ntbl,err);
 if (err<>0) or (ntbl<1) then  begin err:=2; goto EXIT; end;

 if eof(mfile)  then  begin err:=2; goto EXIT; end;
 readtextfile(flag, tbuff, mfile);
 menutype:=ExtractFileExt(copy(tbuff,1,32));

 EXIT:
 CloseFile(mfile);
 
 EXIT2:
end; {getmenutype}

{****** Get Menu File Table *******
   extname:                  (in) File extension ('TRS' for Team match result
                                                  'PRS' for Pair match result)
   MenuFileName[nMenuFile] : (out) Menu file name
   MenuFileTitle[nMenuFile]: (out) Menu file title }

procedure  GetMenuFile( var extname: char4 );

var
 finfo:                TSearchRec;
 mTitle:               char255;
 fext:                 char4;

 i, nDir,
 DosError:             integer;

begin {GetMenuFile}
  nDir:=0;
  DosError:=FindFirst(InstallDir+'*.*', faDirectory+faReadOnly, finfo);

  while (DosError=0) and (nDir<nDirMax)  do
  begin
    if ((finfo.Attr and faDirectory)=faDirectory) and
       (finfo.Name<>'.') and (finfo.Name<>'..') then
    begin
      nDir:=nDir+1;
      DirName[nDir]:=finfo.Name;
    end;
    DosError:=FindNext(finfo);
  end;
  FindClose(finfo);

  nMenuFile:=0;
  for i:=1 to nDir do
  begin
    DosError:=FindFirst(InstallDir+DirName[i]+'\*.MNU',
                        faReadOnly, finfo);
    while (DosError = 0) and (nMenuFile<nMenuFileMax)  do
    begin
      getmenutype( InstallDir+DirName[i]+'\'+finfo.Name, mTitle, fext, err );
      fext:=UpperCase(fext);
      if (err=0) and (fext=extname)  then
      begin
        nMenuFile:=nMenuFile+1;
        MenuFileName[nMenuFile]:=DirName[i]+'\'+finfo.Name;
        MenuFileTitle[nMenuFile]:=mTitle;
      end;
      DosError:=FindNext(finfo);
    end;
    FindClose(finfo);
  end;
end;

{****** Get file name list from menu file. *******
   menufile:            (in) menu file name (Full path)
   extname:             (in) File extension ('TRS' for Team match result
                                             'PRS' for Pair match result)
   err:                 (out) error code
   MenuList[nMenuList]: (out) Menu list
   svtitle[nMenuList]:  (out) Result information}

procedure GetFileFromMenu(menufile, extname: string; var err: integer);

var
 mfile:                     TextFile;
 dirpathmenu, filenamew:    char255;

 i, ntbl:                   integer;
 flag, a:                   char1;

label
 EXIT2, EXIT;

begin {readbymenu}
 err:=0;
 nMenuList:=0;

 {$I-}

 AssignFile(mfile,menufile);
 reset(mfile);
 if ioresult<>0  then  begin err:=1; goto EXIT2; end;

 {$I+}

 if eof(mfile)  then  begin err:=2; goto EXIT; end;
 readtextfile(flag, tbuff, mfile);
 if eof(mfile)  then  begin err:=2; goto EXIT; end;
 readtextfile(flag, tbuff, mfile);
 val(copy(tbuff,1,2),ntbl,err);
 if (err<>0) or (ntbl<1) then  begin err:=2; goto EXIT; end;
 if ntbl>MenuMax then  ntbl:=MenuMax;
 for i:=1 to ntbl do
 begin
  if eof(mfile)  then  begin err:=2; goto EXIT; end;
  readtextfile(flag, tbuff, mfile);
  MenuList[i].fname:=copy(tbuff,1,32);
  if eof(mfile)  then  begin err:=2; goto EXIT; end;
  readtextfile(flag, tbuff, mfile);
  MenuList[i].title:=copy(tbuff,1,72);
 end;

 nMenuList:=ntbl;

 dirpathmenu:=ExtractFilePath(menufile);
 for i:=1 to nMenuList do
 begin
   filenamew:=ExtractFileBody(char255(MenuList[i].fname));
   if extname='.TRS'  then  filenamew:=dirpathmenu+filenamew+'.TLG'  else
   if extname='.PRS'  then  filenamew:=dirpathmenu+filenamew+'.PLG';

   {$I-}
   AssignFile(tfile,filenamew);
   reset(tfile);
   {$I+}

   if  ioresult<>0  then  MenuList[i].flag:=''  else
   if  eof(tfile)   then
   begin
     MenuList[i].flag:='';
     CloseFile(tfile);
   end else
   begin
     readtextfile(a,tbuff,tfile);
     MenuList[i].flag:=a;
     svtitle[i]:=copy(tbuff,1,50);
     CloseFile(tfile);
   end;
 end;

 EXIT:
 CloseFile(mfile);

 EXIT2:
end; {GetFileFromMenu}

end.
