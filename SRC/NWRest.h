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
		Class definitions for NWRest (subclass of NWImage)
*************/
/*********************************************************************/
#import "NWAll.h"
/*******************************/
/*******************************/

@interface NWRest : NWImage
/*******************************/
{
	BOOL		isBeamed;		// rest is beamed
	BOOL		drawsTuplet;	// rest starts tuplet
	BOOL		isFirstNote;	// is the first note in a beam group
	int 		dotted;			// number of dots
	int 		direction;		// direction of stem (if beamed)
	int 		tuplet;			// number of tuplet eg 3
	int 		inTimeOf;		// number of in the time of eg 2
	float 		noteDuration;	// actual duration of the rest
	NWTuplet 	*tupletImage;	// pointer to tuplet image
	NWBeam		*beam;			// pointer to beam image
	NWBeam 		*wasInBeam;		// previous beam image
	BOOL		stemOn;			// there should be a stem drawn to the beam
	int			forceDirection; // direction of stem force;
	BOOL   		hasFermata;
	NWFermata 	*fermata;
	BOOL		isHidden;
	BOOL hasAntescofoData;		//250
	NSString *antescofoData;	//250
	NWTuplet *tupletImage2;		// 251
	BOOL drawsTuplet2;			// 251
	int tuplet2;				// 251
	int inTimeOf2;				// 251
	int fivosID;				// 277
}	
/*******************************/
- (id)chord;
- (void)addLine;
- (void)addWLine;
- (void)setNADuration:(float)dur;
- (float)noteDuration;
- (BOOL)onLine;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)adjustToNewPoint2:(NSPoint)pos;
- (void)calcOffsets;
- (int)dotted;
- (void)adjustToStaff;
- (float)endBeatPos;
- (void)calcValuesInMove;
- (void)setTupletValue:(int)theTuplet;
- (void)setInTimeOf:(int)inTime;
- (int)tuplet;
- (int)inTimeOf;
- (void)setTupletImage:(NWTuplet *)theImage;
- (NWTuplet *)tupletImage;
- (void)setDrawsTuplet:(BOOL)yesOrNo;
- (BOOL)drawsTuplet;
- (int)direction;
- (float)noteWidth;
- (BOOL)isFirstNote;
- (BOOL)isBeamed;
- (void)setIsBeamed:(BOOL)val;
- (void)setIsFirstNote:(BOOL)val;
- (void)setBeam:(NWBeam *)theBeam;
- (float)beamNotePos;
- (void)changeDirection;
- (BOOL)isLastNote;
- (void)setStemDirection:(int)dir;
- (void)setForceDirection:(int)newDirection;
- (int)forceDirection;
- (void)setForceDirectionFromChord:(int)newDirection;
- (void)setDirectionFromChord:(int)dir;
- (float)furthestY1;
- (int)minimumSteps;
- (void)setDefaultStem;
- (void)checkStemFlip:(int)newDir;
- (void)calcFlipStem;
- (void)flipStem;
- (void)recalcStem;
- (void)adjustStem;
- (int)stemHeightInSteps;
- (void)alterY2:(int)addSteps;
- (void)drawImage;
- (void)drawDoubleWhole;
- (void)drawFourBeat;
- (void)drawWhole;
- (void)drawHalf;
- (void)drawQuarter;
- (void)drawEighth;
- (void)drawSixteenth;
- (void)drawThirtySecond;
- (void)drawSixtyFourth;
- (void)drawOneTwentyEighth;
- (void)drawDot;
- (float)leftEdge;
- (float)rightEdge;
- (void)linkObjects:(ScoreView *)theScore;
- (NSRect)getEraseRect;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)setWasInBeam:(NWBeam *)oldBeam;
- (NWBeam *)wasInBeam;
- (NWBeam *)beam;
- (void)setDotted:(int)numDots;
- (void)addDot;
- (void)removeDot;
- (void)recalcDuration;
- (void)setRhythm:(int)newRhythm;
- (void)drawStem;
- (void)toggleStems;
- (void)adjust;
- (void)chooseStemDirection;
- (void)calcGuidoDuration:(int *)num :(int *)denom :(int)dots;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void)addFermata:(id)ferm;
- (void)addFermataSoft:(id)ferm;
// 1.932
- (id)fermata;
- (void)removeFermata;
- (BOOL)hasFermata;
- (void)freeFermata;
- (void)setFermata:(id)ferm;
- (void)setHasFermata:(BOOL)yesOrNo;
- (void)passFermata:(id)ferm;
- (void)passImageBounds:(NSRect)ib;
- (id)convertToGraphicRest;
- (id)convertToRegularRest;
- (void)toggleRest;
- (void)setIsHidden:(BOOL)yesOrNo;
- (void)setHasAntescofoData:(BOOL)yesOrNo;
- (BOOL)hasAntescofoData;
- (void)setAntescofoData:(NSString *)newString;
- (NSString *)antescofoData;

- (NWTuplet *)tupletImage2;	
- (void)setTupletImage2:(NWTuplet *)t;
- (BOOL)drawsTuplet2;
- (void)setDrawsTuplet2:(BOOL)dt;
- (int)tuplet2;
- (void)setTuplet2:(int)t2;
- (int)inTimeOf2;
- (void)setInTimeOf2:(int)it2;
- (void)buildOM:(NSMutableString *)stream;
- (void)halveDuration;
- (void)doubleDuration;
- (void)setFivosID:(int)newID;
- (int)fivosID;
- (void)setStemOn:(BOOL)yesOrNo;
- (id)tremoloBeam;
- (float)accidentalWidth;
- (void)writeRestTypeTo:(NSMutableString *)stream;
- (void)writeXMLDisplayLocTo:(NSMutableString *)stream;
- (void)writeTimeModTo:(NSMutableString *)stream;
- (void)writeTupletRestTypeTo:(NSMutableString *)stream;
- (void)writeNotationsTo:(NSMutableString *)stream;
- (void)writeNestedNoteTypeTo:(NSMutableString *)stream;
- (float)getXMLNoteDuration;
- (float)calcDur;
- (int)omDuration;
- (int)tuningValue;

@end
