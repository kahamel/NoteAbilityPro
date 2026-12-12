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

/*********************************************************************/
/* One octave of a piano keyboard control. Drawing code by Doug Keislar. */
/*********************************************************************/
#import "NWAll.h"
/*********************************************************************/
enum keyRectNum {CLOW,CUP,DLOW,DUP,ELOW,EUP,FLOW,FUP,GLOW,GUP,
    ALOW,AUP,BLOW,BUP,CSH,DSH,FSH,GSH,ASH};
static int rectToKey[] = {0,0,2,2,4,4,5,5,7,7,9,9,11,11,1,3,6,8,10};
static int keyToRect[] = {0,14,2,15,4,6,16,8,17,10,18,12};
/**********************************/
@implementation PianoOctave : NSControl
/**********************************/
static NSColor *keyColor = nil;
static NSColor *middleCColor = nil;
static NSColor *highLightColor = nil;
/**********************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) {
        double viewWidth,viewHeight, viewX,viewY,
        lowerWhiteWidth, lowerWhiteHeight,
        CDEupperWidth, upperWhiteHeight ,FGABupperWidth,
        blackWidth,blackHeight, gap,
        upperWhiteY,blackY,whitePlusGap;
        if (!keyColor){
            keyColor = [NSColor colorWithCalibratedRed:.9 green:.9 blue:1.0 alpha:1.0];
            highLightColor = [NSColor colorWithCalibratedRed:1.0 green:0.4 blue:0.2 alpha:1.0];
            middleCColor = [NSColor colorWithCalibratedRed:.8 green:.8 blue:1.0 alpha:1.0];
       }
        self = [super initWithFrame:frameRect];
        viewX = [self bounds].origin.x;
        viewY = [self bounds].origin.y;
        viewWidth = [self bounds].size.width;
        viewHeight = [self bounds].size.height;
        gap = 0;
        lowerWhiteWidth = viewWidth/7 - gap;
        lowerWhiteHeight = viewHeight * .4;
        whitePlusGap = lowerWhiteWidth + gap;
        blackWidth  = lowerWhiteWidth / 1.5;
        upperWhiteY = lowerWhiteHeight;
        upperWhiteHeight = viewHeight - lowerWhiteHeight;
        blackY = upperWhiteY + gap;
        blackHeight = upperWhiteHeight - gap;
        CDEupperWidth = ((whitePlusGap*3)-gap-(blackWidth*2+gap*4))/3;
        FGABupperWidth = ((whitePlusGap*4)-gap-(blackWidth*3+gap*6))/4;
        keyRects[CLOW] = NSMakeRect(0, 0, lowerWhiteWidth, lowerWhiteHeight);
        keyRects[DLOW] = NSMakeRect(whitePlusGap, 0, lowerWhiteWidth, lowerWhiteHeight);
        keyRects[ELOW] = NSMakeRect(whitePlusGap*2.0, 0, lowerWhiteWidth, lowerWhiteHeight);
        keyRects[FLOW] = NSMakeRect(whitePlusGap*3.0, 0, lowerWhiteWidth, lowerWhiteHeight);
        keyRects[GLOW] = NSMakeRect(whitePlusGap*4.0, 0, lowerWhiteWidth, lowerWhiteHeight);
        keyRects[ALOW] = NSMakeRect(whitePlusGap*5.0, 0, lowerWhiteWidth, lowerWhiteHeight);
        keyRects[BLOW] = NSMakeRect(whitePlusGap*6.0, 0, lowerWhiteWidth, lowerWhiteHeight);
        keyRects[CUP] = NSMakeRect(0, upperWhiteY, CDEupperWidth, upperWhiteHeight);
        keyRects[CSH] = NSMakeRect(CDEupperWidth+gap, blackY, blackWidth, blackHeight);
        keyRects[DUP] = NSMakeRect(CDEupperWidth + gap *2 + blackWidth, upperWhiteY, CDEupperWidth, upperWhiteHeight);
        keyRects[DSH] = NSMakeRect(CDEupperWidth*2+gap*3+blackWidth, blackY, blackWidth, blackHeight);
        keyRects[EUP] = NSMakeRect(viewWidth*3/7-CDEupperWidth-gap, upperWhiteY, CDEupperWidth, upperWhiteHeight);
        keyRects[FUP] = NSMakeRect(whitePlusGap*3.0, upperWhiteY, FGABupperWidth, upperWhiteHeight);
        keyRects[FSH] = NSMakeRect(whitePlusGap*3.0+FGABupperWidth+
                                   gap, blackY, blackWidth, blackHeight);
        keyRects[GUP] = NSMakeRect(whitePlusGap*3.0+FGABupperWidth+
                                   gap*2+blackWidth, upperWhiteY, FGABupperWidth, upperWhiteHeight);
        keyRects[GSH] = NSMakeRect(whitePlusGap*3.0+FGABupperWidth*2+
                                   gap*3+blackWidth, blackY, blackWidth, blackHeight);
        keyRects[AUP] = NSMakeRect(viewWidth-(FGABupperWidth*2+gap*3+blackWidth), upperWhiteY, FGABupperWidth, upperWhiteHeight);
        keyRects[ASH] = NSMakeRect(viewWidth-(FGABupperWidth+gap*2+blackWidth), blackY, blackWidth, blackHeight);
        keyRects[BUP] = NSMakeRect(viewWidth-(FGABupperWidth+gap), upperWhiteY, FGABupperWidth, upperWhiteHeight);
        value = -1;
        theState = OFF;
        keyNum = 0;
        selectedKey = -1;
    }
    return self;
}

/**********************************/
- (void)drawRect:(NSRect)rects
{
	NSRect drawRect;
	register int i;
    [keyColor set];
    NSRectFillList(&keyRects[CLOW],14);
    if ([target octave] + [self tag] == 5) {
        [middleCColor set];
        NSRectFillList(&keyRects[CLOW], 2);
    }
    [[NSColor blackColor] set];

    NSRectFillList(&keyRects[CSH],5);
    for (i = 0; i < 7; i++) {
        drawRect = NSUnionRect(keyRects[i*2], keyRects[i*2+1]);
        NSFrameRectWithWidth(drawRect, 1.0);
    }

    if (selectedKey != -1) {
        [[NSColor redColor] set];
        if (selectedKey < 14) {
            NSRectFillList(&keyRects[selectedKey],2);
        }
        else {
            NSRectFill(keyRects[selectedKey]);
        }
    }
}

/**********************************/
- (void)setKey:(int)keyNumber toState:(NSInteger)state
{
    int rectNum;
//	NSRect drawRect;
    if (keyNumber < 0 || keyNumber > 11) return;
    
    if (state == 1) {
        rectNum = keyToRect[keyNumber];
        selectedKey = rectNum;
    }
    else {
        selectedKey = -1;
    }
    [self display];
}
/**********************************/
- (void)mouseDown:(NSEvent *)event
{
    int i;
    NSPoint position = [event locationInWindow];
    position = [self convertPoint:position fromView:nil];
    for (i=0; i<19; i++)
        if (NSPointInRect(position , keyRects[i])) {
            value = rectToKey[i];
            theState = ON;
            [self sendAction:action to:target];
            [self setKey:value toState:ON];
            break;
        }
}
/**********************************/
- (void)mouseUp:(NSEvent *)event
{
    theState = OFF;
    [self sendAction:action to:target];
    [self setKey:value toState:OFF];
}
/**********************************/
- (BOOL)acceptsFirstMouse:(NSEvent *)theEvent;
{
    return(YES);
}
/**********************************/
- (int)intValue
{
    return value;
}
/**********************************/
- (void)setTarget:(id)anObject
{
    target = anObject;
}
/**********************************/
- (void)setAction:(SEL)aSelector
{
    action = aSelector;
}
/**********************************/
- (NSInteger)state
{
    return theState;
}
/**********************************/
- (void)setKeyNum:(int)theKeyNum
{
    keyNum = theKeyNum;
}
/**********************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC PianoOctave\n");
#endif	
}
/**********************************/
@end


