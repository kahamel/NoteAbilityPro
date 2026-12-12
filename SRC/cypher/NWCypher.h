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



#import "CypherStruct.h"
#import "CypherSymbol.h"

@class NWNote;
@interface NWCypher : NWTab
/*******************************/
{
    CypherStruct *cypher;
    int tupletValue;
    int inTimeOf;
    NWCypher *tiedTo;
    NWCypher *tiedFrom;
    BOOL startsTie;
    BOOL endsTie;
    BOOL dottedTie;
    int tiedToID;
    
}
/*******************************/

- (void)drawMainCypher:(CypherStruct *)cypherStruct :(float)xPos :(float)yPos;
- (void)drawOrnCypher:(OrnStruct *)cypherStruct :(float)xPos :(float)yPos withExtension:(BOOL)hasExtension;
- (void)drawOrnamentsAndGift:(float)xPos :(float)yPos :(float)pSize;
- (void)drawDurationFromNoteType:(float)xPos :(float)yPos :(int)noteType :(float)pSize;
- (void)drawCypherAcc:(float) xPosition :(float)yPosition :(int)accType :(BOOL)brackOn :(float)pSize;
- (void)drawCypherTriplet;
- (void)drawCypherQuintuplet;
- (int)beamsFromType:(int) type;
- (void)drawHook:(float)xPos :(float)yPos :(float)xPos2 :(float)yPos2;
- (void)drawGiftHook:(float)xPos :(float)yPos :(float)xPos2 :(float)yPos2;
- (void) drawSymbol: (CypherSymbol *) sym;
- (CypherStruct *)cypher;
- (void)setCypher:(CypherStruct *)cy;
- (void)drawCypherBeam:(float)xPos :(float)yPos :(int)noteType :(float)pSize;
- (void)drawBeamGroupIncluding:(NSMutableArray *)array :(float)pSize;
- (void)setPitch:(int)p;
- (int)pitch;
- (void)setTupletValue:(int)t;
- (void)setInTimeOf:(int)t;
- (int)tupletValue;
- (int)inTimeOf;
- (int)tiedTieID;
- (void)setTiedToID:(int)t;

- (BOOL)startsTie;
- (BOOL)endsTie;
- (BOOL)dottedTie;
- (NWCypher *)tiedTo;
- (NWCypher *)tiedFrom;
- (void)setStartsTie:(BOOL)yesOrNo;
- (void)setEndsTie:(BOOL)yesOrNo;
- (void)setDottedTie:(BOOL)yesOrNo;
- (void)setTiedFrom:(NWCypher *)t;
- (void)setTiedTo:(NWCypher *)t;


- (void)addNotes:(Player *)player :(int)trans :(float)startTime :(float)bMult :(int) vNum :(ScoreView *)theScore;

- (float)getLeftEdge;
- (float)getRightEdge;
- (float)accidentalWidth;

- (int)direction;
- (float)slurTop;
- (float)slurBottom;
- (float)beamEnd;
- (float)beamStart;

- (void)drawImage;
- (void)adjustToNewPoint:(NSPoint)pos;
- (void)calcOffsets;
- (void)adjustToStaff;
- (void)calcValuesInMove;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;

- (void)createCypherFrom:(NWNote *)note inKey:(int)key;
- (void)createExtenderCypherFrom:(id)note inKey:(int)key;
- (void)drawTie;
- (void)drawShortTie;
- (void)drawShortDottedTie;
- (float)tieTop;
- (void)findTies;
- (float)fullDuration;
- (float)addDuration;
- (BOOL)isExtendedNote;
- (int)tuningValue;
@end
