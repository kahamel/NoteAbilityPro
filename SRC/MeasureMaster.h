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
		Class definitions for MeasureMaster (subclass of Object)
*************/
/*********************************************************************/
#import "RoutineCodes.h"
@class ScoreView;
@class ScoreBuilder;

/*********************************************************************/
@interface MeasureMaster:NSObject
/*********************************************************************/
{
NSMutableArray *voiceList;		/* an array-list of Voices and Measures */
NSMutableArray *measureInfoList;	/* a list of measure information */
ScoreView *score;			/* the score */
}
/*********************************************************************/
- (id)init;
- (void)setNAScore:(ScoreView *)theScore;
- (void)createVoices:(int)numVoices;
- (NSMutableArray *)voiceList;
- (NSMutableArray *)measureInfoList;
- (void)addPageMeasures:(int)numOfMeasures :(int)num :(int)denom :(NSMutableArray *)keySig
          :(int)staves :(NSMutableArray *)cList :(id)score :(int)mNum :(System *)system
          :(int)encodeN :(int)encodeD;
- (void)addMeasuresToLastSystem:(int)addNum :(id)score;
- (void)deleteMeasuresFromLastSystem:(int)delNum;
- (void)addVoices:(int)newVoices inScore:(ScoreView *)score;
- (void)buildNumbers:(int)numOfMeasures :(int)startNum;
- (void)buildNumbers:(int)numMeasures :(int)startNum inSystem:(System *)system;
- (void)buildNumbersBeginningAt:(int)mNum;
- (void)buildClefData:(int)numMeasures :(int)startNum :(NSMutableArray *)cTypeList;
- (void)excludeMeasureFrom:(int)mNum;
- (void)includeMeasureFrom:(int)mNum;
- (void)insertGlobalClef:(int)theClef onStaff:(int)gNum;
- (void)deleteMeasure:(int)fMeasure through:(int)lMeasure;
- (void)copyPageMeasures:(int)numOfMeasures :(NSMutableArray *)mInfoCopy :(int)staves :(id)theScore :(int)mNum :(System *)system :(GArray *)gNumArray;
- (void)recountMeasureNumbersFrom:(int)sNum to:(int)eNum;
- (void)linkObjects:(ScoreView *)theScore;
- (void)insertMeasureAfter:(int)mNum inScore:(ScoreView *)theScore;
- (void)deleteMeasure:(int)mNum inScore:(ScoreView *)theScore;
- (void)addMissingMInfo:(ScoreView *)theScore;
- (void)deleteExtraMeasures:(int)delNum;
- (void)adjustMeasuresStarting:(int)sMeasure by:(int)delMeasures;
- (void)addPageMeasures:(int)numOfMeasures :(int)num :(int)denom :(NSMutableArray *)keySigList
					   :(int)staves :(NSMutableArray *)cList :(id)theScore :(int)mNum :(System *)system
                       :(int)encodeN :(int)encodeD using:(ScoreBuilder *)sb;
- (void)insertMeasuresAfter:(int)mNum number:(int)numMeasures inScore:(ScoreView *)theScore;
- (void)insertMeasuresAtBeginning:(int)numMeasures inScore:(ScoreView *)theScore;
- (void)insertMeasuresBefore:(int)mNum number:(int)numMeasures inScore:(ScoreView *)theScore;
- (void)preReleaseMeasure:(int)fMeasure through:(int)lMeasure;
@end
