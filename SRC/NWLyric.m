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
#define DASH_OFFSET (pointSize * .25)
#define UNDERSCORE_BELOW (pointSize * .1)
#define UNDERSCORE_BELOW2 (pointSize * .05)
#define UNDERSCORE_OFFSET (pointSize * .1)
#define UNDERSCORE_OFFSET2 (pointSize * .05)
#define UNDERSCORE_DEFAULT (pointSize * .5)
#define UNDERSCORE_WIDTH (pointSize / 48)
#define INDENT_UNDERSCORE (pointSize * 1.0)
#define HALF_NOTEWIDTH (pointSize * .156)
#define DASH_DIST (pointSize * 2.0)
#define MIN_DASH_DIST (pointSize * 0.25)
#define DASH_WIDTH (pointSize * 0.1665)
#define HALF_DASH_WIDTH (pointSize * 0.08325)
#define DASH_INSET (pointSize * .65)
#define LYRIC_EXTRA (pointSize * 1.0)
/*******************************/
extern NSColor *lizColor;
@implementation NWLyric
/*******************************/
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        text = [[NSMutableString alloc] init];
        font = [CONTROLLER lyricFont];
        pointSize = [font pointSize] * 2;
        hasUnderscore = NO;
        hasDash = NO;
        underscoreTo = nil;
        dashTo = nil;
        dashToID = NO_IMAGE;
        underscoreToID = NO_IMAGE;
        hasSlur = NO;
        dashSave = 0.0;
        underscoreSave = 0.0;
    }
    return self;
}
/*******************************/
- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        if (hasSlur) [self slurText];
        if (isSelected) [DRAWER placeColouredStringAt:text : x1-(sWidth / 2) : y1 - ([font pointSize] * .1) : font : [CONTROLLER selectionColour]];
        else [DRAWER placeColouredStringAt:text : x1-(sWidth / 2) : y1 - ([font pointSize] * .1) : font : imageColor];
        if (hasDash) [self doDash];
        else if (hasUnderscore) [self doUnderscore];
        if (![[NSGraphicsContext currentContext] isDrawingToScreen])
            [score checkPreviousLyric:self];
        [self drawCP];
    }
}
/*******************************/
- (void)drawLyric
{
    [font set];
    if (hasSlur) [self slurText];
    [DRAWER placeCharAt:(char *)[text UTF8String] : x1-(sWidth / 2) : y1 : font];
    if (hasDash) [self doDash];
    [self drawCP];
}
/*******************************/
#define OPTION_SPACE 160
#define SUBSTRING_LENGTH 24
- (void)slurText
{
    int tLength = (int)[text length];
    char subString[SUBSTRING_LENGTH];
    char blank [2] = {32, 0};
    float xPos = x1 - (sWidth / 2);
    float xStart, xEnd;
    float yStart = y1 - ([font pointSize] * .2);
    register int i = 0;
    int counter = 0;
    float pSize = [font pointSize];
    float off = (pSize / 12);
    float tDep = (pSize / 8);
    unsigned char ch = 0;
    while (i < tLength) {
        ch = [text characterAtIndex:i];
        if (ch == OPTION_SPACE) {
            xStart = xPos + [CONTROLLER widthOfString:font :[NSString stringWithCString:(char *)subString encoding:NSUTF8StringEncoding]];
            xEnd = xStart + [CONTROLLER widthOfString:font :[NSString stringWithCString:(char *)blank encoding:NSUTF8StringEncoding]];
            [DRAWER PSCurve:xStart-off : yStart : (xStart+xEnd)/2 : yStart-tDep : xEnd+(off*1.5) : yStart : pSize / 18.0];
            counter = 0;
            xPos = xEnd;
        }
        else {
            subString[counter++] = ch;
            subString[counter] = 0;
        }
        i++;
    }
}
/*******************************/
- (void)doDash
{
    char dash[2] = {'-', 0};
    NSString *endash = [NSString stringWithFormat:@"%C", (unsigned short)0x2013];
	float dashWidth = ([PREFS dashLength] + 3.0) / 12.0 * [font pointSize];
	int dashType =[PREFS dashType];
    if (dashTo) {
        if (staffAssoc == [dashTo staffAssoc]) {
            [self calcDashPos:[self rightEdge] :[dashTo leftEdge]:y1];
        }
        else {
            [self calcDashPos:[self rightEdge]:[staffAssoc x2]:y1];
            if ([score onSamePage:self :dashTo]) {
                [self calcDashPos:[[dashTo staffAssoc] x1] + DASH_INSET
                                                                    :[dashTo leftEdge] :[dashTo y1]];
            }
        }
    }
    else {
		switch (dashType) {
            case HYPHEN_TYPE:
                [DRAWER placeCharAt:(char *)dash : x1 + (sWidth/2) + DASH_OFFSET : y1 : font]; break;
            case ENDASH_TYPE:
                [DRAWER placeColouredStringAt:endash : x1 + (sWidth/2) + DASH_OFFSET : y1 : font : imageColor]; break;
            case DASH_TYPE:
                [DRAWER drawRLineWithWidth:x1 + (sWidth/2) - (dashWidth / 2.0) : y1 + ([font pointSize] * .30)  : dashWidth : 0.0 : [font pointSize] / 12.0];
			}
    }
}
/*******************************/
- (void)drawEndDash
{
    [self calcDashPos:[staffAssoc x1] :[self leftEdge] :y1];
}
/*******************************/
- (void)calcDashPos:(float)start :(float)end :(float)yPos
{
    char dash[2] = {'-', 0};
    NSString *endash = [NSString stringWithFormat:@"%C", (unsigned short)0x2013];
    int numDashes,i;
    float dashSpace;
    float xDist = end - start;
	float dashWidth = ([PREFS dashLength] + 3.0) / 12.0 * [font pointSize];
	int dashType =[PREFS dashType];
    if (xDist > MIN_DASH_DIST) {
        numDashes = (int)(xDist / DASH_DIST) + 1;
        dashSpace = xDist / ((float)(numDashes + 1));
        for (i = 0 ; i < numDashes; i++) {
			switch (dashType) {
                case HYPHEN_TYPE:
                     [DRAWER placeCharAt:(char *)dash : start + (dashSpace * (i + 1)) - HALF_DASH_WIDTH : yPos : font]; break;
                 case ENDASH_TYPE:
                      [DRAWER placeColouredStringAt:endash : start + (dashSpace * (i + 1)) - HALF_DASH_WIDTH : yPos : font : imageColor]; break;
                 case DASH_TYPE:
                     [DRAWER drawRLineWithWidth:start + (dashSpace * (i + 1)) - (dashWidth / 2.0) : yPos + ([font pointSize] * .30)  : dashWidth : 0.0 : [font pointSize] / 12.0];
                     break;
            }
        }
    }
}
/*******************************/
- (void)doUnderscore
{
    float secondYPos;
    float xPos = x1 + (sWidth/2) + UNDERSCORE_OFFSET2;
    float yPos = y1 - [PREFS underscorePosition] / 24.0 * pointSize;
    Page *whichPage = [score findPageOfMeasure:measureNum];
    float verseOffset = [whichPage lyricPositionOnStaff:staffAssoc] - yPos;
    if (!underscoreTo)
        [DRAWER drawLineWithWidth:xPos : yPos : xPos + UNDERSCORE_DEFAULT : yPos : UNDERSCORE_WIDTH];
    else {
        if (staffAssoc == [underscoreTo staffAssoc]) {
            [DRAWER drawLineWithWidth:xPos : yPos : [underscoreTo x1] + HALF_NOTEWIDTH : yPos : UNDERSCORE_WIDTH];
        }
        else {
            [DRAWER drawLineWithWidth:xPos : yPos : [staffAssoc x2] : yPos : UNDERSCORE_WIDTH];
            if ([whichPage hasStaff:[underscoreTo staffAssoc]]) {
             secondYPos = [whichPage lyricPositionOnStaff:[underscoreTo staffAssoc]] - verseOffset;
  //              secondYPos = [[underscoreTo staffAssoc] y1] + verseOffset;
                    [DRAWER drawLineWithWidth:[[underscoreTo staffAssoc] x1] + INDENT_UNDERSCORE :
                                   secondYPos : [underscoreTo x1] + HALF_NOTEWIDTH : secondYPos : UNDERSCORE_WIDTH];
            }
        }
    }
}
/*******************************/
#define ENDASH 8211
- (void)setLyricText:(NSString *)theText
{
    register int i = 0;
	int dashType = [PREFS dashType];
    NSUInteger tLength;
    text = [[NSMutableString alloc] initWithString:theText];
    tLength = [text length];
    while (i < tLength) {
		if (dashType == ENDASH_TYPE && [text characterAtIndex:i] == ENDASH){
            hasDash = YES;
            [text deleteCharactersInRange:(NSRange){i,1}];
             [self calcStringWidth];
			tLength = [text length];
       }
		else if (dashType != ENDASH_TYPE && [text characterAtIndex:i] == '-') {
            hasDash = YES;
            [text deleteCharactersInRange:(NSRange){i,1}];
            [self calcStringWidth];
			tLength = [text length];
		}
        else if ([text characterAtIndex:i] == '_') {
            hasUnderscore = YES;
            [text deleteCharactersInRange:(NSRange){i,1}];
            [self calcStringWidth];
            return;
        }
        else if ([text characterAtIndex:i] == 160 || [text characterAtIndex:i] == 32) hasSlur = YES;
        i++;
    }
//    [font set];
    [self calcStringWidth];
}
/*******************************/
- (void)calcStringWidth
{
    sWidth = [CONTROLLER widthOfString:font :text];
}
/*******************************/
- (NSRect)getEraseRect
{
    float addWidth = [font pointSize] * .75;
    NSRect theRect = NSMakeRect((x1-(sWidth/2)) - addWidth, y1 - (pointSize * .2), sWidth+addWidth+addWidth, pointSize * .75);
    return theRect;
//    return NSInsetRect(theRect, pointSize * -.25, 0.0);
}
/*******************************/
- (NSRect)getImageRect
{
    NSRect theRect = NSMakeRect(x1-(sWidth/2), y1 - 2.0, sWidth, pointSize / 2);
    return theRect;
}
/*******************************/
- (BOOL)hasUnderscore
{
    return hasUnderscore;
}
/*******************************/
- (BOOL)hasDash
{
    return hasDash;
}
/*******************************/
- (void)setDashTo:(id)nextLyric
{
    dashTo = nextLyric;
}
/*******************************/
- (void)setHasDash:(BOOL)yesOrNo
{
    hasDash = yesOrNo;
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x2 = x1Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y2 = y1Pos - (verse * [score verseLeading]) ;
}
/*******************************/
- (void)setLyricVerse:(int)theVerse
{
    verse = theVerse;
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
    System *system = [score findSystemWithStaff:staffAssoc];
    if (system) {
        [self sety1:[[system lyricButtonOn:staffAssoc] yPos]];
    }
}
/*******************************/
- (float)rightEdge
{
    return x1 + (sWidth / 2);
}
/*******************************/
- (float)leftEdge
{
    return x1 - (sWidth / 2);
}
/*******************************/
- (void)setUnderscoreTo:(id)nextNote
{
    underscoreTo = nextNote;
}
/*******************************/
- (void)setHasUnderscore:(BOOL)yesOrNo
{
    hasUnderscore = yesOrNo;
}
/*******************************/
- (id)underscoreTo
{
    return underscoreTo;
}
/*******************************/
- (id)dashTo
{
    return dashTo;
}
/*******************************/
- (int) verse
{
    return verse;
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    [stream appendFormat:@"\"#X\", \"insert\", \"%@\", \";\", \";\"", text];
    return YES;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    char tBuffer[64];
    NSUInteger tLength;
    int tSize = (int)((pointSize / 2) * NW_TEXT / NA_TEXT);
    short y2Pos = (short)[CONVERTER nWYCoord:(int)y1];
    short y1Pos = y2Pos - (short)tSize;
    short x1Pos = (short)(nWXCoord(x1-(sWidth / 2)));
    short x2Pos = (short)(nWXCoord(x1 + (sWidth / 2) + LYRIC_EXTRA));
    NSUInteger length = [text length];
    for (int i = 0; i < length; ++i) {
        tBuffer[i] = [text characterAtIndex:i];
    }
    tBuffer[length] = 0;
    if (hasDash) strcat((char *)tBuffer, " - ");
    else if (hasUnderscore) strcat((char *)tBuffer, "___");
    tLength = strlen((char *)tBuffer);
    writeNWText(x1Pos,y1Pos, x2Pos, y2Pos,(short)tSize,(short)tLength,
                (short)[CONVERTER getNWFont:font],
                (short)[CONVERTER getNWFace:font], NW_LEFT_JUSTIFY, outStream);
    writeTextData(outStream, (char *)tBuffer, (int)tLength );
}
/*******************************/
- (int)onPage
{
    return onPage;
}
/*******************************/
- (void)setPageNum:(int)pNum
{
    onPage = pNum;
}
/*******************************/
- (void)setLyricFont:(NSFont *)newFont
{
    font = newFont;
    pointSize = [font pointSize] * 2.0;
}
/*******************************/
- (NSFont *)lyricFont
{
    return font;
}
/*******************************/
// this should be changed - it creates a new font constantly - when copying
- (void)setPointSize:(float)newPointSize
{
    pointSize = newPointSize;
    font = [NSFont fontWithName:[font fontName] size:pointSize / 2];
    [self calcStringWidth];
}
/*******************************/
- (NSString *)getText
{
    return text;
}
/*******************************/
- (void)rebuildDash
{
    id foundImage = nil;
    if (dashToID != NO_IMAGE) {
        foundImage = [score findNoteImageWithID:dashToID beginningAt:measureNum];
        if (foundImage) {
            dashTo = foundImage;
            hasDash = YES;
        }
    }
    if (underscoreToID != NO_IMAGE) {
        foundImage = [score findNoteImageWithID:underscoreToID
                                                         beginningAt:measureNum];
        if (foundImage) {
            underscoreTo = foundImage;
            hasUnderscore = YES;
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
- (void)calcSaveDash
{
    if (hasDash && dashTo) {
        dashSave = [[CONTROLLER editor] calcDurFrom:measureNum :beatPos
                                                                     to:[dashTo measureNum] :[dashTo beatPos] inScore:score];
    }
    else dashSave = 0.0;
}
/*******************************/
- (void)calcSaveUnderscore
{
    if (hasUnderscore && underscoreTo) {
        underscoreSave = [[CONTROLLER editor] calcDurFrom:measureNum :beatPos to:[underscoreTo measureNum] :[underscoreTo beatPos] inScore:score];
    }
    else underscoreSave = 0.0;
}
/*******************************/
- (float)underscoreSave
{
    return underscoreSave;
}
/*******************************/
- (float)dashSave
{
    return dashSave;
}

/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    int activity = [CONTROLLER activity];
    float pSize = [font pointSize];
    dashToID = (hasDash ? [dashTo imageID] : NO_IMAGE);
    underscoreToID = (hasUnderscore ? [underscoreTo imageID] : NO_IMAGE);
    if (activity == COPYING) {
        [self calcSaveDash];
        [self calcSaveUnderscore];
    }
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {  
		NSString *fName = [font fontName];  
		[aCoder encodeInt:verse forKey:@"verse"];
		[aCoder encodeInt:onPage forKey:@"onPage"];
		[aCoder encodeInt:underscoreToID forKey:@"underscoreToID"];
		[aCoder encodeBool:hasDash forKey:@"hasDash"];
		[aCoder encodeBool:hasUnderscore forKey:@"hasUnderscore"];
		[aCoder encodeFloat:sWidth forKey:@"sWidth"];
		[aCoder encodeFloat:sHeight forKey:@"sHeight"];
		[aCoder encodeObject:fName forKey:@"fName"];
		[aCoder encodeFloat:pSize forKey:@"pSize"];
		[aCoder encodeObject:text forKey:@"text"];
		[aCoder encodeBool:underscoreToID forKey:@"hasSlur"];
		[aCoder encodeFloat:dashSave forKey:@"dashSave"];
		[aCoder encodeFloat:underscoreSave forKey:@"underscoreSave"];  
	}
	else {	
   		const char *fName = [[font fontName] UTF8String];
 		[aCoder encodeValuesOfObjCTypes:"iiiiccff",&verse,&onPage,&dashToID,&underscoreToID,
			&hasDash,&hasUnderscore,&sWidth,&sHeight];
		[aCoder encodeValuesOfObjCTypes:"*f", &fName, &pSize];
		[aCoder encodeObject:text];
		[aCoder encodeValuesOfObjCTypes:"cff", &hasSlur, &dashSave, &underscoreSave];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    float pSize;
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		verse = [aDecoder decodeIntForKey:@"verse"];
		onPage = [aDecoder decodeIntForKey:@"onPage"];
		dashToID = [aDecoder decodeIntForKey:@"dashToID"];
		underscoreToID = [aDecoder decodeIntForKey:@"underscoreToID"];
		hasDash = [aDecoder decodeBoolForKey:@"hasDash"];
		hasUnderscore = [aDecoder decodeBoolForKey:@"hasUnderscore"];
		sWidth = [aDecoder decodeFloatForKey:@"sWidth"];
		sHeight = [aDecoder decodeFloatForKey:@"sHeight"];
		NSString *fName = [aDecoder decodeObjectForKey:@"fName"];
		pSize = [aDecoder decodeFloatForKey:@"pSize"];
		text = [aDecoder decodeObjectForKey:@"text"];
    	if (fName) font = [NSFont fontWithName:fName size:pSize];
    	else font = [CONTROLLER lyricFont];
		if (activity == OPENING_FILE && rVersion < 124) {
			hasSlur = NO;
			dashSave = 0.0;
			underscoreSave = 0.0;
		}
		else {
			hasSlur = [aDecoder decodeBoolForKey:@"hasSlur"];
			dashSave = [aDecoder decodeFloatForKey:@"dashSave"];
			underscoreSave = [aDecoder decodeFloatForKey:@"underscoreSave"];
		}
	}
	else {
    	const char *fName;   
		[aDecoder decodeValuesOfObjCTypes:"iiiiccff",&verse,&onPage,&dashToID,&underscoreToID,
			&hasDash,&hasUnderscore,&sWidth,&sHeight];
		[aDecoder decodeValuesOfObjCTypes:"*f", &fName, &pSize];
    	if (fName) font = [NSFont fontWithName:[NSString stringWithCString:fName encoding:NSUTF8StringEncoding] size:pSize];
   		else font = [CONTROLLER lyricFont];
		text = [aDecoder decodeObject];
		if (activity == OPENING_FILE && rVersion < 124) {
			hasSlur = NO;
			dashSave = 0.0;
			underscoreSave = 0.0;
		}
		else [aDecoder decodeValuesOfObjCTypes:"cff", &hasSlur, &dashSave, &underscoreSave];
	}
	if (!font) font = [CONTROLLER lyricFont];
    if (activity == PASTING || activity == EXACT_PASTING) {
        score = SCORE;
        onPage = [[score findPageOfMeasure:measureNum] pageNumber];
        [score addLyric:self];
    }
    return self;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setLyricVerse:verse];
    [newObj setHasDash:hasDash];
    [newObj setHasUnderscore:hasUnderscore];
    [newObj setDashTo:dashTo];
    [newObj setUnderscoreTo:underscoreTo];
//    [newObj setLyricFont:[NSFont fontWithName:[font fontName] size:[font pointSize]]];
    [newObj passFont:font];
    [newObj setSWidth:sWidth : sHeight];
    [newObj setHasSlur:hasSlur];
    [newObj setSave:dashSave :underscoreSave];
    [newObj passLyricText:[text copy]];  // take a copy of the text
}
- (void)passLyricText:(NSMutableString *)s { text = s;}
- (void)passFont:(NSFont *)f { font = f; }

/*******************************/
- (void)setHasSlur:(BOOL)yesOrNo { hasSlur = yesOrNo; }
/*******************************/
- (void)setSWidth:(float)sW :(float)sH
{
    sWidth = sW;
    sHeight = sH;
}
/*******************************/
- (void)setSave:(float)dSave :(float)uSave
{
    dashSave = dSave;
    underscoreSave = uSave;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWLyric *newObj = [[NWLyric allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
- (void)buildGuido:(NSMutableString *)stream;
{
    guidoString[0] = 0;
	if (hasDash) sprintf((char *)guidoString,"\\lyric<\"%s-\">\n", (char *)[text UTF8String]);
	else if (hasUnderscore) sprintf((char *)guidoString,"\\lyric<\"%s_\">\n", (char *)[text UTF8String]);
	else sprintf((char *)guidoString,"\\lyric<\"%s\">\n", (char *)[text UTF8String]);
    [stream appendFormat:@"%s", (char *)guidoString];
}

/*******************************/
- (float)accidentalWidth { return 0.0; }
/*******************************/
- (void)preRelease
{
#ifdef DEBUG_NA
	NSLog(@"Pre-Release Lyric\n");
#endif
	if (hasUnderscore || underscoreTo) {
		hasUnderscore = NO;
		underscoreTo = nil;
	}
	if (hasDash && dashTo) {
		hasDash = NO;
		dashTo = nil;
	}
	[score checkDashFrom:self];
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWLyric\n");
#endif	

}
/*******************************/

@end
