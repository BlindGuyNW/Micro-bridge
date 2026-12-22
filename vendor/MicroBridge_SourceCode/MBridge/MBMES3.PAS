unit MBmes3;

interface

uses
  MBglob;

procedure setmessageLANG3;

implementation

procedure setmessageLANG3;
var
 mfile:                      TextFile;   {work}
label LANG3;

begin
 AssignFile(mfile,HelpPath+'lang3mb.txt');
{$I-}
 Reset(mfile);   if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v2   :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v3   :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v4   :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v6   :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v7   :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v8   :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v10a :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v10b :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v10c :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v11a :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v11b :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v11c :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v30  :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v30a :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v30b :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v30c :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v30d :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v30e :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v30f :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v30g :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v30h :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v30i :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v30p :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v30q :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v30r :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v30s :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v31  :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v31a :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v31b :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v31c :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v31d :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v31e :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v31f :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v31g :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v32  :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v32a :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v32b :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v32c :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v32d :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v32e :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v32f :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v32g :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v32h :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v32i :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v32j :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v32k :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v32m :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v32n :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v33  :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v33a :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v33b :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v33c :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v33d :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v33e :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v33f :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v33g :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v34  :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v34a :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v34b :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v34c :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v34d :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v34e :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v34f :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v35  :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v35a :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v35b :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v35c :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v35d :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v35e :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v35f :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v35g :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v35h :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v35i :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v35j :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v36  :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v36a :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v36b :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v36c :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v36d :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v36e :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v36f :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v36g :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v37  :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v37a :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v37g :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v37b :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v37c :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v37e :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v38  :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v38a :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v38b :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v38c :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v38d :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v38e :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v38f :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v38g :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v38i :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v38j :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v45a :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v45b :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v45c :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v45d :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v45e :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v45f :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v45g :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v45h :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v45i :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v45j :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v45k :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v45m :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v50  :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v120  :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v121  :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v122  :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v144 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v145 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v146a:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v146b:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v147a:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v147b:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v147c:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v153 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v154 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v155 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v156 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v157 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v153a:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v154a:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v155a:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v156a:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v157a:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v162 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v163 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v164 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v165 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v166 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v167 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v170 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v171 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v180 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v181 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v200 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v201 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v202 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v203 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v210 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v240 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v241 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v250 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v252 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v262 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v262a:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v264 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v265 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v268 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v269 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v270 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v271 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v280 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v282 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v311 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v320 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v321 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v322 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v323 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v324 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v325 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v330 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v331 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v355 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v356 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v357 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v360 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v361 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v362 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v363 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v363a:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v365 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v365a:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v387 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v388 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v398 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v398a:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v400 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v454 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v456 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v458 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v460 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v462 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v464 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v466 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v470 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v472 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v520 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v532 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v533 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v540 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v541 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v542 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v543 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v544 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v545 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v546 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v547 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v548 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v549 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v700 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v701 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v702 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v700a:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v701a:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v702a:=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v703 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v705 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v706 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v707 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v710 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v711 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v712 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v715 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v716 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v717 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v720 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v721 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v723 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v725 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v726 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v730 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v731 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v732 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v799 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v800 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v801 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v802 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v803 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v804 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v805 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v806 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v807 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v808 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v809 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v810 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v811 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v812 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v813 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v814 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

 readln(mfile,tbuff); v900 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v901 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v902 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v905 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v906 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v907 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v908 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v909 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v910 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v911 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;
 readln(mfile,tbuff); v912 :=copy(tbuff,11,117); if ioresult<>0  then  goto  LANG3;

LANG3:
 CloseFile(mfile);
{$I+}
end;

end.
