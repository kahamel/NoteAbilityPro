/********************************
* NoteAbilityPro Music Notation Software
* Copyright (C) 1992-2026 Keith A. Hamel
*
* This program is free software: you can redistribute it and/or modify
* it under the terms of the GNU General Public License as published by
* the Free Software Foundation, either version 3 of the License, or
* (at your option) any later version.
*
* This program is distributed in the hope that it will be useful,
* but WITHOUT ANY WARRANTY; without even the implied warranty of
* MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
* GNU General Public License for more details.
*
* You should have received a copy of the GNU General Public License
* along with this program.  If not, see <https://gnu.org>.
********************************/

/* CODES FOR ALL NOTEWRITER IMAGES */

enum {
NullCode,
SignaCode,
RepeatCode,
NewTextCode,
CommaCode,
PedOffCode,			/*5*/
Trem1Code,
Trem2Code,
Trem3Code,
NumCode,
TimeSigCode,		/*10*/		
ACCode,	
AC2Code,
HatCode,
Hat2Code,
TenutoCode,			/*15*/
DotTenutoCode,
TenutoDotCode,
ACLCode,
BCCode,
BLCode,				/*20*/		
DBLCode,
CutTimeCode,
CommonTimeCode,
CodaCode,
DFLCode,			/*25*/	
DBCode,
DSHCode,
FCode,
FFCode,
FFFCode,			/*30*/	
FFFFCode,
FPCode,
FLCode,	
FL1Code,
FermCode,			/*35*/	
FermuCode,
GFLCode,
GFSCode,
GFDCode,
GFTCode,			/*40*/	
GDFCode,
GDSCode,
GNCode,
GSCode,
GBRCode,			/*45*/	
GTRCode,
LVCode,
LedgerUCode,
MPCode,
MFCode,				/*50*/		
MordCode,
NCode,
OCode,
PCode,
PPCode,				/*55*/	
PPPCode,
PPPPCode,	
PedCode,
RWCode,
RHCode,				/*60*/		
RQCode,	
RECode,	
RSICode,
RTSCode,
SHCode,				/*65*/	
SH1Code,
SH3Code,
SFCode,
SFZCode,
UBCode,				/*70*/	
WCode,
RepeatFCode,
RepeatBCode,
CBrace1Code,
CBrace2Code,		/*75*/	
CBrace3Code,
TCCode,
TNCCode,
TurnCode,
DotCode,			/*80*/	
LedgerDCode,
LuteCharCode,
LuteStaffCode,
GraceSiNSCode,
BraceCode = 85,		/*85*/
BeamUCode,
BeamDCode,
ArpCode,
DiaCode,
DFlagCode,			/*90*/
ECode,
SICode,
TSecCode,
GraceCode,
GBCode,				/*95*/
GBDCode,
HCode,
QFlagCode,
QCode,
SlashCode,			/*100*/
StemCode,
SFTCode,
SDiaCode,
SBCode,
SACode,				/*105*/
SZCode,
SFlagCode,
StaffCode,
TFlagCode,
TrillCode,			/*110*/
XCode,
XYCode,
YCode,
BracketACode,
BracketBCode,		/*115*/
OctACode,
OctBCode,
CrescCode,
PipeCode,
PipeDotCode,		/*120*/
BackSlashCode,
DashCode,
DashDotCode,
MeRestCode,
DrawRectCode,		/*125*/
DrawOvalCode,
DrawLineCode,
SlurCode,
TieCode,
GraceSi2Code,		/*130*/
OldTextCode,
MultBeamCode,
SubBeamCode,
DWCode,
STCCode,			/*135*/
SACCode,
STNCCode,
SBCCode,
XNoteCode,
RSFCode,			/*140*/
GBNoteCode,
SmallStaffCode,
PictCode,
TQDFlatCode,		
TQFlatCode,			/*145*/
TQNaturalCode,
TQSharpCode,	
TQDSharpCode,
CurveCode,
RWDCode,			/*150*/
RHDCode,
GraceTSec2Code,
SpikeCode,
SpikeRCode,
GraceWCode,
GraceHCode,
GraceECode,
GraceSICode,
GraceTSecCode
};

/* CODES FOR CONVERTING TO AND FROM FLAGGED NOTES. */

enum{
WasQuarter,
WasEighth,
WasSixteenth,
WasThirtySecond,
WasSixtyFourth
};

/* ACCIDENTAL TYPES */

enum {
NWNoAccidental,
NWDoubleFlat,
NWFlat,
NWNatural,
NWSharp,
NWDoubleSharp
};

#define	AccPosMul	10
/* multiplier for accidental position codes */
#define	AddDotCode	10
/* for rests and notes */
/************************************************************************/
/************************************************************************/
