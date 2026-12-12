/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import "NWAll.h"

extern char guidoString[];
extern void buildGraphicFillerRest();
extern int drawingPage;
/*******************************/
#define CONVERTER [[score controller] converter]
#define EDITOR [[score controller] editor]
/*******************************/
/*******************************/
#define CRESC_WIDTH (pointSize / 48)
#define X_OFF (lineWidth * 2)
#define Y_OFF (lineWidth * 2)
#define MIN_HEIGHT (lineWidth * 4)
#define MIN_WIDTH (lineWidth * 4)
#define MR_WIDTH (pointSize * .25)
#define NUMBER_POS (pointSize * .5)
#define MREST_NUM_SIZE 6
#define ADD_HEIGHT (pointSize * .5)

/*******************************/
#define UPRIGHT_WIDTH (pointSize / 24)
#define UPRIGHT_OFFSET (pointSize * .25)
#define UPRIGHT_HEIGHT (pointSize * .5)
/*******************************/
/*******************************/

@implementation NWGraphics : NWImage

/*******************************/
- (id)init
{
    [super init];
    numCP = 2;
    lineType = NORMAL_LINE;
    isDotted = NO;
    forceSize = YES;
    lineColor = [[NSColor blackColor] retain];
    fillColor = [[NSColor whiteColor] retain];
	hasNiente = NO;
	isSplit = NO_SPLIT;
    return self;
}
/*******************************/
#define FILL_OFFSET (.9)
#define DFILL_OFFSET (1.75)
/*******************************/
- (void)drawImage
{
    NSRect theRect;
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        switch (routineCode) {
            case LINE:
                [self drawLine];
                break;
            case RECTANGLE:
                if (y2 > y1) theRect = NSMakeRect(x1, y1, x2 - x1, y2 - y1);
                else theRect = NSMakeRect(x1, y2, x2 - x1, y1 - y2);
                if (fillMethod == FRAME_ONLY) {
                    if (isSelected) [[[NSApp delegate] selectionColour] set];
                    else [self setLineColor];
                    NSFrameRectWithWidth(theRect , lineWidth);
                }
                    else if (fillMethod == FILL_ONLY) {
                        if (isSelected) [[[NSApp delegate] selectionColour] set];
                   	else [self setFillColor];
                        NSRectFill(NSMakeRect(x1-FILL_OFFSET, y1, (x2-x1)+DFILL_OFFSET,y2-y1));
                    }
                    else if (fillMethod == FRAME_AND_FILL) {
                         if (isSelected) [[[NSApp delegate] selectionColour] set];
                   	 else [self setFillColor];
                        NSRectFill(NSMakeRect(x1, y1, x2-x1,y2-y1));
                          if (isSelected) [[[NSApp delegate] selectionColour] set];
                   	 else [self setLineColor];
                        NSFrameRectWithWidth(theRect , lineWidth);
                    }
                    break;
            case OVAL:
                if (fillMethod == FRAME_ONLY) {
                    if (isSelected) [[[NSApp delegate] selectionColour] set];
                    else [self setLineColor];
                    PSFrameOval(x1,y1,x2-x1, y2-y1, lineWidth);
                }
                else if (fillMethod == FILL_ONLY) {
                    if (isSelected) [[[NSApp delegate] selectionColour] set];
                    else [self setFillColor];
                    PSFillOval(x1, y1, x2-x1, y2-y1);
                }
                else if (fillMethod == FRAME_AND_FILL) {
                    if (isSelected) [[[NSApp delegate] selectionColour] set];
                    else [self setFillColor];
                    PSFillOval(x1, y1, x2-x1, y2-y1);
                   if (isSelected) [[[NSApp delegate] selectionColour] set];
                    else [self setLineColor];
                    PSFrameOval(x1, y1, x2-x1, y2-y1, lineWidth);
                }
                break;
            case CRESC:
                [self drawCrescendo]; break;
            case MREST:
            case MRESTFIXED:
                PSMeasureRest(x1, y1, x2,pointSize,drawNumber,[NSApp musicFont]);
                break;
            case TRILL:
                PSTrill(x1, y1, x2, pointSize, [NSApp musicFont]); break;
            case OCTAVA:
                PSOctavaAbove(x1, y1, x2, pointSize, [NSApp musicFont]); break;
            case OCTAVAB:
                PSOctavaBelow(x1, y1, x2, pointSize, [NSApp musicFont]); break;
            case ARPEGGIO:
                PSArpeggio(x1 + xOffset, y1, y2, pointSize, [NSApp musicFont]); break;
            case SYSTEMDIVIDER:
                [self drawSystemDivider]; break;
            case BRACE:
                [self drawBrace]; break;
            case BRACEEND:
                [self drawBraceEnd]; break;
            case CBRACE:
                [self drawCBrace]; break;
            case CBRACEEND:
                [self drawCBraceEnd]; break;
        }
        if ([score cPOn]) [self drawCP];
    }
}
/*******************************/
- (void)setLineColor
{
    [lineColor set];
}
/*******************************/
- (void)setFillColor
{
    [fillColor set];
}
/*******************************/
- (void)drawBrace
{
    [NSApp setMusicFont:pointSize];
    if (y1 > y2) PSBrace(x1, y1, y2, pointSize);
    else PSBrace(x1, y2, y1, pointSize);
}
/*******************************/
- (void)drawBraceEnd
{
    [NSApp setMusicFont:pointSize];
    if (y1 > y2) PSBraceEnd(x1, y1, y2, pointSize);
    else PSBraceEnd(x1, y2, y1, pointSize);
}
/*******************************/
- (void)drawCBrace
{
    PSPianoBrace(x1,y1,x1,y2,pointSize);
}
/*******************************/
- (void)drawCBraceEnd
{
    PSReversePianoBrace(x1,y1,x1,y2,pointSize);
}
/*******************************/
- (void)drawSystemDivider
{
    PSSystemDivider(x1, y1, x2, pointSize);
}
/*******************************/
- (void)drawLine
{
    if (isSelected) [[[NSApp delegate] selectionColour] set];
    else [self setLineColor];
    if (dashLineType == DASH1) PSSetDotted(pointSize);
    else if (dashLineType == DASH2) PSSetDotted(pointSize/2);
    else if (dashLineType == DASH3) PSSetDotted(pointSize*2);
    switch(lineType) {
        case NORMAL_LINE:
            drawLineWithWidth(x1, y1, x2, y2, lineWidth); break;
        case ARROW:
            PSArrowLine(x1, y1, x2, y2, pointSize, lineWidth); break;
        case DOUBLE_ARROW:
            PSDoubleArrowLine(x1, y1, x2, y2, pointSize, lineWidth); break;
        case BRACKET_SINGLE:
            PSBracketSingle(x1, y1, x2, y2, pointSize, lineWidth); break;
        case BRACKET_ABOVE:
            PSBracketAbove(x1, y1, x2, y2, pointSize, lineWidth); break;
        case BRACKET_BELOW:
            PSBracketBelow(x1, y1, x2, y2, pointSize, lineWidth); break;
        case TUPLET_ABOVE:
            PSTupletAbove(x1, y1, x2, y2, pointSize, lineWidth); break;
        case TUPLET_BELOW:
            PSTupletBelow(x1, y1, x2, y2, pointSize, lineWidth); break;
        case GLISS_LINE:
            PSGliss(x1, y1, x2, y2, pointSize, [NSApp musicFont]); break;
        case PED_DOWN_UP:
            PSPianoDownUp(x1, y1, x2, y2, pointSize, lineWidth); break;
        case PED_START:
            PSPianoStart(x1, y1, x2, y2, pointSize, lineWidth); break;
        case PED_END:
            PSPianoEnd(x1, y1, x2, y2, pointSize, lineWidth); break;
        case FIRST_END:
            PSFirstEnding(x1, y1, x2, pointSize,lineWidth); break;
        case SECOND_END:
            PSSecondEnding(x1, y1, x2, pointSize, lineWidth); break;
        case NO_END:
            PSNoEnding(x1, y1, x2, pointSize, lineWidth); break;
        case BRACKET_SINGLE_UP:
            PSBracketSingleUp(x1, y1, x2, y2, pointSize, lineWidth); break;
        case EVAN_ABOVE:
            PSEvanAbove(x1, y1, x2, y2, pointSize, lineWidth); break;
        case GLISS_ARROW:
            PSGlissArrow(x1, y1, x2, y2, pointSize, [NSApp musicFont]); break;
        case EVAN_BELOW:
            PSEvanBelow(x1, y1, x2, y2, pointSize, lineWidth); break;
        case OTHER_END:
            PSOtherEnding(x1, y1, x2, pointSize, lineWidth); break;
		case EIGHT_ABOVE:
			PSOctavaAbove(x1, y1, x2, pointSize, [NSApp musicFont]); break;
		case EIGHT_BELOW:
			PSOctavaBelow(x1, y1, x2, pointSize, [NSApp musicFont]); break;
		case FIFTEEN_ABOVE:
			PSFifteenAbove(x1, y1, x2, pointSize, [NSApp musicFont]); break;
		case FIFTEEN_BELOW:
			PSFifteenBelow(x1, y1, x2, pointSize, [NSApp musicFont]); break;			
    }
    if (dashLineType == DASH1) PSSetSolid(pointSize);
    else if (dashLineType == DASH2) PSSetSolid(pointSize/2);
    else if (dashLineType == DASH3) PSSetSolid(pointSize*2);
}
/*******************************/
- (void)setNumber:(int)theNumber
{
    drawNumber = theNumber;
}
/*******************************/
- (void)setLineWidth:(float)lWidth
{
    lineWidth = lWidth;
}
/*******************************/
- (void)setLineColor:(NSColor *)color
{
    if (lineColor) [lineColor release];
    lineColor = [[color copyWithZone:[self zone]] retain];  // retain removed
}
/*******************************/
- (void)setFillColor:(NSColor *)color
{
    if (fillColor) [fillColor release];
    fillColor = [[color copyWithZone:[self zone]] retain];  // retain removed
}
/*******************************/
- (NSColor *)fillColor
{
    return fillColor;
}
/*******************************/
- (NSColor *)lineColor
{
    return lineColor;
}
/*******************************/
- (void)setFillGray:(float)gScale
{
    fillGray = gScale;
}
/*******************************/
- (void)setLineGray:(float)gScale
{
    lineGray = gScale;
}
/*******************************/
- (void)setFillMethod:(int)fMethod
{
    fillMethod = fMethod;
}
/*******************************/
- (int)fillMethod
{
    return fillMethod;
}
/*******************************/
- (float)lineWidth
{
    return lineWidth;
}
/*******************************/
- (float)fillGray
{
    return fillGray;
}
/*******************************/
- (float)lineGray
{
    return lineGray;
}
/*******************************/
- (void)setMeasureNum2:(int)mNum2
{
    measureNum2 = mNum2;
}
/*******************************/
- (void)setBeatPos2:(float)bPos2
{
    beatPos2 = bPos2;
}
/*******************************/
- (int)measureNum2
{
    return measureNum2;
}
/*******************************/
- (float)beatPos2
{
    return beatPos2;
}
/*******************************/
- (void)countSteps2
{
	if ([self isSplitCresc])
		steps2 = iRound((y2-[staffAssoc2 y1]) / ([staffAssoc2 pointSize]/ 8));
	else steps2 = iRound((y2-[staffAssoc y1]) / ([staffAssoc pointSize]/ 8));
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect;
	float width, startY;
    switch(routineCode) {
        case LINE:
        case OVAL:
        case RECTANGLE:
            if (x2 > x1) {
                if (y2 > y1)
                    theRect = NSMakeRect(x1, y1, x2 - x1, y2 - y1);
                else theRect = NSMakeRect(x1, y2, x2 - x1, y1 - y2);
            }
            else {
                if (y2 > y1)
                    theRect = NSMakeRect(x2, y1, x1 - x2, y2 - y1);
                else theRect = NSMakeRect(x2, y2, x1 - x2, y1 - y2);
            }			
            break;
        case TRILL:
            theRect = NSMakeRect(x1, y1-5.0, (x2-x1)+(pointSize * .5), 10.0); break;
        case OCTAVA:
        case OCTAVAB:
        case MREST:
        case MRESTFIXED:
            theRect = NSMakeRect(x1, y1-5.0, x2-x1, 10.0); break;
        case SYSTEMDIVIDER:
            theRect = NSMakeRect(x1, y1-12.0, x2-x1, 24.0); break;
        case ARPEGGIO:
        case BRACE:
        case BRACEEND:
        case CBRACE:
        case CBRACEEND:
            if (y2 > y1)
                theRect = NSMakeRect(x1-5.0, y1, 10.0, y2-y1);
            else
                theRect = NSMakeRect(x1-5.0, y2, 10.0, y1-y2);
            break;
        case CRESC:
			if (isSplit == SPLIT_CRESC && staffAssoc2) {
				width =  khAbs(steps2 - steps) * [staffAssoc staffSpace];
				startY = (steps * [staffAssoc2 staffSpace]) - width;
				if ([score findPageOfMeasure:measureNum] != [score findPageOfMeasure:measureNum2]) {
					theRect = NSMakeRect([staffAssoc x1], [staffAssoc y1] + startY, 
						[staffAssoc2 x2] - [staffAssoc x1], y2 - ([staffAssoc y1] + startY) + (width * 2));			
				}
				else {
					theRect = NSMakeRect([staffAssoc2 x1], [staffAssoc2 y1] + startY, 
						[staffAssoc x2] - [staffAssoc2 x1], y1 - ([staffAssoc2 y1] + startY) + (width * 2));
				}
			}
			else if (isSplit == SPLIT_DECRESC && staffAssoc2) {
				width =  khAbs(steps2 - steps) * [staffAssoc staffSpace];
				startY = (steps * [staffAssoc staffSpace]) - width;
				if ([score findPageOfMeasure:measureNum] != [score findPageOfMeasure:measureNum2]) {
					theRect = NSMakeRect([staffAssoc x1], [staffAssoc2 y1] + startY, 
										 [staffAssoc2 x2] - [staffAssoc x1], y1 - ([staffAssoc2 y1] + startY) + (width * 2));
				}
				else {
					theRect = NSMakeRect([staffAssoc x1], [staffAssoc y1] + startY, 
							[staffAssoc2 x2] - [staffAssoc x1], y2 - ([staffAssoc y1] + startY) + (width * 2));
				}
			}
			else {
            if (x2 > x1) {
					if (y2 > y1) theRect = NSMakeRect(x1, y1 - (y2-y1), x2-x1, (y2-y1) * 2);
					else theRect = NSMakeRect(x1, y2, x2-x1, (y1-y2) * 2);
				}
				else {
					if (y2 > y1) theRect = NSMakeRect(x2, y1 - (y2-y1), x1-x2, (y2-y1) * 2);
					else theRect = NSMakeRect(x2, y2, x1-x2, (y1-y2) * 2);
				}
			}
            break;
    }
	return NSInsetRect(theRect, (pointSize * -0.5), (pointSize * -0.5));
}

/*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
	if ([self isSplitCresc]) {
		[self sety2:[staffAssoc2 y1] + (steps2 * [staffAssoc2 staffSpace])];
	}
	else [self sety2:[staffAssoc y1] + (steps2 * [staffAssoc staffSpace])];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
    [self setx1:pos.x];
    [self sety1:pos.y];
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    [self setx2: pos.x];
    [self sety2: pos.y];
	if ([self isSplitCresc]) [self calcOffsets2];
}
/*******************************/
- (void)adjustToSpine
{
    float width = x2 - x1;
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    if ((routineCode == OVAL || routineCode == RECTANGLE) && forceSize)
        [self forceWidth:width];
    else [self setX2FromBeatPos];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)setX1FromSpine
{
    float width = x2 - x1;
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    x2 = x1 + width;
}
/*******************************/
- (void)forceX2
{
    float width = x2 - x1;
    MSpine *spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    x2 = x1 + width;
    [self setBeatPosFromX2];
}
/*******************************/
- (void)forceWidth:(float)fWidth  /* with rectangle or oval - keep the width */
{
    x2 = x1 + fWidth;
    [self setBeatPosFromX2];
}
/*******************************/
- (void)setForceSize:(BOOL)yesOrNo;
{
    forceSize = yesOrNo;
}
/*******************************/
- (BOOL)forceSize
{
    return forceSize;
}
/*******************************/
- (float)savedWidth
{
    return savedWidth;
}
/*******************************/
- (void)setX2FromBeatPos
{
    MSpine *spine2 = [score spineFromMeasure:measureNum2];
	if ([self isSplitCresc]) {
		[self setx2:[spine2 getBeatPos:[self beatPos2]] + [staffAssoc2 x1]];
	}	
	else [self setx2:[spine2 getBeatPos:[self beatPos2]] + [staffAssoc x1]];
    [score checkSecondPoint:self];
}
/*******************************/
- (void)setBeatPosFromX2
{
    measureNum2 = [score findMeasureFromCoords:x2 :y2];
    beatPos2 = [score getBeatPosFromX:x2 inMeasure:measureNum2];
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
- (void)calcOffsets
{
	int gNum1, gNum2;
	gNum1 = [staffAssoc gStaffNum];
    [score checkInSameMeasure:self];
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
#ifdef SMART_CRESC
	if ([self isSplitCresc]) {
//		[self setStaffAssocOnly:[score closestStaffAbove:y1]];
		gNum2 = [staffAssoc gStaffNum];
		if (gNum1 != gNum2) {
            staffAssoc2 = [[score findSystemFromMeasure:measureNum2] findGlobalStaff:gNum2];
		}
	}
	else {
		if (routineCode == CRESC) [self setStaffAssoc:[score closestStaffAbove:y1]];
		else [self setStaffAssoc:[score closestStaff:y1]];	
	}
#else
	if (routineCode == CRESC) [self setStaffAssoc:[score closestStaffAbove:y1]];
	else [self setStaffAssoc:[score closestStaff:y1]];	
#endif
    [self countSteps];
	[self calcOffsets2];
}
/*******************************/
- (void)calcOffsets2
{
	if ([self isSplitCresc]) {
		measureNum2 = [score findMeasureSameSystemFromCoords:measureNum2 :x2 :y2];
	}
    else measureNum2 = [score findMeasureFromCoords:x2 :y2];
    beatPos2 = [score getBeatPosFromX:x2 inMeasure:measureNum2];
    [self countSteps2];
    if (routineCode == MREST) [self countMeasures];
}
/*******************************/
- (void)transposeSteps:(int)newSteps
{
    steps += newSteps;
    steps2 += newSteps;
    [self setY1FromSteps:steps];
    [self setY2FromSteps:steps2];
}
/*******************************/
- (void)setY2FromSteps:(int)theSteps
{
	if ([self isSplitCresc]) 
		 y2 = (theSteps * [staffAssoc2 staffSpace]) + [staffAssoc2 y1];
	else  y2 = (theSteps * [staffAssoc staffSpace]) + [staffAssoc y1];
}
/*******************************/
- (void)countMeasures
{
    drawNumber = (measureNum2 - measureNum) + 1;
}
/*******************************/
- (void)setx1:(float)xPos
{
    x1 = xPos;
    if (routineCode == ARPEGGIO || routineCode == BRACE ||
        routineCode == BRACEEND || routineCode == CBRACE ||
        routineCode == CBRACEEND) {
        if (![self gotSecondCP]) x2 = xPos;
    }
    else if (routineCode != CRESC && routineCode != LINE) {
        if (x1 > x2 && x2 != 0.0) [self swapX];
    }
}
/*******************************/
- (void)setx2:(float)xPos
{
    x2 = xPos;
    if (routineCode == ARPEGGIO || routineCode == BRACE ||
        routineCode == BRACEEND || routineCode == CBRACE ||
        routineCode == CBRACEEND) {
        if (![self gotFirstCP]) x1 = xPos;
    }
}
/*******************************/
- (void)setCoords:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos
{
    x1 = x1Pos;
    x2 = x2Pos;
    y1 = y1Pos;
    y2 = y2Pos;
}
/*******************************/
- (void)sety1:(float)yPos
{
    float dif = yPos - y1;
    if (routineCode == TRILL || routineCode == MREST || routineCode == MRESTFIXED ||
        routineCode == OCTAVA || routineCode == OCTAVAB ||
        routineCode == SYSTEMDIVIDER ||
		(routineCode == LINE && lineType >= EIGHT_ABOVE)) {
        y1 = y2 = yPos;
    }
    else if (routineCode == CRESC) {
        y1 = yPos;
        if (![self gotSecondCP]) y2 = y2 + dif;
    }
    else y1 = yPos;
}
/*******************************/
- (void)sety2:(float)yPos
{
    if (routineCode == TRILL || routineCode == MREST || routineCode == MRESTFIXED ||
        routineCode == OCTAVA || routineCode == OCTAVAB ||
        routineCode == SYSTEMDIVIDER ||
		(routineCode == LINE && lineType >= EIGHT_ABOVE)) {
        if (![self gotFirstCP]) y1 = y2 = yPos;
    }
    else y2 = yPos;
}
/*******************************/
- (void)setIsDottedLine:(int)dashType
{
    dashLineType = dashType;
}
/*******************************/
- (int)dashLineType
{
    return dashLineType;
}
/*******************************/
- (BOOL)isDottedLine;
{
    return isDotted;
}
/*******************************/
- (void)setDeltaBeat2:(float)dBeat
{
    deltaBeat2 = dBeat;
    savedWidth = x2 - x1;
}
/*******************************/
- (float)getDeltaBeat2
{
    return deltaBeat2;
}
/*******************************/
- (void)swapX
{
    float temp = x1;
    x1 = x2;
    x2 = temp;
}
/*******************************/
- (void)setTheLineType:(int)lType;
{
    lineType = lType;
}
/*******************************/
- (int)lineType
{
    return lineType;
}
/*******************************/
- (float)endBeatPos
{
    return beatPos2;
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
    float sTempo = ([[score controller] useScoreTempo] ?
                    [score scoreTempo] : SECONDS);
    float dBeat = [[[score controller] editor] calcDeltaBeat:self];
    float fSec = (dBeat * (SECONDS / sTempo));
    int mSec = (int)(fSec * MSEC);
    BOOL mSecTime = [[[score controller] qlistTimeOutlet] selectedTag];
    guidoString[0] = 0;
    switch (routineCode) {
        case LINE:
            if (mSecTime) sprintf((char *)guidoString, "graphic 0 %d;\n", mSec);
            else sprintf((char *)guidoString, "graphic 0 %f;\n", fSec);
            break;
        case OVAL:
            if (mSecTime) sprintf((char *)guidoString, "graphic 1 %d;\n", mSec);
            else sprintf((char *)guidoString, "graphic 1 %f;\n", fSec);
            break;
        case RECTANGLE:
            if (mSecTime) sprintf((char *)guidoString, "graphic 2 %d;\n", mSec);
            else sprintf((char *)guidoString, "graphic 2 %f;\n", fSec);
            break;
        case CRESC:
            if (x2 > x1) {
                if (mSecTime)sprintf((char *)guidoString, "cresc %d;\n", mSec);
                else sprintf((char *)guidoString, "cresc %f;\n", fSec);
            }
            /* else {
            if (mSecTime)sprintf((char *)guidoString, "decresc %d;\n", mSec);
            else sprintf((char *)guidoString, "decresc %f;\n", fSec);
            } */
            break;
        case TRILL:
            if (mSecTime) sprintf((char *)guidoString, "longsymbol 0 %d;\n", mSec);
            else sprintf((char *)guidoString, "longsymbol 0 %f;\n", fSec);
            break;
        case OCTAVA:
            if (mSecTime)sprintf((char *)guidoString, "longsymbol 1 %d;\n", mSec);
            else sprintf((char *)guidoString, "longsymbol 1 %f;\n", fSec);
            break;
        case OCTAVAB:
            if (mSecTime) sprintf((char *)guidoString, "longsymbol 2 %d;\n", mSec);
            else sprintf((char *)guidoString, "longsymbol 2 %f;\n", fSec);
            break;
        case MREST:
        case MRESTFIXED:
            if (mSecTime)sprintf((char *)guidoString, "longsymbol 3 %d;\n", mSec);
            else sprintf((char *)guidoString, "longsymbol 3 %f;\n", fSec);
            break;
        case ARPEGGIO:
            sprintf((char *)guidoString, "symbol 40;\n"); break;
        default: break;
    }
    [stream appendFormat:@"%s", (char *)guidoString];
	return YES;
}
/*******************************/

- (void)writeNWImage
{
    short x1Pos = (short)(nWXCoord((int)x1));
    short y1Pos = (short)([CONVERTER nWYCoord:(int)y1]);
    short x2Pos = (short)(nWXCoord((int)x2));
    short y2Pos = (short)([CONVERTER nWYCoord:(int)y2]);
    short height = (x2Pos - x1Pos) / 4;
    switch(routineCode) {
        case LINE: writeNWLine(x1Pos,y1Pos,x2Pos,y2Pos,(short)(int)lineWidth);
            break;
        case OVAL: writeNWOval(x1Pos,y2Pos,x2Pos,y1Pos,(short)(int)lineWidth);
            break;
        case RECTANGLE: writeNWRect(x1Pos,y2Pos,x2Pos,y1Pos,
                                    (short)(int)lineWidth); break;
        case CRESC: writeNWCrescendo(x1Pos,y1Pos,x2Pos,y2Pos); break;
        case TRILL: writeNWTrill(x1Pos,y1Pos,x2Pos); break;
        case OCTAVA: writeNWOctaveAbove(x1Pos,y1Pos,x2Pos); break;
        case OCTAVAB: writeNWOctaveBelow(x1Pos,y1Pos,x2Pos); break;
        case ARPEGGIO: writeNWArpeggio(x1Pos,y2Pos,y1Pos); break;
        case MREST: 
        case MRESTFIXED: writeNWMeasuresRest(x1Pos,y1Pos,x2Pos,(short)drawNumber); break;
        case CBRACE: writeNWCurlyBrace(x1Pos, y1Pos, y2Pos); break;
        case BRACE: writeNWStraightBrace(x1Pos, y1Pos, y2Pos); break;
        case SYSTEMDIVIDER: writeNWSingleBeam(x1Pos, y1Pos-height,
                                              x2Pos, y2Pos+height, 2, 1); break;
    }
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    int activity = [[NSApp delegate] activity];
    [super encodeWithCoder:aCoder];
    [aCoder encodeValuesOfObjCTypes:"fffffiiiiicc", &lineWidth, &lineGray, &fillGray,
        &beatPos2, &deltaBeat2, &fillMethod, &measureNum2, &steps2,
        &drawNumber, &lineType, &isDotted, &forceSize];
    if (isADrawGraphic(routineCode)) {
        [aCoder encodeObject:lineColor];
        [aCoder encodeObject:fillColor];
    }
	[aCoder encodeValueOfObjCType:"i" at:&dashLineType]; // version 204
	[aCoder encodeValueOfObjCType:"c" at:&hasNiente]; // version 204
#ifdef SMART_CRESC
	[aCoder encodeValueOfObjCType:"i" at:&isSplit];
#endif		
    if (activity == COPYING || activity == EXTRACTING) {
        [aCoder encodeValueOfObjCType:"f" at:&savedWidth];
    }
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    NSColor *color;
    int activity = [[NSApp delegate] activity];
    int rVersion = [[NSApp delegate] readVersion];
    [super initWithCoder:aDecoder];
    if (activity == OPENING_FILE && rVersion <= 51) {
        [aDecoder decodeValuesOfObjCTypes:"fffffiiii", &lineWidth, &lineGray, &fillGray,
            &beatPos2, &deltaBeat2, &fillMethod, &measureNum2, &steps2, &drawNumber];
        lineType = 0;
        isDotted = NO;
        forceSize = YES;
    }
    else if (activity == OPENING_FILE && rVersion <= 55) {
        [aDecoder decodeValuesOfObjCTypes:"fffffiiiii", &lineWidth, &lineGray, &fillGray,
            &beatPos2, &deltaBeat2, &fillMethod, &measureNum2, &steps2, &drawNumber,
            &lineType];
        isDotted = NO;
        forceSize = YES;
    }
    else if (activity == OPENING_FILE && rVersion <= 64) {
        [aDecoder decodeValuesOfObjCTypes:"fffffiiiiic", &lineWidth, &lineGray, &fillGray,
            &beatPos2, &deltaBeat2, &fillMethod, &measureNum2, &steps2, &drawNumber,
            &lineType, &isDotted];
        forceSize = YES;
    }
    else if (activity == OPENING_FILE && rVersion <= 80) {
        [aDecoder decodeValuesOfObjCTypes:"fffffiiiiic", &lineWidth, &lineGray, &fillGray,
            &beatPos2, &deltaBeat2, &fillMethod, &measureNum2, &steps2, &drawNumber,
            &lineType, &isDotted];
        forceSize = YES;
    }
    else {
        [aDecoder decodeValuesOfObjCTypes:"fffffiiiiicc", &lineWidth, &lineGray, &fillGray,
            &beatPos2, &deltaBeat2, &fillMethod, &measureNum2, &steps2, &drawNumber,
            &lineType, &isDotted, &forceSize];
    }
    if (isADrawGraphic(routineCode)) {
        if (activity == OPENING_FILE && rVersion <= 118) {
            color = [NSColor colorWithCalibratedWhite:lineGray alpha:1.0];
            [self setLineColor:color];
            color = [NSColor colorWithCalibratedWhite:fillGray alpha:1.0];
            [self setFillColor:color];
        }
        else {
            lineColor = [[aDecoder decodeObject] retain];
            fillColor = [[aDecoder decodeObject] retain];
        }
    }
	if (activity == OPENING_FILE && rVersion < 204) dashLineType = isDotted;
	else [aDecoder decodeValueOfObjCType:"i" at:&dashLineType];
	if (activity == OPENING_FILE && rVersion < 206) hasNiente = NO;
	else [aDecoder decodeValueOfObjCType:"c" at:&hasNiente];
#ifdef SMART_CRESC
    if (activity == OPENING_FILE && rVersion < 238) {
		isSplit = NO_SPLIT;
		staffAssoc2 = nil;
	}
	else {
		[aDecoder decodeValueOfObjCType:"i" at:&isSplit];
		staffAssoc2 = nil;
	}
#endif
    if (activity == PASTING || activity == EXACT_PASTING) {
        [aDecoder decodeValueOfObjCType:"f" at:&savedWidth];
    }
    return self;
}
/*******************************/
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setBeatPos2:beatPos2];
    [newObj setMeasureNum2:measureNum2];
    [newObj setSteps2:steps2];
    [newObj setDeltaBeat2:deltaBeat2];
    [newObj setNumber:drawNumber];
    [newObj setLineWidth:lineWidth];
    [newObj setLineGray:lineGray];
    [newObj setFillGray:fillGray];
    [newObj setSavedWidth:savedWidth];
    [newObj setFillMethod:fillMethod];
    [newObj setIsDottedLine:dashLineType];  // altered from isDotted (to support multiple dash line types
    [newObj setForceSize:forceSize];
    [newObj setLineColor:lineColor];
    [newObj setFillColor:fillColor];
	[newObj setHasNiente:hasNiente];
#ifdef SMART_CRESC
	[newObj setIsSplit:isSplit];
	[newObj setStaffAssoc2:staffAssoc2];
#endif
}
/*******************************/
- (void)setSteps2:(int)s2 { steps2 = s2; }
/*******************************/
- (void)setSavedWidth:(float)sw { savedWidth = sw; }
/*******************************/
- (void)setIsDotted:(BOOL)yesOrNo { isDotted = yesOrNo; }
/*******************************/

- (id)copyWithZone:(NSZone *)zone
{
    NWGraphics *newObj = [[NWGraphics allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)buildGuido:(NSMutableString * )stream
{
    float dBeat;
    if (routineCode == CRESC) {
        dBeat = [EDITOR calcDeltaBeat:self];
        if (dBeat > 0.0) {
            sprintf((char *)guidoString,"\\crescBegin <dy=\"%dhs\", height=\"%dhs\"> ", steps, steps2-steps);
            [stream appendFormat:@"%s", (char *)guidoString];
            buildGraphicFillerRest(stream, dBeat);
            sprintf((char *)guidoString,"\\crescEnd ");
            [stream appendFormat:@"%s", (char *)guidoString];
        }
    }
}
/*******************************/
- (void)buildGuidoStart:(NSMutableString *)stream :(int)tagCounter
{
    if (routineCode == CRESC) {
        if (x2 > x1) sprintf((char *)guidoString,"\\crescBegin:%d<dy=\"%dhs\", height=\"%dhs\"> ", tagCounter, steps, steps2-steps);
        else sprintf((char *)guidoString,"\\dimEnd:%d ", tagCounter);
        [stream appendFormat:@"%s", (char *)guidoString];
    }
}
/*******************************/
- (void)buildGuidoEnd:(NSMutableString * )stream :(int)tagCounter
{
    if (routineCode == CRESC) {
        if (x2 > x1) sprintf((char *)guidoString,"\\crescEnd:%d ", tagCounter);
        else sprintf((char *)guidoString,"\\dimBegin:%d<dy=\"%dhs\", height=\"%dhs\"> ", tagCounter, steps, steps2-steps);
        [stream appendFormat:@"%s", (char *)guidoString];
    }
}
/*******************************/
- (void)setHasNiente:(BOOL)yesOrNo
{
	hasNiente = yesOrNo;
}
/*******************************/
/*******************************/
/*******************************/
/*******************************/
- (void)drawCrescendo
{
#ifdef SMART_CRESC
	if (measureNum2 > measureNum) {
		if ([self crossesSystemCres]) {
			[self drawSplitCresc];
			return;
		}
	}
	else if (measureNum > measureNum2) {
		if ([self crossesSystemCres]) {
			[self drawSplitDecresc];
			return;
		}
	}
#endif
	if (hasNiente) PSDrawCrescNiente(x1, y1, x2, y2, pointSize);
	else PSDrawCresc(x1, y1, x2, y2, pointSize);
}	
/***************************/
- (void)afterUndo
{
//	[self  SecondSystem];
}
/***************************/
#ifdef SMART_CRESC
/***************************/
- (void)drawSplitDecresc
{
	MSpine *mSpine;
	Editor *editor = [[score controller] editor];
	float xStart = x1;
	float yStart = y1;
	float xEnd = x2;
	float yEnd = y2;
	float yMid;
	int stepDif;
	float endSteps;
	float totalDur, partialDur; // CHECK < and >
	System *system = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];
	if (system != system2) {
		mSpine = [[system systemSpine] objectAtIndex:0];
		xEnd = [mSpine startMeasure];
		stepDif = steps2 - steps;
		totalDur = [editor calcDurFrom:measureNum :beatPos 
									to:measureNum2 :beatPos2 inScore:score];
		partialDur = [editor calcDurFrom:measureNum :beatPos 
									  to:[mSpine measureNum] :0.0 inScore:score];
		if (totalDur == partialDur) {
			if (stepDif > 1 ) endSteps = steps2 - 1;
			else if (stepDif < -1) endSteps = steps2 + 1;
			else endSteps = steps2;
		}
		else  {
			endSteps = steps + (stepDif * (partialDur/totalDur));
		}
		yEnd = [staffAssoc y1] + (endSteps * [staffAssoc staffSpace]);
		if ([score measure:measureNum isOnPage:drawingPage]) {
			if (hasNiente) PSDrawCrescNiente(xStart, yStart, xEnd, yEnd, pointSize);			
			else PSDrawCresc(xStart, yStart, xEnd, yEnd, pointSize);
		}
		xStart = [[[[system2 systemSpine] lastObject] barline] x1];
		xEnd = x2;
		yMid = [staffAssoc2 y1] + [staffAssoc2 staffSpace] * steps;
		yStart = [staffAssoc2 y1] + ([staffAssoc2 staffSpace] * endSteps);
		yEnd = [staffAssoc2 y1] + ([staffAssoc2 staffSpace] * steps2);
		if ([score measure:measureNum2 isOnPage:drawingPage]) {
			PSDrawHalfCresc(xStart, yStart, yMid, xEnd, yEnd, pointSize);
		}
	}	
}
/***************************/
- (void)drawSplitCresc
{
	MSpine *mSpine;
	Editor *editor = [[score controller] editor];
	float xStart = x1;
	float yStart = y1;
	float xEnd = x2;
	float yEnd = y2;
	float yMid;
	int stepDif;
	float endSteps;
	float totalDur, partialDur; // CHECK < and >
	System *system = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];
	if (system != system2) {
		mSpine = [[system systemSpine] lastObject];
		xEnd = [[mSpine barline] x1];
		stepDif = steps2 - steps;
		totalDur = [editor calcDurFrom:measureNum :beatPos 
									to:measureNum2 :beatPos2 inScore:score];
		partialDur = [editor calcDurFrom:measureNum :beatPos 
									  to:[mSpine measureNum] :(float)[mSpine numBeats] inScore:score];
		if (totalDur == partialDur) {
			if (stepDif > 1 ) endSteps = steps2 - 1;
			else if (stepDif < -1) endSteps = steps2 + 1;
			else endSteps = steps2;
		}
		else  {
			endSteps = steps + (stepDif * (partialDur/totalDur));
		}
		yEnd = [staffAssoc y1] + (endSteps * [staffAssoc staffSpace]);
		if ([score measure:measureNum isOnPage:drawingPage]) {
			if (hasNiente) PSDrawCrescNiente(xStart, yStart, xEnd, yEnd, pointSize);			
			PSDrawCresc(xStart, yStart, xEnd, yEnd, pointSize);
		}
		xStart = [[[system2 systemSpine] objectAtIndex:0] startMeasure];
		xEnd = x2;
		yMid = [staffAssoc2 y1] + [staffAssoc2 staffSpace] * steps;
		yStart = [staffAssoc2 y1] + ([staffAssoc2 staffSpace] * endSteps);
		yEnd = [staffAssoc2 y1] + ([staffAssoc2 staffSpace] * steps2);
		if ([score measure:measureNum2 isOnPage:drawingPage]) {
			PSDrawHalfCresc(xStart, yStart, yMid, xEnd, yEnd, pointSize);
		}
	}
}
/***************************/
- (void)checkSecondSystem
{
	System *system1 = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];
    int gStaff = [staffAssoc gStaffNum];
    if (system1 != system2) {
        if (measureNum2 > measureNum) {
			isSplit = SPLIT_CRESC;
            staffAssoc2 = [system2 findGlobalStaff:gStaff];
			[self setSplitCrescCoords];
        }
        else {
            staffAssoc2 = [system2 findGlobalStaff:gStaff];
			isSplit = SPLIT_DECRESC;
			[self setSplitCrescCoords];
        }
    }
	else {
		staffAssoc2 = staffAssoc;
		isSplit = NO_SPLIT;
	}
}	
/***************************/
- (void)checkSystemBreak:(id)system1 :(id)system2
{
    int gStaff = [staffAssoc gStaffNum];
    if (system1 != system2) {
        if (measureNum2 > measureNum) {
			isSplit = SPLIT_CRESC;
            staffAssoc2 = [system2 findGlobalStaff:gStaff];
			[self setSplitCrescCoords];
        }
        else {
            staffAssoc2 = [system2 findGlobalStaff:gStaff];
			isSplit = SPLIT_DECRESC;
			[self setSplitCrescCoords];
        }
    }
	else {
		if (staffAssoc2) {
			[self adjustToStaff];
		}
		staffAssoc2 = staffAssoc;
		isSplit = NO_SPLIT;
	}
}
/***************************/
- (void)setSplitCrescCoords
{
	y2 = (steps2 * [staffAssoc2 staffSpace]) + [staffAssoc2 y1];
}
/***************************/
// override this routine for smart_cresc
- (void)setStaffAssoc:(NWStaff *)staff
{
	staffAssoc = staff;
//	staffAssoc2 = staff;
}
/***************************/
// override this routine for smart_cresc
- (void)setStaffAssocOnly:(NWStaff *)staff
{
	staffAssoc = staff;
}
/***************************/
- (void)setStaffAssoc2:(NWStaff *)staff
{
	staffAssoc2 = staff;
}
/***************************/
- (BOOL)crossesSystemCres
{
	System *system = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];
	if (system != system2) return YES;
	else return NO;
}
/*******************************/
- (int)isSplit { return isSplit; }
- (void)setIsSplit:(int)split { isSplit = split; }
- (NWStaff *)staffAssoc2 { return staffAssoc2; }
/*******************************/

- (BOOL)isSplitCresc
{
	if (isSplit == SPLIT_CRESC || isSplit == SPLIT_DECRESC) return YES;
	return NO;
}
/*******************************/
- (id)checkCPAgainstRect:(NSRect)checkRect;
{
    NSRect cPRect;
    selectedCP = SELECT_NONE;
	if (![self isSplitCresc]) return [super checkCPAgainstRect:checkRect];	
	if ([score measure:measureNum isOnPage:drawingPage]) {
		cPRect = [self getControlRect1];
		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) {
			selectedCP = SELECT_FIRST;
		}
	}
	if ([score measure:measureNum2 isOnPage:drawingPage]) {
        cPRect = [self getControlRect2];
        if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            selectedCP += SELECT_SECOND;
    }
    if (selectedCP) return self;
    else return nil;
}
/*******************************/
- (id)checkCPAgainstPt:(NSPoint)checkPoint
{
    NSRect cPRect;
    selectedCP = SELECT_NONE;
	if (![self isSplitCresc]) return [super checkCPAgainstPt:checkPoint];	
	if ([score measure:measureNum isOnPage:drawingPage]) {
		cPRect = [self getControlRect1];
		if (NSPointInRect(checkPoint , cPRect)) {
			selectedCP = SELECT_FIRST;
			return self;
		}
	}
	if ([score measure:measureNum2 isOnPage:drawingPage]) {
		cPRect = [self getControlRect2];
		if (NSPointInRect(checkPoint , cPRect))	{
			selectedCP = SELECT_SECOND;
			return self;
		}
    }
    return nil;
}
/*******************************/
- (id)checkCPAgainstNextRect:(NSRect)checkRect;
{
    NSRect cPRect;
	if (![self isSplitCresc]) return [super checkCPAgainstNextRect:checkRect];	
	if ([score measure:measureNum isOnPage:drawingPage]) {
		cPRect = [self getControlRect1];
		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) selectedCP = SELECT_FIRST;
	}
	if ([score measure:measureNum2 isOnPage:drawingPage]) {
		cPRect = [self getControlRect2];
		if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) selectedCP += SELECT_SECOND;
	}
    if (selectedCP) return self;
    else return nil;
}
/*******************************/
- (id)checkCPAgainstRects:(const NSRect *)rectList :(int)count
{
    register int i;
    const NSRect *checkRects = rectList;
    NSRect cPRect, cRect;
    selectedCP = SELECT_NONE;
	if (![self isSplitCresc]) return [super checkCPAgainstRects:rectList :count];	
    cPRect = [self getControlRect1];
	if ([score measure:measureNum isOnPage:drawingPage]) {
		for (i = 0; i < count; i++) {
			cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
			if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
				selectedCP = SELECT_FIRST; break;
			}
			checkRects++;
		}
	}
	if ([score measure:measureNum2 isOnPage:drawingPage]) {
        checkRects = rectList;
        cPRect = [self getControlRect2];
        for (i = 0; i < count; i++) {
            cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
            if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
                selectedCP += SELECT_SECOND; break;
            }
            checkRects++;
        }
    }
    if (selectedCP) return self;
    else return nil;
}
/*******************************/
#endif
/*******************************/
- (void)dealloc

{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWGraphic\n");
#endif	
    [lineColor release];
    [fillColor release];
    [super dealloc];
    return;
}
/*******************************/
@end
