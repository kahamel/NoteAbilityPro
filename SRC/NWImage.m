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
#import "NWAll.h"
#import "NWNoteWriterStaff.h"
extern char guidoString[];
/*******************************/

#define CPNEW ([self pointSize] / 4.0)
#define HALF_CPNEW ([self pointSize] / 8.0)

@implementation NWImage : NSObject

extern NSColor *lizColor;
extern NSColor *voiceTwoColor;
extern NSColor *voiceThreeColor;
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        numCP = 1;
        selectedCP = SELECT_NONE;
        saveStaffNum = NO_STAFF;
        imageID = NO_IMAGE;
        imageColor = [NSColor blackColor];
        isSelected = NO;
    }
    return self;
}
/*******************************/

static BOOL isBlack(NSColor *color)
{
    CGFloat red, green, blue, alpha;
    CGFloat white;
    if ([[color colorSpace] colorSpaceModel] == NSColorSpaceModelGray) {
        [color getWhite:&white alpha:&alpha];
        if (white == 0.0 && alpha == 1.0) return YES;
        else return NO;
    }
    else if ([[color colorSpace] colorSpaceModel] == NSColorSpaceModelRGB) {
        [color getRed:&red green:&green blue:&blue alpha:&alpha];// NSColor
        if (red == 1.0 && blue == 1.0 && green == 1.0 && alpha == 1.0) return YES;
        else return NO;
    }
    return YES;
}
/*******************************/
- (void)setColor
{
	BOOL colourVoices = [score shouldColourVoices];
    if (![NSGraphicsContext currentContextDrawingToScreen]) [imageColor set];
    else if (isSelected) [[CONTROLLER selectionColour] set];
    else if (imageColor == nil) [[NSColor blackColor] set];
	else if (!isBlack(imageColor)) [imageColor set];
    else if (voiceNum % VOICES_PER_STAFF == 1 && colourVoices) {
        [voiceTwoColor set];
    }
    else if (voiceNum % VOICES_PER_STAFF == 2 && colourVoices) {
        [voiceThreeColor set];
    }
    else [imageColor set];
}
/*******************************/
- (void)setImageColor:(NSColor *)color
{
    imageColor = [color copy];
}
/*******************************/
- (NSColor *)imageColor
{
    return imageColor;
}
/*******************************/
- (NSRect)getExtendedEraseRect
{
    imageBounds = [self getEraseRect];
    return imageBounds;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(x1,y1,0.0,0.0);
    return theRect;
}
/*******************************/
- (NSRect)getExtendedAndTiedRect
{
    imageBounds = [self getEraseRect];
    return imageBounds;
}

/*******************************/
- (void)howardAdjustToNewPoint:(NSPoint)pos
{
	[self adjustToNewPoint:pos];
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
}
/*******************************/
- (void)calcOffsets
{
}
/*******************************/
- (void)adjustToStaffWithoutSlurs
{
	[self adjustToStaff];
}
/*******************************/
- (void)adjustToStaff
{
    [self getExtendedEraseRect];
    
}
/*******************************/
- (void)calcValuesInMove
{
}

/*******************************/
- (void)undrawImage
{
    
}
/*******************************/
- (void)drawImage
{
}
/*******************************/
- (void)setPointSize:(float)pSize
{
    pointSize = pSize;
}
/*******************************/
- (void)setRoutineCode:(int)rCode
{
    routineCode = rCode;
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x1Pos;
}
/*******************************/

- (void)setx2:(float)x2Pos
{
    x2 = x2Pos;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y1Pos;
}
/*******************************/
- (void)sety2:(float)y2Pos
{
    y2 = y2Pos;
}
/*******************************/
- (void)selectAllCP
{
    if (numCP == 1) selectedCP = SELECT_FIRST;
    else if (numCP == 2) selectedCP = SELECT_TWO;
    else if (numCP == 3) selectedCP = SELECT_THREE;
    else if (numCP == 4) selectedCP = SELECT_FOUR;
    else if (numCP == 5) selectedCP = SELECT_FIVE;
    else if (numCP > 5) {
        if (routineCode == FREEGRAPHIC || routineCode == EXTENDED_PEDAL) {
            if (numCP > 64)
                selectedCP = (UInt64)(pow(2, 63) - 1);
            else
                selectedCP = (UInt64)(pow(2, numCP) - 1);
        }
    }
}
/*******************************/
- (void)setSelectedCP:(UInt64)cPCode
{
    selectedCP = cPCode;
}
/*******************************/
- (void)addSelectedCP:(UInt64)cPCode
{
    selectedCP += cPCode;
}
/*******************************/
- (void)subSelectedCP:(UInt64)cPCode
{
    if (cPCode < selectedCP) selectedCP -= cPCode;
    else selectedCP = 0;
}
/*******************************/
- (void)clearSelectedCP
{
    selectedCP = 0;
}
/*******************************/
- (UInt64)selectedCP
{
    return selectedCP;
}
/*******************************/
- (int)routineCode
{
    return routineCode;
}
/*******************************/
- (float)pointSize
{
    return pointSize;
}
/*******************************/
- (float)x1
{
    return x1;
}
/*******************************/
- (float)x2
{
    return x2;
}
/*******************************/
- (float)y1
{
    return y1;
}
/*******************************/
- (float)y2
{
    return y2;
}
/*******************************/
- (float)height
{
    return y2 - y1;
}
/*******************************/
- (float)width
{
    return x2 - x1;
}
/*******************************/
- (NSRect)getControlRect1
{
    NSRect theRect = NSMakeRect(x1-CP_WIDTH, y1-CP_WIDTH, CP_WIDTH*2.0, CP_HEIGHT*2.0);
    return theRect;
}
/*******************************/
- (NSRect)getControlRect2
{
    NSRect theRect = NSMakeRect(x2-CP_WIDTH, y2-CP_WIDTH, CP_WIDTH*2.0, CP_HEIGHT*2.0);
    return theRect;
}
/*******************************/
- (NSRect)getControlRect3
{
    NSRect theRect = NSMakeRect(0.0, 0.0, 0.0, 0.0);
    return theRect;
}
/*******************************/
- (NSRect)getControlRect4
{
    NSRect theRect = NSMakeRect(0.0, 0.0, 0.0, 0.0);
    return theRect;
}
/*******************************/
- (NSRect)getControlRect5
{
    NSRect theRect = NSMakeRect(0.0, 0.0, 0.0, 0.0);
    return theRect;
}
/*******************************/
- (NSRect)getImageRect
{
    NSRect theRect = NSMakeRect(x1, y1, 0.0, 0.0);
    return theRect;
}
/*******************************/
- (float)imageWidth
{
	NSRect theRect = [self getImageRect];
	return theRect.size.width;
}
/*******************************/
- (void)setStaffAssoc:(NWStaff *)theStaff
{
    staffAssoc = theStaff;
}
/*******************************/
- (NWStaff *)staffAssoc
{
    return staffAssoc;
}
/*******************************/
- (void)countSteps
{
    float baseLine =  [staffAssoc y1];
    float spaceHeight = [staffAssoc pointSize]/ 8;
    steps = iRound((y1-baseLine)/ spaceHeight);
}
/*******************************/
- (void)setXOffset:(float)xPos
{
    xOffset = xPos;
}
/*******************************/
- (float)xOffset
{
    return xOffset;
}
/*******************************/
- (int)steps
{
    return steps;
}
/*******************************/
- (void)setSteps:(int)theSteps
{
    steps = theSteps;
}
/*******************************/
- (void)setY1FromSteps:(int)theSteps
{
    y1 = (theSteps * [staffAssoc staffSpace]) + [staffAssoc y1];
}
/*******************************/
- (void)setMeasureNum:(int)mNum
{
    measureNum = mNum;
}
/*******************************/
- (int)measureNum
{
    return measureNum;
}
/*******************************/
- (void)setBeatPos:(float)bPos
{
    beatPos = bPos;
}
/*******************************/
- (void)setVoiceNum:(int)vNum
{
    voiceNum = vNum;
}
/*******************************/
- (float)beatPos
{
    return beatPos;
}
/*******************************/
- (void)clearCP
{
    NSRect cpRect;
    cpRect = NSMakeRect(x1-CONTROLPOINT_HALFWIDTH, y1-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
    NSEraseRect(cpRect);
    if (numCP > 1) {
        cpRect = NSMakeRect(x2-CONTROLPOINT_HALFWIDTH, y2-CONTROLPOINT_HALFWIDTH, CONTROLPOINT_WIDTH, CONTROLPOINT_WIDTH);
        NSEraseRect(cpRect);
    }
}
/*******************************/
- (void)drawCP
{
	if (![score isPrinting]) {
		if ([score cPOn]) {
			[self drawSelectedCP1];
			if (numCP >= 2) {
				if (isAnyRest(routineCode)) {
					if ([(NWRest *)self isBeamed]) [self drawSelectedCP2];
				}
				else [self drawSelectedCP2];
			}
			if (numCP >= 3 || routineCode == CRESC) [self drawSelectedCP3];
			if (numCP >= 4) [self drawSelectedCP4];
			if (numCP >= 5) [self drawSelectedCP5];
            if (numCP > 5) [self drawSelectedCPExtra];

		}
		else  if ([score whatFlag] == SELECT || [score whatFlag] == SELECT_SCORE) {
            if ([self gotFirstCP]) {
                [self drawSelectedCP1];
                if (isATextImage(routineCode)) [self drawSelectedCP2];
            }
            if ([self gotSecondCP]) {
                if (isAnyRest(routineCode)) {
                    if ([(NWRest *)self isBeamed]) [self drawSelectedCP2];
                }
                else [self drawSelectedCP2];
            }
            if ([self gotThirdCP]) [self drawSelectedCP3];
            if ([self gotFourthCP]) [self drawSelectedCP4];
            if ([self gotFifthCP]) [self drawSelectedCP5];
            if (selectedCP >= SELECT_EXTRA) [self drawSelectedExtra];
		}
	}
}
/*******************************/
- (void)drawSelectedCP1
{
	[[NSColor colorWithCalibratedRed:1.0 green:1.0 blue:0.0 alpha:0.5] set];
    [DRAWER PSFillOval:[self x1]-CP_HALFWIDTH :[self y1]-CP_HALFWIDTH :CP_WIDTH :CP_WIDTH];
    [[NSColor blackColor] set];
    [DRAWER PSFrameOval:[self x1]-CP_HALFWIDTH :[self y1]-CP_HALFWIDTH :CP_WIDTH :CP_WIDTH :0.5];
}
/*******************************/
- (void)drawSelectedCP2
{
	[[NSColor colorWithCalibratedRed:0.0 green:1.0 blue:0.0 alpha:0.5] set];
    [DRAWER PSFillOval:[self x2]-CP_HALFWIDTH :[self y2]-CP_HALFWIDTH :CP_WIDTH :CP_WIDTH];
    [[NSColor blackColor] set];
    [DRAWER PSFrameOval:[self x2]-CP_HALFWIDTH :[self y2]-CP_HALFWIDTH :CP_WIDTH :CP_WIDTH :0.5];
}
/*******************************/
- (void)drawSelectedCP3
{
	if (numCP >= 3 || routineCode == CRESC) {
		[[NSColor colorWithCalibratedRed:0.0 green:1.0 blue:0.0 alpha:0.5] set];
        [DRAWER PSFillOval:[self x3]-CP_HALFWIDTH :[self y3]-CP_HALFWIDTH :CP_WIDTH :CP_WIDTH];
        [[NSColor blackColor] set];
        [DRAWER PSFrameOval:[self x3]-CP_HALFWIDTH :[self y3]-CP_HALFWIDTH :CP_WIDTH :CP_WIDTH :0.5];
	}
}
/*******************************/
- (void)drawSelectedCP4
{
	if (numCP >= 4) {
		if (routineCode == DOUBLESLUR) {
			[[NSColor colorWithCalibratedRed:1.0 green:0.5 blue:0.0 alpha:0.5] set];
            [DRAWER PSFillOval:[self eX1]-CP_HALFWIDTH :[self eY1]-CP_HALFWIDTH :CP_WIDTH :CP_WIDTH];
             [[NSColor blackColor] set];
             [DRAWER PSFrameOval:[self eX1]-CP_HALFWIDTH :[self eY1]-CP_HALFWIDTH :CP_WIDTH :CP_WIDTH :0.5];
		}
		else {
			[[NSColor colorWithCalibratedRed:1.0 green:0.5 blue:0.0 alpha:0.5] set];
            [DRAWER PSFillOval:[self x4]-CP_HALFWIDTH :[self y4]-CP_HALFWIDTH :CP_WIDTH :CP_WIDTH];
              [[NSColor blackColor] set];
              [DRAWER PSFrameOval:[self x4]-CP_HALFWIDTH :[self y4]-CP_HALFWIDTH :CP_WIDTH :CP_WIDTH :0.5];

		}
	}
}
/*******************************/
- (void)drawSelectedCP5
{
	if (numCP >= 5) {
		if (routineCode == DOUBLESLUR) {
 			[[NSColor colorWithCalibratedRed:1.0 green:0.5 blue:0.0 alpha:0.5] set];
             [DRAWER PSFillOval:[self eX2]-CP_HALFWIDTH :[self eY2]-CP_HALFWIDTH :CP_WIDTH :CP_WIDTH];
            [[NSColor blackColor] set];
            [DRAWER PSFrameOval:[self eX2]-CP_HALFWIDTH :[self eY2]-CP_HALFWIDTH :CP_WIDTH :CP_WIDTH :0.5];
		}
		else {
			[[NSColor colorWithCalibratedRed:1.0 green:0.5 blue:0.0 alpha:0.5] set];
            [DRAWER PSFillOval:[self x5]-CP_HALFWIDTH :[self y5]-CP_HALFWIDTH :CP_WIDTH :CP_WIDTH];
            [[NSColor blackColor] set];
            [DRAWER PSFrameOval:[self x5]-CP_HALFWIDTH :[self y5]-CP_HALFWIDTH :CP_WIDTH :CP_WIDTH :0.5];
		}
	}
}
/*******************************/
- (void)drawCP1 { }
- (void)drawCP2 { }
- (void)drawCP3 { }
- (void)drawCP4 { }
- (void)drawCP5 { }
/*******************************/
/*******************************/
- (void)setNAScore:(ScoreView *)theScore
{
    score = theScore;
}
/*******************************/
- (ScoreView *)score;
{
    return score;
}
/*******************************/
- (int)voiceNum
{
    return voiceNum;
}
/*******************************/
- (int)saveStaffNum
{
    return saveStaffNum;
}
/*******************************/
- (float)endBeatPos
{
    return beatPos;
}
/*******************************/
- (void)cleanUp
{
}
/*******************************/
- (void)adjust
{
}
/*******************************/
- (void)adjustToSpine
{
    id spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1] + xOffset];  // KAH ALTERED THIS
    [self getExtendedEraseRect];
}
/*******************************/
- (int)numCP
{
    return numCP;
}
/*******************************/
- (void)afterMove
{
    [self calcOffsets];
}
/*******************************/
- (void)setImageID:(int)theID
{
    imageID = theID;
}
/*******************************/
- (int)imageID
{
    return imageID;
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
    score = theScore;
}
/*******************************/
- (BOOL)gotFirstCP
{
    if (selectedCP & SELECT_FIRST) return YES;
    return NO;
}
/*******************************/
- (BOOL)gotSecondCP
{
    if (selectedCP & SELECT_SECOND) return YES;
    return NO;
}
/*******************************/
- (BOOL)gotThirdCP
{
    if (selectedCP & SELECT_THIRD) return YES;
    return NO;
}
/*******************************/
- (BOOL)gotFourthCP
{
    if (selectedCP & SELECT_FOURTH) return YES;
    return NO;
}
/*******************************/
- (BOOL)gotFifthCP
{
    if (selectedCP & SELECT_FIFTH) return YES;
    return NO;
}
/*******************************/
- (BOOL)gotOtherCP
{
    if (selectedCP >= 16) {
        return YES;
    }
    return NO;
}
/*******************************/
- (void)adjustToNewPointExtra:(NSPoint)newPos { }
- (float)extraX { return 0.0; }
- (float)extraY { return 0.0; }
/*******************************/
- (id)checkCPAgainstRect:(NSRect)checkRect;
{
    NSRect cPRect;
    selectedCP = SELECT_NONE;
    cPRect = [self getControlRect1];
    if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) {
		selectedCP = SELECT_FIRST;
	}
    if (numCP >= 2) {
        cPRect = [self getControlRect2];
        if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            selectedCP += SELECT_SECOND;
    }
    if (numCP >= 3 || (routineCode == CRESC && ![score isCrescLocked])) {
        cPRect = [self getControlRect3];
        if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            selectedCP += SELECT_THIRD;
    }
	if (numCP >= 4) {
		if (routineCode == DOUBLESLUR) cPRect = [self getControlRectE1];
		else cPRect = [self getControlRect4];
        if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) {
            selectedCP += SELECT_FOURTH;
		}
	}
	if (numCP >= 5) {
	    if (routineCode == DOUBLESLUR) cPRect = [self getControlRectE2];
		else cPRect = [self getControlRect5];
        if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            selectedCP += SELECT_FIFTH;
	}
    if (numCP > 5 && (routineCode == FREEGRAPHIC || routineCode == EXTENDED_PEDAL)) {
        int i;
        PointData *data;
        NSMutableArray *list = [(NWFreeGraphic *)self pointList];
        if ([list count] > 3) {
            for (i = 3; i < [list count]; ++i) {
                data = [list objectAtIndex:i];
                cPRect = NSMakeRect(data.xPos-CP_WIDTH, data.yPos-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
                if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) {
                    selectedCP += ((UInt64)(1) << (i + 2));
               }
            }            
        }
    }
	if (routineCode == SMARTSLUR || routineCode == EXTENDEDSLUR || routineCode == SLUR) {
		if ([self gotFirstCP] || [self gotThirdCP]) {
			return self;
		}
		selectedCP = 0;
		return nil;
	}
    if (selectedCP) return self;
    else return nil;
}
/*******************************/
- (id)checkCP2AgainstRect:(NSRect)checkRect;
{
    NSRect cPRect;
    selectedCP = SELECT_NONE;
    if (numCP >= 2) {
        cPRect = [self getControlRect2];
        if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            selectedCP += SELECT_SECOND;
    }
    if (selectedCP) return self;
    else return nil;
}
/*******************************/
- (id)checkCPAgainstNextRect:(NSRect)checkRect;
{
    NSRect cPRect;
    cPRect = [self getControlRect1];
    if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) selectedCP = SELECT_FIRST;
    if (numCP >= 2) {
        cPRect = [self getControlRect2];
        if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            selectedCP += SELECT_SECOND;
    }
    if (numCP >= 3 || routineCode == CRESC) {
        cPRect = [self getControlRect3];
        if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            selectedCP += SELECT_THIRD;
    }
	if (numCP >= 4) {
		if (routineCode == DOUBLESLUR) cPRect = [self getControlRectE1];
		else cPRect = [self getControlRect4];
        if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            selectedCP += SELECT_FOURTH;
	}
	if (numCP >= 5) {
		if (routineCode == DOUBLESLUR) cPRect = [self getControlRectE2];
		else  cPRect = [self getControlRect5];
        if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect)))
            selectedCP += SELECT_FIFTH;
	}
    if (numCP > 5 && (routineCode == FREEGRAPHIC || routineCode == EXTENDED_PEDAL)) {
        int i;
        PointData *data;
        NSMutableArray *list = [(NWFreeGraphic *)self pointList];
        if ([list count] > 3) {
            for (i = 3; i < [list count]; ++i) {
                data = [list objectAtIndex:i];
                cPRect = NSMakeRect(data.xPos-CP_WIDTH, data.yPos-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
                if (!NSIsEmptyRect(NSIntersectionRect(checkRect , cPRect))) {
                     selectedCP += ((UInt64)(1) << (i + 2));
                }
            }
        }
    }
	if (routineCode == SMARTSLUR || routineCode == EXTENDEDSLUR || routineCode == SLUR) {
		if ([self gotFirstCP] || [self gotThirdCP]) {
			return self;
		}
		selectedCP = 0;
		return nil;
	}
    if (selectedCP) return self;
    else return nil;
}

/*******************************/

/**** THIS NEEDS TO BE ALTERED ******/
- (id)checkCPAgainstRects:(const NSRect *)rectList :(int)count
{
    register int i;
    const NSRect *checkRects = rectList;
    NSRect cPRect, cRect;
    selectedCP = SELECT_NONE;
    cPRect = [self getControlRect1];
    for (i = 0; i < count; i++) {
        cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width,
                           checkRects->size.height);
        if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
            selectedCP = SELECT_FIRST; break;
        }
        checkRects++;
    }
    if (numCP >= 2) {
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
    if (numCP >= 3 || routineCode == CRESC) {
        cPRect = [self getControlRect3];
        for (i = 0; i < count; i++) {
            cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
            if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
                selectedCP += SELECT_THIRD; break;
            }
            checkRects++;
        }
	}
    if (numCP >= 4) {
		if (routineCode == DOUBLESLUR) cPRect = [self getControlRectE1];
		else  cPRect = [self getControlRect4];
        for (i = 0; i < count; i++) {
            cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
            if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
                selectedCP += SELECT_FOURTH; break;
            }
            checkRects++;
        }
	}
    if (numCP >= 5) {
		if (routineCode == DOUBLESLUR) cPRect = [self getControlRectE2];
		else  cPRect = [self getControlRect5];
        for (i = 0; i < count; i++) {
            cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
            if (!NSIsEmptyRect(NSIntersectionRect(cRect, cPRect))) {
                selectedCP += SELECT_FIFTH; break;
            }
            checkRects++;
        }
    }
    if (numCP > 5 && (routineCode == FREEGRAPHIC || routineCode == EXTENDED_PEDAL)) {
        int j;
        PointData *data;
        NSMutableArray *list = [(NWFreeGraphic *)self pointList];
        if ([list count] > 3) {
            for (j = 3; j < [list count]; ++j) {
                data = [list objectAtIndex:j];
                cPRect = NSMakeRect(data.xPos-CP_WIDTH, data.yPos-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
                for (i = 0; i < count; i++) {
                    cRect = NSMakeRect(checkRects->origin.x, checkRects->origin.y, checkRects->size.width, checkRects->size.height);
                    if (!NSIsEmptyRect(NSIntersectionRect(cRect , cPRect))) {
                    selectedCP += ((UInt64)(1) << (j + 2));
                    }
                    checkRects++;
                }
            }
        }
    }
	if (routineCode == SMARTSLUR || routineCode == EXTENDEDSLUR || routineCode == SLUR) {
		if ([self gotFirstCP] || [self gotThirdCP]) {
			return self;
		}
		selectedCP = 0;
		return nil;
	}
    
    if (selectedCP) return self;
    else return nil;
}
/*******************************/
- (id)checkCPAgainstPt:(NSPoint)checkPoint
{
    NSRect cPRect;
    selectedCP = SELECT_NONE;
    cPRect = [self getControlRect1];
    if (NSPointInRect(checkPoint , cPRect)) {
        selectedCP = SELECT_FIRST;
        return self;
    }
    if (numCP >= 2) {
        cPRect = [self getControlRect2];
        if (NSPointInRect(checkPoint , cPRect))	{
            selectedCP = SELECT_SECOND;
            return self;
        }
    }
    if (numCP >= 3 || routineCode == CRESC) {
        cPRect = [self getControlRect3];
        if (NSPointInRect(checkPoint , cPRect)) {
            selectedCP = SELECT_THIRD;
            return self;
        }
    }
    if (numCP >= 4 ) {
		if (routineCode == DOUBLESLUR) cPRect = [self getControlRectE1];
		else cPRect = [self getControlRect4];
        if (NSPointInRect(checkPoint , cPRect)) {
            selectedCP = SELECT_FOURTH;
            return self;
        }
    }
    if (numCP >= 5) {
		if (routineCode == DOUBLESLUR) cPRect = [self getControlRectE2];
		else cPRect = [self getControlRect5];
        if (NSPointInRect(checkPoint , cPRect)) {
            selectedCP = SELECT_FIFTH;
            return self;
        }
    }
    if (numCP > 5 && (routineCode == FREEGRAPHIC || routineCode == EXTENDED_PEDAL)) {
        int i;
        PointData *data;
        NSMutableArray *list = [(NWFreeGraphic *)self pointList];
        if ([list count] > 3) {
            for (i = 3; i < [list count]; ++i) {
                data = [list objectAtIndex:i];
                cPRect = NSMakeRect(data.xPos-CP_WIDTH, data.yPos-CP_HEIGHT, CP_WIDTH * 2.0, CP_HEIGHT * 2.0);
                if (NSPointInRect(checkPoint , cPRect)) {
                    selectedCP += ((UInt64)(1) << (i + 2));
                    return self;
                }
            }
            
        }
            
    }
    return nil;
}
/*******************************/
- (NSRect)getControlRectE1
{
    NSRect theRect = NSMakeRect(0.0, 0.0, 0.0, 0.0);
    return theRect;
}
/*******************************/
- (NSRect)getControlRectE2
{
    NSRect theRect = NSMakeRect(0.0, 0.0, 0.0, 0.0);
    return theRect;
}
/*******************************/
- (void)restrainMove:(NSPoint *)newPos;
{
}
/*******************************/
- (float)pasteOffset
{
    return pasteOffset;
}
/*******************************/
- (void)setPasteOffset:(float)durOff;
{
    pasteOffset = durOff;
}
/*******************************/
- (void)afterUndo
{
    [self calcOffsets];
}
/*******************************/
- (void)transposeSteps:(int)newSteps
{
    steps += newSteps;
    [self setY1FromSteps:steps];
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
}
/*******************************/
- (BOOL)validQList
{
    return YES;
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
	return NO;
}
/*******************************/
- (void)buildExplode:(NSMutableString *)stream
{
}
/*******************************/
- (void)setCoords:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)y2Pos
{
    x1 = x1Pos;
    y1 = y1Pos;
    x2 = x2Pos;
    y2 = y2Pos;
}
/*******************************/
- (void)setSaveStaffNum:(int)sSN
{
    saveStaffNum = sSN;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWImage *newObj = [[NWImage allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)setStaffAssocOnly:(NWStaff *)staff
{
	staffAssoc = staff;
}
/*******************************/
- (BOOL)isSplitCresc { return NO; }
- (BOOL)isSplitTrill { return NO; }
- (BOOL)isSplitOctava { return NO; }
- (BOOL)isSplitLine { return NO; }
- (BOOL)isSplitPedal { return NO; }

/*******************************/
- (void)copyDataTo:(id)newObj
{
    [newObj setRoutineCode:routineCode];
    [newObj setMeasureNum:measureNum];
    [newObj setVoiceNum:voiceNum];
    [newObj setSteps:steps];
    [newObj setSaveStaffNum:saveStaffNum];
    [newObj setImageID:imageID];
    [newObj setSelectedCP:selectedCP];
    [newObj setPointSize:pointSize];
    [newObj setCoords:x1 :y1 :x2 :y2];
    [newObj setXOffset:xOffset];
    [newObj setBeatPos:beatPos];
    [newObj setPasteOffset:pasteOffset];
	if (routineCode == CRESC && [self isSplitCresc]) [newObj setStaffAssocOnly:staffAssoc];
    else [newObj setStaffAssoc:staffAssoc];
    [newObj setNAScore:score];
    [newObj setImageColor:imageColor];
    [newObj setImageBounds:imageBounds];
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    BOOL isBlack = YES;
    if (staffAssoc) {
		if ([staffAssoc isKindOfClass:[NWNoteWriterStaff class]])
			saveStaffNum = [staffAssoc staffNum];
		else saveStaffNum = [staffAssoc gStaffNum];
    }
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
		[aCoder encodeInt:routineCode forKey:@"routineCode"];
		[aCoder encodeInt:measureNum forKey:@"measureNum"];
		[aCoder encodeInt:voiceNum forKey:@"voiceNum"];
		[aCoder encodeInt:steps forKey:@"steps"];
		[aCoder encodeInt:saveStaffNum forKey:@"saveStaffNum"];
		[aCoder encodeInt:numCP forKey:@"numCP"];
		[aCoder encodeInt:imageID forKey:@"imageID"];
		[aCoder encodeFloat:x1 forKey:@"x1"];
		[aCoder encodeFloat:x2 forKey:@"x2"];
		[aCoder encodeFloat:y1 forKey:@"y1"];
		[aCoder encodeFloat:y2 forKey:@"y2"];
		[aCoder encodeFloat:pointSize forKey:@"pointSize"];
		[aCoder encodeFloat:beatPos forKey:@"beatPos"];
		[aCoder encodeFloat:xOffset forKey:@"xOffset"];
		[aCoder encodeFloat:pasteOffset forKey:@"pasteOffset"];
		if (![[NSColor blackColor] isEqual:imageColor]) isBlack = NO;
		[aCoder encodeBool:isBlack forKey:@"isBlack"];
		if (!isBlack) {
     		CGFloat r, b, g, a;
            float rr, bb, gg, aa;
			[imageColor getRed:&r green:&g blue:&b alpha:&a];
            rr = (float)r;
            bb = (float)b;
            gg = (float)g;
            aa = (float)a;
			[aCoder encodeFloat:rr forKey:@"imageColor.r"];
			[aCoder encodeFloat:gg forKey:@"imageColor.g"];
			[aCoder encodeFloat:bb forKey:@"imageColor.b"];
			[aCoder encodeFloat:aa forKey:@"imageColor.a"];
            //      [aCoder encodeObject:imageColor forKey:@"imageColor"];
		}
		[aCoder encodeFloat:imageBounds.origin.x forKey:@"imageBounds.x"];
		[aCoder encodeFloat:imageBounds.origin.y forKey:@"imageBounds.y"];
		[aCoder encodeFloat:imageBounds.size.width forKey:@"imageBounds.w"];
		[aCoder encodeFloat:imageBounds.size.height forKey:@"imageBounds.h"];
	}
	else {
        int sCP = (int)selectedCP;
		[aCoder encodeValuesOfObjCTypes:"iiiiiiii",&routineCode,&measureNum,&voiceNum,
         &steps,&saveStaffNum,&numCP,&imageID,&sCP];
		[aCoder encodeValuesOfObjCTypes:"ffffffff",&x1,&x2,&y1,&y2,&pointSize,&beatPos,
         &xOffset,&pasteOffset];
		if (![[NSColor blackColor] isEqual:imageColor])isBlack = NO;
		[aCoder encodeValueOfObjCType:"c" at:&isBlack];
		if (!isBlack) [aCoder encodeObject:imageColor];
        [aCoder encodeRect:imageBounds];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
    BOOL isBlack;
	if ([CONTROLLER importFromIPad] == YES) {
		routineCode = [aDecoder decodeIntForKey:@"routineCode"];
		measureNum = [aDecoder decodeIntForKey:@"measureNum"];
		voiceNum = [aDecoder decodeIntForKey:@"voiceNum"];
		steps = [aDecoder decodeIntForKey:@"steps"];
		saveStaffNum = [aDecoder decodeIntForKey:@"saveStaffNum"];
		numCP = [aDecoder decodeIntForKey:@"numCP"];
		imageID = [aDecoder decodeIntForKey:@"imageID"];
		x1 = [aDecoder decodeFloatForKey:@"x1"];	// WAS IOS_MULT
		x2 = [aDecoder decodeFloatForKey:@"x2"];	// WAS IOS_MULT
		y1 =  [aDecoder decodeFloatForKey:@"y1"];	// WAS IOS_MULT
		y2 = [aDecoder decodeFloatForKey:@"y2"];	// WAS IOS_MULT
		pointSize = [aDecoder decodeFloatForKey:@"pointSize"];	// WAS IOS_MULT
		beatPos = [aDecoder decodeFloatForKey:@"beatPos"];
		xOffset = [aDecoder decodeFloatForKey:@"xOffset"];	// WAS IOS_MULT
		pasteOffset = [aDecoder decodeFloatForKey:@"pasteOffset"];
		if (activity == OPENING_FILE && rVersion < 125) {
			imageColor = [NSColor blackColor];
		}
		else {
			isBlack = [aDecoder decodeBoolForKey:@"isBlack"] ;
			if (!isBlack) {
				float r = [aDecoder decodeFloatForKey:@"imageColor.r"];
				float g = [aDecoder decodeFloatForKey:@"imageColor.g"];
				float b = [aDecoder decodeFloatForKey:@"imageColor.b"];
				float a = [aDecoder decodeFloatForKey:@"imageColor.a"];
				imageColor = [NSColor colorWithCalibratedRed:r green:g blue:b alpha:a] ;
			}
			else imageColor = [NSColor blackColor];
		}
		if (activity == OPENING_FILE && rVersion < 180) {
			imageBounds = [self getExtendedEraseRect];
		}
		else {
			imageBounds.origin.x = [aDecoder decodeFloatForKey:@"imageBounds.x"];	// WAS IOS_MULT
			imageBounds.origin.y = [aDecoder decodeFloatForKey:@"imageBounds.y"];	// WAS IOS_MULT
			imageBounds.size.width = [aDecoder decodeFloatForKey:@"imageBounds.w"];	// WAS IOS_MULT
			imageBounds.size.height = [aDecoder decodeFloatForKey:@"imageBounds.h"];	// WAS IOS_MULT
		}
	}
	else {
        int sCP;
		[aDecoder decodeValuesOfObjCTypes:"iiiiiiii",&routineCode,&measureNum,&voiceNum,
         &steps,&saveStaffNum,&numCP,&imageID,&sCP];
        selectedCP = (UInt64)sCP;
		[aDecoder decodeValuesOfObjCTypes:"ffffffff",&x1,&x2,&y1,&y2,&pointSize,&beatPos,
         &xOffset,&pasteOffset];
		if (activity == OPENING_FILE && rVersion < 125) {
			imageColor = [NSColor blackColor];
		}
		else {
			[aDecoder decodeValueOfObjCType:"c" at:&isBlack];
			if (!isBlack) imageColor = [aDecoder decodeObject];
			else imageColor = [NSColor blackColor];
		}
		if (activity == OPENING_FILE && rVersion < 180) {
			imageBounds = [self getExtendedEraseRect];
		}
		else imageBounds = [aDecoder decodeRect];
	}
    score = nil;
    staffAssoc = nil;
    if (pointSize < 4.0) pointSize = 24.0;
	selectedCP = 0;
	isSelected = NO;
    return self;
}
/*******************************/
- (void)setIsSelected:(BOOL)yesOrNo
{
    isSelected = yesOrNo;
	if (!yesOrNo) selectedCP = 0;
}
/*******************************/
- (void)forceSelected:(BOOL)val
{
    isSelected = val;
}
/*******************************/
- (BOOL)isSelected { return isSelected; }
/*******************************/
- (void)preRelease
{
}
/*******************************/
- (NSRect)imageBounds
{
    return imageBounds;
}
/*******************************/
- (void)setImageBounds:(NSRect)newBounds
{
    imageBounds = newBounds;
}
/*******************************/
- (BOOL)isSplitGraphic { return NO; }
/*******************************/
- (void)buildGuido:(NSMutableString *)stream
{
    sprintf((char *)guidoString, "%%Unimplemented image type %d\n", routineCode);
    [stream appendFormat:@"%s", (char *)guidoString];
}
/******************************/
- (NSComparisonResult)compareByBeatPos:(id)otherObject
{
    NSComparisonResult result = NSOrderedSame;
    if (beatPos < [otherObject beatPos]) result = NSOrderedAscending;
	else if (beatPos > [otherObject beatPos]) result = NSOrderedDescending;
    return result;
}
/*******************************/
- (void)writeXML:(float)mStart :(int)voice :(int)staff to:(NSMutableString *)stream
{
}
/*******************************/
- (float)x3 { return 0.0; }
- (float)x4 { return 0.0; }
- (float)x5 { return 0.0; }
- (float)eX1 { return 0.0; }
- (float)eX2 { return 0.0; }
- (float)y3 { return 0.0; }
- (float)y4 { return 0.0; }
- (float)y5 { return 0.0; }
- (float)eY1 { return 0.0; }
- (float)eY2 { return 0.0; }

// return the first one selected...
/*******************************/
- (int)gotSelectedExtra
{
    int i;
    if (routineCode == FREEGRAPHIC && numCP > 5) {
        for (i = 6; i <= numCP; ++i) {
            
            if (selectedCP & ((UInt64)(1) << (i + 2))) {
                 return i;
            }
        }
    }
    return 0;
}
/*******************************/
- (void)drawSelectedCPExtra
{
    int i;
    if ((routineCode == FREEGRAPHIC || routineCode == EXTENDED_PEDAL) && numCP > 5) {
        for (i = 6; i <= numCP; ++i) {
            float xPos = [(NWFreeGraphic *)self getXPosAt:i];
            float yPos = [(NWFreeGraphic *)self getYPosAt:i];
            [[NSColor colorWithCalibratedRed:1.0 green:0.5 blue:0.0 alpha:0.5] set];
            [DRAWER PSFillOval:xPos-CP_HALFWIDTH :yPos-HALF_CPNEW :CPNEW :CPNEW];
            [[NSColor blackColor] set];
            [DRAWER PSFrameOval:xPos-CP_HALFWIDTH :yPos-HALF_CPNEW :CPNEW :CPNEW :0.5];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)drawSelectedExtra
{
    if ((routineCode == FREEGRAPHIC || routineCode == EXTENDED_PEDAL) && selectedCP >= SELECT_EXTRA) {
        int i;
        for (i = 3; i < [[(NWFreeGraphic *)self pointList] count]; ++i) {
            PointData *data = [[(NWFreeGraphic *)self pointList] objectAtIndex:i];
        
            if (selectedCP & ((UInt64)(1) << (i + 2))) {
                [[NSColor colorWithCalibratedRed:1.0 green:0.5 blue:0.0 alpha:0.5] set];
                [DRAWER PSFillOval:data.xPos-CP_HALFWIDTH :data.yPos-HALF_CPNEW :CPNEW :CPNEW];
                [[NSColor blackColor] set];
                [DRAWER PSFrameOval:data.xPos-CP_HALFWIDTH :data.yPos-HALF_CPNEW :CPNEW :CPNEW :0.5];
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (int)conTimbreID {
    return 0;
}
/*******************************/
- (void)setNumCP:(int)cp { numCP = cp; }

- (void)checkTiedSelection:(BOOL)state
{
    
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWImage %d\n", routineCode);
#endif
}
/*******************************/

@end
