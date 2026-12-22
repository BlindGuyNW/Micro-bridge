unit MBmesE;

interface

uses
  Windows, SysUtils, MBglob;

procedure setmessageENG;

implementation

procedure setmessageENG;
var
 i, j:    integer;
begin

{***** System Message *****}

z43    :='Developed by Tomio Uchida and Yumiko Uchida';
z44    :='Copyright (C) 2026 Japan Contract Bridge League, Inc.';
z45    :='Open Source Software under the MIT License';

z100   :='Start Auction';
z101   :='Next Board';
z102   :='&Private Score';
z103   :='&Recorded Score';

z110   :='Hand records of the Closed Room are saved to ';
z111   :='Not Finished';
z112   :='Please start the next board';

z120   :='Please choose'+chr(13)+
         'Connect from the Network menu'+chr(13)+
         'to start One Hand Play';

z130   :='Free Play'; {'Jeu libre'}
z131   :='Free Bid';  {'Enchère libre'}

z378   :='                                                             ';
z379   :='                                                                                ';
z382   :='                         ';
z384   :='          ';

StrPCopy(zError,'Error');         {'Erreur'}
StrPCopy(zInfo, 'Information');   {'Information'}
StrPCopy(zConf, 'Confirmation');  {'Confirmation'}
StrPCopy(zWarn, 'Warning');       {'Attention'}

{***** Special Alert Message *****}

for i:=AltNoMax+1 to 275  do
  for j:=0 to 3 do
    altmesNS[j,i]:=z382;

altmesNS[0,AltNoMax+ 1]:='Cue bid.';
altmesNS[1,AltNoMax+ 1]:='One round forcing.';
altmesNS[0,AltNoMax+ 2]:='Roman Key Card Blackwood';
altmesNS[1,AltNoMax+ 2]:='(0314)';
altmesNS[0,AltNoMax+ 3]:='Roman Key Card Blackwood';
altmesNS[1,AltNoMax+ 3]:='(1430)';
altmesNS[0,AltNoMax+ 4]:='0 or 3 key cards';
altmesNS[0,AltNoMax+ 5]:='1 or 4 key cards';
altmesNS[0,AltNoMax+ 6]:='2 or 5 key cards,';
altmesNS[1,AltNoMax+ 6]:='without the trump queen';
altmesNS[0,AltNoMax+ 7]:='2 or 5 key cards,';
altmesNS[1,AltNoMax+ 7]:='with the trump queen';
altmesNS[0,AltNoMax+ 8]:='Asks for the trump queen.';
altmesNS[0,AltNoMax+ 9]:='No trump queen.';
altmesNS[0,AltNoMax+10]:='Trump queen or';
altmesNS[1,AltNoMax+10]:='10+ trumps between';
altmesNS[2,AltNoMax+10]:='the combined hands';
altmesNS[0,AltNoMax+11]:='Normal response is';
altmesNS[1,AltNoMax+11]:='5 level of trump suit.';
altmesNS[2,AltNoMax+11]:='Void somewhere.';
altmesNS[0,AltNoMax+12]:='Asks the partner how many';
altmesNS[1,AltNoMax+12]:='of the remaining Kings';
altmesNS[2,AltNoMax+12]:='are held.';

for i:=AltNoMax+1 to 275  do
  for j:=0 to 3 do
  begin
    altmesNS[j,i]:=copy(altmesNS[j,i]+z382,1,25);
    altmesEW[j,i]:=altmesNS[j,i];
  end;

{***** General Message *****}

v2     :='Error: ';
v3     :='Memory allocation error.';
v4     :='  file not found.';
v6     :='  file format error.';
v7     :='There is no data. Please install tournament data.';
v8     :='Cannot load auction and play records.';

v10a   :='Please choose';
v10b   :='NewSession from the menu bar';
v10c   :='to start a new session';
v11a   :='  Please wait';
v11b   :='  until the host player starts';
v11c   :='  a new session';

v30    :='&NewSession';
v30a   :='&Practice';
v30b   :='&2-Team Match';
v30c   :='&3-Team Match...';
v30d   :='P&airs Tournament...';
v30e   :='Load P&BN Files...';
v30f   :='&Review Hand Records...';
v30g   :='&Follow Hand Records...';
v30h   :='P&lay Hand Records...';
v30i   :='E&xit';

v30p   :='&Automatic Deal';
v30q   :='&Restricted Deal...';
v30r   :='&Load Hand from File...';
v30s   :='&Continuation of the Last Session';

v31    :='&Records';
v31a   :='About This &Session...';
v31b   :='Save &Hands...';
v31c   :='Save Hand &Records...';
v31d   :='&View Hand Records...';
v31e   :='Print H&ands...';
v31f   :='Print Hand R&ecords...';
v31g   :='&Printer Setup...';

v32    :='&Actions';
v32a   :='&Hint';
v32b   :='&Undo';
v32c   :='Review &Auction...';
v32d   :='&Review Play...';
v32e   :='C&laim';
v32f   :='C&oncede';
v32g   :='Start &Free Play';
v32h   :='Re&bid';
v32i   :='Re&play';
v32j   :='&Next Board';
v32k   :='&Select Board...';
v32m   :='Cancel && &Expose';
v32n   :='Set &Contract...';

v33    :='&Score';
v33a   :='&Last Board';
v33b   :='&Private Score';
v33c   :='&Recorded Score';
v33d   :='&Traveling Score';
v33e   :='&Ranking Sheet';
v33f   :='&View Closed Room Play';
v33g   :='&Original Score';

v34    :='&Bidding';
v34a   :='&Convention Card';
v34b   :='&Summary';
v34c   :='Bidding &Information';
v34d   :='&Bidding System Browser';
v34e   :='Next Bidding &Rules';
v34f   :='&How to Change Bidding Systems';

v35    :='&Options';
v35a   :='&Player Mode...';
v35b   :='&Change Seat...';
v35c   :='Show &All Hands';
v35d   :='&Level...';
v35e   :='&Bidding Aggressiveness...';
v35f   :='S&ignals...';
v35g   :='2-&Team Match Options...';
v35h   :='&Others...';
v35i   :='&Save Option Settings';
v35j   :='Show Action B&uttons';

v36    :='Net&work';
v36a   :='&Network Settings...';
v36b   :='&Save Network Settings';
v36c   :='&Open Network Play...';
v36d   :='C&lose Network Play';
v36e   :='&Connect...';
v36f   :='&Disconnect';
v36g   :='&Message Board';

v37    :='&Tools';
v37b   :='&Bidding System Manager';
v37a   :='&Hand Editor';
v37g   :='Hand &Generator (PBN format)';
v37c   :='&Card Selection';
v37e   :='&Environment Settings';

v38    :='&Help';
v38a   :='&Manual Contents';
v38b   :='&Quick Start';
v38c   :='Changing &Bidding Systems';
v38d   :='&Network Play';
v38e   :='Robot Interface';
v38f   :='Table Manager Interface';
v38g   :='Other Extended Functions';
v38i   :='If you can not open the help';
v38j   :='&About...';

v45a   :='Hint';
v45b   :='Undo';
v45c   :='Review Auction...';
v45d   :='Review Play...';
v45e   :='Claim';
v45f   :='Concede';
v45g   :='Start Free Play';
v45h   :='Rebid';
v45i   :='Replay';
v45j   :='Next Board';
v45k   :='Select Board...';
v45m   :='Cancel && Expose';

v50    :='These comments are added to the hand and hand record files when saving.';

v120   :='DP : Doubleton=1, Singleton=3, Void=5';
v121   :='       if total is not zero, deduct one point.';
v122   :='O = The restrictions are satisfied,   X = Not satisfied';

v144   :='Hand record file format error.';
v145   :='Hand file format error.';
v146a  :='Could not open the Team Match file.';
v146b  :='Could not open the Pair Match file.';
v147a  :='Team Match File format error.';
v147b  :='Pair Match File format error.';
v147c  :='Log File format error.';

v153   :='Declarer''s claim was rejected. Please continue.';
v154   :='Declarer''s claim was accepted.';
v155   :='Declarer claimed to cash ';
v156   :='all remaining tricks.';
v157   :='Will you accept the claim?';

v153a  :='Declarer''s concession was rejected.';
v154a  :='Declarer''s concession was accepted.';
v155a  :='Declarer conceded ';
v156a  :='all remaining tricks.';
v157a  :='Will you accept the concession?';

v162   :='Beginner''s and Normal Mode:';
v163   :='A regular partnership is assumed between you and Micro Bridge,';
v164   :='Multi-Control Mode:';
v165   :='and Micro Bridge trusts your bidding completely.';
v166   :='There are no regular partnerships between checked sides and Micro Bridge.';
v167   :='Micro Bridge does not fully trust their bidding.';

v170   :='Results of the selected tournament will be erased.';
v171   :='Are you sure you want to erase them?';
v180   :='Computer''s recommended call is  ';
v181   :='Computer''s recommended play is  ';

v200   :='Alerted by network';
v201   :='player. Please ask';
v202   :='for more information';
v203   :='using Message Board.';
v210   :='Please call after waiting 10 seconds.';

v240   :='Thinking...';
v241   :='Press the Enter key or click a mouse button.';
v250   :='Illegal call';
v252   :='Illegal play';

v262   :='Computer does not accept your claim. Please continue.';
v262a  :='Computer does not accept your concession. Please continue.';
v264   :='Hand record file is empty.';
v265   :='Hand file is empty.';
v268   :='The number of boards in the hand file exceeds 32.';
v269   :='The number of boards in the hand record file exceeds 32.';
v270   :='Could not open the file.';
v271   :='The comments will be replaced by new comments.';

v280   :='To save a file using PBN format, specify .PBN for the file name extension.';
v282   :='Closed Room play can not be saved directly as a PBN file.';

v311   :='Do you play as declarer?';
v320   :='Recorded call is ';
v321   :='Do you follow the recorded call?';
v322   :='Recorded contract is ';
v323   :='Will you play the recorded contract?';
v324   :='Declarer claims in recorded play. Will you claim?';
v325   :='Declarer concedes in recorded play. Do you concede?';
v330   :='Recorded play is ';
v331   :='Do you follow the recorded play?';
v355   :='Current board is not finished.';
v356   :='You have not played out the selected board.';
v357   :='Are you sure you want to show the Closed Room play?';
v360   :='Please wait until previous Closed Room play is interrupted.';
v361   :='If this message is still displayed after waiting a few minutes,';
v362   :='please click the following button.';
v363   :='Closed Room is still playing. If you exit now, the results will be discarded.';
v363a  :='Are you sure you want to exit?';
v365   :='You can continue this';
v365a  :='session after quitting.';

v387   :='Played out: ';
v388   :='Results:    ';
v398   :='This board is already played out. If you continue to play,';
v398a  :='your score of this board will be changed.';
v400   :='Duplicate score cannot be saved to the disk.';

v454   :='Board no. error.';
v456   :='Vulnerability error.';
v458   :='Dealer error.';
v460   :='Unexpected end of file.';
v462   :='Illegal character.';
v464   :='Duplicate cards.';
v466   :='Suit is too long.';
v470   :='Not enough cards.';
v472   :='Illegal distribution.';
v520   :='Random number seed must be an integer.';

v532   :='There must be one Host Player on the';
v533   :='network. Others are called Guest Player.';
v540   :='Cards will be displayed by characters because the screen resolution is 640x480';
v541   :='The PBN file contains no result.';
v542   :='The PBN file contains one result per board.';
v543   :='The PBN file contains two results per board.';
v544   :='"ScoreTable" tag was found but ignored.';
v545   :='Two results were found for some boards and were ignored.';
v546   :='More than 32 boards were ignored.';
v547   :='You have played out all boards.';
v548   :='You have played out:';
v549   :='<== Click the button to erase the result you played.';


v700   :=' does not respond.';
v701   :='Do you want to retry or';
v702   :='cancel the connection?';
v700a  :='Host player does not respond.';
v701a  :='Do you want to retry or';
v702a  :='cancel the connection?';
v703   :='Cannot write to the network folder.';
v705   :='Host player already exists in the network.';
v706   :='Current host player started at ';
v707   :='Do you wish to become host player?';
v710   :=' is still in the network.';
v711   :='Are you sure you want to close Network Play?';
v712   :='Are you sure you want to disconnect?';
v715   :='Network Play has not been started.';
v716   :='Four players already exist in the network.';
v717   :='Network Play was closed.';
v720   :=' has just connected.';
v721   :='The new player will wait until a new session starts.';
v723   :='<Please wait a moment.>';
v725   :='Sending hand data ...';
v726   :='Receiving hand data ...';
v730   :='Waiting for network response ...';
v731   :='<Connection failed.>';
v732   :='<Connection successfully completed.>';

v799   :='Initial Settings:';
v800   :='''ACBL Standard American Yellow Card (SAYC)'' is initially chosen';
v801   :='for each side system. To change the bidding systems, choose';
v802   :='Tools -> Bidding System Manager from the menu bar.';
v803   :='Defenders'' Signals are: King from AK, 4th Best, Top from xxx, etc.';
v804   :='To change Signals, choose Options -> Signals from the menu bar.';
v805   :='Play Level is set to 5 or 8. If you feel the play is slow,';
v806   :='choose Options -> Level from the menu bar and change Play Level.';
v807   :='The small aquamarine circle displayed above your cards is the';
v808   :='cursor which selects a card. Use the arrow keys to move the cursor.';
v809   :='To hide this cursor, choose Options -> Others from the menu bar, and';
v810   :='reset the check of the ''Use the Keyboard to Play a Card'' option.';
v811   :='The Sound setting is On. To turn off the sound, choose Tools ->';
v812   :='Environment Settings from the menu bar, and choose Sounds Off.';
v813   :='For more information, please read Quick Start of Online Help.';
v814   :='Show this message each time.';

v900   :='Attention: LAN play is slow when Windows 7 or later is running on both PCs.';
v901   :='                To solve this problem, click Solve button on both PCs.';
v902   :='This is not an opening leader''s card.';
v905   :='Solution 1:';
v906   :='Right-click the downloaded ZIP file and choose [Properties].';
v907   :='Then check the [Unblock] checkbox in the [General] tab and';
v908   :='click the OK button.';
v909   :='After that, unzip the downloaded file.';
v910   :='Solution 2:';
v911   :='Double-click HTML_Help\English\toppage.html in the';
v912   :='Micro Bridge folder.';
end;

end.