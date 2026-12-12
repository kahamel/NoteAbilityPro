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

/*******************************/
#define CONVERTER [[score controller] converter]
#define PREFERENCES [[score controller] getPreferences]
/*******************************/
#define CP_WIDTH (pointSize / 4)
#define CP_HEIGHT (pointSize / 4)
#define CP_HALFWIDTH (pointSize / 8)
#define CP_HALFHEIGHT (pointSize / 8)
#define MAX_SLUR (pointSize / 1.5)
#define MIN_SLUR (pointSize / 8)
#define SLUR_DIV 5
/*******************************/

@implementation NWSlur : NWGraphics

/*******************************/
- (id)init
{
	[super init];
	numCP = 3;
	x4 = x5 = y4 = y5 = 0.0;
	return self;
}
/*******************************/
- (void)drawImage
{
    float thickness;
	float curve;
	int sMethod = [PREFERENCES slurMethod];
    if (NSIntersectsRect(imageBounds,updateRect)) {    
        [self setColor];
        thickness = pointSize * [NSApp slurThickness];
		curve = [PREFERENCES getSlurCurve];
		if (dashLineType) {
			if (x3 != x1) {
				PSSetDotted(pointSize);
				if (sMethod == HOOS_SLUR)  PSNewCurve(x1, y1, x2, y2, x3, y3, pointSize/24.0, curve);
				else PSCurve(x1, y1, x2, y2, x3, y3, pointSize/24.0);
				PSSetSolid(pointSize);
			}
		}
		else {
			if (sMethod == HOOS_SLUR)   PSNewSlurCurve(x1, y1, x2, y2, x3, y3, pointSize, thickness, curve);
			else PSSlur(x1, y1, x2, y2, x3, y3, pointSize, thickness);
		}
		
		
		if (isSelected) [self drawExtraPoints];
		
		
        if ([score cPOn]) [self drawCP];
    }
}
/*******************************/
- (void)setMeasureNum3:(int)mNum3
{
	measureNum3 = mNum3;
}
/*******************************/
- (void)setx3:(float)x3Pos
{
	x3 = x3Pos;
}
/*******************************/
- (void)sety3:(float)y3Pos
{
	y3 = y3Pos;
}
/*******************************/
- (void)setx2:(float)x2Pos
{
	x2 = x2Pos;
}
/*******************************/
- (void)sety2:(float)y2Pos
{
	y2 = y2Pos;
}
/*******************************/
- (void)setx1:(float)x1Pos
{
	x1 = x1Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
	y1 = y1Pos;
}
/*******************************/
- (float)x3
{
	return x3;
}
/*******************************/
- (float)y3
{
	return y3;
}
/*******************************/
- (void)setBeatPos3:(float)bPos3
{
	beatPos3 = bPos3;
}
/*******************************/
- (float)beatPos3
{
	return beatPos3;
}
/*******************************/
- (int)measureNum3
{
	return measureNum3;
}
/*******************************/
- (void)countSteps3
{
	float baseLine =  [staffAssoc y1];
	float spaceHeight = [staffAssoc pointSize]/ 8;
	steps3 = iRound((y3-baseLine) / spaceHeight);
}
/*******************************/
- (void)setDeltaBeat3:(float)dBeat
{
	deltaBeat3 = dBeat;
}
/*******************************/
- (float)getDeltaBeat3
{
	return deltaBeat3;
}
/*******************************/
- (void)clearCP
{
	NSRect cpRect;
	cpRect = NSMakeRect(x1-CONTROLPOINT_HALFWIDTH, y1-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
	NSEraseRect(cpRect);
	cpRect = NSMakeRect(x2-CONTROLPOINT_HALFWIDTH, y2-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
	NSEraseRect(cpRect);
	cpRect = NSMakeRect(x3-CONTROLPOINT_HALFWIDTH, y3-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
	NSEraseRect(cpRect);
}
/*******************************/
- (void)drawCP
{
	NSRect cpRect;
        [[NSColor yellowColor] set];
	cpRect = NSMakeRect(x1-CONTROLPOINT_HALFWIDTH, y1-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
	NSRectFill(cpRect);
        [[NSColor blackColor] set];
	NSFrameRectWithWidth(cpRect , 1.0);
	cpRect = NSMakeRect(x2-CONTROLPOINT_HALFWIDTH, y2-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
        [[NSColor yellowColor] set];
	NSRectFill(cpRect);
	[[NSColor blackColor] set];
	NSFrameRectWithWidth(cpRect , 1.0);
	cpRect = NSMakeRect(x3-CONTROLPOINT_HALFWIDTH, y3-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
        [[NSColor yellowColor] set];
	NSRectFill(cpRect);
	[[NSColor blackColor] set];
	NSFrameRectWithWidth(cpRect , 1.0);
}
/*******************************/
- (void)shiftToNewPoint:(NSPoint)pos
{
	float deltaX1 = x2 - x1;
	float deltaX2 = x3 - x1;
	float deltaY1 = y2 - y1;
	float deltaY2 = y3 - y1;
	x1 = pos.x;
	x2 = x1 + deltaX1;
	x3 = x1 + deltaX2;
	y1 = pos.y;
	y2 = y1 + deltaY1;
	y3 = y1 + deltaY2;
}
/*******************************/
- (void)adjustToStaff
{
	float delta1, delta2;
	delta1 = y2 - y1;
	delta2 = y3 - y1;
	[self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
	[self sety2:y1 + delta1];
	[self sety3:y1 + delta2];
	[self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
    [self setx2: pos.x];
    [self sety2: pos.y];
}
/*******************************/
- (void)adjustToNewPoint3:(NSPoint)pos
{
	[self setx3: pos.x];
	[self sety3: pos.y];
}
/*******************************/
- (void)adjustToSpine
{
	MSpine *spine = [score spineFromMeasure:measureNum];
	MSpine *spine2 = [score spineFromMeasure:measureNum2];
	MSpine *spine3 = [score spineFromMeasure:measureNum3];
	[self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
	[self setx2:[spine2 getBeatPos:[self beatPos2]] + [staffAssoc x1]];
	[self setx3:[spine3 getBeatPos:[self beatPos3]] + [staffAssoc x1]];
	[score checkThirdPoint:self];
	[self getExtendedEraseRect];

}
/*******************************/
- (void)setX3FromBeatPos
{
	MSpine *spine3 = [score spineFromMeasure:measureNum3];
	[self setx3:[spine3 getBeatPos:[self beatPos3]] + [staffAssoc x1]];
	[score checkThirdPoint:self];
}	
/*******************************/
- (void)calcOffsets3
{
	measureNum3 = [score findMeasureFromCoords:x3 :y3];
	beatPos3 = [score getBeatPosFromX:x3 inMeasure:measureNum3];
	[self countSteps3];
}
/*******************************/
- (void)calcValuesInMove
{	
	[self calcOffsets];
}
/*******************************/
- (void)calcOffsets
{
	[score checkInSameMeasure:self];
	beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
	[self setStaffAssoc:[score closestStaff:y1]];
	[self countSteps];
	[self calcOffsets2];
	[self calcOffsets3];
}
/*******************************/
- (void)transposeSteps:(int)newSteps
{
	steps += newSteps;
	steps2 += newSteps;
	steps3 += newSteps;
	[self setY1FromSteps:steps];
	[self setY2FromSteps:steps2];
	[self setY3FromSteps:steps3];
}
/*******************************/
- (void)setY3FromSteps:(int)theSteps
{	
	y3 = (theSteps * [staffAssoc staffSpace]) + [staffAssoc y1];
}
/*******************************/
- (NSRect)getControlRect3
{
	NSRect theRect = NSMakeRect(x3-CP_HALFWIDTH, y3-CP_HALFHEIGHT, CP_WIDTH, CP_HEIGHT);
	return theRect;
}
/*******************************/
- (float)endBeatPos
{
	return beatPos2;
}
/*******************************/
static float getSmallest(float v1, float v2, float v3)
{
	if (v1 <= v2 && v1 <= v3) return v1;
	else if (v2 <= v1 && v2 <= v3) return v2;
	else return v3;
} 
/*******************************/
static float getLargest(float v1, float v2, float v3)
{
	if (v3 >= v1 && v3 >= v2) return v3;
	else if (v2 >= v1 && v2 >= v3) return v2;
	else return v1;
} 
/*******************************/
/*
 static float getSmallest5(float v1, float v2, float v3, float v4, float v5)
{
	float small = v1;
	if (v2 < small) small = v2;
	if (v3 < small) small = v3;
	if (v4 < small) small = v4;
	if (v5 < small) small = v5;
	return small;
} 
*/
/*******************************/
/*
static float getLargest5(float v1, float v2, float v3, float v4, float v5)
{
	float large = v1;
	if (v2 > large) large = v2;
	if (v3 > large) large = v3;
	if (v4 > large) large = v4;
	if (v5 > large) large = v5;
	return large;
} 
*/
/*******************************/
- (NSRect)getEraseRect
{
	NSRect theRect;
	float lowest, highest, left, right;
	lowest = getSmallest(y1,y2,y3);
	highest = getLargest(y1,y2,y3);
	left = getSmallest(x1,x2,x3);
	right = getLargest(x1,x2,x3);
	theRect = NSMakeRect(left, lowest-pointSize*.5,  right-left, (highest-lowest) + pointSize);
	return NSInsetRect(theRect, pointSize*-.5, pointSize*-.5);
}
/*******************************/
- (void)autoSecondCP
{
	float height = (x3 - x1 / SLUR_DIV);
	if (height < MIN_SLUR) height = MIN_SLUR;
	if (height > MAX_SLUR) height = MAX_SLUR;
	[self setx2:((x3 - x1) / 2) + x1];
//	[self sety2:[staffAssoc y1] + (steps2 * [staffAssoc staffSpace])];
//	[self calcOffsets2];
	[self adjustToStaff];
}
/*******************************/
- (void)writeNWImage
{
	short x1Pos = (short)(nWXCoord((int)x1));
	short y1Pos = (short)([CONVERTER nWYCoord:(int)y1]);
	short x2Pos = (short)(nWXCoord((int)x2));
	short y2Pos = (short)([CONVERTER nWYCoord:(int)y2]);
	short x3Pos = (short)(nWXCoord((int)x3));
	short y3Pos = (short)([CONVERTER nWYCoord:(int)y3]);
	writeNWSlur(x1Pos,y1Pos,x2Pos,y2Pos,x3Pos,y3Pos);
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	[super encodeWithCoder:aCoder];
	[aCoder encodeValuesOfObjCTypes:"ffffii", &x3, &y3, &beatPos3, &deltaBeat3, &measureNum3, &steps3];
//	[aCoder encodeValuesOfObjCTypes:"ffff", &x4, &y4, &x5, &y5];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [[NSApp delegate] activity];
    int rVersion = [[NSApp delegate] readVersion];
	[super initWithCoder:aDecoder];
	[aDecoder decodeValuesOfObjCTypes:"ffffii", &x3, &y3, &beatPos3, &deltaBeat3, &measureNum3, &steps3];
//	if (activity == OPENING_FILE && rVersion < 207) 
	calcExtraPoint(x1,y1,x2,y2,x3,y2,&x4,&y4,&x5,&y5);
//	else [aDecoder decodeValuesOfObjCTypes:"ffff", &x4,&y4,&x5,&y5];
	return self;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    [newObj setBeatPos3:beatPos3];
    [newObj setMeasureNum3:measureNum3];
    [newObj setSteps3:steps3];
    [newObj setDeltaBeat3:deltaBeat3];
    [newObj setx3:x3];
    [newObj sety3:y3];
//	[newObj setPoint4:x4 :y4];
//	[newObj setPoint5:x5 :y5];
}
/*******************************/
- (void)setSteps3:(int)s3 { steps3 = s3; }
/*******************************/
- (void)buildGuido:(NSMutableString *)stream
{
}
/*******************************/
- (void)buildGuidoStart:(NSMutableString *)stream :(int)tagCounter
{
    if ([[score controller] includeGuidoSlurData]) {
        if (tagCounter)
            sprintf((char *)guidoString, "\\slurBegin:%d<dx1=0.0,dy1=%dhs> ", tagCounter, steps);
        else
            sprintf((char *)guidoString, "\\slurBegin<dx1=0.0,dy1=%dhs> ", steps);
        [stream appendFormat:@"%s", (char *)guidoString];
    }
    else {
        if (tagCounter)
            sprintf((char *)guidoString, "\\slurBegin:%d ", tagCounter);
        else
            sprintf((char *)guidoString, "\\slurBegin ");
        [stream appendFormat:@"%s", (char *)guidoString];
    }
}
/*******************************/
- (void)buildGuidoEnd:(NSMutableString *)stream :(int)tagCounter
{
    float midPoint = (x2 - x1)/(x3 - x1);
    if ([[score controller] includeGuidoSlurData]) {
        if (tagCounter)
            sprintf((char *)guidoString, "\\slurEnd:%d<dx2=0.0,dy2=%dhs,r3=%.2f,dy3=%dhs> ", tagCounter,steps3, midPoint,steps2);
        else
            sprintf((char *)guidoString, "\\slurEnd<dx2=0.0,dy2=%dhs,r3=%.2f,dy3=%dhs> ", steps3, midPoint,steps2);
        [stream appendFormat:@"%s", (char *)guidoString];
    }
    else {
        if (tagCounter)
            sprintf((char *)guidoString, "\\slurEnd:%d ", tagCounter);
        else
            sprintf((char *)guidoString, "\\slurEnd ");
        [stream appendFormat:@"%s", (char *)guidoString];
    }
}
/*******************************/

static void calcExtraPoint(float x1p, float y1p, float x2p, float y2p, float x3p, float y3p,
	float *x4p, float *y4p, float *x5p, float *y5p);

static void calcExtraPoint(float x1p, float y1p, float x2p, float y2p, float x3p, float y3p,
						   float *x4p, float *y4p, float *x5p, float *y5p)
{
    float ratio, addY2, addX, addY, h1, h2, mid;
	if (x3p - x1p < MIN_SLUR_SIZE) {
		mid = (x3p + x1p) / 2;
		x1p = mid - 1.5;
		x3p = mid + 1.5;
	}
	ratio = (y3p - y1p) / (x3p - x1p);
	addY2 = (y2p - y1p) / 3;
	addX = (x3p - x1p) / 5;
	addY = addX * ratio;	
	*x4p = x2p - addX;
	*y4p = y2p - addY + addY2;
	*x5p = x2p + addX;
	*y5p = y2p - addY + addY2;
	h1 = khAbs(*y4p - y1p);
	h2 = khAbs(*y5p - y3p);
	if (*x4p - x1p > h1) *x4p = x1p + h1;
	if (x3p - *x5p > h2) *x5p = x3p - h2;
}

/*******************************/
- (void)calcExtraPointsOnNew
{
	calcExtraPoint(x1,y1,x2,y2,x3,y3,&x4,&y4,&x5,&y5);
}
/*******************************/
//- (void)setPoint4:(float)x :(float)y
//{
//	x4 = x;
//	y4 = y;
//}
/*******************************/
//- (void)setPoint5:(float)x :(float)y
//{
//	x5 = x;
//	y5 = y;
//}
/*******************************/
- (NSRect)getControlRect4
{
	NSRect theRect = NSMakeRect(x4-CP_HALFWIDTH, y4-CP_HALFHEIGHT, CP_WIDTH, CP_HEIGHT);
	return theRect;
}
/*******************************/
- (NSRect)getControlRect5
{
	NSRect theRect = NSMakeRect(x5-CP_HALFWIDTH, y5-CP_HALFHEIGHT, CP_WIDTH, CP_HEIGHT);
	return theRect;
}
/*******************************/
- (void)drawExtraPoints
{
	if (x4 > 0.0 && y4 > 0.0) {
		[[NSColor grayColor] set];
		PSFillOval(x2-CONTROLPOINT_HALFWIDTH,y2-CONTROLPOINT_HALFWIDTH,CONTROLPOINT_WIDTH,CONTROLPOINT_WIDTH);
		PSFillOval(x4-CONTROLPOINT_HALFWIDTH,y4-CONTROLPOINT_HALFWIDTH,CONTROLPOINT_WIDTH,CONTROLPOINT_WIDTH);
		PSFillOval(x5-CONTROLPOINT_HALFWIDTH,y5-CONTROLPOINT_HALFWIDTH,CONTROLPOINT_WIDTH,CONTROLPOINT_WIDTH);
		drawLineWithWidth(x4, y4, x5, y5, 0.5);
	}
}
/*******************************/
//- (void)adjustExtraCP:(int)whichCP to:(NSPoint)newPos
//{
//	if (whichCP == 4) {
		//		x4 = newPos.x;
		//		y4 = newPos.y;
//	}
//	else if (whichCP == 5) {
		//		x5 = newPos.x;
		//		y5 = newPos.y;
//	}
//}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWSlur *newObj = [[NWSlur allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWSlur\n");
#endif
	{ [super dealloc]; return; };
}
/*******************************/
@end
