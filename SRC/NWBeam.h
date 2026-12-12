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
		Class definitions for NWBeam (subclass of NWImage)
*************/
/*********************************************************************/
/*******************************/
/*******************************/
@class ScoreView;

@interface NWBeam: NWImage
/*******************************/
/*******************************/
{
	id startNote;		// start note of beam
	id endNote;			// end note of beam
	NSMutableArray *noteList;		// list of notes contained in the beam
	NSMutableArray *subBeams;		// list of subBeams (different rhythmic groups)
	NSMutableArray *saveNotes;		// list of note IDs (when beam is saved)
	int beamExtensionLeft;
	int beamExtensionRight;
    float savey1;
    float savey2;
}
/*******************************/
- (void)drawImage;
- (void)drawBeamGroup;
- (void)undrawBeamGroup;
- (void)setStartNote:(id)sNote;
- (void)setEndNote:(id)eNote;
- (id)startNote;
- (id)endNote;
- (void)recalcBeam;
- (void)buildBeamsFromNoteList;
- (NWSubBeam *)setSubBeam:(id)newBeam :(id)theNote :(int)dir :(int)nBeams;
- (int)getBeamDirection:(NSMutableArray *)bList;
- (void)clipStem:(id)note;
- (void)resetStems;
- (void)addNoteToBeam:(id)newNote;
- (void)insertNoteInList:(id)note;
- (void)adjustAllStems;
- (float)durFromGraceNote:(id)image;
- (float)getNewY:(float)xPos;
- (void)smartBeam:(NSMutableArray *)bList;
- (void)smartBeam:(NSMutableArray *)bList withDir:(int)dir;
- (void)flipBeam;
- (int)startDirection;
- (void)adjustBeamAngle:(NSMutableArray *)bList :(int)dir;
- (void)checkShortStems:(NSMutableArray *)bList :(int)dir;
- (int)beamsFromDuration:(float)dur;
- (NSRect)getEraseRect;
- (float)realBeatDifference:(id)note2 :(id)note1;
- (void)replaceNote:(id)prevImage with:(id)newImage;
- (void)recalcBeamStructure:(NSMutableArray *)mNoteList;
- (void)adjustBeamStructure:(NSMutableArray *)mNoteList;
- (float)finalDuration;
- (void)adjustBeam:(id)whichNote :(float)prevY;
- (void)redrawBeam;
- (void)removeSubBeams;
- (void)softRemoveSubBeams;
- (void)removeBeam;
- (NSMutableArray *)noteList;
- (void)setDefaultStems;
- (void)removeImageFromBeam:(id)theImage;
- (void)nWSingleBeam:(NSMutableData *)outStream;
- (void)nWMasterBeam:(NSMutableData *)outStream;
- (void)nWGraceBeam:(NSMutableData *)outStream;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)writeNWGBeam:(NSMutableData *)outStream;
- (void)createSaveNotes;
- (void)rebuildNoteList;
- (id)rebuildNoteListFrom:(NSMutableArray *)pasteList;
- (id)findNoteInList:(NSMutableArray *)pasteList withID:(int)lostID;
- (BOOL)checkBadBeam;
- (NSMutableArray *)subBeams;
- (void)addNoteInRedo:(id)newNote;
- (float)beatFraction:(id)note;
- (void)reconnectNotes;
- (float)durFromGraceRest:(id)image;
- (void)copyBeamToAll;
- (void)adjust:whichNote to:(float)newPos;
- (int)calcLastNote :(id)note;
- (int) calcNumBeams :(id)note2 :(id)note1 :(float)bMult;
- (void)savePositions;
- (void)setStartY:(float)newStart endY:(float)newEnd;
- (void)adjustToPoints;
- (id)findNoteInList:(NSMutableArray *)pasteList withID:(int)lostID andScore:(ScoreView *)theScore;
- (id)rebuildNoteListFrom:(NSMutableArray *)pasteList inScore:(ScoreView *)theScore;
- (void)setNoteList:(NSMutableArray *)nL;
- (void)setSubBeams:(NSMutableArray *)sB;
- (BOOL)checkStartsBeamGroup:(id)image;
- (BOOL)checkEndsBeamGroup:(id)image;
- (NSRect)getGroupEraseRect;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (NWSubBeam *)lastSubBeam;
- (void)clipAllStems;
- (void)resetBeam;
- (void)clearFeatherBeams;
- (BOOL)createFeather:(int)fType startingAt:(id)note;
- (int)numBeamsFromType:(id)note;
- (int)decideOnShortBeamDirectionFor:(id)note;
- (int)countEndsBeamGroup:(id)image;
- (int)findMaxBeamsAround:(id)note;
- (void)checkForStraightBeam;
- (BOOL)crossesStaves;
- (void)adjustBeamNoAccAdjust:(id)whichNote :(float)prevY;
- (void)writeBeamAt:(id)note to:(NSMutableString *)stream;
- (void)setBeamExtensionLeft:(int)bLeft;
- (void)setBeamExtensionRight:(int)bRight;
- (int)beamExtensionLeft;
- (int)beamExtensionRight;

- (void)drawBeamExtensionLeft;
- (void)drawBeamExtensionRight;

- (NWSubBeam *)findShortBeamWith:(id)note;
- (NWSubBeam *)findNonShortBeamWith:(id)note;
- (NWSubBeam *)findSubBeamEnding:(id)note;
- (NWSubBeam *)findSubBeamWith:(id)note;
- (NWSubBeam *)locatedSubBeamWith:(id)note;
- (BOOL)lastBeamIsShortBeam;
- (float)endDrawPosition;
- (float)calcShortBeamY:(float)x1Pos :(float)x2Pos :(float)y1Pos;
- (int)calcMinBeams;
- (float)startY;
- (float)endY;
- (void)straightenBeam;
- (float)calcIntersection:(id)note;
- (float)getTopBeamStart;
- (float)getBottomBeamStart;
- (float)getTopBeamEnd;
- (float)getBottomBeamEnd;
- (float)calcMasterIntersection:(id)note with:(NWSubBeam *)sub;
- (float)savey1;
- (float)savey2;
- (void)setSavey1:(float)val y2:(float)val2;

@end
