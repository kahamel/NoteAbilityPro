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
		Class definitions for NWTuplet (subclass of NWImage)
*************/
/*********************************************************************/
/*******************************/
/*******************************/
@class ScoreView;

@interface NWTuplet: NWImage
/*******************************/
/*******************************/
{
	BOOL	hasBracket;		// bracket is visible
	BOOL	isHidden;		// tuplet is hidden
	BOOL	showRatio;		// ratio is shown
	int 	tupletValue;	// tuplet number
	int 	inTimeOf;		// in the time of
	int 	direction;		// direction (above or below)
	int 	forceDirection; // direction should be forced
	float	xOffset1;		// x offset of start
	float	xOffset2;		// x offset of end
	float	yOffset1;		// y offset of start
	float	yOffset2;		// y offset of end
	id 	startNote;		// pointer to starting note
	id 	endNote;			// pointer to ending note
	NSMutableArray *noteList;			// list of notes in the tuplet
	NSMutableArray *saveNotes;	// list of note IDs (when the tuplet is saved)
	BOOL isNested;
	BOOL showNoteRatio;		// noten ratio is shown

}
/*******************************/
- (void)drawImage;
- (NSRect)getEraseRect;
- (void)replaceNote:(id)prevImage with:(id)newImage;
- (void)insertNoteInList:(id)note;
- (void)buildTupletFromNoteList;
- (void)calcTupletValue;
- (void)removeTuplet;
- (void)setStartNote:(id)sNote;
- (void)setEndNote:(id)eNote;
- (id)startNote;
- (id)endNote;
- (void)toggleIsHidden;
- (void)toggleHasBracket;
- (void)toggleShowRatio;
- (void)removeImageFromTuplet:(id)theImage;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)createSaveNotes;
- (void)rebuildNoteList;
- (id)findNoteInList:(NSMutableArray *)pasteList withID:(int)lostID;
- (BOOL)checkBadTuplet;
- (id)rebuildNoteListFrom:(NSMutableArray *)pasteList;
- (float)calcY1;
- (float)calcY2;
- (float)calcX1;
- (float)calcX2;
- (void)adjustToStaff;
- (float)xOffset1;
- (float)xOffset2;
- (float)yOffset1;
- (float)yOffset2;
- (void)adjustToSpine;
- (void)flipTuplet;
- (NSMutableArray *)noteList;
- (void)setOffsetsFrom:(id)image;
- (void)adjustForNestedTuplets;
- (id)freeExceptNotes;
- (int)direction;
- (int)tupletValue;
- (int)inTimeOf;
- (void)reinstateTuplet;
- (void)setOffsets:(float)xa :(float)xb :(float)ya :(float)yb;
- (void)copyTupletToAll;
- (id)findNoteInList:(NSMutableArray *)pasteList withID:(int)lostID andScore:(ScoreView *)theScore;
- (id)rebuildNoteListFrom:(NSMutableArray *)pasteList inScore:(ScoreView *)theScore;
- (void)setTupletDirection:(int)d;
- (void)setForceDirection:(int)fd;
- (void)setTupletValues:(int)t :(int)it;
- (void)setNoteList:(NSMutableArray *)nl;
- (void)straightenTuplet;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)setIsNested:(BOOL)yesOrNo;
- (BOOL)isNested;
- (void)toggleShowNoteRatio;
- (int)calcNoteTypeTuplet;
- (int)calcNoteTypeInTimeOf;
- (BOOL)allSameDuration;
- (void)setHasBracket:(BOOL)yesOrNo;
- (void)setShowRatio:(BOOL)yesOrNo;
- (void)setOuterTupletLocation;
- (void)setInnerTupletLocation;
- (void)checkNoteOverlaps;
- (BOOL)hasBracket;
- (BOOL)showRatio;
- (BOOL)isHidden;
@end
