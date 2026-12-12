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

@class ScoreView;

@interface NWChord :NWNote

{
	int nANoteType;
	id mainNote;
	NSMutableArray *noteList;
}

- (void)drawImage;
- (void)calcMainNote;
- (void)addNoteToChord:(id)theNote;
- (int)spaces:(float)yPos1 :(float)yPos2;
- (void)checkShift;
- (void)neutralizeShifts;
- (void)calcAccidental:(int)keySig;
- (void)calcShifts;
- (void)setMainNote;
- (void)calculateDirection;
- (void)copyDataFromImage:(id)theImage;
- (void)setChordStem:(id)lastNote;
- (void)sortNotes;
- (void)setDefaultStem;
- (void)checkDirection;
- (void)setx1:(float)x1Pos;
- (void)sety1:(float)y1Pos;
- (void)setx2:(float)x2Pos;
- (void)sety2:(float)y2Pos;
- (void)setIsBeamed:(BOOL)val;
- (void)setBeam:(NWBeam *)theBeam;
- (void)setTupletImage:(NWTuplet *)newTuplet;
- (void)setIsFirstNote:(BOOL)val;
- (void)setStemDirection:(int)dir;
- (void)adjustToStaff;
- (NSMutableArray *)noteList;
- (void)resetChord;
- (void)whichDirection;
- (void)checkStemFlip:(int)newDir;
- (int)stemHeightInSteps;
- (id)lastNote;
- (void)alterY2:(int)addSteps;
- (float)beamNotePos;
- (void)setNADuration:(float)dur;
- (void)setNANoteType:(int)rCode;
- (float)slurTop;
- (float)slurBottom;
- (int)nANoteType;
- (void)adjusty1:(float)y1Pos;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)calcOffsets;
- (void)calcAccidentalPos;
- (void)adjustAllAcc:(NSMutableArray *)accList;
- (BOOL)checkDistance :(id)note1 :(id)note2;
- (int)setFirstAcc:(id)note;
- (void)offsetAllNotesTo:(float)xOff;
- (void)insertNoteInList:(id)theNote;
- (void)recalcChord;
- (void)copyBeamToNotes;
- (void)copyTupletToNotes;
- (void)findTies;
- (void)findGlisses;
- (void)calcTieDirection;
- (void)repositionChord;
- (void)setCoordsFromCopy:(NWChord *)copy;
- (void)addArticulationImage:(id)articImage;
- (void)addArticulationSoft:(id)articImage;
- (void)setStaffAssoc:(NWStaff *)theStaff;
- (void)setNAScore:(ScoreView *)theScore;

- (void)buildGuidoTrem:(NSMutableString *)stream;
- (void)buildGuido:(NSMutableString *)stream;

- (void)copyDataTo:newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
// 1.932
- (void)addFermata:(id)ferm;
- (void)addFermataSoft:(id)ferm;
- (int)velocity;
- (float)relDur;
- (id)mainNote;
- (float)getTieEndX;
- (float)getTieStartX;
- (int)getDotPos:(int)shiftPos;
- (int)checkForSecondBelow:(NWNote *)cNote;
- (int)findVerticalDotPositionFor:(NWNote *)cNote;
- (BOOL)isFirstOrLast:(NWNote *)check;
#ifdef SMART_SLUR
- (void)setSlur:(NWSmartSlur *)theSlur;
#endif
- (void)copyTuplet2ToNotes;
- (void)setTupletImage2:(NWTuplet *)newTuplet;
- (void)buildOM:(NSMutableString *)stream;
- (void)removeExcessTuplets;
- (void)adjustFromNote;
- (void)setMainNoteSimple;
- (void)setArtificialHarmonic;
- (void)removeArtificialHarmonic;
- (void)recalcChordInPaste;
- (void)recalcChordInExtract;
- (void)calcShiftsNoAcc;
- (void)checkDirectionNoAccAdjust;
- (void)forceStemDirection:(int)dir;
- (void)orderAccidentalArray:(NSInteger *)accArray :(NSMutableArray *)accList;
- (NSInteger)findNextAlignedNote:(NSMutableArray *)accList startingAt:(NSInteger)start;
- (float) furthestLeftPosition;
- (void)setStaffAssocInChord:(NWStaff *)theStaff;
- (void)recalcChordInMove;
- (void)calculateAllDurations;
- (void)setOnlyBeam:(NWBeam *)theBeam;
- (void)setOnlyIsFirstNote:(BOOL)yesOrNo;
- (void)setOnlyIsBeamed:(BOOL)yesOrNo;
- (void)cleansePart:(NSMutableArray *)eList :(int)allBut;
@end
/**************************************************/
