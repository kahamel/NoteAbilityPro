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

#ifdef NA_VERSION_3
#import "LockButton.h"
#import "FormatSystemButton.h"
#endif

@class ScoreBuilder;
/*********************************************************************/
@interface System : NSObject
/*********************************************************************/
{
	NSMutableArray *staffList;
	NSMutableArray *hiddenStaffList;
	NSMutableArray *clefList;
	NSMutableArray *systemSpine;
	NSMutableArray *staffButtons;
	NSMutableArray *lyricButtons;
	SystemButtonH *systemButtonH;
	SystemButtonV *systemButtonV;
	SysLabelButton *systemLabelButton;
	SystemShiftButton *systemAddButton;
	SystemShiftButton *systemSubButton;
	NSMutableArray *hiddenSetup;
#ifdef NA_VERSION_3
	LockButton *lockButton;
	FormatSystemButton  *formatButton;
#endif
	NWSystemBrace *brace;
	id score;
	int 	mInSystem;
	int 	firstMeasure;
	float	staffLabelOffset;
	int	staffLabelJust;
	BOOL	nSystemUpdate;
	BOOL 	pSystemUpdate;
	NSRect	systemRect;
	BOOL updated;
	BOOL isLocked;
	NSMutableArray *muteButtons;
	NSMutableArray *soloButtons;
	BOOL displayCautionaryTimeSig;
	BOOL displayCautionaryKeySig;
	float tsWidth;
	float ksWidth;
	BOOL hideCautionaryKeySig;
	BOOL hideCautionaryTimeSig;
	
}
/*********************************************************************/
- (id)init;
- (void)eraseSystem;
- (void)addThisStaff:(NWStaff *)theStaff;
- (void)addClef:(NWClef *)theClef;
- (void)adjustLabels;
- (NWStaff *)topStaff;
- (NWStaff *)bottomStaff;
- (void)setFirstMeasure:(int)mNum;
- (void)setMInSystem:(int)mNum;
- (int)firstMeasure;
- (int)lastMeasure; 
- (int)mInSystem;
- (NWSystemBrace *)brace;
- (NSMutableArray *)staffList;
- (NSMutableArray *)clefList;
- (NSMutableArray *)systemSpine;
- (void)drawSystemClefs;
- (void)drawSystemStaves;
- (void)createBrace:(int)brType;
- (void)createStaffLyricButtonAt:(int)sNum inView:(id)theView;
- (void)initSystemSpine:(int)measures inScore:(id)theScore;
- (void)buildSystemSpine:(int)beatsPerMeasure :(int)bType :(int)blType :(id)theView;
- (void)createButtons:(id)theView;
- (MSpine *)getNextMeasure:(MSpine *)theMeasure;
- (MSpine *)getPrevMeasure:(MSpine *)theMeasure;
- (id)score;
- (void)adjustSystemV;
- (void)adjustSystemVTo:(float)newPos;
- (void)moveSystemVTo:(float)newPos;
- (void)adjustSystemH;	
- (void)eraseMeasures;
- (void)recalcBrace;
- (void)recalcClefs;
- (void)recalcSpine;
- (void)recalcBarlines;
- (void)recalcImages;
- (void)redrawSystem;
- (void)adjustBeats;
- (void)adjustMeasures;
- (void)adjustImages;
- (void)adjustStaff:(NWStaff *)theStaff :(StaffButton *)theButton;
- (void)adjustLyrics:(NWStaff *)theStaff :(LyricButton *)theButton;
- (void)recalcStaffButtons;
- (void)recalcSystemButtons;	
- (SystemButtonH *)systemButtonH;
- (SystemButtonV *)systemButtonV;
- (SysLabelButton *)systemLabelButton;
- (NSMutableArray *)staffButtons;
- (NSMutableArray *)lyricButtons;
- (void)recalcSystem;
- (void)redrawButtons;
- (void)redrawSystemButtons;
- (void)drawSystemKeySig;
- (void)calcSystemRect;
- (void)checkNextSystem;
- (void)checkPreviousSystem;
- (void)recalcMeasureRects;
- (void)resetMeasureRects;
- (float)top;
- (float)bottom;
- (NWStaff *)getStaff:(int)staffNum;
- (NSRect)systemRect;
- (float)topOfSecondStaffFromBottom;
- (NWStaff *)secondStaffFromBottom;
- (LyricButton *)lyricButtonOn:(NWStaff *)theStaff;
- (void)adjustSystemRect;
- (void)adjustImagesInMeasure:(int)mNum;
- (float)pastKeySig:(int)mNum;
- (void)stretchMeasures;
- (void)stretchMeasuresTo:(float)blPos;
- (void)refreshSystem;
- (void)recalcAfterInsertion;
- (MSpine *)removeLastMeasure;
- (void)insertFirstMeasure:(MSpine *)firstSpine;
- (MSpine *)removeFirstMeasure;
- (void)insertLastMeasure:(MSpine *)lastSpine;
- (void)deleteLastMeasures:(int)number;
- (void)createLastMeasures:(int)number;
- (void)removeButtonsFromView;
- (void)setSysLeftMargin:(float)newMargin;
- (void)setSysRightMargin:(float)newMargin;
- (void)addButtonsToView:(id)theView;
- (void)changeImagesOnStaff:(NWStaff *)theStaff to:(float)pSize;
- (NWStaff *)insertStaff:(int)whichStaff atSize:(float)pSize :(int)clef :(int)rCode
	:(int)brItem :(int)blItem :(NSString *)mainString :(NSString *)secString :(float)tSize :(int)gNum :(int)dashCode;
- (NWStaff *)appendStaff:(float)pSize :(int)clef :(int)rCode :(int)brItem :(int)blItem
    :(NSString *)mainLabel :(NSString *)secLabel :(float)tSize :(int)gNum :(int)dashCode;
- (void)showStaff:(int)whichNum :(int)gNum :(int)brItem :(int)blItem;
- (void)showStaffWithGNum:(int)gNum :(int)brItem :(int)blItem;
- (void)showStaffBelowGNum:(int)gNum :(int)brItem :(int)blItem;
- (void)deleteStaffWithGNum:(int)gNum;
- (void)hideStaffWithGNum:(int)gNum;
- (void)adjustBrace :(NWStaff *)theStaff :(int)brItem;
- (void)adjustBarline :(NWStaff *)theStaff :(int)blItem;
- (int)gNumberOf:(int)whichStaff;
- (int)staffAfterNum:(int)gNum;
- (int)findStaffWithGNum:(int)gNum;
- (int)findWhichStaffFromGNum:(int)gNum;
- (int)hiddenStaffBefore:(int)whichStaff;
- (int)findGNumAfter:(int)gNum;
- (void)setImagesToStaff:(NWStaff *)theStaff;
- (NWStaff *)findTemplateOf:(int)gNum;
- (float)staffLabelOffset;
- (int)staffLabelJust;
- (void)changeMSpine:(int)mNum :(int)num :(int)denom;
- (NWStaff *)findGlobalStaff:(int)gNum;
- (NWStaff *)closestGStaffBelow:(int)gNum;
- (NWStaff *)closestGStaffAbove:(int)gNum;
- (id)getTSBarline:(int)mNum;
- (float)startOfMeasure:(int)mNum;
- (void)writeAllNWImages:(NSMutableData *)outStream;
- (void)linkObjects:(ScoreView *)theScore;
- (void)replaceClefOn:(int)gNum with:(int)newClef;
- (void)newBrace:(int)type :(int)sNum :(int)eNum;
- (void)drawGraphicsExcept:(int)measureNum;
- (void)eraseSystemRect;
- (void)drawSystemRect;
- (void)quickRedraw;
- (BOOL)hasMeasure:(int)mNum;
- (void)adjustGraphicsExcept:(int)mNum;
- (void)adjustGraphicsExcept:(int)mNum1 and:(int)mNum2;
- (void)changeStaffFont:(NSFont *)staffFont;
- (void)setSpaceBelow:(int)gNum to:(float)distance;
- (void)setSpaceAfter:(int)gNum to:(float)distance;
- (float)lastBarline;
- (void)setLabelJustification:(int)newJust;
- (id)getGlobalStaff:(int)gNum;
- (void)addSpineFromMInfo:(NSMutableArray *)mInfoCopy :(int)mCounter :theView;
- (NWStaff *)findStaffObjWithGNum:(int)gNum;
- (void)rebuildSystemSpine;
- (void)refreshSingleSystem;
- (void)rebuildMeasureSpines;
- (void)setUpdated:(BOOL)yesOrNo;
- (BOOL)updated;
- (void)updateSingleSystem;
- (void)updateSystem;
- (void)insertSpineAfter:(int)mNum;
- (void)checkSystemClefs;
- (void)resetMeasures;
- (void)deleteSpineAt:(int)mNum;
- (void)adjustBeatsAndBarlines;
- (void)addCautionaryTSFrom:(System *)nextSystem;
- (void)addTSWith:(MeasureInfo *)mInfo at:(float)xPos;
- (void)drawConductor;
- (void)setDistanceBelow:(int)sNum to:(float)distance;
- (float)leftEdge;
- (float)rightEdge;
- (NWClef *)getClefObjAt:(int)sNum;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)checkStaffBreaks;
- (void)initSystemShiftButtons:(NSView *)theView;
- (void)getStaffDistance:(id)staff :(float *)distance1 :(float *)distance2;
- (void)recalcImagesToStaves;
- (NWStaff *)findStaffObjIfPresentWithGNum:(int)gNum;
- (NWStaff *)findStaffObjIfPresentOrHiddenWithGNum:(int)gNum;
- (float)undoStaffButton:(int)staffNum :(float)bLoc;
- (int)measureNum;
- (float)undoSystemVButton:(float)bLoc;
- (float)undoSystemHButton:(float)bLoc;
- (float)undoLyricButton:(int)staffNum :(float)bLoc;
- (float)undoSysLabelButton:(float)bLoc;
- (int)hiddenStaffBeforeGNum:(int)gNum;
- (int)staffBeforeNum:(int)gNum;
- (int)getStaffAfterGNum:(int)gNum;
#ifdef NA_VERSION_3
- (void)initLockButton:(NSView *)theView;
- (void)initFormatButton:(NSView *)theView;
#endif
- (int)lastMeasuresAreEmpty:(int)addNum;
- (BOOL)isLocked;
- (void)changeImagesOnStaff:(NWStaff *)theStaff by:(float)mult;
- (void)updateMeasuresStartingAt:(int)sMeasure;
- (void)adjustSplitCrescInSystem;
#ifdef SMART_CRESC
- (void)drawCrescEndings;
- (void)drawDecrescBeginnings;
- (void)checkNextAndPreviousCresc;
- (void)adjustStaffInSplitDecresc;
- (void)adjustStaffInSplitCresc;
- (void)truncateSplitCresc;
- (void)truncateSplitDecresc;
- (void)adjustAfterDeletion;
#endif
- (void)checkBPFThroughSystem;
- (void)adjustBPFBeginning:(System *)theSystem ending:(int)mNum;

- (LockButton *)lockButton;
- (void)buildSystemSpine:(id)theView startingIn:(int)mNum with:(int)blFormat using:(ScoreBuilder *)sb;
- (void)shiftLeftMarginBy:(float)lMargin;
- (float)firstBeatPos:(int)mNum;
- (float)leftEdgeAfterClef;
- (int) setBarlinesFromMeasuresWidth:(int *)mArray :(int)mCounter;
- (int)totalBeats32nds;
- (float)availableWidth;
- (MSpine *)removeFirstMeasureOnly;
- (MSpine *)removeLastMeasureOnly;
- (void)spineRecalc;
- (void)insertLastMeasureOnly:(MSpine *)lastSpine;
- (void)recalcLastInsert:(MSpine *)lastSpine;
- (void)insertFirstMeasureOnly:(MSpine *)firstSpine;
- (void)recalcFirstInsert:(MSpine *)firstSpine;
- (void)rebuildSystemSpineExceptIndent;
- (int)moveableMeasuresInSystem;
- (float)lastBarlineOnSystem;
- (void)toggleSolo:(id)sender;
- (void)toggleMute:(id)sender;
- (void)createSoloMuteButtonAt:(int)sNum inView:(id )theView;
- (void)setSoloTrackWith:(int)gNum to:(BOOL)state;
- (void)setMuteTrackWith:(int)gNum to:(BOOL)state;
- (void)resetSoloMuteYPos;
- (void)resetSoloMuteXPos;
- (void)resetSoloMuteXYPos;
- (void)drawCrescTrillCrossing:(int)mNum;
- (BOOL)crossesMeasure:(id)image :(int)mNum;
- (void)adjustCrescTrillCrossing:(int)mNum;
- (float)getDistanceAboveStaff:(int)sNum;
- (void)checkAllTimeSigs;
- (BOOL)thisStaffIsHidden:(int)gNum;
- (void)hideStaffOnSetup:(ScoreView *)theScore;
- (void)markHiddenStaffAt:(int)gNum;
- (void)addCautionaryKSFrom:(System *)nextSystem;
- (void)addKSWith:(MeasureInfo *)mInfo :(MeasureInfo *)prevMInfo at:(float)xPos;
- (NSMutableArray *)hiddenStaffList;
- (BOOL)displayCautionaryTimeSig;
- (BOOL)displayCautionaryKeySig;
- (void)setDisplayCautionaryTimeSig:(BOOL)yesOrNo;
- (void)setDisplayCautionaryKeySig:(BOOL)yesOrNo;
- (void)drawCautionaries;
- (void)createCautionaryTimeSigWith:(MeasureInfo *)mInfo;
- (void)createCautionaryKeySigWith:(MeasureInfo *)mInfo;
- (void)removeCautionaryTimeSig;
- (void)removeCautionaryKeySig;
- (BOOL)hideCautionaryTimeSig;
- (BOOL)hideCautionaryKeySig;
- (void)setHideCautionaryTimeSig:(BOOL)yesOrNo; 
- (void)setHideCautionaryKeySig:(BOOL)yesOrNo;
- (void)adjustThisSystemLabel:(float)offset;
- (void)drawTimeSig:(float)x1 :(float)y1 :(int)num :(int)denom :(float)pointSize;
- (void)drawPlusAt:(float)x :(float)y1 :(float)pointSize;
- (void)drawTSAt:(int)n :(int)d :(float)xPos :(float)y1 :(float)pointSize;
- (float)getTSWidth:(int)num :(int)type :(float)pointSize;
- (float)startLocationOfTS:(int)encodeNum :(int)encodeDenom :(float)pointSize;
- (int)countAccidentals:(int)kSig;
- (float)getKeySigWidth:(int)pKey :(int)keySig :(float)pointSize;
- (float)calcCustomWidth:(int)keySig :(int)pKey :(float)pointSize;
- (void)drawKeySig:(float)x1 :(float)y1 :(int)prevKey :(int)nextKey :(int)clefType :(float)pointSize;
- (void)drawCombination:(float)x1 :(float)y1 :(int)pKey :(int)keySig :(int)clefType :(float)pointSize;
- (void)drawCustomKeySig:(float)x1 :(float)y1 :(int)kSig :(float)startPos :(int)clefType :(float)pointSize;
- (void)drawCustomKeySigNaturals:(float)x1 :(float)y1 :(int)kSig :(float)startPos :(int)clefType :(float)pointSize;
- (void)drawNaturals:(float)x1 :(float)y1 :(int)numNat startingAt:(float)startPos :(int)index :(int)clefType :(float)pointSize;
- (void)drawSharps:(float)x1 :(float)y1 :(int)numSharps startingAt:(float)startPos :(int)clefType :(float)pointSize;
- (void)drawFlats:(float)x1 :(float)y1 :(int)numFlats startingAt:(float)startPos :(int)clefType :(float)pointSize;

- (void)adjustLyricPosition:(int)gNum :(float)distance;
- (void)drawPaulGrid:(int)gType;
@end
