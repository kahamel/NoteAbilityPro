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


#import <Foundation/Foundation.h>
#import "KHTextView.h"
@class NWNote;

@interface NWFermata : NWImage <NSTextViewDelegate>
{
    id	noteAssoc;	// the associated note;
    int 	stepsFrom;	// steps from image
    int 	relativePos;	// above or below 0 or 1
    int 	horOffset;	// left/right shift
    BOOL	hasText;	// includes text
    KHTextView *fermText;	// text if any...
    int	accidental;	// accidental if turn or trill
    NWFermata *nextSymbol;
//    float trillDistance;   // this is the trill distance is beats.... version 331

}
- (void)setFermataType:(int)whichFerm;
- (void)setRelativePos:(int)rPos;
- (void)setHorOffset:(int)hPos;
- (void)setStepsFrom:(int)newSteps;
- (void)setNoteAssoc:(id)theNote;
- (void)setHasText:(BOOL)yesOrNo;
- (void)setFermText:(NSTextView *)newText;
- (void)setAccidental:(int)acc;
- (int)stepsFrom;
- (int)relativePos;
- (id)noteAssoc;
- (float)calcY1;
- (int)horOffset;
- (int)accidental;
/******************/
- (void)drawSlash;
- (void)drawFerm;
- (void)drawFermText;
- (void)drawSmall;
- (void)drawSmallText;
- (void)drawLarge;
- (void)drawLargeText;
- (void)drawExtra;
- (void)drawFermataText:(float)xPos :(float)yPos;
- (void)initializeTextUsing:(NSTextView *)newText;
- (void)initializeText:(NSRect)withFrame;
- (void)drawSigna;
- (void)drawComma;
- (void)drawTurn;
- (void)drawMordent;
- (void)drawReverseMordent;
- (void)drawCoda;
- (void)drawUpbow;
- (void)drawDownbow;
- (void)drawTrillSimple;
- (void)drawAccidental:(float)xPos :(float)yPos;
- (void)printFermataText:(id) printView;
- (int)trillInterval;
- (NWFermata *)nextSymbol;
- (void)setNextSymbol:(NWFermata *)ns;
- (void)drawFermHarm;
- (void)drawFermPlus;
- (void)addNextSymbol:(NWFermata *)sym :(NWNote *)note;
- (void)drawBartokPizz;
- (void)drawDamp;
- (void)drawDampAll;
- (void)drawNail;
- (void)drawNailPizz;
- (void)drawFermAngled;
- (int)numLines;

- (void)drawTrillLine;
- (void)drawPartialTrillLine:(int)mNum;
- (BOOL)crossesMeasure:(int)lastMeasure;
- (NSRect)getTrillEraseRect;
- (void)removeTextFromView;


@end
