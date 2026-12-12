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

#import <stdio.h>
#import <string.h>
#import "NWAll.h"
extern char guidoString[];
/*******************************/
/*******************************/
@implementation NWFiguredBass
/*******************************/
#define XOFF (pointSize * .15)
#define YINC (pointSize * .425)
/*******************************/
#define SHARP_OFF (pSize / 6.0)
#define FLAT_OFF (pSize / 7.5)
#define NAT_OFF (pSize / 8.0)


#define ACCD_OFF (pSize * .125)
/*******************************/
#define LEFT_OFF (pointSize / 12)
#define SINGLE_CHAR (pointSize / 3.5)
#define DOUBLE_CHAR (pointSize / 2)
#define FB_LINE_WIDTH (pointSize / 48)
#define LINE_UP (pointSize / 6)
#define LINE_DIST (pointSize * .4)
#define MIN_DASH (pointSize * .5)
#define SLASH_WIDTH (pSize * .2)
#define SLASH_HEIGHT (pSize * .7)
#define SLASH_X_OFF (pSize *.4)
#define SLASH_Y_OFF (pSize *.1)
/*******************************/
/*******************************/
- (id)init
{
    self = [super init];
    if (self) text = [[NSMutableString alloc] init];
    return self;
}
/*******************************/
static BOOL isAnAcc(char aChar)
{
    if (aChar == '#' || aChar == 'b' || aChar == 'n') return YES;
    return NO;
}
/*******************************/
static BOOL isAnFBNumber(char aChar)
{
    if (aChar >= '0' && aChar <= '9') return YES;
    return NO;
}
/*******************************/
- (int)myFBshow:(float)xPos :(float)yPos :(float)pSize :(shortStr)str :(int)wLine
{
    register int i = 0;
    if (isAnFBNumber(str[1])) {
        if (str[0] == '#') xPos -= SHARP_OFF;
        else if (str[0] == 'b') xPos -= NAT_OFF;
        else if (str[0] == 'n') xPos -= FLAT_OFF;
        else if (str[0] == '/') xPos += (pointSize * .25);
    }
    else if (isAnAcc(str[0])) xPos += ACCD_OFF;
    while (str[i] != 0) {
        [font set];
        if (str[i] == '-') [self doDashOn:wLine :str];
        else if (str[i] == '/') {
            [DRAWER drawLineWithWidth:xPos-SLASH_X_OFF :yPos-SLASH_Y_OFF :xPos + SLASH_WIDTH :yPos + SLASH_HEIGHT :FB_LINE_WIDTH];
        }
        else {
            [DRAWER FBcharAt:(int)(str[i]) :pSize :xPos :yPos :font];
            xPos += (pointSize * .25);
        }
        i++;
    }
    return 0;
}  // jon siddall (604) 662-6078

/*******************************/
- (void)doDashOn:(int)whichLine :(shortStr)str
{
    float yPos = y1 + LINE_UP - (whichLine * LINE_DIST);
    float xPos = [self rightEdgeAt:whichLine];
    if (dashTo && hasDash) {
        [DRAWER drawLineWithWidth:xPos :yPos :[dashTo leftEdgeAt:whichLine] :yPos :FB_LINE_WIDTH];
    }
    else [DRAWER drawLineWithWidth:xPos :yPos :xPos + MIN_DASH :yPos :FB_LINE_WIDTH];
}
/*******************************/
- (float)rightEdgeAt:(int)wLine
{
    shortStr *str = &(lines[wLine]);
    if ((*str)[0] == '-') return x1;
    return x1 + SINGLE_CHAR;
}
/*******************************/
- (float)leftEdgeAt:(int)wLine
{
    shortStr *str = &(lines[wLine]);
    if ((*str)[0] == 0) return x1 + LEFT_OFF;
    else if ((*str)[0] == '-') return x1 + LEFT_OFF;
    else if (isAnFBNumber((*str)[1])) {
        return x1 - DOUBLE_CHAR;
    }
    return x1 - SINGLE_CHAR;
}
/*******************************/
- (void)drawImage
{
    float xPos = x1 - XOFF;
    float yPos = y1;
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        [font set];
        if (lines[0][0]) [self myFBshow:xPos :yPos :pointSize / 2 :lines[0] :0];
        yPos -= YINC;
        if (lines[1][0]) [self myFBshow:xPos :yPos :pointSize / 2 :lines[1] :1];
        yPos -= YINC;
        if (lines[2][0]) [self myFBshow:xPos :yPos :pointSize / 2 :lines[2] :2];
        yPos -= YINC;
        if (lines[3][0]) [self myFBshow:xPos :yPos :pointSize / 2 :lines[3] :3];
        [self drawCP];
    }
}
/*******************************/
/*******************************/
- (void)setFBText:(NSString *)theText
{
    text = [[NSMutableString alloc] initWithString:theText];
    [self parseText];
}
/*******************************/
- (void)parseText
{
    register int i = 0;
    int count = 0;
    int cNum = 0;
    while (i < [text length] && count < 4) {
        if ([text characterAtIndex:i] == ',') {
            count++;
            cNum = 0;
        }
        else {
            if (cNum < 4) lines[count][cNum] = [text characterAtIndex:i];
            cNum++;
        }
        if ([text characterAtIndex:i] == '-') hasDash = YES;
        i++;
    }
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1-(pointSize*.25), y1 - (pointSize * 1.5), pointSize, pointSize * 2);
    return theRect;
}
/*******************************/
- (NSRect)getImageRect
{
    NSRect theRect = NSMakeRect(x1-(pointSize*.25), y1 - (pointSize * 1.5), pointSize, pointSize * 2);
    return theRect;
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x2 = x1Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y2 = y1Pos;
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    x1 = x2 = pos.x;
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
- (void)calcOffsets
{
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
}
/*******************************/
- (void)adjustToStaff
{
    id system = [score findSystemWithStaff:staffAssoc];
    if (system) {
        [self sety1:[[system lyricButtonOn:staffAssoc] yPos]];
    }
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
//    [stream appendString:[NSString stringWithFormat:@"%s", text]];
	return NO;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    register int i;
    char tBuffer[64];
    int tLength;
    int tSize = (int)((pointSize / 2) * NW_TEXT / NA_TEXT);
    short y2Pos = (short)[CONVERTER nWYCoord:(int)y1];
    short y1Pos = y2Pos - (short)tSize;
    short x1Pos = (short)(nWXCoord(x1-XOFF));
    short x2Pos = (short)(nWXCoord(x1 + pointSize));
    int counter = 0;
    for (i = 0; i < 4; i++) {
        if (lines[i][0]) {
            tBuffer[counter++] = lines[i][0];
            if (hasDash) strcat((char *)tBuffer, " -");
            tLength = (int)strlen((char *)tBuffer);
            writeNWText(x1Pos,y1Pos, x2Pos, y2Pos,(short)tSize,(short)tLength,
                        (short)[CONVERTER getNWFont:font],
                        (short)[CONVERTER getNWFace:font], NW_LEFT_JUSTIFY, outStream);
            writeTextData(outStream, (char *)tBuffer, tLength);
        }
        y1Pos += (short)(pointSize * .6);
    }
}
/*******************************/
- (void)setPointSize:(float)newPointSize
{
    pointSize = newPointSize;
    font = [NSFont fontWithName:[font fontName] size:pointSize / 2];
    [font set];
}
/*******************************/
- (void)rebuildDash
{
    NWImage *foundImage = nil;
    if (dashToID != NO_IMAGE) {
        foundImage = [score findNoteImageWithID:dashToID beginningAt:measureNum];
        if (foundImage) {
            dashTo = foundImage;
            hasDash = YES;
        }
    }
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
    score = theScore;
    [score addLyric:self];
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    [super encodeWithCoder:aCoder];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    if (self) {
        [self parseText];
        if ([CONTROLLER activity] == PASTING ||
            [CONTROLLER activity] == EXACT_PASTING) {
            score = SCORE;
            onPage = [[score findPageOfMeasure:measureNum] pageNumber];
            [score addLyric:self];
        }
    }
    return self;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWFiguredBass *newObj = [[NWFiguredBass allocWithZone:zone] init];
    [self copyDataTo:newObj];
    [newObj parseText];
    return newObj;
}
/*******************************/
- (void)buildGuido:(NSMutableString *)stream;
{
    guidoString[0] = 0;
//	if (hasDash) sprintf((char *)guidoString,"\\figuredBass<\"%s-\">\n", (char *)[text cString]);
//	else if (hasUnderscore) sprintf((char *)guidoString,"\\figuredBass<\"%s_\">\n", (char *)[text cString]);
	sprintf((char *)guidoString,"\\figuredBass<\"%s\">\n", (char *)[text UTF8String]);
    [stream appendFormat:@"%s", (char *)guidoString];
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWFiguredBass\n");
#endif	

}
/*******************************/
@end
