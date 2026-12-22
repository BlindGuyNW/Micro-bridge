Micro Bridge - Open Source Software                                 2026-12-01

1. Overview ------------------------------------------------------------------

Purpose:      Contract Bridge software for Windows (32-bit).
Developed by: Tomio Uchida and Yumiko Uchida
Development
       Tools: Delphi 2010 (Pascal and inline 80386 assembler)
              You need to install dclsockets140.bpl. To install this package,
              choose Component->Install Packages...->Add... and choose
              Embarcadero\RAD Studio\7.0\bin\dclsockets140.bpl
              Purchasing the latest version of Delphi from Embarcadero
              provides a license to use Delphi 2010 as well.


2. Folder Structure ----------------------------------------------------------

< Code >

asm           AI engine part written by inline 80386 assembler.
              The code in this folder is for "No Multi-Threading" mode.
asm_T01       Assembler code for thread 01.
asm_T02       Assembler code for thread 02.
 ...          ...
asm_T16       Assembler code for thread 16.
Autoplay      Automatic player for the closed room.
              MMBauto.dproj is the Delphi project file.
BSC           Contains two programs.
              Bidding System Manager.
              Bsc.dproj is the Delphi project file.
              User System Generator.
              Btg.dproj is the Delphi project file.
Hedit         Hand Editor.
              Hedit.dproj is the Delphi project file.
Mbridge       Micro Bridge.
              Mbridge.dproj is the Delphi project file.
SmbFix        Utility for resolving an SMB2.x and SMB3.x issue.
Util          Contains three programs.
              Card Selection (including Regional Notation and Table Top color)
              Carsback.dproj is the Delphi project file.
              HTML simple browser.
              HTMLBrowser.dproj is the Delphi project file.
              Environment Settings (Language, Window size, Sound)
              LANG.dproj is the Delphi project file.

< Tools >

MaintainMultiThreadAssembler
              asm_T01 contains copies of selected subroutines from asm.
              Some variables have been changed to thread-local variables,
              with their names systematically changed from xxx to xxx_T01.
              For example:
              HCP_:    Variable for No Multi-Threading routine
              HCP_T01: Same as HCP_, but local to thread 01

              When updating the assembler code, make the same changes to
              both asm and asm_T01. You can compare them
              using MaintainMultiThreadAssembler.exe.
              After that, copy asm_T01 to asm_T02, asm_T03, ... asm_T16
              using MaintainMultiThreadAssembler.exe while replacing _T01
              with _T02, _T03, ... _T16.

Robot         Test program for the Robot interface of Micro Bridge.
              RobotSrv.dproj is the Delphi project file.

< Data and documents >

Bidfiles      Bidding system data. Text.
bidsys        Bidding system data. Binary.
bin           Execution module.
bitmap        Bitmap data used in the user interface.
Card          Card image files which are loaded at run time.
Document      Miscellaneous documents.
Flowchart     Flowchart of the assembler code (Japanese)
HTML_Help     HTML data for HTML Help.
ICON          Icon data used in the user interface.
LOGO          Micro Bridge logo.
MyHands       Default working folder at runtime.
Summary       Summary text data for bidding system of Micro Bridge.
Wave          Sound data.

3. Copyright and License -----------------------------------------------------

Copyright (C) 2026 Japan Contract Bridge League, Inc.
Website: https://www.jcbl.or.jp/
Email: info@jcbl.or.jp

This release includes the source code, documents, executable files,
and associated data files, all of which are released under the MIT License.
See the LICENSE file for the full license text.
