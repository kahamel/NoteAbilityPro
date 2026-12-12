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
#import "NWNoteWriterImage.h"
/*******************************/
/*******************************/

@interface NWNoteWriterOrnament : NWNoteWriterImage
/*******************************/
{
	char	luteChar[2];
	int		numDots;
}
/*******************************/
- (void) drawImage;
- (void) drawLedgerU;
- (void) drawLedgerD;
- (void) drawGuitarChart;
- (void) drawGraceBracket;
- (void) drawAccent;
- (void) drawSpike;
- (void) drawSpikeR;
- (void) drawDot;
- (void) drawTenuto;
- (void) drawHat;
- (void) drawHatR;
- (void) drawTenutoDot;
- (void) drawAccentDot;
- (void) drawAccentTenuto;
- (void) drawDotTenuto;
- (void) drawDotAccent;
- (void) drawTenutoAccent;
- (void) drawHnClosed;
- (void) drawHnOpen;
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
- (void) drawLute;
- (void) drawDots;
- (void) setNumDots:(int)num;
- (void) setChar:(char)theChar;
- (void) drawTremolo:(int)numTrem;
- (void) drawTrillSimple;
- (void) adjustToNewPoint:(NSPoint)pos;
- (void) calcOffsets;
- (void) adjustToStaff;
- (void) calcValuesInMove;
- (void) writeNWImage:(NSMutableData *)outStream;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
@end
