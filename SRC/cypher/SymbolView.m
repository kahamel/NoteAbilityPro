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


#import "SymbolView.h"
#import "CypherSymbol.h"
#import "NWAll.h"
#import "CypherSymbolsDefs.h"

@implementation SymbolView


#define PT_SIZE 64.0
#define SYMBOL_GRID 8.0
#define GRID_LENGTH 400

-(id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) {
        sym = [[CypherSymbol alloc] init];
        [sym setType:0];
        [sym setRelativeSize:1.0];
    }
    return self;
}
/*********************************************************************/
- (void)drawRect:(NSRect)rects
{
    float x1 = NSMidX([self bounds]);
    float y1 = NSMidY([self bounds]);
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor grayColor] set];
    [DRAWER drawLineWithWidth:x1 :0 :x1 :GRID_LENGTH :0.5];
    [DRAWER drawLineWithWidth:0 :y1 :GRID_LENGTH :y1 :0.5];
    [[NSColor blackColor] set];
    NSFrameRectWithWidth([self bounds], 1.0);
    
    
    [self drawSymbol: sym :x1 :y1];
}
/**********************************/
- (void) drawSymbol: (CypherSymbol *)symbol :(float)x1 :(float)y1
{
	int type = [symbol type];
	CGGlyph lString[2] = {0,0};
    if ([symbol type] < NUM_CYPHER_SYMBOLS) {
        float pSize = PT_SIZE * [symbol relativeSize];
        float offX = x1 + (pSize * CYPHER_SYMBOL_MULT * symbolXOffsets[type]);
        float offY = y1 + (pSize * CYPHER_SYMBOL_MULT * symbolYOffsets[type]);
        NSPoint drawPoint = NSMakePoint(offX, offY);
        NSFont *erhuFont = [NSFont fontWithName:@"Cypher" size: pSize * CYPHER_SYMBOL_MULT];
        lString[0] = [erhuFont glyphWithName:symbolNames[type]];
        [DRAWER placeCypherCharAt:lString :1 :drawPoint.x :drawPoint.y :erhuFont];
    }
}
/**********************************/

- (IBAction)passSymTag:(id)sender
{
    int tag = (int)[sender selectedTag];
    if (!sym) {
        sym = [[CypherSymbol alloc] init];
        [sym setType:tag];
        [sym setRelativeSize:1.0];
    }
    else {
        [sym setType:tag];
    }
    [self setNeedsDisplay:YES];
    
}
/**********************************************/
- (IBAction)setSymbolSize:(id)sender
{
    float startValue = [symbolSizeOutlet floatValue];
    float inc = 0.25;
    float newValue = startValue + (float)(inc * [sender tag]);
    if (newValue < 0.25) newValue = 0.25;
    if (newValue > 4.0) newValue = 4.0;
    [symbolSizeOutlet setFloatValue:newValue];
    [sym setRelativeSize:newValue];
    [self setNeedsDisplay:YES];
    
}

- (int)getSymbolType { return [sym type]; }
- (float)getRelativeSize { return [sym relativeSize]; }

- (void) dealloc
{
}
    
@end
