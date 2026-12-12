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
#import "ascii.h"
#import "NWTempoText.h"
/*******************************/
#define MAX_FRAME_WIDTH 1.0
#define OUTLET_WIDTH (pointSize / 3)
#define OUTLET_HEIGHT (pointSize / 24)
#define FWD_MIN_WIDTH 72.0
#define BAR_LINE_WIDTH 0.5

/*******************************/
/*******************************/

@implementation NWTempoText

/*******************************/
/*******************************/
- (id)initTextFrame:(NSRect)theFrame inView:(id)pageView
{
    self = [super initTextFrame:theFrame inView:pageView];
    if (self) {
        tempoType = TEMPO_Q;
        routineCode = TEMPO_TEXT;
        measureLink = -1;
    }
    return self;
}
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        tempoType = TEMPO_Q;
        routineCode = TEMPO_TEXT;
        measureLink = -1;
    }
    return self;
}
/*******************************/
- (void)display
{
    [text display];
}
/*******************************/
/*******************************/
- (void)drawImage
{
	if (NSIntersectsRect(imageBounds, updateRect)) {
        if ([NSGraphicsContext currentContextDrawingToScreen]) {
            if ([text superview] == inView) {
                [text display];
            }
            else {
                if ([text superview]) {
                    [text removeFromSuperviewWithoutNeedingDisplay];
                }
                [inView addSubview:text];
                [text display];
            }
            if (isGlobal && [NSGraphicsContext currentContextDrawingToScreen]) [self frameText];
            [self drawNote];
            [self drawCP];
            if (measureLink != -1) [self drawLink];
        }
    }
}
/*******************************/
- (void)drawLink
{
    [[NSColor lightGrayColor] set];
    NSPoint toPoint = [score getLinkPoint:measureLink :beatLink];
    [DRAWER PSSimpleLine:x1 :y1 :toPoint.x :toPoint.y];
}

/*******************************/
- (void)printText:(NSView *)printView
{
	if (!isAnnotation) {
		if ([text superview] == printView) {
			[text display];
		}
		else {
            [printView addSubview:text];
            [text display];
		}
		[self drawNote];
	}
}
/*******************************/
//#define OFFSET_DOT 1.5
//#define OFFSET_NO_DOT 1.25
//#define OFFSET_EQUAL 0.45
#define OFFSET_DOT 1.75
#define OFFSET_NO_DOT 1.5
#define OFFSET_EQUAL 0.35
#define EQUAL_Y 0.15
#define NOTE_Y 0.34
#define DOT_SHIFT_X 0.70
#define DOT_SHIFT_X_EXTRA 0.82

#import "fontEnums.h"

- (void)drawNote
{
    float baseSize = [lastFont pointSize];
    float xPos;
    if (tempoType % 2 == 0)
        xPos = x1 - (baseSize * OFFSET_DOT);
    else xPos = x1 - (baseSize * OFFSET_NO_DOT);
    float yPos = y1 + (baseSize * NOTE_Y);
    [DRAWER drawTempoTextNote:xPos :yPos :tempoType :baseSize];
}
/*******************************/
- (void)setPointSize:(float)pSize
{
    pointSize = pSize;
}
#define NO_ROW -1
/*******************************/
- (void)insertNewTempo  // really only necessary in the TempoText - here for safety
{
    if ([[[self text] string] length] > 1) {
        float tempoValue = [self parseString];
        if (tempoValue > 30.0 && tempoValue < 400.0) {
            measureLink = measureNum;
            beatLink = (float)lroundf(beatPos);
            if (measureLink == 0)
                [score insertNewTempo: tempoType :tempoValue :measureLink :beatLink];
            else {
                int row = [score findRowWith:measureLink :beatLink];
                if (row == NO_ROW) {
                    [score insertNewTempo: tempoType :tempoValue :measureLink :beatLink];
                }
                else {
                    [score setTempoTempo:row :tempoValue];
                }
            }
        }
    }
}
/*******************************/
- (float)parseString
{
    NSArray *array = [[[self text] string] componentsSeparatedByString:@"-"];
    if ([array  count] > 0) {
        NSCharacterSet *numbers = [[NSCharacterSet characterSetWithCharactersInString:@"0123456789."] invertedSet];
        NSString  *local = [[[array objectAtIndex:0] componentsSeparatedByCharactersInSet:numbers] componentsJoinedByString:@""];
        return [local floatValue];
    }
    return 0.0;
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
	[super linkObjects:theScore];
	[self getExtendedEraseRect];	
}
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
    if ([CONTROLLER activity] == EXPORTING_IPAD) {

        [aCoder encodeInt:tempoType forKey:@"tempoType"];
        [aCoder encodeInt:measureLink forKey:@"measureLink"];
        [aCoder encodeFloat:beatLink forKey:@"beatLink"];
    }
    else {
        [aCoder encodeValuesOfObjCTypes:"i", &tempoType];
        [aCoder encodeValuesOfObjCTypes:"i", &measureLink];
        [aCoder encodeValuesOfObjCTypes:"f", &beatLink];
    }
    
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
    if ([CONTROLLER importFromIPad] == YES) {
        if (activity == OPENING_FILE && rVersion < 306) {
            tempoType = TEMPO_Q;
        }
        else {
            tempoType = [aDecoder decodeIntForKey:@"tempoType"];
        }
        if (activity == OPENING_FILE && rVersion < 350) {
            measureLink  = measureNum;
            beatLink = (float)lroundf(beatPos);
        }
        else {
            measureLink = [aDecoder decodeIntForKey:@"measureLink"];
            beatLink = [aDecoder decodeFloatForKey:@"beatLink"];
        }
     }
    else {
        if (activity == OPENING_FILE && rVersion < 306) {
            tempoType = TEMPO_Q;
        }
        else [aDecoder decodeValuesOfObjCTypes:"i", &tempoType];
        if (activity == OPENING_FILE && rVersion < 350) {
            measureLink  = measureNum;
            beatLink = (float)lroundf(beatPos);
        }
        else {
            [aDecoder decodeValuesOfObjCTypes:"i", &measureLink];
            [aDecoder decodeValuesOfObjCTypes:"f", &beatLink];
        }
    }
    return self;
}

/*******************************/
- (void)adjustToNewPoint:(CGPoint)pos
{
    [super adjustToNewPoint:pos];
}
/*******************************/
- (void)afterMove
{
    [super afterMove];
    [score sortTempoMap:nil];
}
- (void)adjustNewText
{
    [super adjustNewText];
    [self insertNewTempo];  // the text has been pasted...
}
/*******************************/
- (void)calcOffsets
{
    [super calcOffsets];
    int oldM = measureLink;
    float oldB = beatLink;
    measureLink = measureNum;
    beatLink = (float)lroundf(beatPos);
    if (measureLink != oldM || beatLink != oldB) {
        [score adjustTempoMapFrom:oldM :oldB to:measureLink :beatLink];
    }
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setTempoType:tempoType];
    [newObj setMeasureLink:measureLink];
    [newObj setBeatLink:beatLink];
}
/*******************************/
- (void)setMeasureLink:(int)t { measureLink = t; }
- (void)setBeatLink:(float)t { beatLink = t; }
- (int)measureLink { return measureLink; }
- (float)beatLink { return beatLink; }
- (void)setTempoType:(int)t { tempoType = t; }
- (int)tempoType { return tempoType; }
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWTempoText *newObj = [[NWTempoText allocWithZone:zone] init];
    [self copyDataTo:newObj];
    
    return newObj;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = [text frame];
    theRect.origin.x -= pointSize * 1.5;
    theRect.size.width += pointSize * 1.75;
    return NSInsetRect(theRect, pointSize*-.2, pointSize * -.2);
}

/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWTempoText\n");
#endif	

}

/*******************************/

@end
