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
		Class definitions for Measure (subclass of Object)
*************/
/*********************************************************************/
//#import <Foundation/NSObject.h>
//#import <AppKit/NSGraphics.h>
//#import "NWAll.h"
/*********************************************************************/
@class ScoreView;
@class MeasureInfo;
@class NWNoteWriterNote;

@interface Measure:NSObject

/*********************************************************************/
{
	ScoreView *score;				// score
	int measureNum;		// measure number
	int voiceNum;			// voice number
	NSMutableArray *noteList;			// list of all images
	BOOL hidden;			// flag to indicate whether the measure is hidden
}
@property (nonatomic, assign) MeasureInfo *mInfo;
/*********************************************************************/
- (id)init;
- (void)setNoteList:(NSMutableArray *)newList;
- (id)checkForChord:(float)bPos;
- (id)checkForSameBeatPos:(float)bPos;
- (id)addNoteOrChord:(id)theImage update:(BOOL)doUpdate;
- (id)addNote:(id)theImage;
- (id)addRest:(id)theRest;
- (void)addImage:(id)theImage;
- (void)addImage:(id)theImage :(float)beatPos;
- (void)addAnyImage:(id)image;
- (void)addAnyImageIfAbsent:(id)image;
- (id)insertGraceNoteOrChord:(id)theImage;
- (id)checkForGraceChord:(float)bPos;
- (void)setMeasureNum:(int)num;
- (void)setVoiceNum:(int)num;
- (void)setNAScore:(ScoreView *)theScore;
- (void)setMInfo:(MeasureInfo *)theInfo;
- (NSMutableArray *)noteList;
- (id)searchForNote:(float)bCounter;
- (id)addToChord:(id)theImage :(id)prevChord;
- (id)buildChord:(id)theImage :(id)prevNote;
- (void)drawMeasure;
- (void)drawGraphics;
- (void)adjustImagesToStaff;
- (void)adjustImagesToSpine;
- (int)checkAccidental:(id)note;
- (void)insertImage:(id)theImage;
- (void)removeRests:(id)theImage;
- (float)nextBeatPositionAfter:(float)bCounter;
- (float)firstBeatInMeasure;
- (id)nextNoteAfter:(float)bCounter;
- (id)nextNoteOnOrAfter:(float)bCounter;
- (id)firstNoteInMeasure;
- (BOOL)removeImage:(id)theImage;
- (void)removeImageAndFree:(id)theImage;
- (BOOL)softRemoveImage:(id)theImage;
- (BOOL)reversibleRemoveImage:(id)theImage;
- (id)nextNoteEndingAfter:(float)bPos :(float)bMult onStaff:(NWStaff *)staff;
- (void)changeImages:(NWStaff *)staff to:(float)pSize;
- (void)changeImages:(NWStaff *)staff by:(float)mult;
- (void)setHidden:(BOOL)yesOrNo;
- (void)setToStaff:(NWStaff *)theStaff;
- (void)moveImageInMeasure:(id)theImage;
- (void)removeClef:(int)wasClef at:(float)startBeat;
- (void)resetImages;
- (void)removeAllClefs;
- (void)removeClefsBefore:(float)bPos;
- (id)addGraceNoteOrChord:(id)theImage :(id)prevImage;
- (void)removeAllRests;
- (void)writeNWMeasure:(NSMutableData *)outStream;
- (void)linkObjects:(ScoreView *)theScore :(MeasureInfo *)theMInfo;
- (void)reinstateChord:(id )image;
- (void)adjustGracePos:(id )image;
- (BOOL) checkTiedFrom:(NWNote *)image;
- (void)checkTies:(NWNote *)theImage;
- (BOOL)hidden;
- (id)buildNewChord:(id)theImage :(id)prevImage;
- (void)changeMNumTo:(int) newNum;
- (void)clearConnections:(id)image;
- (id)noteBefore:(float)bPos;
- (id)lastNoteInMeasure;
- (void)removePreviousLyric:(id)newImage;
- (id)findLyricAt:(float)bPos :(int)vNum;
- (id)findNoteAt:(float)bPos;
- (BOOL)didRemoveImage:(id)image from:(NSMutableArray *)nList;
- (void)removeTSAt:(float)bPos;
- (void) preRelease;
- (BOOL)removeNoteExceptBeam:(id)theImage;
- (int)measureNum;
- (void)checkGliss:(NWNote *)theImage;
- (void)adjustImagesToStaffOnly;
- (void)drawSymbolText:(id)pView;
- (void)removeTimeSigLike:(id)tSModel;
- (void)adjustSplitCresc;
- (void)adjustBPFEnding:(int)mNum;
- (BOOL)removeImageInTransfer:(id)theImage;
- (void)checkNWNoteClip:(id)beam;
- (float)checkNWBeamClip:(NWNoteWriterNote *)note;
- (float)calcIntersection:(float)x1Pos :(float)x2Pos :(float)y1Pos :(float)y2Pos :(float)midX;
- (int)voiceNum;
- (int)noteCount;
- (void)checkTremoloBeam:(NWNote *)theImage;
- (id)firstUntiedNoteInMeasure;
- (id)nextUntiedNoteAfter:(float)bCounter;
- (id)nextNoteOrRestAfter:(float)bCounter;
- (void)drawGraphicsAndTextOnly;
- (id)cypherBefore:(float)bPos withSteps:(int)steps;
- (id)lastCypherInMeasureWithSteps:(int)steps;
- (float)nextBeatPositionIncludingGraphicNotesAfter:(float)bCounter;
- (float)firstBeatIncludingGraphicNotesInMeasure;
- (id)nextNoteIncludingGraphicNotesAfter:(float)bCounter;
- (id)firstNoteInMeasureIncludingGraphicNotes;
@end
