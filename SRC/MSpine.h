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

@class System;
@class ScoreView;

@interface MSpine : NSObject

{
int measureNum;		/* the measure number */
NWStaff *systemStaff;	/* top staff of the system */
System *system;		/* id of the system */
float xStart;		/* the X position of measure start */
float mWidth;		/* the width (pixels) of the measure */
int mUnits;		/* the number of units in the measure */
float unitSize;		/* the size of the unit */
int numBeats;		/* TS numerator */
int beatType;		/* TS denominator */
BOOL tSVisible;		/* is Time Signature drawn */
NSMutableArray *beats;		/* a list of beat objects */
NSMutableArray *buttons;	/* a list of button objects */
NWSystemBarline *barline;	/* the barline Image */
int compressionFactor;
}

- (id)init;
- (void)setButtonRect:(NSRect *)theRect :(int)whichBeat;
- (void)setBarlineButtonRect:(NSRect *)theRect :(int)whichBeat;
- (void)setValues:(NWStaff *)theStaff :(float)xPos :(float)theWidth :(int)bUnits
	:(int)num :(int)denom :(NSView *)theView :(System *)theSystem :(int)mNum;
- (int)numBeats;
- (float)getBeatPos:(float)bCounter;
- (NWStaff *)systemStaff;
- (void)createBarline:(NWStaff *)tStaff :(NWStaff *)bStaff :(int)bType;
- (void)buildBarline:(NWStaff *)tStaff :(NWStaff *)bStaff :(int)rCode;
- (void)changeBarlineAt:(int)sNum to:(int)type;
- (void)drawBarline;
- (void)drawButtons;
- (void)adjustBeatPos:sender;
- (void)adjustAllBeats;
- (void)adjustMeasure;
- (void)setAllBeats;
- (void)setXStart:(float)pos;
- (NSMutableArray *)spineButtons;
- (float)xStart;
- (float)mWidth;
- (System *)system;
- (void)setUnitSize:(float)uSize;
- (float)unitSize;
- (void)adjustOneMeasure;
- (void)adjustTwoMeasures:(MSpine *)nextMeasure;
- (void)recalcButtons;
- (void)recalcBarline:(NWStaff *)tStaff :(NWStaff *)bStaff;
- (void)calcMWidth;
- (float)calBeatPos:(float)xPos;
- (float)endMeasure;
- (float)startMeasure;
- (NWSystemBarline *)barline;
- (void)setSystemBarline:(NWSystemBarline *)theBarline;
- (float)midMeasure;
- (float)midBeat;
- (void)calcMWidthFromButtons;
- (void)resetAllBeats;
- (void)shiftSpineStartBy:(float)indent;
- (void)createBeatPoint:(float)bPos;
- (void)changeBeatSize:(int)whichBeat to:(float)distance;
- (void)changeBeatPoint:(float)beatPos by:(float)distance;
- (void)resetBarline;
- (void)adjustSingleImage:(NWImage *)theImage;
- (void)shiftButtonsFrom:(int)startButton by:(float)dist;
- (void)stealFromPrevious:(float)dist;
- (void)setNextMeasureStart:(MSpine *)thisSpine;
- (void)stretchBeatsFrom:(float)startDistance;
- (float)firstBeatPos;
- (float)beatPointAfter:(float)bPos;
- (float)beatPointBefore:(float)bPos;
- (float)lastPointInMeasure;
- (void)setSystemStaff:(NWStaff *)theStaff;
- (void)setSystem:(System *)theSystem;
- (NSView *)superview;
- (int)beatType;
- (void)removeButtonsFromView;
- (void)addButtonsToView:(NSView *)theView;
- (void)removeButtons;
- (float)leftMeasure;
- (NSMutableArray *)beats;
- (void)setBeats:(NSMutableArray *)bList;
- (void)recalcBarlineFrom:(System *)oldSystem like:(NWSystemBarline *)systemBL;
- (void)newBarline:(int)newType;
- (void)newStaffBarline:(int)newType;
- (void)newSystemBarline:(int)newType;
- (void)joinBarlineAbove:(int)sNum;
- (void)breakBarlineAbove:(int)sNum;
- (void)shiftBarlineBy:(float)adjustment;
- (void)linkObjects:(ScoreView *)theScore :(System *)theSystem;
- (void)freeButtons;
- (int)calcFirstBeatOffset;
- (BOOL)checkDoubleWholeRest;
- (void)reinstateBeats:(NSMutableArray *)newBeats;
- (void)toggleBarlineAt:(int)sNum;
- (void)changeLocalBeatPoint:(float)beatPos by:(float)distance;
- (void)shiftLocalButtonsFrom:(int)startButton by:(float)dist;
- (void)setMeasureNum:(int)newNum;
- (int)measureNum;
- (void)stretchByRatio:(float)ratio;
- (void)setBarlineFromWidth;
- (void)setAllBeatsAndBarline;
- (void)setBarlineTo:(float)blPos;
- (float)realFirstBeatPos;
- (void)adjustFirstButton;
- (void)toggleMensurBL;
- (float)checkNextAndPrevButton:(float)currentPos :(id)theButton;
- (id)getNextButton:(id)theButton;
- (id)getPrevButton:(id)theButton;
- (void)checkStaffBreaks;
- (float)getStaffBeatPos:(float)bCounter;
- (float)staffTopWithID:(int)theID;
- (NSRect)measureArea;
- (NSRect)beatArea:(int)bNum;
- (int)beatOfButton:(id)theButton;
- (float)undoBeatButton:(int)beatNum :(float)newPos;
- (void)duplicateBarline:(NWSystemBarline *)bl;
- (void)toggleTickBL;
- (NSRect)subBeatArea:(float)bNum;
- (void)createBarline:(NWStaff *)tStaff :(NWStaff *)bStaff :(int)bType withType:(int)bl;
- (float)closestBeatTo:(float)xPos;
- (float)closestQuarterBeatTo:(float)xPos;
- (NSMutableArray *)buttons;
- (void)stealFromPrevious:(float)dist using:(float)blPos;
- (void)adjustBarlineTo:(float)blPos;
- (int)calcExistingFirstBeatOffset;
- (float)calcButtonXPos:(int)whichBeat;
- (void)recalcBeatPositions:(float)xPos :(float)theWidth :(int)bUnits :(int)num :(int)denom;
- (void)adjustOneBarline;
- (void)adjustTwoBarlines:(id)nextSystem;
- (void)removeSpineButtonsOnly;
- (void)reinstateSpineButtonsOnly;
- (void)setCompressionFactor:(int)c;
- (int)compressionFactor;
- (float)defaultIndentDistance;
- (void)drawGridLines:(int)gType;
@end
