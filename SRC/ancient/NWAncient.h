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



#import "AncientStruct.h"

@class NWNote;
@interface NWAncient : NWTab
/*******************************/
{
    AncientStruct *ancient;
    int tupletValue;
    int inTimeOf;
    NWAncient *tiedTo;
    NWAncient *tiedFrom;
    BOOL startsTie;
    BOOL endsTie;
    BOOL dottedTie;
    int tiedToID;
    
}
/*******************************/

- (void)drawMainAncient:(AncientStruct *)ancientStruct :(float)xPos :(float)yPos;
- (void)drawAncientTriplet;
- (void)drawAncientQuintuplet;
- (AncientStruct *)ancient;
- (void)setAncient:(AncientStruct *)cy;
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
- (NWAncient *)tiedTo;
- (NWAncient *)tiedFrom;
- (void)setStartsTie:(BOOL)yesOrNo;
- (void)setEndsTie:(BOOL)yesOrNo;
- (void)setDottedTie:(BOOL)yesOrNo;
- (void)setTiedFrom:(NWAncient *)t;
- (void)setTiedTo:(NWAncient *)t;
- (float)accidentalWidth;

- (void)addNotes:(Player *)player :(int)trans :(float)startTime :(float)bMult :(int) vNum :(ScoreView *)theScore;

- (float)getLeftEdge;
- (float)getRightEdge;

- (int)direction;
- (float)slurTop;
- (float)slurBottom;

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

- (void)createAncientFrom:(NWNote *)note;
- (void)setAncientBeatFrom:(NWNote *)note;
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
