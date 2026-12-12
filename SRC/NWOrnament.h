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

#import "NWAll.h"
/*******************************/
/*******************************/

@interface NWOrnament : NWImage
/*******************************/
{
	int numTrem;  // number of tremolo lines
}
/*******************************/
- (void) drawImage;
- (void) drawSigna;
- (void) drawComma;
- (void) drawStaccato;
- (void) drawFermata1;
- (void) drawFermata2;
- (void) drawTurn;
- (void) drawMordent;
- (void) drawReverseMordent;
- (void) drawRepeatSign;
- (void) drawCoda;
- (void) drawUpbow;
- (void) drawDownbow;		
- (void) drawPed;		
- (void) drawPedOff;		
- (void) drawLVDown;
- (void) drawLVUp;
- (void) drawTremolo;
- (void) drawTrillSimple;
- (void) drawHook;
- (void) adjustToNewPoint:(NSPoint)pos;
- (void) setNumTrem:(int)nTrem;
- (void) calcOffsets;
- (void) adjustToStaff;
- (void) calcValuesInMove;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
- (void) drawNeumeRests;
@end
