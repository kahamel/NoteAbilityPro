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
CONTENTS OF FILE:	interface for Formatter (subClass of Object)
*************/
/*********************************************************************/
@class Controller;
@class ScoreView;

@interface Formatter:NSObject

{
	int sysWrapType;
	int staffType;
	int clefType;
	int braceItem;
	int barlineItem;
}
@property (nonatomic, assign) Controller *controller;

- (id)init;
- (void)setController:(Controller *)theController;
- (void)formatAllPages;
- (void)formatAllPagesInScore:(ScoreView *)score;
- (void)formatPage:(Page *)page;
- (void)formatTheSystem:(System *)system;
- (void)formatMeasuresWithinSystem:system;
- (void)formatSystemsFrom:(int)startsystem;
- (void)formatSystemNoRefresh:(System *)system;
- (void)formatSystemsNoRefreshFrom:(int)startSystem;
- (void)formatPageToEnd:(Page *)page;
- (void)formatSystemsToEndFrom:(int)startSystem;
- (void)formatSystemToEnd:(System *)system;
- (void)formatAllBeats:(int)mNum;
- (int)countNotes:(int)mNum;
- (BOOL)isNewBeatPos:(float)bPos :(int)counter;
- (void)checkCollisions:(int)mNum;
- (void)checkLyricCollisons:(int)mNum;
- (void)fixCollisionOf:(id)note by:(float)distance;
- (System *)wrapDown:(System *)system :(int)numMeasures;
- (System *)wrapUp:(System *)system :(int)numMeasures;
- (System *)wrapInto:(System *)system :(int)numMeasures;
- (System *)wrapFromNext:(System *)system :(int)numMeasures;
- (System *)wrapFromBottomTo:(System *)system;
- (System *)wrapToBottomFrom:(System *)system;
- (System *)wrapOutOf:(System *)system :(int)numMeasures;
- (void)wrapMeasureForward;
- (void)wrapMeasureBackward;
- (void)formatMeasuresInSystem:(int)wrapType;
- (void)alterMeasuresInSystem;
- (void)setPageMeasuresInSystem;
- (void)changeMeasuresFromSystem;
- (void)sendMeasures:(int)addNum fromSystem:system;
- (void)getMeasures:(int)addNum toSystem:system;
- (void)calcNewPages:(System *)system :(int)mOnSys;
- (void)adjustLastPageFrom:system :(int)addNum;
- (int)countSystemsFrom:(System *)system;
- (void)adjustLastSystem:(int)needed :(System *)system;
- (void)calcNewPagesFrom:(Page *)page :(int)sysOnPage;
- (void)alterSystemsOnPage:(BOOL)centreStaves;
- (void)changeSystemsOnPage:(BOOL)centreStaves;
- (void)setSysWrapType:(int)wType;
- (void)formatSystemsOnPage:(BOOL)centreStaves;
- (void)resetCursor;
- (void)wrapSystemForward:(BOOL)centreStaves;
- (void)wrapSystemBackward:(BOOL)centreStaves;
- (void)sysWrapUp:(Page *)page :(BOOL)centreStaves;
- (void)sysWrapDown:(Page *)page :(BOOL)centreStaves;
- (void)wrapDownToEnd:(int)numSystems :(Page *)startPage :(BOOL)centreStaves;
- (void)wrapUpFromEnd:(int)numSystems :(Page *)startPage :(BOOL)centreStaves;
- (void)setThisStaff:(int)sType;
- (void)setThisClef:(int)cType;
- (void)insertNewStaff:(int)sNum :(int)sType :(int)where :(int)cType :(float)sSize
	:(float)lSize :(id)labels :(int)dashType;
- (void)addNewStaff:(int)sType :(int)where :(int)cType :(float)sSize :(float)lSize 
				   :(id)labels :(int)dashType;

//- (void)deleteStaff;
- (void)newStaff:(int)sNum :(int)sType :(int)where :(int)cType :(float)sSize 
				:(float)lSize :(id)labels :(int)dashType;
- (void)setTheBarline:(int)theValue;
- (void)setBrace:(int)theValue;


- (void)changeTimeSignature :(int)type :(int)num :(int)denom :(int)tsN :(int)tsD :(int)endM :(int)adjust :(BOOL)recalc;
- (void)changeOneMeasure:(int)startM :(int)num :(int)denom :(int)tsN :(int)tsD :(int)adjust :(BOOL)recalc;
- (void)changeAllMeasures:(int)startM :(int)num :(int)denom :(int)tsN :(int)tsD :(int)adjust :(BOOL)recalc;
- (void)changeSomeMeasures:(int)startM :(int)num :(int)denom :(int)tsN :(int)tsD :(int)endM :(int)adjust :(BOOL)recalc;
- (void)buildTS :(int)firstM :(int)lastM;
- (int)firstNoteOrRest:(NSMutableArray *)nList;
- (void)newKeySig:(int)staffType :(int)mType :(int)newKeySig;
- (void)changeKeySig:(int)keySig :(int)mType on:(int)sNum;
- (void)changeKSToEnd :(int)keySig :(int)pKeySig :(int)mNum :(int)sNum;
- (void)changeKSOneMeasure :(int)keySig :(int)pKeySig :(int)mNum :(int)sNum;
- (void)changeKSToNext :(int)keySig :(int)pKeySig :(int)mNum :(int)sNum;
- (void)changeSingleKeySig:(int)newKeySig :(int)mType on:(int)sNum;
- (void)changeSingleKSOneMeasure :(int)keySig :(int)pKeySig :(int)mNum :(int)sNum;
- (void)changeSingleKSToNext :(int)keySig :(int)pKeySig :(int)mNum :(int)sNum;
- (void)changeSingleKSToEnd :(int)keySig :(int)pKeySig :(int)mNum :(int)sNum;
- (void)checkTimeSigInMeasure:(int)mNum;
- (void)makeDoubleBarlineBefore:(int)mNum;
- (void)makeSingleBarlineBefore:(int)mNum;
- (void)hideCurrentKeySig;
- (void)showCurrentKeySig;
- (void)hideKeySigThisStaff;
- (void)barlineWithAbove:(int)where;
- (void)breakWithAbove:(int)where;
- (void)hideBarline;
- (void)changeBarline:(int)type :(int)format :(int)where;
- (void)changeBarline:(int)type :(int)where;
- (void)setSingleBarline:(int)type :(int)where;
- (void)makeSystemBarline:(int)type :(int)where;
- (void)makeStaffBarlines:(int)type :(int)where;
- (void)removeThisBrace:(int)where;
- (void)addNewBrace:(int)type :(int)where :(int)startNum :(int)endNum;
- (void)changeThisBrace:(int)type :(int)where;
- (void)doChangeStaff:(int)newType :(int)whichStaff :(int)staffWhere :(BOOL)fromCursor :(int)dashType;
- (void)changeJust:(int)where :(int)newJust;
- (int)firstLyric:(NSMutableArray *)nList;
- (void)changeTSig:(int)startM :(int)endM :(int)num :(int)denom;
- (void)formatBeatsInMeasure:(int)mNum;
- (void)checkLocalCollisions:(int)mNum;
- (void)fixLocalCollisionOf:(id)note by:(float)distance;
- (void)forceFormatSystem:(System *)system;
- (void)forceFormatPage:(Page *)page;
- (void)forceFormatSystemToEnd:(System *)system;
- (void)forceFormatSystemsToEndFrom:(int)startSystem;
- (void)forceFormatPageToEnd:(Page *)page;
- (void)forceFormatSystemsFrom:(int)startSystem;

- (void)singleFormatSystem:(System *)system;
- (void)singleFormatSystemToEnd:(System *)system;
- (void)hideThisStaff;
- (void)makePartialMeasure:(int)startM :(int)num :(int)denom :(BOOL)excludeNum;
- (void)transferStaffTypes:(int)mNum :(System *)oldSystem :(System *)newSystem;
- (System *)findLastSystemStarting:(System *)firstSystem;
- (void)forceFormatSystemsFrom:(System *)startSystem to:(System *)endSystem;
- (void)forceFormatSystemsFrom:(System *)startSystem upTo:(System *)endSystem;
- (void)forceStaffTypeFrom:(NWStaff *)oldStaff to:(NWStaff *)newStaff;
- (void)forceNextStaffTypeFrom:(NWStaff *)oldStaff to:(NWStaff *)newStaff;
- (void)oldFormatAllBeats:(int)mNum;

- (void)alterStaff:(int)sNum :(int)rCode inSystem:(System *)system toSize:(float)pSize :(id)labels :(int)dashType;
- (void)hideStaff:(BOOL)shouldCentre :(int)sType :(int)gNum;
- (void)showStaff:(int)sType :(int)gNum :(int)brType :(int)blType;
- (void)appendStaff:(int)sNum :(int)sType :(int)where :(int)cType :(float)sSize
				   :(float)lSize :labels :(int)dashType;
- (void)changeStaffLabels:(int)gNum :(int)staffWhere :(id)labels;
- (void)changeStaff:(int)type :(int)staffWhere :(int)gNum :(id)labels :(int)dashType;
- (void)removeAllStaffLabels:(int)staffWhere;
- (void)clearStaffLabels:(int)gNum :(int)staffWhere;
- (void)doLabels:(int)sNum :(System *)system :(id)labels;
- (void)alterStaffSize:(int)sNum inSystem:(id)system toSize:(float)pSize :(BOOL)allStaves;
- (void)changeStaffSize:(int)gNum :(float)pSize :(int)staffWhere :(BOOL)allStaves;
- (void)makeDoubleBarlineBefore:(int)mNum inScore:(ScoreView *)score;
- (void)makePartialMeasure:(int)startM :(int)num :(int)denom :(BOOL)excludeNum inScore:(ScoreView *)score;

- (void)forceSystemsOnPage:(Page *)page :(int)numberOfSystems;
- (void)recalcPagesToEndFrom:(Page *)page;
- (void)countSystemDensity:(System *)sys;
- (int)countNotes:(int)mNum startingAt:(int)indexStart;
- (void)formatAllBeats:(int)mNum usingIndex:(int)measureIndex;
- (void)changeTimeSignatureIrrational:(int)type :(int)num :(int)denom :(int)tsN :(int)tsD :(int)endM :(int)adjust :(BOOL)recalc;
- (int)calcBeatTimeSig:(int)denom;
- (void)alterMeasures:(System *)system toCount:(int)mCount;
- (void)sendMeasuresNoFormat:(int)addNum fromSystem:system;
- (void)getMeasuresNoFormat:(int)addNum toSystem:system;
- (void)transpositionKeySig:(int)keySig :(int)sNum inScore:(ScoreView *)score;
- (void)omChangeTSig:(int)mNum :(int)num :(int)denom :(ScoreView *)score;
- (void)formatAllOMPages:(ScoreView *)score;
@end
