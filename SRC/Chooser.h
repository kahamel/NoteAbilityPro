/*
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
 */

#import "NWAll.h"
#import "NWImportBPF.h"
#import "CypherSymbol.h"
#import "CypherStruct.h"
#import "AncientStruct.h"

@class Controller;
@class NWNoteWriterText;
@class NWFreeGraphic;
@class NWCypher;
@class NWAncient;
@class AncientStruct;
@class NWTempoText;

@interface Chooser:NSObject
{
	Controller *controller;
	NSPoint	mouseLoc;
	NSPoint	mouseLoc2;
	BOOL	clearCommand;
	int	lastQKSteps;
} 
/*********************************************************************/
- (id)init;
- (void)processKey:(NSEvent *)theEvent;
- (int)check1Click;
- (void)parseCommand;
- (float)adjustToGrid:(float)pos;
- (void)adjustToGridXY:(NSPoint)thePoint;
- (void)collectPoints:(NSPoint)thePoint;
- (NWImage *)chooseImage;
- (NWImage *)setupImage: (int)imageCode :(float)x1Pos :(float)y1Pos :(float)pSize;
- (NWImage *)setup2Image: (int)imageCode :(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos :(float)pSize;
- (NWImage *)createImage:(int)rCode;
- (void)checkPrevLyric:(NWLyric *)lyricImage;
- (NWImage *)whichImage:(int)imageCode :(BOOL)addFlag :(float)pSize;
- (NWImage *)addImage:(int)imageCode :(BOOL)addFlag :(float)pSize :(int)mNum :(float)bPos :(int)gNum;
- (void)noteFromClavier:(int)keyNum;
- (int)countSteps:(int)keyNum :(int)clefType :(int)kSig;
- (void)makeBeam:(NSMutableArray *)beamList;
- (void)makeBeamNoDraw:(NSMutableArray *)beamList;
- (float)durationForNoteType:(int)noteType;
- (float)durationForRestType:(int)restType;
- (BOOL)inSameBeat:(float)startDur :(float)endDur :(float)bSize;
- (BOOL)inSameMeasure:(float)endDur :(int)mNum inScore:(ScoreView *)score;
- (BOOL)isOnSixteenth :(float)startDur :(float)startDur :(float)bSize;
- (BOOL) bothOnBeat:(float)startDur :(float)endDur :(float)bSize;
- (BOOL)inHalfMeasure:(float)startDur :(float)endDur :(int)mNum inScore:(ScoreView *)score;
- (float)remainderOfBeat:(float)bPos :(float)bSize :(float)dur :(int)mNum inScore:(ScoreView *)score;
- (float)restRemainderOfBeat:(float)bPos :(float)bSize :(float)dur :(int)mNum inScore:(ScoreView *)score;
- (float)remainderOfMeasure :(int)mNum :(float)durPos inScore:(ScoreView *)score;
- (NWNote *)makeTie:(float)bPos :(float)dur :(float)bSize :(NWNote *)lastNote :(int)measure inScore:(ScoreView *)score;
- (int)typeFromDur:(float)dur;
- (int)restTypeFromDur:(float)dur;
- (void)autoRest;
- (int)searchForDots;
- (void)setClearCommand:(BOOL)newVal;
- (NWRest *)createOtherRests:(NWRest *)prevImage inScore:(ScoreView *)score;
- (void)inputFromMidi:(int)keyNum;
- (int)calcStemForceFrom:(int)vNum;
- (NWLyric *)createLyricFrom:(NSString *)text;
- (NWFiguredBass *)createFiguredBassFrom:(NSString *)text;
- (void)processReturn;
- (void)processTab;
- (NWText *)createTextWith:(NSPoint)MLoc inView:(id)pageView;
- (void)createDimTextWith:(NSPoint)MLoc inView:(id)pageView;
- (void)createMaxTextWith:(NSPoint)MLoc inView:(id)pageView;
- (void)createFWDTextWith:(NSPoint)MLoc inView:(id)pageView;
- (void)createPFWDTextWith:(NSPoint)MLoc inView:(id)pageView;
- (void)createGFWDTextWith:(NSPoint)MLoc inView:(id)pageView;
- (void)noteFromRecorder:(noteData *)theData;
- (NWNote *)alterNote:(NWNote *)oldImage to:(float)newDur;
- (NWRest *)alterRest:(NWRest *)oldImage to:(float)newDur;
- (NWNote *)insertNoteFromData:(noteData *)theData;
- (NWNote *)createNoteFromData:(noteData *)theData;
- (NWRest *)insertRestFromData:(noteData *)theData inScore:(ScoreView *)score;
- (NWRest *)firstRest:(float)bPos :(float)dur :(float)bSize :(noteData *)theData inScore:(ScoreView *)score;
- (NWRest *)makeNextRest:(float)bPos :(float)dur :(float)bSize :(id)prevImage :(int)measure;

- (NWGraphics *)createMRest:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(BOOL)fixed;
- (NWRest *)createRestFromData:(noteData *)theData inScore:(ScoreView *)score;
- (NWNote *)createGraceNote:(int)rCode fromData:(noteData *)theData;
- (NWNote *)pasteGraceNote:(NWNote *)image fromData:(noteData *)theData;

- (float)nextBeatPos:(float)bPos :(float)dur :(int *)measure inScore:(ScoreView *)score;
- (void)setController:(Controller *)theController;
- (void)checkForTuplet:(noteData *)theData;
- (void)makeTuplet:(NSMutableArray *)tupletList;
- (void)makeTupletNoDraw:(NSMutableArray *)tupletList;
- (void)setCommand:(NSString *)newCommand;
- (void)addCommand:(NSString *)newCommand;
- (BOOL)checkDurationAgainstTuplet:(noteData *)theData :(float)baseDur;
- (void)calcTupletFromDur:(noteData *)theData :(float)dur :(float)bDur;
- (int)calcNoteTypeFromData :(noteData *)theData;
- (int)calcRestTypeFromData :(noteData *)theData;
- (NWNote *)pasteNote:(NWNote *)theImage;
- (NWRest *)pasteRest:(NWRest *)theImage;
- (int)realClef:(int)imageCode;
- (NWGraphics *)createLine:(float)x1 :(float)y1 :(float)x2 :(float)y2;
- (NWGraphics *)createOval:(float)x1 :(float)y1 :(float)x2 :(float)y2;
- (NWGraphics *)createRect:(float)x1 :(float)y1 :(float)x2 :(float)y2;
- (NWGraphics *)createCresc:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(BOOL)withShift;
- (NWGraphics *)createTrill:(float)x1 :(float)y1 :(float)x2 :(float)y2;
- (NWGraphics *)createArp:(float)x1 :(float)y1 :(float)x2 :(float)y2;
- (NWGraphics *)createOct:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(int)direction;
- (NWMoveableTuplet *)createTuplet:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(int)direction;
- (NWSlur *)createSlur:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)x3 :(float)y3;
- (NWCurve *)createCurve:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)x3 :(float)y3 :(BOOL)hasArrow;
- (NWSlur *)createAutoSlur:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)x3 :(float)y3 :(NWImage *)firstImage;
- (NWMoveableBeam *)createMoveableBeam:(float)x1 :(float)y1 :(float)x2 :(float)y2;
- (NWGraphics *)createBrace:(int)imageCode :(float)x1 :(float)y1 :(float)y2;
- (int)getNumerator;
- (int)getDenominator;
- (BOOL)checkDottedQuarter:(float)startDur :(float)endDur :(int)mNum inScore:(ScoreView *)score;
- (NWImportGraphic *)locateImportGraphic:(NWImportGraphic *)newGraphic;
- (NWImportGraphic *)placeImportGraphic:(NWImportGraphic *)importImage at:(NSPoint)pos inScore:(id)theScore;
- (NWDimText *)locateImportText:(NWDimText *)importImage;
- (NWDimText *)placeImportText:(NWDimText *)importImage at:(NSPoint)pos inScore:(id)theScore;
- (NWGraphics *)buildMRestInScore:(id)theScore :(float)x1 :(float)y1 :(float)x2 :(float)y2 
	:(int)num :(float)pSize :(float)bPos :(float)bPos2 :(int)mNum :(int)mNum2;
- (NWLute *)enterLute:(int)row :(int)col :(float)dur;
- (void)setTupletValues:(NWMoveableTuplet *)image;
- (float)durationForGraceRestType:(int)restType;
- (float)durationFromChar:(char)theChar;
- (void)scrawlImage:(int)rCode;
- (void)midiNotes:(NSMutableArray *)noteList;
- (void)transferText:tField :(BOOL)isBelow;
- (NWGraphics *)createSystemDivider:(float)x1 :(float)y1 :(float)x2 :(float)y2;
- (void)parseDuration;
- (NWNote *)buildNoteFromData:(noteData *)theData;
/********/
- (NWNote *)buildNoteFromData:(noteData *)theData inScore:(ScoreView *)score;
- (NWNote *)insertNoteFromData:(noteData *)theData inScore:(ScoreView *)score;
- (NWNote *)buildTiesFrom:(NWNote *)prevImage inScore:(ScoreView *)score;
/********/
- (NWNote *)tieWithNoteData:(noteData *)theData from:(NWNote *)lastNote;
- (NWNote *)buildTiesFrom:(NWNote *)prevImage;
- (NWMoveableClef *)addClef:(int)rCode :(float) pSize :(int)mNum :(float) bPos :(int)gNum;
- (NWRest *)buildRestFromData:(noteData *)theData inScore:(ScoreView *)score;
- (NWRest *)buildOtherRestsFrom:(NWRest *)prevImage inScore:(ScoreView *)score;
- (void)insertRest:(int)mNum :(int)gNum :(int)vNum :(float)dur :(float)bPos;
- (void)insertWholeRest:(int)mNum :(int)gNum :(int)vNum :(float)dur :(float)bPos 
	inScore:theScore;
- (float)durationForNatNoteType:(int)noteType;
- (NWNote *)createNatNote:(int)noteType fromData:(noteData *)theData;
- (NWNote *)pasteNatNote:(NWNote *)image fromData:(noteData *)theData;
- (void)clearPrevLyric;
- (NWNote *)createNatGraceNote:(int)noteType fromData:(noteData *)theData;
- (NWNote *)pasteNatGraceNote:(NWNote *)image fromData:(noteData *)theData;
- (void)imageToUndoer:(NWImage *)image;
- (void)setImageAsSelected:(id)theImage;
- (void)parseTimeSig:(int *)n :(int *)d;
- (NSString *)createAccentString:(int)theChar;
- (void)enterQuickKey:(int)kCode :(NSEvent *)theEvent;
- (void)noteFromQuickKeys:(int)newSteps;
- (void)setQKSteps:(int)newValue;
- (void)passCommand:(NSString *)addCommand;
- (NWTab *)enterDulcimer:(int)pitch :(int)string :(const char *)str :(float)dur :(int)stemOption :(int)tabType;
- (void)enterTabStem:(int)stemOption :(int)nValue  :(float)originalDur :(int)steps;
- (NWTab *)enterGuitar:(int)pitch :(int)string :(const char *)str :(float)dur :(int)stemOption :(int)tabType;
- (BOOL)isComplexDur:(float)startDur :(float)endDur :(float)bSize;
- (BOOL)crossesSmallBeat:(float)startDur :(float)endDur :(float)bSize;
- (int)checkTieRule:(int)tieRule :(int)counter :(int *)mNum :(float *)bPos;
- (float)fillBeginningOfMeasure:(float)fullDur :(float *)cBeat :(int *)mNum :(int *)counter;
- (float)fillRemainderOfMeasure:(float)fullDur :(float *)cBeat :(int *)mNum :(int *)counter;
#ifdef IIMPE_VERSION_1_0
- (NWImportSound *)placeImportSound:(NWImportSound *)importImage at:(NSPoint)pos inScore:(id)theScore;
- (NWImportBPF *)placeImportBPF:(NWImportBPF *)importImage at:(NSPoint)pos inScore:(id)theScore;
#endif
- (void)importNoteWriterText:(NoteWriterImage *)image1 :(NoteWriterImage *)image2 :(char *)str onPage:(int)pNum;
- (void)importNoteWriter:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWStaff:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWBarline:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWClef:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWAcc:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWTimeSig:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWGraphics:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWDynamics:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWOrnament:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWRest:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWNote:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWSlur:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWCurve:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWOldText:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWBeam:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWMultiBeam:(NoteWriterImage *)image onPage:(int)pNum;
- (void)createNWSubBeam:(NoteWriterImage *)image onPage:(int)pNum;
- (float)durationForNatGraceNoteType:(int)rCode;
- (float)durationForGraceNoteType:(int)rCode;
- (NWMoveableClef *)addClef:(int)rCode :(float) pSize :(int)mNum :(float) bPos :(int)gNum inScore:(ScoreView *)score;
- (void)createLFWDTextWith:(NSPoint)MLoc inView:(id)pageView;
- (void)createKillFWDTextWith:(NSPoint)MLoc inView:(id)pageView;
- (void)networkNote:(NetworkNote *)netNote withDurationBar:(BOOL)yesOrNo;
- (void)networkNote2:(NetworkNote *)netNote :(int)graceType withColor:(BOOL)hasColor;
- (int)graceTypeFromDuration:(float)dur;
- (int)graceRestTypeFromDuration:(float)duration;
- (NWNote *)createGraceNote:(int)noteType fromData:(noteData *)theData inScore:(ScoreView *)score;
- (void)networkRest:(NetworkNote *)netNote;
- (void)networkGraceRest:(NetworkNote *)netNote;
- (NWNote *)createNoteFromData:(noteData *)theData inScore:(ScoreView *)score;
- (NWNote *)startTie:(float)bPos :(float)dur :(float)bSize :(noteData *)theData inScore:(ScoreView *)score;
- (NWNote *)createTiedNotes:(NWNote *)lastNote inScore:(ScoreView *)score;
- (int)restTypeFromDuration:(float)duration;
- (void)addLyricNote:(float)bPos :(float)duration :(NSString *)lyricString;
- (void)makeBeamNoAdjust:(NSMutableArray *)beamList;
- (void) addExternalText:(float)bPos :(int)sNum :(NSString *)textString;
- (void)fixComplexDuration:(float *)cDur :(float *)rDur;
- (int)insertGraphicNote:(int)keyNum :(int)vel :(float)dur atTime:(float)startTime onStaffNum:(int)whichStaff inVoice:(int)cVoice;
- (void)insertDynamicMark:(int)vel atTime:(float)startTime onStaffNum:(int)whichStaff inVoice:(int)cVoice;
- (int)getDynamicFromVelocity:(int)vel;
- (void)addDynamic:(NetworkNote *)netNote;
- (void)findTupletFromDuration:(noteData *)aNoteData;
- (NWSlur5 *)createSlur5:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(float)x3 :(float)y3 :(float)x4 :(float)y4 :(float)x5 :(float)y5;
- (void)networkNote:(NetworkNote *)netNote withDurationBar:(BOOL)yesOrNo andColor:(NSColor *)color;
- (NWFreeGraphic *)createFreehand:(float)x1 :(float)y1 :(float)x2 :(float)y2 :(int)whichType;


- (NWCypher *)enterCypher:(CypherStruct *)cypher :(float)dur :(int)tupletValue :(int)inTimeOf :(int)chordOff :(int)pitch :(BOOL)hasDur :(int)nSize;
- (NWNote *)createNewNoteUsing:(NWCypher *)image;
- (void)makeBeamNoDraw:(NSMutableArray *)beamList inScore:(ScoreView *)score;
- (NWAncient *)enterAncient:(AncientStruct *)ancient :(float)dur :(int)tupletValue :(int)inTimeOf;
- (NWNote *)createNewNoteFromAncientUsing:(NWAncient *)image;
- (NWTempoText *)createTempoTextWith:(int)mNum :(float)bPos text:(NSString *)string;

- (void)newImportNoteWriterText:(NoteWriterImage *)image1 :(NoteWriterImage *)image2 :(NSString *)str onPage:(int)pNum;

@end
