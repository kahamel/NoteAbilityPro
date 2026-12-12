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

/************ 
CONTENTS OF FILE:
		Class definitions for MeasureInfo (subclass of Object)
*************/
/*********************************************************************/
#import "RoutineCodes.h"
@class ScoreView;
@class ClefData;

/*********************************************************************/
@interface MeasureInfo:NSObject

{
	MeasureNumber *measureNumber;
	ScoreView *score;
	int 	numBeats;
	int 	typeBeats;
	int	tSBeats;
	int	measureNum;
	int	countMeasureNum;
	NSRect	measureRect;
	NSMutableArray *keySigTypeList;
	NSMutableArray *clefDataList;
	SystemTimeSig *timeSig;
	SystemKeySig *keySigObj;
	BOOL	displayTimeSig;
	BOOL	displayKeySig;
	BOOL	excluded;
	int	startCountAt;
	int	encodeNum;
	int	encodeDenom;
	short   beatArray[BEAT_ARRAY_SIZE];
	float measureStartDur;
	float measureEndDur;
	int realDenom;
} 

- (id)init;
- (void)setTimeSig:(int)num :(int)denom;
- (void)adjustMeasureRect:(id)theImage;
- (void)measureRedraw;
- (void)measureRedraw2;
- (void)setMeasureRect;
- (int)numBeats;
- (int)typeBeats;
- (void)setMeasureNum:(int)num;
- (void)setMeasureNumOnly:(int)num;
- (void)setNAScore:(ScoreView *)theScore;
- (void)eraseMeasureRect;
- (void)redrawSpine;
- (void)redrawStaves;
- (void)redrawBarline;
- (NSRect)measureRect;
- (void)updateMeasureRect;
- (float)top;
- (float)bottom;
- (void)recalcMeasureRect;
- (void)checkAboveAndBelow;
- (void)checkAbove;
- (void)checkBelow;
- (void)checkOtherMeasures;
- (void)measureRedrawNoCheck;
- (void)checkPreviousMeasure;
- (void)checkNextMeasure;
- (int)keySigOn:(int)gStaffNum;
- (void)insertClef:(id)clef onStaff:(int)sNum;
- (void)removeClefOnStaff:(int)sNum;
- (int)clefOn:(int)staffNum at:(float)beatPos;
- (float)beatsFromDuration:(float)dur;
- (void)quickMeasureRedraw:(NSRect)eraseRect;
- (float)realBeat:(float)spineBeat;
- (float)getBeatSize;
- (float)largeBeatSize;
- (float)beatMultiplier;
- (float)beatFormatter;
- (float)fullMeasureDur;
- (BOOL)allowsHalfMeasure;
- (float)fullBeats;
- (float)halfBeats;
- (int)measureNum;
- (SystemTimeSig *)timeSig;
- (BOOL)displayTimeSig;
- (void)setDisplayTimeSig:(BOOL)yesOrNo;
- (void)setTimeSig:(SystemTimeSig *)timeSigImage;
- (void)buildMeasureNumber:(System *)system;
- (void)setMeasureNumber:(int)style :(int)position :(int)distance
                        :(int)code :(int)above1 :(int)above2 :(int)hOffset :(int)newType;
- (void)drawMeasureNumber;
- (MeasureNumber *)measureNumber;
- (void)clearMeasureNumber;
- (NSMutableArray *)keySigTypeList;
- (void)copyKeySigType:(NSMutableArray *)kSList;
- (ScoreView *)score;
- (void)setDisplayKeySig:(BOOL)yesOrNo;
- (BOOL)displayKeySig;
- (SystemKeySig *)keySigObj;
- (void)setKeySigObj:(SystemKeySig *)keySigImage;
- (SystemKeySig *)buildNewKeySig :(int)keySig;
- (SystemKeySig *)createKeySig;
- (void)changeKeySigType:(int)newType;
- (void)redrawKeySig;
- (void)adjustKeySig;
- (void)insertKeySigOnStaff:(int)sNum :(NSMutableArray *)staffList;
- (void)removeKeySigOnStaff:(int)sNum :(NSMutableArray *)staffList;
- (void)alterKeySig:(int)keySig :(int)sNum;
- (void)changeSingleKeySigType:(int)keySig :(int)sNum;
- (SystemKeySig *)rebuildKeySig:(NSMutableArray *)kSigTypeList;
- (void)hideAllKSExcept:(int)sNum;
- (void)showAllKS;
- (void)hideAllKS;
- (void)appendKSType:(int)kSType;
- (void)recalcKeySig;
- (void)writeNWMeasureNumber:(NSMutableData *)outStream;
- (BOOL)excluded;
- (int)countMeasureNum;
- (void)setCountMeasureNum:(int)newCount;
- (void)setExcluded:(BOOL)yesOrNo;
- (void)setTSBeats:(int)newTSBeats;
- (int)tSBeats;
- (void)linkObjects:(ScoreView *)theScore;
- (void)buildClefData:(NSMutableArray *)cTypeList;
- (void)addClefPoint:(int)cType on:(int)sNum at:(float)bPos;
- (void)createClefData:(NSMutableArray *)prevDataList;
- (NSMutableArray *)clefDataList;
- (BOOL)hasOtherClef:(int)oldClef :(int)sNum after:(float)startBeat;
- (float)findOtherClef:(int)oldClef :(int)sNum after:(float)startBeat;
- (void)forceClef:(int)newClef on:(int)sNum;
- (void)forceClef:(int)newClef on:(int)sNum before:(float)bPos;
- (void)removeClefPointOn:(int)gNum at:(float)bPos;
- (void)insertClefData:(int)cType on:(int)gNum;
- (void)adjustClefPointOn:(int)gNum at:(float)bPos to:(float)newPos;
- (BOOL)shouldBeamNow:(float)durPos :(float *)startDur;
- (void)createClefData:(NSMutableArray *)existingList :(int)numS :(GArray *)gNumArray;
- (void)createKeySigType:(NSMutableArray *)kSList :(int)numS :(GArray *)gNumArray;
- (int)getBarlineAt:(int)gNum;
- (int)startCountAt;
- (void)setStartCountAt:(int)newCount;
- (float)beatSpace;
- (void)removeTimeSig:(id)tsObj;
- (void)setMeasureRect:(NSRect)newRect;
- (void)setMeasureNumber:(MeasureNumber *)newM;
- (void)setKeySigTypeList:(NSMutableArray *)kSList;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)setEncodeNum:(int)val;
- (void)setEncodeDenom:(int)val;
- (int)encodeNum;
- (int)encodeDenom;
- (int)calcBeatArrayUsingNum:(int)n denom:(int)d at:(int)index starting:(int *)n32;
- (void)calcBeatArray;
- (float) getStartDurBefore:(float)thisDur;
- (void)setEncode:(int)eNum :(int)eDenom;
- (void)setBeatArrayWith:(BeatArray *)bArray;
- (void)copyBeatArrayFrom:(MeasureInfo *)oldM;
- (int)getBeatArrayAt:(int)index;
- (float)getRemainderOfBeat:(float)startDur :(float)endDur;
- (float)getDurToBeat:(float)startDur :(float)endDur;
- (BOOL)isComplexDur:(float)dur;
- (void)resetMeasureNumberBy:(int)del;
- (BOOL)displayBeginRepeat;
- (float)beginRepeatWidth;
- (int)num32nds;
- (float)rigidBeatFormatter;
- (void)setScoreDurations:(float)sTime :(float)eTime;
- (float)measureStartDur;
- (float)measureEndDur;
- (void)drawScoreDuration;
- (void)setComplexTimeSig:(int)num :(int)denom;
- (void)calcBeatArray2;
- (float)tempoMultiplier;
- (void)setRealDenom:(int)rd;
- (int)realDenom;
- (BOOL)isIrrationalTimeSig:(int)denom;
- (int)irrationalTime:(int)denom;
- (ClefData *)getClefDataOn:(int)gNum;
- (int)topKeySig;
- (float)getTimeSignatureSizeOnStaff:(int)gNum;
- (BOOL)checkSameBeat:(float)startBeat :(float)endBeat;
- (int)beatIndex:(float)durPos;
- (BOOL)checkFullBeat:(float)startPos :(float)endPos;
- (BOOL)isAlignedToBeat:(float)durPos;
- (int)beatGroupOf:(float)durPos;
- (NSRect)scrollRect;
- (short *)beatArray;
- (int)omDurOfMeasure;
- (BOOL)isAncientMiddle:(float)bPos;
- (float)realFullMeasureDur;
@end
