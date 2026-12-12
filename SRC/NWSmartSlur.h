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

#import "NWSlur.h"
#import "NWExtendedSlur.h"
/*******************************/
/*******************************/

@interface NWSmartSlur : NWSlur
/*******************************/
{
	NSMutableArray *noteList;
	SlurOffsetData offsetData;
	NSMutableArray *saveNotes;	// list of note IDs (when the slur is saved)
	NWExtendedSlur *nextSlur;
	int direction;
	int forceDirection;
	float offsetDataX4;
	float offsetDataX5;
	float offsetDataY4;
	float offsetDataY5;
}
/*******************************/
- (void)drawImage;
- (void)adjustToStaff;
- (void)adjustToSpine;
- (NSRect)getEraseRect;
- (NSMutableArray *)noteList;
- (void)fillNotesOnSystem:(id)system into:(NSMutableArray *)imageList;
- (void)fillNotesOnSingleSystem:(id)system into:(NSMutableArray *)imageList;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)setOffsetData:(SlurOffsetData *)sData;
- (void)resetOffsets;
- (void)copyDataTo:(id)newObj;
- (void)buildGuido:(NSMutableString *)stream;
- (id)copyWithZone:(NSZone *)zone;
- (void)dealloc;
- (NWExtendedSlur *)nextSlur;
- (BOOL)crossesPage;
- (void)buildNextSlurs;
- (void)removeNoteFromSlur:(NWNote *)note;
- (void)removeNoteFromSlurNoRecalc:(NWNote *)note;
- (void)insertNoteInList:(id)note;
- (void)addNoteInRedo:(id)newNote;
- (void)removeSlur;
- (BOOL)hasSomeDistance;
- (void)reinstateOffsetsFrom:(NWSmartSlur *)newImage;
- (void)reinstateOffsetsAndCoordsFrom:(NWSmartSlur *)newImage;
- (SlurOffsetData *)offsetData;
- (int)direction;
- (int)forceDirection;
- (void)setForceDirection:(int)fdir;
- (void)setSlurDirection:(int)dir;
- (int)lastMeasureNum;
- (void)flipSlurDirection;
/*****************/
- (BOOL)allNotesUp:(NSMutableArray *)imageList;
- (BOOL)allNotesSameDirection:(NSMutableArray *)imageList;
- (void)transferNotes:(NSMutableArray *)imageList;
- (void)replaceNote:(id)prevImage with:(id)newImage;
- (void)setData;
- (void)setOtherData;
- (void)calcCoordsOfSlurSegment:(id)note;
- (void)calcCoords;
- (void)calcSingleCoords;
- (BOOL)doSlurCalc:(NWStaff *)staff :(NSMutableArray *)imageList;
- (BOOL)doSlurCalcStart:(NWStaff *)staff :(NSMutableArray *)imageList;
- (void)limitImageList:(NSMutableArray *)imageList to:(System *)system;
- (NSPoint)findHighestPoint:(NSMutableArray *)imageList :(float)y1Pos :(float)y2Pos;
- (NSPoint)findLowestPoint:(NSMutableArray *)imageList :(float)y1Pos :(float)y2Pos;
//- (NSPoint)findHighestPointFromAngle:(NSMutableArray *)imageList :(NSPoint)start :(NSPoint)end;
//- (NSPoint)findLowestPointFromAngle:(NSMutableArray *)imageList :(NSPoint)start :(NSPoint)end;
/*****************/
- (void)rebuildNoteList;
- (id)rebuildNoteListFrom:(NSMutableArray *)pasteList;
- (id)rebuildNoteListFrom:(NSMutableArray *)pasteList inScore:(id)theScore;
- (void)createSaveNotes;
- (id)findNoteInList:(NSMutableArray *)pasteList withID:(int)lostID;
- (id)findNoteInList:(NSMutableArray *)pasteList withID:(int)lostID andScore:(id)theScore;
- (id)findSavedNoteInList:(NSMutableArray *)pasteList withID:(int)lostID;
- (id)findSavedNoteInList:(NSMutableArray *)pasteList withID:(int)lostID andScore:(id)theScore;
- (void)findAllSavedNotesInList:(NSMutableArray *)pasteList withID:(int)lostID;
- (void)reconnectNotes;
- (id)firstImage;
- (id)lastImage;
- (BOOL)isAGraceNoteFigure;
- (NSPoint)findHighestHead:(NSMutableArray *)imageList :(float)y1Pos :(float)y2Pos;
- (NSPoint)findLowestHead:(NSMutableArray *)imageList :(float)y1Pos :(float)y2Pos;
- (BOOL)allNotesSameDirectionExceptLast:(NSMutableArray *)imageList;
- (BOOL)onlyLastNoteUp:(NSMutableArray *)imageList;
- (float)bezierX1; 
- (float)bezierX2; 
- (float)bezierY1;
- (float)bezierY2;
- (BOOL)isFirstNoteOrChord:(NWNote *)checkNote;
- (BOOL)isLastNoteOrChord:(NWNote *)checkNote;
- (void)insertNoteInListIfAbsent:(id)note;
/*****************/
/*****************/
/*****************/
- (void)calcMidPointFrom:(NSPoint)p;
- (void)calcMidPoint:(float)x1p :(float)y1p :(float)x2p :(float)y2p :(float)x3p :(float)y3p :(float *)newX4 :(float *)newY4 :(float *)newX5 :(float *)newY5 :(float)curve;
- (float)offsetDataY4;
- (float)offsetDataY5;
- (void)setOffsetDataY4:(float)off;
- (void)setOffsetDataY5:(float)off;
- (void)calculateAngleAndDistance;
- (float)offsetDataX4;
- (float)offsetDataX5;
- (void)setOffsetDataX4:(float)off;
- (void)setOffsetDataX5:(float)off;
- (float)calcDistanceFrom:(float) x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos :(float)noteX :(float)noteY;
- (void)resetOffsetsSolo;
- (void)calcSingleCoordsNoReset;
- (id)checkCPAgainstRect:(NSRect)checkRect onPage:(int)whichPage;
- (id)checkCPAgainstPt:(NSPoint)pt onPage:(int)whichPage;
- (void)setDefaultDirection;
- (void)doSaveNotes;
- (id)rebuildNoteListIncludingChordsFrom:(NSMutableArray *)pasteList;

@end
