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
#import "NWSmartSlur.h"
extern char guidoString[];
#define SLUR_MAX ([(NWNote *)[noteList objectAtIndex:0] pointSize] * .35)
#define SLUR_MIN ([(NWNote *)[noteList objectAtIndex:0] pointSize] * .125)
#define SLUR_OFFSET ([[[noteList objectAtIndex:0] staffAssoc] staffLine] * 1.0)
#define END_STAFF_OFFSET (pointSize * .25)
#define START_STAFF_OFFSET (pointSize * .25)
#define MID_DIV 9.0
#define MEASURE_MULT 32.0

/*******************************/
#define MAX_SLUR (pointSize / 1.5)
#define MIN_SLUR (pointSize / 8)
#define SLUR_DIV 5
extern int drawingPage;
enum {NO_FORCE, FORCE_UP, FORCE_DOWN};
/*
 BUGS with smart slurs ---
 - selection of slurs using the score selection tool
 - drawing across pages
 - selection across multiple staves
 - erase area problems....
 */
/*******************************/

@implementation NWSmartSlur : NWSlur


/*******************************/
- (id)init
{
	self = [super init];
    if (self) {
        routineCode = SMARTSLUR;
        noteList = [[NSMutableArray alloc] initWithCapacity:2];
        saveNotes = [[NSMutableArray alloc] initWithCapacity:2];
        nextSlur = nil;
        direction = UP;
        forceDirection = NO_FORCE;
        offsetDataY4 = offsetDataY5 = 0.0;
        offsetDataX4 = offsetDataX5 = 0.0;
    }
    return self;
}
/*******************************/
- (void)flipSlurDirection
{
	if (direction == UP) forceDirection = FORCE_DOWN;
	else forceDirection = FORCE_UP;
	[self calcSingleCoords];
}
/*******************************/
- (void)drawImage
{
    float thickness;
	float curve;
	float x1Pos = x1 + offsetData.x1;
	float y1Pos = y1 + offsetData.y1;
	float x2Pos = x2 + offsetData.x2;
	float y2Pos = y2 + offsetData.y2;
	float x3Pos = x3 + offsetData.x3;
	float y3Pos = y3 + offsetData.y3;
	float y4Pos = y4 + offsetDataY4;
	float y5Pos = y5 + offsetDataY5;
	float x4Pos = x4 + offsetDataX4;
	float x5Pos = x5 + offsetDataX5;
	BOOL isPrinting = (![NSGraphicsContext currentContextDrawingToScreen] ? YES : NO);
	if ([self isNewSlur] && !drawing) {
		[self calcExtraPointsOnNew];
		x4Pos = x4 + offsetDataX4;
		x5Pos = x5 + offsetDataX5;
		y4Pos = y4 + offsetDataY4;
		y5Pos = y5 + offsetDataY5;
	}
    
	if ([self hasSomeDistance]) {
		if (NSIntersectsRect(imageBounds,updateRect)) {
			[self setColor];
			thickness = pointSize * [NSApp slurThickness];
			curve = [PREFERENCES getSlurCurve];
			if (dashLineType) {
				NSPoint cp4 = NSMakePoint(x4Pos, y4Pos);
				NSPoint cp5 = NSMakePoint(x5Pos, y5Pos);
                [DRAWER PSSetDotted:pointSize];
                [DRAWER PSNewCurve5Point:x1Pos :y1Pos :x2Pos :y2Pos :x3Pos :y3Pos :cp4 :cp5 :pointSize/24.0 :curve];
                [DRAWER PSSetSolid:pointSize];
			}
			else {
				NSPoint cp4 = NSMakePoint(x4Pos, y4Pos);
				NSPoint cp5 = NSMakePoint(x5Pos, y5Pos);
                [DRAWER PSNewSlur5Point:x1Pos :y1Pos :x2Pos :y2Pos :x3Pos :y3Pos :cp4 :cp5 :pointSize :thickness];
			}
			if (nextSlur) [nextSlur drawImage];
			if (!drawing && !isPrinting && [score whatFlag] == SELECT) [self drawOutline];
			[self drawCP];
		}
	}
}
/*******************************/
- (BOOL)hasSomeDistance
{
	NSEnumerator *enum1;
	id note;
	float startX;
	int mNum;
	if ([noteList count] < 2) return NO;
	enum1 = [noteList objectEnumerator];
	note = [enum1 nextObject];
	startX = [note x1];
	mNum = [note measureNum];
	while ((note = [enum1 nextObject])) {
		if (([note x1] - startX) > 0.0) return YES;
		if ([note measureNum] > mNum) return YES;
	}
	return NO;
}
/*******************************/
- (void)insertNoteInList:(id)note
{
    register int i;
    float pos;
    NSInteger tCount = [noteList count];
    for (i = 0; i < tCount; i++) {
        pos = ([note measureNum] * MEASURE_MULT) + [note beatPos];
        if (pos < ([[noteList objectAtIndex:i] measureNum] * MEASURE_MULT) + [[noteList objectAtIndex:i] beatPos]) {
            [noteList insertObject:note atIndex:i];
            return;
        }
    }
    [noteList addObject:note];
}
/*******************************/
- (void)insertNoteInListIfAbsent:(id)note
{
    register int i;
    float pos;
    if ([note slurObject] != self) {
        NSInteger tCount = [noteList count];
        for (i = 0; i < tCount; i++) {
            pos = ([note measureNum] * MEASURE_MULT) + [note beatPos];
            if (pos < ([[noteList objectAtIndex:i] measureNum] * MEASURE_MULT) + [[noteList objectAtIndex:i] beatPos]) {
                [noteList insertObject:note atIndex:i];
                [note setSlur:self];
                return;
            }
        }
        [noteList addObject:note];
        [note setSlur:self];
    }
}
/*******************************/
- (void)transferNotes:(NSMutableArray *)imageList
{
	NSEnumerator *enum1 = [imageList objectEnumerator];
	id note, prevSlur;
	enum1 = [imageList objectEnumerator];
	while ((note = [enum1 nextObject])) {
		if (isAnyNote([note routineCode])) {
			if ([note slurObject] && [note hasSlur]) {
				prevSlur = [note slurObject];
				[prevSlur removeNoteFromSlur:note];
				[note setWasInSlur:prevSlur];  // this could be used in a reinstate.....
                //				if ([[prevSlur noteList] count] < 2) {
                //					THERE NEEDS TO BE SOME UNDO STUFF HERE -- SET THE WASINSLUR TO THE PREVIOUS SLUR SO IT CAN BE FOOUND AGAIN
                //					NSLog(@"the previous slur should probably be removed since it has %d notes in it\n", [[prevSlur noteList] count]);
                //					[[[[score voices] objectAtIndex:[prevSlur voiceNum]] objectAtIndex:[prevSlur measureNum]] reversibleRemoveImage:prevSlur];
                //				}
			}
			[self insertNoteInList:note];
			[note setSlur:self];
		}
	}
}
/*******************************/
- (void)replaceNote:(id)prevImage with:(id)newImage
{
    NSInteger index = [noteList indexOfObject:prevImage];
    if (index != NSNotFound) [noteList replaceObjectAtIndex:index withObject:newImage];
}

/*******************************/
- (void)fillNotesOnSystem:(id)system into:(NSMutableArray *)imageList
{
	NSEnumerator *enum1 = [noteList objectEnumerator];
	id image;
	BOOL shouldContinue = NO;
	while ((image = [enum1 nextObject])) {
		if ([score existingSystemFromMeasure:[image measureNum]] == system || shouldContinue) {
			[imageList addObject:image];
			shouldContinue = YES;
		}
	}
}
/*******************************/
- (void)fillNotesOnSingleSystem:(id)system into:(NSMutableArray *)imageList
{
	NSEnumerator *enum1 = [noteList objectEnumerator];
	id image;
	while ((image = [enum1 nextObject])) {
		if ([score existingSystemFromMeasure:[image measureNum]] == system) {
			[imageList addObject:image];
		}
	}
}
/*******************************/
- (void)setData
{
	id firstImage, system;
    int mNum, vNum;
	if ([noteList count] > 0) {
		firstImage = [noteList objectAtIndex:0];
		mNum = [firstImage measureNum];
		system = [score existingSystemFromMeasure:mNum];
		[self setRoutineCode:SMARTSLUR];
		[self setPointSize:[(NWNote *)firstImage pointSize]];
		[self setx1:[firstImage x1]];
		[self sety1:[firstImage y1]];
		[self setStaffAssoc:[firstImage staffAssoc]];
		vNum = [firstImage voiceNum];
		[self setMeasureNum:mNum];
		[self setVoiceNum:vNum];
        [self setDefaultDirection];
		if ([CONTROLLER getSlurType]) [self setIsDottedLine:DASH1];
	}
}
/*********************************/
- (void)setDefaultDirection
{
	if (([self allNotesUp:noteList] && forceDirection != FORCE_UP) || (forceDirection == FORCE_DOWN)) direction = DOWN;
	else direction = UP;
}

/*********************************/
- (void)setOtherData
{
	System *system = [score findSystemFromMeasure:measureNum];
	measureNum4 = [score findMeasureFrom:x4 onSystem:system];
	measureNum5 = [score findMeasureFrom:x5 onSystem:system];
	beatPos4 = [score getBeatPosFromX:x4 inMeasure:measureNum4];
	beatPos5 = [score getBeatPosFromX:x5 inMeasure:measureNum5];
	[self countSteps4];
	[self countSteps5];
	[self realignMidPoint];
	measureNum3 = [score findMeasureFrom:x3 onSystem:system];
	beatPos3 = [score getBeatPosFromX:x3 inMeasure:measureNum3];
	[self countSteps3];
    
	[self getEraseRect];
}
/*********************************/
- (id)findFirstNoteNotOnSystem:(id)system
{
	NSEnumerator *enum1 = [noteList objectEnumerator];
	id image;
	while ((image = [enum1 nextObject])) {
		if ([score existingSystemFromMeasure:[image measureNum]] != system) {
			return image;
		}
	}
	return nil;
}
/*********************************/
- (void)reinstateOffsetsFrom:(NWSmartSlur *)newImage
{
	SlurOffsetData *oData = [newImage offsetData];
	offsetData.x1 = oData->x1;
	offsetData.x2 = oData->x2;
	offsetData.x3 = oData->x3;
	offsetData.y1 = oData->y1;
	offsetData.y2 = oData->y2;
	offsetData.y3 = oData->y3;
	offsetDataX4 = [newImage offsetDataX4];
	offsetDataX5 = [newImage offsetDataX5];
	offsetDataY4 = [newImage offsetDataY4];
	offsetDataY5 = [newImage offsetDataY5];
	
	
	if (nextSlur && [newImage nextSlur]) [nextSlur fixOffsets:[newImage nextSlur]];
}
/*********************************/
- (void)reinstateOffsetsAndCoordsFrom:(NWSmartSlur *)newImage
{
	SlurOffsetData *oData = [newImage offsetData];
	offsetData.x1 = oData->x1;
	offsetData.x2 = oData->x2;
	offsetData.x3 = oData->x3;
	offsetData.y1 = oData->y1;
	offsetData.y2 = oData->y2;
	offsetData.y3 = oData->y3;
	offsetDataY4 = [newImage offsetDataY4];
	offsetDataY5 = [newImage offsetDataY5];
	offsetDataX4 = [newImage offsetDataX4];
	offsetDataX5 = [newImage offsetDataX5];
	x1 = [newImage x1] - offsetData.x1;
	x2 = [newImage x2] - offsetData.x2;
	x3 = [newImage x3] - offsetData.x3;
	y1 = [newImage y1] - offsetData.y1;
	y2 = [newImage y2] - offsetData.y2;
	y3 = [newImage y3] - offsetData.y3;
	y4 = [newImage y4] - offsetDataY4;
	y5 = [newImage y5] - offsetDataY5;
	x4 = [newImage x4] - offsetDataX4;
	x5 = [newImage x5] - offsetDataX5;
	beatPos4 = [newImage beatPos4];
	beatPos5 = [newImage beatPos5];
	measureNum4 = [newImage measureNum4];
	measureNum5 = [newImage measureNum5];
	[self countSteps];
	[self countSteps2];
	[self countSteps3];
	[self countSteps4];
	[self countSteps5];
	if (nextSlur && [newImage nextSlur]) [nextSlur fixOffsetsAndCoords:[newImage nextSlur]];
}
/*********************************/
- (SlurOffsetData *)offsetData
{
	return &offsetData;
}
/*********************************/
- (void)resetOffsets
{
	offsetData.x1 = 0.0;
	offsetData.x2 = 0.0;
	offsetData.x3 = 0.0;
	offsetData.y1 = 0.0;
	offsetData.y2 = 0.0;
	offsetData.y3 = 0.0;
	offsetDataX4 = 0.0;
	offsetDataY4 = 0.0;
	offsetDataX5 = 0.0;
	offsetDataY5 = 0.0;
	if (nextSlur) [nextSlur resetOffsets];
}
/*********************************/
- (void)calcCoordsOfSlurSegment:(id)note
{
	id system;
	NSMutableArray *imageList;
	if (!nextSlur) [self calcSingleCoords]; //there is only one slur
	else {
		imageList = [[NSMutableArray alloc] initWithCapacity:8];
		system = [score existingSystemFromMeasure:[[noteList objectAtIndex:0] measureNum]];
		[self fillNotesOnSingleSystem:system into:imageList];
		if ([imageList containsObject:note]) {
			[self calcSingleCoords];
		}
		else {
			[nextSlur calcSingleCoords:note];
		}
		[imageList removeAllObjects];
	}
}
/*****************************/
- (float)bezierX1
{
	return x1 + ((x3 - x1) * .25);
}
/*****************************/
- (float)bezierX2
{
	return x1 + ((x3 - x1) * .75);
}
/*****************************/
- (float)bezierY1
{
	if (direction == UP) return y2;
	else return y2;
}
/*****************************/
- (float)bezierY2
{
	if (direction == UP) return y2;
	else return y2;
}
/*****************************/
- (BOOL)isFirstNoteOrChord:(NWNote *)checkNote
{
	int mNum = [[noteList objectAtIndex:0] measureNum];
	float bPos = [[noteList objectAtIndex:0] beatPos];
	id image;
	NSEnumerator *enum1 = [noteList objectEnumerator];
	while ((image = [enum1 nextObject])) {
		if ([image measureNum] != mNum || [image beatPos] != bPos) return NO;
		if (image == checkNote) return YES;
	}
	return NO;
}
/*****************************/
- (BOOL)isLastNoteOrChord:(NWNote *)checkNote
{
	int mNum = [[noteList lastObject] measureNum];
	float bPos = [[noteList lastObject] beatPos];
	id image;
	NSEnumerator *enum1 = [noteList reverseObjectEnumerator];
	while ((image = [enum1 nextObject])) {
		if ([image measureNum] != mNum || [image beatPos] != bPos) return NO;
		if (image == checkNote) return YES;
	}
	return NO;
}
/*****************************/
- (BOOL)doSlurCalc:(NWStaff *)staff :(NSMutableArray *)imageList
{
	NSPoint midPoint, maxPoint, p1, p2;
	BOOL flipped = NO;
	float midOff = (x3 - x1) / MID_DIV;
	if (midOff > SLUR_MAX) midOff = SLUR_MAX;
	if ([self isAGraceNoteFigure]) {
		if ([[imageList objectAtIndex:0] y2] >  [[imageList objectAtIndex:0] y1]) {
			direction = DOWN;
			y1 = [[imageList objectAtIndex:0] graceNoteSlurBelow] - SLUR_OFFSET;
			y3 = [[imageList lastObject] graceNoteSlurBelow] - SLUR_OFFSET;
			maxPoint = [self findLowestHead:imageList :y1 :y3];
			p1.x = x1;
			p1.y = y1;
			p2.x = x3;
			p2.y = y3;
            midPoint = [DRAWER calculateMidPointCheck:&p1 :&p2 :DOWN :maxPoint];
			x1 = p1.x;
			y1 = p1.y;
			x3 = p2.x;
			y3 = p2.y;
			[self calcMidPointFrom:midPoint];
		}
		else {
			direction = UP;
			y1 = [[imageList objectAtIndex:0] graceNoteSlurAbove] + SLUR_OFFSET;
			y3 = [[imageList lastObject] graceNoteSlurAbove] + SLUR_OFFSET;
			maxPoint = [self findHighestHead:imageList :y1 :y3];
			p1.x = x1;
			p1.y = y1;
			p2.x = x3;
			p2.y = y3;
            midPoint = [DRAWER calculateMidPointCheck:&p1 :&p2 :UP :maxPoint];
			x1 = p1.x;
			y1 = p1.y;
			x3 = p2.x;
			y3 = p2.y;
			[self calcMidPointFrom:midPoint];
		}
	}
	else if (([self allNotesUp:imageList] && forceDirection != FORCE_UP) || (forceDirection == FORCE_DOWN)) {
		if (direction == UP) flipped = YES;
		direction = DOWN;
		y1 = [[imageList objectAtIndex:0] slurBottom] - SLUR_OFFSET;
		y3 = [[imageList lastObject] slurBottom] - SLUR_OFFSET;
		maxPoint = [self findLowestPoint:imageList :y1 :y3];
		p1.x = x1;
		p1.y = y1;
		p2.x = x3;
		p2.y = y3;
        midPoint = [DRAWER calculateMidPointCheck:&p1 :&p2 :DOWN :maxPoint];
		x1 = p1.x;
		y1 = p1.y;
		x3 = p2.x;
		y3 = p2.y;
		[self calcMidPointFrom:midPoint];
	}
	else  {
		if (direction == DOWN) flipped = YES;
		direction = UP;
		y1 = [[imageList objectAtIndex:0] slurTop] + SLUR_OFFSET;
		if ([self onlyLastNoteUp:imageList]) {
			y3 = [[imageList lastObject] graceNoteSlurAbove] + SLUR_OFFSET;
		}
		else {
			y3 = [[imageList lastObject] slurTop] + SLUR_OFFSET;
		}
		maxPoint = [self findHighestPoint:imageList :y1 :y3];
		p1.x = x1;
		p1.y = y1;
		p2.x = x3;
		p2.y = y3;
        midPoint = [DRAWER calculateMidPointCheck:&p1 :&p2 :UP :maxPoint];
		x1 = p1.x;
		y1 = p1.y;
		x3 = p2.x;
		y3 = p2.y;
		[self calcMidPointFrom:midPoint];
	}
	return flipped;
}
/*
 The rule here is:  do we start with a grace note (smaller grace note w / stems up)
 and do we end with a non-grace note (full sized note stems down  */
//	if ([self allNotesSameDirectionExceptLast:noteList]) return YES;

// We could force the current angle in the recalculation....
// This routine could be altered if there is an existing angle
// or we need a different routine when there are adjustments to the spine -- we don't need to recalculate each time...
//  we really only need to recalculate when the notes have been

/******************************/
- (void)calcMidPoint:(float)x0p :(float)y0p :(float)xmax :(float)ymax :(float)x3p :(float)y3p :(float *)newX4 :(float *)newY4 :(float *)newX5 :(float *)newY5 :(float)curve
{
	float xr0, yr0, xr1, yr1, xr2, yr2, xr3, yr3;
	float phi, angle, yrmax, xrmax, dxy, mid;
    
    
//    CGContextRef ctx = ctx = [[NSGraphicsContext currentContext] graphicsPort];
//    CGAffineTransform tt = CGContextGetCTM(ctx);
    
    
    
	NSAffineTransform *t = [NSAffineTransform transform];
	xr0 = yr0 = yr3 = 0.0;
	if (x3p - x0p < MIN_SLUR_SIZE) {
		mid = (x3p + x0p) / 2;
		x0p = mid - 1.5;
		x3p = mid + 1.5;
	}
	angle = atan2((y3p-y0p),(x3p-x0p));
    
//    CGContextTranslateCTM(ctx, x0p, y0p);
//    CGContextRotateCTM(ctx, angle);
//    CGContextConcatCTM(ctx, tt);
    
	[t translateXBy:x0p yBy:y0p];
	[t rotateByRadians:angle];
//	[t concat];
	xr3 = sqrt(pow((y3p - y0p), 2) + pow((x3p - x0p), 2));
	phi = atan2((ymax - y0p),(xmax - x0p)) - angle;
	dxy = sqrt(pow((ymax - y0p), 2) + pow((xmax - x0p), 2));
	yrmax = sin(phi) * dxy;
	xrmax = cos(phi) * dxy;
	yr1 = (yrmax / .75) - (yr0 * 2)  / 5.2;
	yr2 = yr1;
	xr1 = xrmax - ((xrmax - xr0) * curve);
	xr2 = xrmax + ((xr3 - xrmax) * curve);
    
//    CGPoint newPoint1 = CGContextConvertPointToUserSpace(ctx, CGPointMake(xr1, yr1));
//    CGPoint newPoint2 = CGContextConvertPointToUserSpace(ctx, CGPointMake(xr2, yr2));

	NSPoint newPoint1 = [t transformPoint:NSMakePoint(xr1, yr1)];
	NSPoint newPoint2 = [t transformPoint:NSMakePoint(xr2, yr2)];
	*newX4 = newPoint1.x;
	*newY4 = newPoint1.y;
	*newX5 = newPoint2.x;
	*newY5 = newPoint2.y;
//CGContextConcatCTM(ctx,tt);
//  [t invert];
// 	[t concat];
}
/*****************************/
- (void)calcMidPointFrom:(NSPoint)p
{

	float curve = [PREFERENCES getSlurCurve];  // we should use the xratio values here...
	[self calcMidPoint:[self x1] :[self y1] :p.x  :p.y :[self x3] :[self y3] :&x4 :&y4 :&x5 :&y5 :curve];
	[self realignMidPoint];
}
/*****************************/
- (void)calculateAngleAndDistance
{
    /*
     float x1Pos = [self x1];
     float x3Pos = [self x3];
     float x4Pos = [self x4];
     float x5Pos = [self x5];
     float y1Pos = [self y1];
     float y3Pos = [self y3];
     float y4Pos = [self y4];
     float y5Pos = [self y5];
     
     distance4 = sqrt(pow((y4Pos - y1Pos), 2) + pow((x4Pos - x1Pos), 2));
     distance5 = sqrt(pow((y5Pos - y3Pos), 2) + pow((x5Pos - x3Pos), 2));
     angle4 = atan2((y4Pos-y1Pos),(x4Pos-x1Pos));
     angle5 = atan2((y5Pos-y3Pos),(x5Pos-x3Pos));
     
     NSLog(@"DISTANCES ARE 4: %f  5: %f", distance4, distance5);
     NSLog(@"ANGLES ARE 4: %f  5: %f", angle4, angle5);
     */
    
}
/*****************************/
- (BOOL)isAGraceNoteFigure
{
	id firstImage, lastImage;
	if ([self allNotesSameDirection:noteList]) return NO;  // in this case it doesn't matter...
	if ([noteList count] < 2)  return NO;
	firstImage = [noteList objectAtIndex:0];
	lastImage = [noteList lastObject];
	if (isAGraceNote([firstImage routineCode]) && !isAGraceNote([lastImage routineCode])) {
		if ([(NWNote *)firstImage pointSize] < [(NWNote *)lastImage pointSize]) return YES;
	}
	
	return NO;
}
/*****************************/
- (BOOL)doSlurCalcStart:(NWStaff *)staff :(NSMutableArray *)imageList
{
	BOOL flipped = NO;
	NSPoint midPoint, maxPoint, p1, p2;
	float midOff = (x3 - x1) / MID_DIV;
	if (midOff > SLUR_MAX) midOff = SLUR_MAX;
	if ([self isAGraceNoteFigure]) {
		if ([[imageList objectAtIndex:0] y2] >  [[imageList objectAtIndex:0] y1]) {
			direction = DOWN;
			y1 = [[imageList objectAtIndex:0] graceNoteSlurBelow] - SLUR_OFFSET;
			y3 = [[imageList lastObject] graceNoteSlurBelow] - SLUR_OFFSET;
			maxPoint = [self findLowestHead:imageList :y1 :y3];
			p1.x = x1;
			p1.y = y1;
			p2.x = x3;
			p2.y = y3;
            midPoint = [DRAWER calculateMidPointCheck:&p1 :&p2 :DOWN :maxPoint];
			x1 = p1.x;
			y1 = p1.y;
			x3 = p2.x;
			y3 = p2.y;
			[self calcMidPointFrom:midPoint];
		}
		else {
			direction = UP;
			y1 = [[imageList objectAtIndex:0] graceNoteSlurAbove] + SLUR_OFFSET;
			y3 = [[imageList lastObject] graceNoteSlurAbove] + SLUR_OFFSET;
			maxPoint = [self findHighestHead:imageList :y1 :y3];
			p1.x = x1;
			p1.y = y1;
			p2.x = x3;
			p2.y = y3;
            midPoint = [DRAWER calculateMidPointCheck:&p1 :&p2 :UP :maxPoint];
			x1 = p1.x;
			y1 = p1.y;
			x3 = p2.x;
			y3 = p2.y;
			[self calcMidPointFrom:midPoint];
		}
	}
	else if (([self allNotesUp:imageList] && forceDirection != FORCE_UP) || (forceDirection == FORCE_DOWN)) {
		if (direction == UP) flipped = YES;
		direction = DOWN;
		y1 = [[imageList objectAtIndex:0] slurBottom] - SLUR_OFFSET;
		if (y1 > [staff y1] - SLUR_OFFSET) y3 = y1;
		else y3 = [staff y1] - SLUR_OFFSET;
		maxPoint = [self findLowestPoint:imageList :y1 :y3];
		p1.x = x1;
		p1.y = y1;
		p2.x = x3;
		p2.y = y3;
        midPoint = [DRAWER calculateMidPointCheck:&p1 :&p2 :DOWN :maxPoint];
		x1 = p1.x;
		y1 = p1.y;
		x3 = p2.x;
		y3 = p2.y;
		[self calcMidPointFrom:midPoint];
	}
	else  {
		if (direction == DOWN) flipped = YES;
		direction = UP;
		y1 = [[imageList objectAtIndex:0] slurTop] + SLUR_OFFSET;
		if (y1 < [staff top] + SLUR_OFFSET) y3 = y1;
		else y3 = [staff top] + SLUR_OFFSET;
		maxPoint = [self findHighestPoint:imageList :y1 :y3];
		p1.x = x1;
		p1.y = y1;
		p2.x = x3;
		p2.y = y3;
        midPoint = [DRAWER calculateMidPointCheck:&p1 :&p2 :UP :maxPoint];
		x1 = p1.x;
		y1 = p1.y;
		x3 = p2.x;
		y3 = p2.y;
		[self calcMidPointFrom:midPoint];
	}
	return flipped;
}
/****************************/
- (void)buildNextSlurs
{
	// the main slur has been created with all notes load3ed...
	// create all the nextSlurs and set the staffAssoc and measureNum
    System *system;
	id lastImage = nil;
	id firstNote;
    if ([noteList count] > 1) {
        system = [score existingSystemFromMeasure:[[noteList objectAtIndex:0] measureNum]];
		firstNote = [noteList objectAtIndex:0];
		lastImage = [self findFirstNoteNotOnSystem:system];
		if (lastImage) {
			if (!nextSlur) {
				nextSlur = [[NWExtendedSlur alloc] init];
				[nextSlur buildSlurOnStaff:[lastImage staffAssoc] with:[(NWNote *)firstNote pointSize] on:[firstNote voiceNum] from:self];
			}
		}
	}
}
/****************************/
- (void)calcCoords
{
    System *system;
	id lastImage = nil;
	id firstNote;
	NWStaff *staff;
	NSMutableArray *imageList;
    if ([noteList count] > 1) {
        system = [score existingSystemFromMeasure:[[noteList objectAtIndex:0] measureNum]];
		firstNote = [noteList objectAtIndex:0];
		x1 = [firstNote x1];
		lastImage = [self findFirstNoteNotOnSystem:system];
		imageList = [NSMutableArray arrayWithArray:noteList];
		if (lastImage) {
			if (!nextSlur) {
				nextSlur = [[NWExtendedSlur alloc] init];
				[nextSlur createSlurOnStaff:[lastImage staffAssoc] with:[(NWNote *)firstNote pointSize] on:[firstNote voiceNum] from:self];
				[nextSlur updateSlurCoords];
			}
			else {
				[nextSlur checkNextSystem:[lastImage staffAssoc]];
				[nextSlur updateSlurCoords];
			}
			staff = [[noteList objectAtIndex:0] staffAssoc];
			x3 = [staff x2] + END_STAFF_OFFSET;
			[self limitImageList:imageList to:system];
			if ([self doSlurCalcStart:staff :imageList]) {
				[self resetOffsets];   // this resets all next slurs
			}
		}
		else {
			if (nextSlur) {
				nextSlur = nil;
			}
			staff = [[noteList objectAtIndex:0] staffAssoc];
			x3 = [[noteList lastObject] x1];
			[self limitImageList:imageList to:system];
			if ([self doSlurCalc:staff :imageList]) {
				[self resetOffsets];	// this resets all next slurs
			}
		}
		[imageList removeAllObjects];
	}
}
/*****************************/
- (void)calcSingleCoords
{
    System *system;
	id lastImage = nil;
	id firstNote;
	NWStaff *staff;
	NSMutableArray *imageList;
    if ([noteList count] > 1) {
		firstNote = [noteList objectAtIndex:0];
        system = [score existingSystemFromMeasure:[firstNote measureNum]];
		x1 = [firstNote x1];
		lastImage = [self findFirstNoteNotOnSystem:system];
		imageList = [NSMutableArray arrayWithArray:noteList];
		if (lastImage) {
			staff = [[noteList objectAtIndex:0] staffAssoc];
			x3 = [staff x2] + END_STAFF_OFFSET;
			[self limitImageList:imageList to:system];
			if ([self doSlurCalcStart:staff :imageList]) {
				[self resetOffsets];	// this resets all next slurs
				if (nextSlur) [nextSlur updateSlurCoords];
			}
		}
		else {
			staff = [[noteList objectAtIndex:0] staffAssoc];
			x3 = [[noteList lastObject] x1];
			[self limitImageList:imageList to:system];
			if ([self doSlurCalc:staff :imageList]) {
				[self resetOffsets];	// this resets all next slurs
			}
		}
		[imageList removeAllObjects];
    }
}
/*************************/
- (void)limitImageList:(NSMutableArray *)imageList to:(System *)system
{
	NSEnumerator *enum1 = [imageList objectEnumerator];
	id image;
	NSMutableArray *imagesToRemove = [NSMutableArray array];
	while ((image = [enum1 nextObject])) {
		if ([score existingSystemFromMeasure:[image measureNum]] != system) {
			[imagesToRemove addObject:image];
		}
	}
	[imageList removeObjectsInArray:imagesToRemove];
}
/**************************/
- (BOOL)allNotesUp:(NSMutableArray *)imageList  // KAH MODIFIED....
{
    id image;
    //	id lastImage = [imageList lastObject];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if ([image direction] == DOWN) return NO;
    }
    return YES;
}
/**************************/
- (BOOL)onlyLastNoteUp:(NSMutableArray *)imageList
{
	int i;
	id chord;
	if ([imageList count] < 3) return NO;
	chord = [[imageList lastObject] chord];
	if ([[imageList objectAtIndex:0] direction] == UP) return NO;
	if ([[imageList lastObject] direction] == DOWN) return NO;
	for (i = 0; i < [imageList count] - 1; ++i) {
		if ([[imageList objectAtIndex:i] direction] == UP) {
			if (chord == nil || chord != [[imageList objectAtIndex:i] chord]) return NO;
		}
	}
	return YES;
}
/**************************/
- (BOOL)allNotesSameDirection:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    int dir;
    if ([imageList count]) {
        image = [enum1 nextObject];
        dir = [image direction];
        while ((image = [enum1 nextObject])) {
            if ([image direction] != dir) return NO;
        }
    }
    return YES;
}
/**************************/
- (BOOL)allNotesSameDirectionExceptLast:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
	id lastImage = [imageList lastObject];
    int dir;
    if ([imageList count] > 1) {
        image = [enum1 nextObject];
        dir = [image direction];
		if ([image direction] != dir && image != lastImage) return NO;
	}
	return YES;
}
/*****************************/
- (NSPoint)findHighestHead:(NSMutableArray *)imageList :(float)y1Pos :(float)y2Pos
{
	NSPoint returnPoint = NSZeroPoint;
	int i;
	id image;
	float distFromCentre = 0.0;
	float midY, midX, testCentre;
	float x1Pos = [[imageList objectAtIndex:0] x1];
	float x2Pos = [[imageList lastObject] x1];
	
	returnPoint = NSMakePoint((x1Pos + x2Pos) / 2.0, (y1Pos > y2Pos ? y1Pos : y2Pos)); //default position...
	
	
	if ([imageList count] < 3) return returnPoint;
	
	float highest = 0.0;
	float current = 0.0;
	
	midX = ([[imageList objectAtIndex:0] x1] + [[imageList lastObject] x1]) / 2.0;
	for (i = 1; i < [imageList count]; i++) {
		image = [imageList objectAtIndex:i];
		midY = [image y1] + SLUR_OFFSET;
		
		current = [self calcDistanceFrom:x1Pos :y1Pos :x2Pos :y2Pos :[image x1] :midY];
		if (current > highest) {
			returnPoint = NSMakePoint([image x1], midY);
			highest = current;
			distFromCentre = khAbs([image x1] - midX);
		}
		else if (current == highest) {
			testCentre = khAbs([image x1] - midX);
			if (testCentre > distFromCentre) {
				distFromCentre = testCentre;
				returnPoint = NSMakePoint([image x1], midY);
				highest = current;
			}
		}
	}
	return returnPoint;
}
/*****************************/
- (NSPoint)findLowestHead:(NSMutableArray *)imageList :(float)y1Pos :(float)y2Pos
{
	NSPoint returnPoint = NSZeroPoint;
	int i;
	float distFromCentre = 0.0;
	float midY, midX, testCentre;
	float x1Pos = [[imageList objectAtIndex:0] x1];
	float x2Pos = [[imageList lastObject] x1];
	id image;
	
	returnPoint = NSMakePoint((x1Pos + x2Pos) / 2.0, (y1Pos < y2Pos ? y1Pos : y2Pos)); //default position...
    
	midX = ([[imageList objectAtIndex:0] x1] + [[imageList lastObject] x1]) / 2.0;
	if ([imageList count] < 3) return returnPoint;
	
	float lowest = 0.0;
	float current = 0.0;
    
	for (i = 1; i < [imageList count]; i++) {
		image = [imageList objectAtIndex:i];
		midY = [image y1] - SLUR_OFFSET;
		
		current = [self calcDistanceFrom:x1Pos :y1Pos :x2Pos :y2Pos :[image x1] :midY];
        
		if (current < lowest) {
			returnPoint = NSMakePoint([image x1], midY);
			lowest = current;
			distFromCentre = khAbs([image x1] - midX);
		}
		else if (current == lowest) {
			testCentre = khAbs([image x1] - midX);
			if (testCentre > distFromCentre) {
				distFromCentre = testCentre;
				returnPoint = NSMakePoint([image x1], midY);
				lowest = current;
			}
		}
	}
	return returnPoint;
}

/*****************************/
- (float)calcDistanceFrom:(float) x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos :(float)noteX :(float)noteY
{
	float diff = 0.0;
	float intersectY = x1Pos;
	if (x2Pos != x1Pos) {
		float slope = (y2Pos - y1Pos) / (x2Pos - x1Pos);
		intersectY = (slope * (noteX - x1Pos)) + y1Pos;
		float angleTheta = atan2( (y2Pos - y1Pos), (x2Pos - x1Pos));
		float angleAlpha = (M_PI * .5) - angleTheta;
		float distA = noteY - intersectY;
		float distY = sin(angleAlpha) * distA;
		return distY;
	}
	return diff;
}
/*****************************/
- (NSPoint)findHighestPoint:(NSMutableArray *)imageList :(float)y1Pos :(float)y2Pos
{
	NSPoint returnPoint = NSZeroPoint;
	int i;
	id image;
	id lastImage = [imageList lastObject];
	id lastChord = [lastImage chord];
	BOOL lastNoteException = NO;
	float distFromCentre = 0.0;
	float midY, midX, testCentre;
	float x1Pos = [[imageList objectAtIndex:0] x1];
	float x2Pos = [[imageList lastObject] x1];
	
	returnPoint = NSMakePoint((x1Pos + x2Pos) / 2.0, (y1Pos > y2Pos ? y1Pos : y2Pos)); //default position...
	
	
	if ([imageList count] < 3) return returnPoint;
	if ([self onlyLastNoteUp:imageList]) lastNoteException = YES;
	
	float highest = 0.0;
	float current = 0.0;
	
	midX = ([[imageList objectAtIndex:0] x1] + [[imageList lastObject] x1]) / 2.0;
	for (i = 1; i < [imageList count]; i++) {
		image = [imageList objectAtIndex:i];
		if ((image == lastImage && lastNoteException) ||
			(lastChord && [image chord] == lastChord && lastNoteException)) midY = [image graceNoteSlurAbove] + SLUR_OFFSET;
		else midY = [image slurTop] + SLUR_OFFSET;
		
		current = [self calcDistanceFrom:x1Pos :y1Pos :x2Pos :y2Pos :[image x1] :midY];
		if (current > highest) {
			returnPoint = NSMakePoint([image x1], midY);
			highest = current;
			distFromCentre = khAbs([image x1] - midX);
		}
		else if (current == highest) {
			testCentre = khAbs([image x1] - midX);
			if (testCentre > distFromCentre) {
				distFromCentre = testCentre;
				returnPoint = NSMakePoint([image x1], midY);
				highest = current;
			}
		}
	}
	return returnPoint;
}
/*****************************/
- (NSPoint)findLowestPoint:(NSMutableArray *)imageList :(float)y1Pos :(float)y2Pos
{
	NSPoint returnPoint = NSZeroPoint;
	int i;
	float distFromCentre = 0.0;
	float  midY, midX, testCentre;
	id image;
	float x1Pos = [[imageList objectAtIndex:0] x1];
	float x2Pos = [[imageList lastObject] x1];
	
	returnPoint = NSMakePoint((x1Pos + x2Pos) / 2.0, (y1Pos < y2Pos ? y1Pos : y2Pos)); //default position...
    
	midX = ([[imageList objectAtIndex:0] x1] + [[imageList lastObject] x1]) / 2.0;
	if ([imageList count] < 3) return returnPoint;
	
	float lowest = 0.0;
	float current = 0.0;
    
	for (i = 1; i < [imageList count]; i++) {
		image = [imageList objectAtIndex:i];
		midY = [image slurBottom] - SLUR_OFFSET;
		
		current = [self calcDistanceFrom:x1Pos :y1Pos :x2Pos :y2Pos :[image x1] :midY];
        
		if (current < lowest) {
			returnPoint = NSMakePoint([image x1], midY);
			lowest = current;
			distFromCentre = khAbs([image x1] - midX);
		}
		else if (current == lowest) {
			testCentre = khAbs([image x1] - midX);
			if (testCentre > distFromCentre) {
				distFromCentre = testCentre;
				returnPoint = NSMakePoint([image x1], midY);
				lowest = current;
			}
		}		
	}
	return returnPoint;
}
/*******************************/
- (float)x1 { return x1 + offsetData.x1; }
- (float)y1 { return y1 + offsetData.y1; }
/*******************************/
- (float)x2 { return x2 + offsetData.x2; }
- (float)y2 { return y2 + offsetData.y2; }
/*******************************/
- (float)x3 { return x3 + offsetData.x3; }
- (float)y3 { return y3 + offsetData.y3; }
/*******************************/
- (void)adjustToStaff
{
//	float delta3 = y4 - y1;
//	float delta4 = y5 - y1;
	[self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace]) - offsetData.y1];
	[self sety2:[staffAssoc y1] + (steps2 * [staffAssoc staffSpace]) - offsetData.y2];
	[self sety3:[staffAssoc y1] + (steps3 * [staffAssoc staffSpace]) - offsetData.y3];
	[self sety4:[staffAssoc y1] + (steps4 * [staffAssoc staffSpace]) - offsetDataY4];
	[self sety5:[staffAssoc y1] + (steps5 * [staffAssoc staffSpace]) - offsetDataY5];
//	[self sety4:y1 + delta3];
//	[self sety5:y1 + delta4];
	[self realignMidPoint];
	[self getExtendedEraseRect];
	if (nextSlur) [nextSlur adjustToStaff];
}
/*******************************/
- (void)adjustToSpine
{
	MSpine *spine4, *spine5;
	MSpine *spine = [score spineFromMeasure:measureNum];
    //	MSpine *spine2 = [score spineFromMeasure:measureNum2];
	MSpine *spine3 = [score spineFromMeasure:measureNum3];
	[self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    //	[self setx2:[spine2 getBeatPos:[self beatPos2]] + [staffAssoc x1]];
	[self setx3:[spine3 getBeatPos:[self beatPos3]] + [staffAssoc x1]];
    //	[score checkThirdPoint:self];  // should never be needed...
	spine4 = [score spineFromMeasure:measureNum4];
	spine5 = [score spineFromMeasure:measureNum5];
	[self setx4:[spine4 getBeatPos:[self beatPos4]] + [staffAssoc x1]];
	[self setx5:[spine5 getBeatPos:[self beatPos5]] + [staffAssoc x1]];
    //	[score checkSlurFourthPoint:self]; // should never be needed...
    //	[score checkSlurFifthPoint:self]; // should never be needed...
	[self realignMidPoint]; // use this rather than calculating the x2 from beatPos...
	[self getExtendedEraseRect];
	if (nextSlur) [nextSlur adjustToSpine];
}
/*******************************/
- (void)countSteps
{
    float baseLine =  [staffAssoc y1];
    float spaceHeight = [staffAssoc pointSize] / 8;
    steps = iRound(([self y1]-baseLine)/ spaceHeight);
}
/*******************************/
- (void)countSteps2
{
    float baseLine =  [staffAssoc y1];
    float spaceHeight = [staffAssoc pointSize] / 8;
    steps2 = iRound(([self y2]-baseLine)/ spaceHeight);
}
/*******************************/
- (void)countSteps3
{
    float baseLine =  [staffAssoc y1];
    float spaceHeight = [staffAssoc pointSize] / 8;
    steps3 = iRound(([self y3]-baseLine)/ spaceHeight);
}
/*******************************/
- (void)calcOffsets
{
	beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
	if ([noteList count]) [self setStaffAssoc:[[noteList objectAtIndex:0] staffAssoc]];
	[self countSteps];
	[self calcOffsets2];
	[self calcOffsets3];
	[self calcOffsets4];
	[self calcOffsets5];
	if (nextSlur) [nextSlur calcOffsets];
}
/*******************************/
- (void)calcOffsets2
{
	[self countSteps2];
}
/*******************************/
- (void)calcOffsets3
{
	[self countSteps3];
}
/*******************************/
- (void)setIsDottedLine:(int)dashType
{
    dashLineType = dashType;
	if (nextSlur) [nextSlur setIsDottedLine:dashType];
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
	float deltaX = pos.x - [self x1];
	float deltaY = pos.y - [self y1];
	offsetData.x1 = pos.x - x1;
	offsetData.y1 = pos.y - y1;
	if (![self gotFourthCP]) {
		offsetDataY4 += deltaY;
		offsetDataX4 += deltaX;
		[self realignMidPoint];
	}
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
	float deltaY = pos.y - [self y2];
	float deltaX = pos.x - [self x2];
    
	if (![self gotFourthCP]) {
		offsetDataY4 += deltaY;
		offsetDataX4 += deltaX;
	}
	if (![self gotFifthCP]) {
		offsetDataX5 += deltaX;
		offsetDataY5 += deltaY;
	}
    //	[self setRatios];
	[self calculateAngleAndDistance];
	[self realignMidPoint];
}

/*******************************/
- (void)adjustToNewPoint3:(NSPoint)pos
{
	float deltaX = pos.x - [self x3];
	float deltaY = pos.y - [self y3];
	offsetData.x3 = pos.x - x3;
	offsetData.y3 = pos.y - y3;
	if (![self gotFifthCP]) {
		offsetDataY5 += deltaY;
		offsetDataX5 += deltaX;
 		[self realignMidPoint];
	}
}
/*******************************/
static float getSmallest5(float v1, float v2, float v3, float v4, float v5)
{
	float small = v1;
	if (v2 < small) small = v2;
	if (v3 < small) small = v3;
	if (v4 < small) small = v4;
	if (v5 < small) small = v5;
	return small;
}
/*******************************/
static float getLargest5(float v1, float v2, float v3, float v4, float v5)
{
	float large = v1;
	if (v2 > large) large = v2;
	if (v3 > large) large = v3;
	if (v4 > large) large = v4;
	if (v5 > large) large = v5;
	return large;
}
/*******************************/
- (NSMutableArray *)noteList
{
    return noteList;
}
/*******************************/
- (id)firstImage
{
	if ([noteList count]) {
		return [noteList objectAtIndex:0];
	}
	return nil;
}

/*******************************/
- (id)lastImage
{
	if ([noteList count]) {
		return [noteList lastObject];
	}
	return nil;
}
/*******************************/
- (void)setOffsetData:(SlurOffsetData *)sData
{
	offsetData.x1 = sData->x1;
	offsetData.y1 = sData->y1;
	offsetData.x2 = sData->x2;
	offsetData.y2 = sData->y2;
	offsetData.x3 = sData->x3;
	offsetData.y3 = sData->y3;
}
/*******************************/
- (NWExtendedSlur *)nextSlur { return nextSlur; }
- (int)direction { return direction; }
- (int)forceDirection { return forceDirection; }
- (void)setForceDirection:(int)fdir { forceDirection = fdir; }
- (void)setSlurDirection:(int)dir { direction = dir; }
/*******************************/
- (NSRect)getEraseRect
{
	NSRect theRect;
	float lowest, highest, left, right;
	lowest = getSmallest5([self y1],[self y2],[self y3], [self y4], [self y5]);
	highest = getLargest5([self y1],[self y2],[self y3], [self y4], [self y5]);
	left = getSmallest5([self x1],[self x2],[self x3], [self x4], [self x5]);
	right = getLargest5([self x1],[self x2],[self x3], [self x4], [self x5]);
	theRect = NSMakeRect(left-pointSize*.5, lowest-pointSize*.5,  right-left + pointSize, (highest-lowest) + pointSize);
	NSInsetRect(theRect, pointSize*-.5, pointSize*-.5);
	if (nextSlur) theRect = NSUnionRect(theRect, [nextSlur getEraseRect]);
	return theRect;
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    int activity = [CONTROLLER activity];
    [saveNotes removeAllObjects];
    [self createSaveNotes];
	[super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
		[aCoder encodeFloat:offsetData.x1 forKey:@"offsetData_x1"];
		[aCoder encodeFloat:offsetData.y1 forKey:@"offsetData_y1"];
		[aCoder encodeFloat:offsetData.x2 forKey:@"offsetData_x2"];
		[aCoder encodeFloat:offsetData.y2 forKey:@"offsetData_y2"];
		[aCoder encodeFloat:offsetData.x3 forKey:@"offsetData_x3"];
		[aCoder encodeFloat:offsetData.y3 forKey:@"offsetData_y3"];
		[aCoder encodeInt:direction forKey:@"direction"];
		[aCoder encodeInt:forceDirection forKey:@"forceDirection"];
		[aCoder encodeObject:saveNotes forKey:@"saveNotes"];
		[aCoder encodeFloat:offsetDataX4 forKey:@"offsetDataX4"];
		[aCoder encodeFloat:offsetDataY4 forKey:@"offsetDataY4"];
		[aCoder encodeFloat:offsetDataX5 forKey:@"offsetDataX5"];
		[aCoder encodeFloat:offsetDataY5 forKey:@"offsetDataY5"];
		if (activity == SAVING_FILE) [aCoder encodeObject:nextSlur forKey:@"nextSlur"];
	}
	else {
		[aCoder encodeValueOfObjCType:"{ffffff}" at:&offsetData];
		[aCoder encodeValuesOfObjCTypes:"ii", &direction, &forceDirection];
		[aCoder encodeObject:saveNotes];
		[aCoder encodeValuesOfObjCTypes:"ffff", &offsetDataX4, &offsetDataY4, &offsetDataX5, &offsetDataY5];
		if (activity == SAVING_FILE) [aCoder encodeObject:nextSlur];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		offsetData.x1 = [aDecoder decodeFloatForKey:@"offsetData_x1"];
		offsetData.y1 = [aDecoder decodeFloatForKey:@"offsetData_y1"];
		offsetData.x2 = [aDecoder decodeFloatForKey:@"offsetData_x2"];
		offsetData.y2 = [aDecoder decodeFloatForKey:@"offsetData_y2"];
		offsetData.x3 = [aDecoder decodeFloatForKey:@"offsetData_x3"];
		offsetData.y3 = [aDecoder decodeFloatForKey:@"offsetData_y3"];
		direction = [aDecoder decodeIntForKey:@"direction"];
		forceDirection = [aDecoder decodeIntForKey:@"forceDirection"];
		saveNotes = [aDecoder decodeObjectForKey:@"saveNotes"];
		noteList = [[NSMutableArray alloc] initWithCapacity:2];
		if (activity == OPENING_FILE && rVersion < 316) {
			offsetDataY4 = offsetDataY5 = 0.0;
			offsetDataX4 = offsetDataX5 = 0.0;
		}
		else {
			offsetDataX4 = [aDecoder decodeFloatForKey:@"offsetDataX4"];
			offsetDataY4 = [aDecoder decodeFloatForKey:@"offsetDataY4"];
			offsetDataX5 = [aDecoder decodeFloatForKey:@"offsetDataX5"];
			offsetDataY5 = [aDecoder decodeFloatForKey:@"offsetDataY5"];
		}
		
		if (activity == OPENING_FILE) nextSlur = [aDecoder decodeObjectForKey:@"nextSlur"];
	}
	else {
		[aDecoder decodeValueOfObjCType:"{ffffff}" at:&offsetData];
		[aDecoder decodeValuesOfObjCTypes:"ii", &direction, &forceDirection];
		saveNotes = [aDecoder decodeObject];
		noteList = [[NSMutableArray alloc] initWithCapacity:2];
		if (activity == OPENING_FILE && rVersion < 316) {
			offsetDataY4 = offsetDataY5 = 0.0;
			offsetDataX4 = offsetDataX5 = 0.0;
		}
		else {
			[aDecoder decodeValuesOfObjCTypes:"ffff", &offsetDataX4, &offsetDataY4, &offsetDataX5, &offsetDataY5];
		}
		if (activity == OPENING_FILE) nextSlur = [aDecoder decodeObject];
	}
    if (activity == PASTING || activity == EXACT_PASTING || activity == UNDO) {
		score = SCORE;
		[score addSlurToScore:self];
    }
	return self;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
	register int i;
    [super copyDataTo:newObj];
	[newObj setOffsetData:&offsetData];
	[newObj setOffsetDataX4:offsetDataX4];
	[newObj setOffsetDataY4:offsetDataY4];
	[newObj setOffsetDataX5:offsetDataX5];
	[newObj setOffsetDataY5:offsetDataY5];
	for (i = 0; i < [noteList count]; i++) {
        [[newObj noteList] addObject:[noteList objectAtIndex:i]];
	}
	[newObj setForceDirection:forceDirection];
	[newObj setSlurDirection:direction];
}
/*******************************/
- (void)buildGuido:(NSMutableString *)stream
{
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWSmartSlur *newObj = [[NWSmartSlur allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
    score = theScore;
	if (nextSlur) [nextSlur linkObjects:theScore :self];
	[score addSlurToScore:self];
}
/*******************************/
- (void)removeNoteFromSlur:(NWNote *)note
{
	if ([note hasSlur] && [note slurObject]) {
		[note setWasInSlur:[note slurObject]];
		[note clearSlur];
		[noteList removeObject:note]; // should set a wasInSlur variable -- like in Beams
		[self calcCoords];
	}
}
/*******************************/
- (void)removeNoteFromSlurNoRecalc:(NWNote *)note
{
	if ([note hasSlur] && [note slurObject]) {
		[note clearSlur];
		[noteList removeObject:note];
	}
}
/*******************************/
- (void)preRelease
{
#ifdef DEBUG_NA
	NSLog(@"PreRelease NWSmartSlur\n");
#endif
	[noteList makeObjectsPerformSelector:@selector(clearSlur)];
	[noteList removeAllObjects];
	noteList = nil;
    //	while ([self retainCount] > 2) [self release];
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWSmartSlur\n");
#endif
	if (noteList) {
		[noteList removeAllObjects];
	}
	if (saveNotes) {
		[saveNotes removeAllObjects];
	}
}
/*******************************/
/*******************************/
/*******************************/
- (id)checkCPAgainstRect:(NSRect)checkRect onPage:(int)whichPage
{
	return nil;
}
/*******************************/
- (id)checkCPAgainstPt:(NSPoint)pt onPage:(int)whichPage
{
	return nil;
}

/*******************************/
/*******************************/
/*******************************/
- (id)checkCPAgainstRect:(NSRect)checkRect;
{
	if ([super checkCPAgainstRect:checkRect]) return self;
	else if (nextSlur) return [nextSlur checkCPAgainstRect:checkRect];
    return nil;
}
/*******************************/
- (id)checkCPAgainstNextRect:(NSRect)checkRect;
{
	if ([super checkCPAgainstNextRect:checkRect]) return self;
	else if (nextSlur) return [nextSlur checkCPAgainstNextRect:checkRect];
    return nil;
}
/*******************************/
- (id)checkCPAgainstRects:(const NSRect *)rectList :(int)count
{
	if ([super checkCPAgainstRects:rectList :count]) return self;
	else if (nextSlur) return [nextSlur checkCPAgainstRects:rectList :count];
    return nil;
}
/*******************************/
- (id)checkCPAgainstPt:(NSPoint)checkPoint
{
	if ([super checkCPAgainstPt:checkPoint]) return self;
	else if (nextSlur) return [nextSlur checkCPAgainstPt:checkPoint];
    return nil;
}
/*******************************/
/*******************************/
/*******************************/
/*******************************/
- (void)createSaveNotes
{
    int theID;
    int what = [CONTROLLER activity];
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id note;
    while ((note = [enum1 nextObject])) {
        theID = [note imageID];
        if ((what == COPYING || what == EXTRACTING) && isAChord([note routineCode]))
            theID = [[[note noteList] objectAtIndex:0] imageID];
        [saveNotes addObject:[NSNumber numberWithInt:theID]];
    }
}
/*******************************/
- (id)findNoteInList:(NSMutableArray *)pasteList withID:(int)lostID
{
    id image, cImage;
    NSEnumerator *enum1 = [pasteList objectEnumerator];
    NSEnumerator *enum2;
    while ((image = [enum1 nextObject])) {
        if ([image imageID] == lostID) return image;
        if (isAChord([image routineCode])) {
            enum2 = [[image noteList] objectEnumerator];
            while ((cImage = [enum2 nextObject])) {
                if ([cImage imageID] == lostID) {
                    return image;
                }
            }
        }
		
    }
    return nil;
}
/*******************************/
- (id)findNoteInList:(NSMutableArray *)pasteList withID:(int)lostID andScore:(id)theScore
{
    id image, cImage;
    NSEnumerator *enum1 = [pasteList objectEnumerator];
    NSEnumerator *enum2;
    while ((image = [enum1 nextObject])) {
        if ([image imageID] == lostID && [image score] == theScore) {
            return image;
        }
        if (isAChord([image routineCode])) {
            enum2 = [[image noteList] objectEnumerator];
            while ((cImage = [enum2 nextObject])) {
                if ([cImage imageID] == lostID && [cImage score] == theScore) {
                    return image;
                }
            }
        }
    }
    return nil;
}
/*******************************/
- (int)lastMeasureNum
{
	NWExtendedSlur *next = nextSlur;
	int mNum = measureNum;
	if (!next) return measureNum;
	while (next) {
		mNum = [next measureNum];
		next = [next nextSlur];
	}
	return mNum;
}
/*******************************/
// THIS IS BEING USED PROPERLY IN EXTRACTION -- CHORDS ARE USED.... BUT NOT IN EXACT PASTE
- (void)findAllSavedNotesInList:(NSMutableArray *)pasteList withID:(int)lostID
{
    id image, cImage, addImage;
    NSEnumerator *enum1 = [pasteList objectEnumerator];
    NSEnumerator *enum2, *enum3;
    while ((image = [enum1 nextObject])) {
		if (isAnyNote([image routineCode])) {
			if ([image saveID] == lostID) {
				[noteList addObject:image];
				[image setSlur:self];
			}
		}
		if (isAChord([image routineCode])) {
			enum2 = [[image noteList] objectEnumerator];
			while ((cImage = [enum2 nextObject])) {
				if ([cImage saveID] == lostID) {
					enum3 = [[image noteList] objectEnumerator];
					while ((addImage = [enum3 nextObject])) {
						if ([noteList indexOfObject:addImage] == NSNotFound) {
							[noteList addObject:addImage];
							[addImage setSlur:self];
						}
					}
					[image setSlur:self];
				}
			}
		}
    }
}
/*******************************/
- (id)findSavedNoteInList:(NSMutableArray *)pasteList withID:(int)lostID
{
    id image, cImage;
    NSEnumerator *enum1 = [pasteList objectEnumerator];
    NSEnumerator *enum2;
    while ((image = [enum1 nextObject])) {
		if (isAnyNote([image routineCode])) {
			if ([image saveID] == lostID) return image;
			if (isAChord([image routineCode])) {
				enum2 = [[image noteList] objectEnumerator];
				while ((cImage = [enum2 nextObject])) {
					if ([cImage saveID] == lostID) {
						return image;
					}
				}
			}
		}
    }
    return nil;
}
/*******************************/
- (id)findSavedNoteInList:(NSMutableArray *)pasteList withID:(int)lostID andScore:(id)theScore
{
    id image, cImage;
    NSEnumerator *enum1 = [pasteList objectEnumerator];
    NSEnumerator *enum2;
    while ((image = [enum1 nextObject])) {
		if (isAnyNote([image routineCode])) {
			if ([image saveID] == lostID && [image score] == theScore) {
				return image;
			}
			if (isAChord([image routineCode])) {
				enum2 = [[image noteList] objectEnumerator];
				while ((cImage = [enum2 nextObject])) {
					if ([cImage saveID] == lostID && [cImage score] == theScore) {
						return image;
					}
				}
			}
		}
    }
    return nil;
}
/*******************************/
- (void)reconnectNotes // this is from used in undo -- the noteList should still be valid
{
    NSEnumerator *enum1 = [noteList objectEnumerator];
    id note;
    while ((note = [enum1 nextObject])) {
        if (isAnyNote([note routineCode])) {
			if ([note slurObject] && [note hasSlur]) {
				[note setWasInSlur:[note slurObject]];
			}
			[note setSlur:self];
		}
	}
 	[self calcCoords];
}
/*******************************/
- (void)rebuildNoteList
{
    int saveID;
    id foundNote = nil;
    int count = 0;
    NSEnumerator *enum1 = [saveNotes objectEnumerator];
    id note;
    while ((note = [enum1 nextObject])) {
        if ([note isKindOfClass:[NSNumber class]]) {
            saveID = [note intValue];
            foundNote = [score findNoteImageWithID:saveID beginningAt:measureNum :voiceNum];
            if (foundNote) {
                if (![noteList containsObject:foundNote]) {
                    [noteList addObject:foundNote];
                    [foundNote setSlur:self];
                }
            }
            else fprintf(stderr, "NO SMART SLUR FOUND\n");
            count++;
        }
        else {
            [CONTROLLER flashError];
            fprintf(stderr, "CORRUPTED SLUR IN MEASURE %d\n", measureNum+1);
        }
    }
}
/*******************************/
- (id)rebuildNoteListFrom:(NSMutableArray *)pasteList
{
    int saveID;
    NSEnumerator *enum1 = [saveNotes objectEnumerator];
    id note;
    while ((note = [enum1 nextObject])) {
        if ([note isKindOfClass:[NSNumber class]]) {
            saveID = [note intValue];
            [self findAllSavedNotesInList:pasteList withID:saveID];
        }
    }
    if ([noteList count] < 2) return nil;
	[self calcCoords];
    return self;
}
/*******************************/
- (id)rebuildNoteListFrom:(NSMutableArray *)pasteList inScore:(id)theScore
{
    int saveID;
    id foundNote = nil;
    int count = 0;
    NSEnumerator *enum1 = [saveNotes objectEnumerator];
    id note;
    while ((note = [enum1 nextObject])) {
        if ([note isKindOfClass:[NSNumber class]]) {
            saveID = [note intValue];
            foundNote = [self findSavedNoteInList:pasteList withID:saveID andScore:theScore];
            if (foundNote) {
                [noteList addObject:foundNote];
                [foundNote setSlur:self];
            }
            count++;
        }
    }
    if ([noteList count] < 2) return nil;
	[self calcCoords];
    return self;
}
/*******************************/
- (BOOL)crossesPage
{
	if (!nextSlur) return NO;
	if (![score onSamePage:self :nextSlur]) return YES; // needs to extend to all nextSlurs
	return [nextSlur crossesPage];
}
/*******************************/
- (void)removeSlur
{
    id note;
	NWSmartSlur *prevSlur;
	NSEnumerator *enum1 = [noteList objectEnumerator];
    while ((note = [enum1 nextObject])) {
		if ([note wasInSlur] && [note wasInSlur] != self) {
			prevSlur = [note wasInSlur];
			[prevSlur insertNoteInList:note];
			[note setSlur:prevSlur];
			[note setWasInSlur:self];
		}
		else {
			[note setWasInSlur:self];
			[note clearSlur];
		}
    }
    //	[noteList removeAllObjects]; // we need to keep a reference to the notes in case we reinstate the slur....
}
/*******************************/
- (void)addNoteInRedo:(id)newNote
{
	NSEnumerator *enum1;
	id image;
	BOOL alreadyExists = NO;
	enum1 = [noteList objectEnumerator];
	while ((image = [enum1 nextObject])) {
		if (image == newNote) {
			alreadyExists = YES;
			break;
		}
	}
	if (!alreadyExists) [self insertNoteInList:newNote];
	[newNote setSlur:self];
	[self calcCoords];
}
/*******************************/
- (NSRect)getControlRect3
{
	NSRect theRect = NSMakeRect([self x3]-CP_WIDTH, [self y3]-CP_HEIGHT,  CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}
/*******************************/
- (NSRect)getControlRect2
{
	NSRect theRect = NSMakeRect([self x2]-CP_WIDTH, [self y2]-CP_HEIGHT,  CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}
/*******************************/
- (NSRect)getControlRect1
{
	NSRect theRect = NSMakeRect([self x1]-CP_WIDTH, [self y1]-CP_HEIGHT,  CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}

/*******************************/
/*******************************/
/*******************************/
/*******************************/
- (NSRect)getControlRect4
{
	NSRect theRect = NSMakeRect([self x4]-CP_WIDTH, [self y4]-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}
/*******************************/
- (NSRect)getControlRect5
{
	NSRect theRect = NSMakeRect([self x5]-CP_WIDTH, [self y5]-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
	return theRect;
}
/*******************************/
- (void)adjustToNewPoint4:(NSPoint)pos
{
	offsetDataX4 = pos.x - x4;
	offsetDataY4 = pos.y - y4;
	[self realignMidPoint];
}
/*******************************/
- (void)adjustToNewPoint5:(NSPoint)pos
{
	offsetDataX5 = pos.x - x5;
	offsetDataY5 = pos.y - y5;
	[self realignMidPoint];
}
/*******************************/
- (void)countSteps4
{
	float baseLine =  [staffAssoc y1];
	float spaceHeight = [staffAssoc pointSize]/ 8;
	steps4 = iRound(([self y4] - baseLine) / spaceHeight);
}
/*******************************/
- (void)countSteps5
{
	float baseLine =  [staffAssoc y1];
	float spaceHeight = [staffAssoc pointSize]/ 8;
	steps5 = iRound(([self y5] - baseLine) / spaceHeight);
}

/*******************************/
- (float)x4 { return x4 + offsetDataX4; }
- (float)y4 { return y4 + offsetDataY4; }
/*******************************/
- (float)x5 { return x5 + offsetDataX5; }
- (float)y5 { return y5 + offsetDataY5; }
/*******************************/
- (float)offsetDataY4 { return offsetDataY4; }
- (float)offsetDataY5 { return offsetDataY5; }
- (void)setOffsetDataY4:(float)off {offsetDataY4 = off; }
- (void)setOffsetDataY5:(float)off {offsetDataY5 = off; }
- (float)offsetDataX4 { return offsetDataX4; }
- (float)offsetDataX5 { return offsetDataX5; }
- (void)setOffsetDataX4:(float)off {offsetDataX4 = off; }
- (void)setOffsetDataX5:(float)off {offsetDataX5 = off; }
/*******************************/
- (void)drawOutline
{
	if (x4 != 0.0 && x5 != 0.0) {
		NSPoint p1 = NSMakePoint(x1 + offsetData.x1, y1 + offsetData.y1);
		NSPoint p2 = NSMakePoint(x2 + offsetData.x2, y2 + offsetData.y2);
		NSPoint p3 = NSMakePoint(x3 + offsetData.x3, y3 + offsetData.y3);
		NSPoint p4 = NSMakePoint(x4 + offsetDataX4, y4 + offsetDataY4);
		NSPoint p5 = NSMakePoint(x5 + offsetDataX5, y5 + offsetDataY5);
        [DRAWER PSSlurOutlet:p1 :p2 :p3 :p4 :p5 :pointSize];
		[self drawExtraPoints];
	}
}
/******************************/
- (void)drawExtraPoints
{
	if (x4 > 0.0 && x5 > 0.0) {
		[[NSColor grayColor] set];
		float x2Pos = x2 + offsetData.x2;
		float y2Pos = y2 + offsetData.y2;
		float x4Pos = x4 + offsetDataX4;
		float y4Pos = y4 + offsetDataY4;
		float x5Pos = x5 + offsetDataX5;
		float y5Pos = y5 + offsetDataY5;
        [DRAWER PSFillOval:[self x1]-CONTROLPOINT_HALFWIDTH :[self y1]-CONTROLPOINT_HALFWIDTH :CONTROLPOINT_WIDTH :CONTROLPOINT_WIDTH];
         [DRAWER PSFillOval:x2Pos-CONTROLPOINT_HALFWIDTH :y2Pos-CONTROLPOINT_HALFWIDTH :CONTROLPOINT_WIDTH :CONTROLPOINT_WIDTH];
         [DRAWER PSFillOval:[self x3]-CONTROLPOINT_HALFWIDTH :[self y3]-CONTROLPOINT_HALFWIDTH :CONTROLPOINT_WIDTH :CONTROLPOINT_WIDTH];
         [DRAWER PSFillOval:x4Pos-CONTROLPOINT_HALFWIDTH :y4Pos-CONTROLPOINT_HALFWIDTH :CONTROLPOINT_WIDTH :CONTROLPOINT_WIDTH];
         [DRAWER PSFillOval:x5Pos-CONTROLPOINT_HALFWIDTH :y5Pos-CONTROLPOINT_HALFWIDTH :CONTROLPOINT_WIDTH :CONTROLPOINT_WIDTH];
	}
}
/*******************************/
- (void)realignMidPoint
{
	float x2Pos = ([self x4] + [self x5]) / 2.0;
	float y2Pos = ([self y4] + [self y5]) / 2.0;
	x2 = x2Pos - offsetData.x2;
	y2 = y2Pos - offsetData.y2;
}
/*******************************/
/*******************************/
- (void)resetOffsetsSolo
{
	offsetData.x1 = 0.0;
	offsetData.x2 = 0.0;
	offsetData.x3 = 0.0;
	offsetData.y1 = 0.0;
	offsetData.y2 = 0.0;
	offsetData.y3 = 0.0;
	offsetDataX4 = 0.0;
	offsetDataY4 = 0.0;
	offsetDataX5 = 0.0;
	offsetDataY5 = 0.0;
}
/*********************************/
/**************************************/
/*****************************/
- (void)calcSingleCoordsNoReset
{
    System *system;
	id lastImage = nil;
	id firstNote;
	NWStaff *staff;
	NSMutableArray *imageList;
    if ([noteList count] > 1) {
		firstNote = [noteList objectAtIndex:0];
        system = [score existingSystemFromMeasure:[firstNote measureNum]];
		x1 = [firstNote x1];
		lastImage = [self findFirstNoteNotOnSystem:system];
		imageList = [NSMutableArray arrayWithArray:noteList];
		if (lastImage) {
			staff = [[noteList objectAtIndex:0] staffAssoc];
			x3 = [staff x2] + END_STAFF_OFFSET;
			[self limitImageList:imageList to:system];
			if ([self doSlurCalcStart:staff :imageList]) {
			}
		}
		else {
			staff = [[noteList objectAtIndex:0] staffAssoc];
			x3 = [[noteList lastObject] x1];
			[self limitImageList:imageList to:system];
			if ([self doSlurCalc:staff :imageList]) {
			}
		}
		[imageList removeAllObjects];
    }
}

/**************************************/
/**************************************/
/**************************************/
- (void)calcExtraPointsOnNew
{
	
    float curve = [PREFERENCES getSlurCurve];
	float tempX4, tempX5, tempY4, tempY5;
	[self calcExtraPoint:[self x1] :[self y1] :[self x2] :[self y2] :[self x3] :[self y3] :&tempX4 :&tempY4 :&tempX5 :&tempY5 :curve];
	
	NSPoint finalPoint1 = NSMakePoint([self x1], [self y1]);
	NSPoint finalPoint3 = NSMakePoint([self x3], [self y3]);
    
    //	NSLog(@"the DESIRED LOCATIONS ARE X1 Y1 %f %f --- X4 Y4 %f %f --- X5 Y5 %f %f --- X3 Y3 %f %f",
    //		[self x1], [self y1], tempX4, tempY4, tempX5, tempY5, [self x3], [self y3]);
    
	SlurOffsetData origData;
	origData.x1 = offsetData.x1;
	origData.x2 = offsetData.x2;
	origData.x3 = offsetData.x3;
	origData.y1 = offsetData.y1;
	origData.y2 = offsetData.y2;
	origData.y3 = offsetData.y3;
	
	
	[self resetOffsetsSolo];
	[self calcSingleCoordsNoReset];
    
    
	[self calcExtraPoint:x1 :y1 :x2 :y2 :x3 :y3 :&x4 :&y4 :&x5 :&y5 :curve];
    
	offsetData.x1 = finalPoint1.x - [self x1];
	offsetData.y1 = finalPoint1.y - [self y1];
	offsetData.x3 = finalPoint3.x - [self x3];
	offsetData.y3 = finalPoint3.y - [self y3];
	
	float finalX4, finalY4, finalX5, finalY5;
	[self calcExtraPoint:[self x1] :[self y1] :[self x2] :[self y2] :[self x3] :[self y3] :&finalX4 :&finalY4 :&finalX5 :&finalY5 :curve];
	
    //	NSLog(@"SECOND CALC is Y4 %f Y5 %f", finalY4, finalY5);
    //	NSLog(@"FINAL ADJUSTMENT is Y4 %f Y5 %f", finalY4 - tempY4, finalY5 - tempY5 );
	
	offsetDataX4 = tempX4 - finalX4;
	offsetDataY4 = tempY4 - finalY4;
	offsetDataX5 = tempX5 - finalX5;
	offsetDataY5 = tempY5 - finalY5;
    //	NSLog(@"OFFSETS ARE NOW Y4  %f Y5  %f", offsetDataY4, offsetDataY5 );
	
	System *system = [score findSystemFromMeasure:measureNum];
	measureNum4 = [score findMeasureFrom:x4 onSystem:system];
	measureNum5 = [score findMeasureFrom:x5 onSystem:system];
	beatPos4 = [score getBeatPosFromX:x4 inMeasure:measureNum4];
	beatPos5 = [score getBeatPosFromX:x5 inMeasure:measureNum5];
	[self countSteps4];
	[self countSteps5];
	[self realignMidPoint];
	measureNum3 = [score findMeasureFrom:x3 onSystem:system];
	beatPos3 = [score getBeatPosFromX:x3 inMeasure:measureNum3];
	[self countSteps3];
	float postX4 = [self x4];
	float postY4 = [self y4];
	float postX5 = [self x5];
	float postY5 = [self y5];
    //	NSLog(@"the FINAL LOCATIONS ARE X1 Y1 %f %f --- X4 Y4 %f %f --- X5 Y5 %f %f --- X3 Y3 %f %f",
    //		[self x1], [self y1], [self x4], [self y4], [self x5], [self y5], [self x3], [self y3]);
    
	[self calcSingleCoordsNoReset];
	
    //	NSLog(@"the POST FINAL LOCATIONS ARE X1 Y1 %f %f --- X4 Y4 %f %f --- X5 Y5 %f %f --- X3 Y3 %f %f",
    //		[self x1], [self y1], [self x4], [self y4], [self x5], [self y5], [self x3], [self y3]);
	offsetDataX4 += postX4 - [self x4];
	offsetDataY4 += postY4 - [self y4];
	offsetDataX5 += postX5 - [self x5];
	offsetDataY5 += postY5 - [self y5];
	[self realignMidPoint];
	
    //	NSLog(@"the POST POST FINAL LOCATIONS ARE X1 Y1 %f %f --- X4 Y4 %f %f --- X5 Y5 %f %f --- X3 Y3 %f %f",
    //		[self x1], [self y1], [self x4], [self y4], [self x5], [self y5], [self x3], [self y3]);
    
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)doSaveNotes
{
    int theID;
    [saveNotes removeAllObjects];
    NWNote *note;
    NSEnumerator *enum1 = [noteList objectEnumerator];
    while ((note = [enum1 nextObject])) {
        theID = [note imageID];
        [saveNotes addObject:[NSNumber numberWithInt:theID]];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
 - (id)rebuildNoteListIncludingChordsFrom:(NSMutableArray *)pasteList
 {
     int lostID;
     NSEnumerator *enum1 = [saveNotes objectEnumerator];
     id note;
     while ((note = [enum1 nextObject])) {
         if ([note isKindOfClass:[NSNumber class]]) {
             lostID = [note intValue];
            NWNote *image, *cImage, *addImage;
             NSEnumerator *enum1 = [pasteList objectEnumerator];
             NSEnumerator *enum2, *enum3;
             while ((image = [enum1 nextObject])) {
                 if (isAnyNote([image routineCode])) {
                     if ([image imageID] == lostID) {
                         [noteList addObject:image];
                         [image setSlur:self];
                     }
                 }
                 if (isAChord([image routineCode])) {
                     enum2 = [[(NWChord *)image noteList] objectEnumerator];
                     while ((cImage = [enum2 nextObject])) {
                         if ([cImage imageID] == lostID) {
                              enum3 = [[(NWChord *)image noteList] objectEnumerator];
                             while ((addImage = [enum3 nextObject])) {
                                 if ([noteList indexOfObject:addImage] == NSNotFound) {
                                     [noteList addObject:addImage];
                                     [addImage setSlur:self];
                                 }
                             }
                             [image setSlur:self];
                         }
                     }
                 }
             }
         }
     }
     if ([noteList count] < 2) return nil;
     [self calcCoords];
     return self;
 }
/*---------------------------------------*/
/*---------------------------------------*/

/**************************************/
/**************************************/
/*******************************/
@end

