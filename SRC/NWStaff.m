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
#import "CustomStaff.h"
extern char guidoString[];
//extern NSColor *keithColor;
/*******************************/
/*******************************/

/*******************************/

@implementation NWStaff

/*******************************/
- (id)init
{
    if (!(self = [super init])) return nil;
    mainFont = [CONTROLLER staffFont];
    secondFont = [CONTROLLER staffFont];
    switchList = nil;
	mainString = @"";
	secondString = @"";
    return self;
}
/*******************************/
- (void)drawNoStaff:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)pSize
{
}
/*******************************/
- (void)drawCypherStaff:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)pSize
{
    if ([NSGraphicsContext currentContextDrawingToScreen]) {
        NSRect drawRect = NSMakeRect(x1Pos, y1Pos, x2Pos - x1Pos, pSize);
        [[NSColor colorWithCalibratedRed:.9 green:.9 blue:1.0 alpha:0.5] set];
		NSRectFillUsingOperation(drawRect, NSCompositingOperationSourceOver);
    }
}
/*******************************/
- (void)drawAncientStaff:(float)x1Pos :(float)y1Pos :(float)x2Pos :(float)pSize
{
    if ([NSGraphicsContext currentContextDrawingToScreen]) {
        NSRect drawRect = NSMakeRect(x1Pos, y1Pos, x2Pos - x1Pos, pSize);
        [[NSColor colorWithCalibratedRed:1.0 green:.9 blue:.9 alpha:0.5] set];
        NSRectFillUsingOperation(drawRect, NSCompositingOperationSourceOver);
    }
}

/*******************************/
- (void)drawStaffWith:(int)rCode :(float) x1Pos :(float)y1Pos :(float)x2Pos
{
    if (rCode > STAFF_DASH_ADD) [DRAWER PSSetDotted:12.0];
	CustomStaff *cStaff = nil;
    switch (rCode) {
       case STAFF:[DRAWER PSStaff:x1Pos: y1Pos: x2Pos: pointSize]; break;
        case NO_LINE_STAFF: [self drawNoStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case ONE_LINE_STAFF: [DRAWER PSOneStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case TWO_LINE_STAFF: [DRAWER PSTwoStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case THREE_LINE_STAFF: [DRAWER PSThreeStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case FOUR_LINE_STAFF: [DRAWER PSFourStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case SIX_LINE_STAFF: [DRAWER PSSixStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case ONE_SIX_STAFF: [DRAWER PS2Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :6]; break;
        case ONE_FIVE_STAFF: [DRAWER PS2Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :5]; break;
        case ONE_FOUR_STAFF: [DRAWER PS2Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :4]; break;
        case TWO_FOUR_STAFF: [DRAWER PS2Staff:x1Pos :y1Pos :x2Pos :pointSize :2 :4]; break;
        case ONE_THREE_FIVE_STAFF:[DRAWER PS3Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :3 :5]; break;
        case ONE_TWO_FIVE_STAFF: [DRAWER PS3Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :2 :5]; break;
        case ONE_FOUR_FIVE_STAFF: [DRAWER PS3Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :4 :5]; break;
        case ONE_TWO_THREE_FIVE_STAFF: [DRAWER PS4Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :2 :3 :5]; break;
        case ONE_TWO_FOUR_FIVE_STAFF: [DRAWER PS4Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :2 :4 :5]; break;
        case ONE_THREE_FOUR_FIVE_STAFF: [DRAWER PS4Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :3 :4 :5]; break;
        case ONE_THREE_FIVE_SEVEN_STAFF: [DRAWER PS4Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :3 :5 :7]; break;
        case SOUND_STAFF: [DRAWER PSSoundStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case STAFF_DASH:[DRAWER PSStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case NO_LINE_STAFF_DASH: [self drawNoStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case ONE_LINE_STAFF_DASH: [DRAWER PSOneStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case TWO_LINE_STAFF_DASH: [DRAWER PSTwoStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case THREE_LINE_STAFF_DASH: [DRAWER PSThreeStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case FOUR_LINE_STAFF_DASH: [DRAWER PSFourStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case SIX_LINE_STAFF_DASH: [DRAWER PSSixStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case ONE_SIX_STAFF_DASH: [DRAWER PS2Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :6]; break;
        case ONE_FIVE_STAFF_DASH: [DRAWER PS2Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :5]; break;
        case ONE_FOUR_STAFF_DASH: [DRAWER PS2Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :4]; break;
        case TWO_FOUR_STAFF_DASH: [DRAWER PS2Staff:x1Pos :y1Pos :x2Pos :pointSize :2 :4]; break;
        case ONE_THREE_FIVE_STAFF_DASH:[DRAWER PS3Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :3 :5]; break;
        case ONE_TWO_FIVE_STAFF_DASH: [DRAWER PS3Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :2 :5]; break;
        case ONE_FOUR_FIVE_STAFF_DASH: [DRAWER PS3Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :4 :5]; break;
        case ONE_TWO_THREE_FIVE_STAFF_DASH: [DRAWER PS4Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :2 :3 :5]; break;
        case ONE_TWO_FOUR_FIVE_STAFF_DASH: [DRAWER PS4Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :2 :4 :5]; break;
        case ONE_THREE_FOUR_FIVE_STAFF_DASH: [DRAWER PS4Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :3 :4 :5]; break;
        case ONE_THREE_FIVE_SEVEN_STAFF_DASH: [DRAWER PS4Staff:x1Pos :y1Pos :x2Pos :pointSize :1 :3 :5 :7]; break;
        case SOUND_STAFF_DASH: [DRAWER PSSoundStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
        case CUSTOM_STAFF_TYPE1:
        case CUSTOM_STAFF_TYPE1_DASH:
            cStaff = [score customStaff1];
            if (cStaff) {
                [DRAWER PSStaffArray:x1Pos :y1Pos :x2Pos :pointSize :[cStaff getLineArray] :[cStaff lineColor] :[cStaff backgroundColor]];
                [[NSColor blackColor] set];
            }
            break;
        case CUSTOM_STAFF_TYPE2:
        case CUSTOM_STAFF_TYPE2_DASH:
            cStaff = [score customStaff2];
            if (cStaff) {
                    [DRAWER PSStaffArray:x1Pos :y1Pos :x2Pos :pointSize :[cStaff getLineArray] :[cStaff lineColor] :[cStaff backgroundColor]];
                [[NSColor blackColor] set];
            }
            break;
        case CUSTOM_STAFF_TYPE3:
        case CUSTOM_STAFF_TYPE3_DASH:
            cStaff = [score customStaff3];
            if (cStaff) {
               [DRAWER PSStaffArray:x1Pos :y1Pos :x2Pos :pointSize :[cStaff getLineArray] :[cStaff lineColor] :[cStaff backgroundColor]];
                [[NSColor blackColor] set];
            }
            break;
        case CUSTOM_STAFF_TYPE4:
        case CUSTOM_STAFF_TYPE4_DASH:
            cStaff = [score customStaff4];
            if (cStaff) {
               [DRAWER PSStaffArray:x1Pos :y1Pos :x2Pos :pointSize :[cStaff getLineArray] :[cStaff lineColor] :[cStaff backgroundColor]];
                [[NSColor blackColor] set];
            }
            break;
        case CYPHER_STAFF:
        case CYPHER_STAFF_DASH:
            [self drawCypherStaff:x1Pos :y1Pos :x2Pos :pointSize];
            break;

         default: [DRAWER PSStaff:x1Pos :y1Pos :x2Pos :pointSize]; break;
    }
    if (rCode > STAFF_DASH_ADD) [DRAWER PSSetSolid:12.0];
}
/*******************************/
- (void)drawImage
{
    NSEnumerator *enumerator;
    StaffSwitch *sSwitch;
    int thisStaff = routineCode;
    int nextStaff = routineCode;
    float xStart = x1;
    float xMid = x1;
    if (NSIntersectsRect(imageBounds,updateRect)) {    
       [[NSColor blackColor] set];
        if (switchList != nil && [switchList count]) {
            enumerator = [switchList objectEnumerator];
            sSwitch = [enumerator nextObject];
            xMid = [sSwitch switchXPos];
            thisStaff = routineCode;
            nextStaff = [sSwitch switchType];
            [self drawStaffWith:routineCode :xStart :y1 :xMid];
            while ((sSwitch = [enumerator nextObject])) {
                thisStaff = nextStaff;
                nextStaff = [sSwitch switchType];
                xStart = xMid;
                xMid = [sSwitch switchXPos];
                [self drawStaffWith:thisStaff :xStart :y1 :xMid];
            }
        }
        [self drawStaffWith:nextStaff :xMid :y1 :x2];
        [self drawLabels];
        [self drawReference];
    }
}
/*******************************/
- (void)insertTypeChange:(int)newType :(int)mNum :(float)bPos
{
    float xPos = [[score vABar] vAPosX];
    StaffSwitch *staffSwitch, *sSwitch;
    NSEnumerator *enumerator;
    int count = 0;
    if (switchList && [switchList count]) {
        enumerator = [switchList objectEnumerator];
        while ((sSwitch = [enumerator nextObject])) {
            if ([sSwitch switchMNum] == mNum && [sSwitch switchBPos] == bPos) {
                [sSwitch setSwitchType:newType];
                return;
            }
            else if (([sSwitch switchMNum] > mNum) ||
                     ([sSwitch switchMNum] == mNum && [sSwitch switchBPos] > bPos)) {
                         staffSwitch = [[StaffSwitch allocWithZone:nil] init];
                         [staffSwitch setSwitch:newType :mNum :bPos :xPos];
                         [switchList insertObject:staffSwitch atIndex:count];
                         return;
            }
            count++;
        }
    }
    if (!switchList) switchList = [[NSMutableArray allocWithZone:nil] initWithCapacity:2];
    staffSwitch = [[StaffSwitch allocWithZone:nil] init];
    [staffSwitch setSwitch:newType :mNum :bPos :xPos];
    [switchList addObject:staffSwitch];
}

/*******************************/
- (void)checkSwitchIn:(int)mNum :(id)spine
{
    float tBeats;
    StaffSwitch *sSwitch;
    NSEnumerator *enumerator;
    if (switchList && [switchList count]) {
        enumerator = [switchList objectEnumerator];
        while ((sSwitch = [enumerator nextObject])) {
            if ([sSwitch switchMNum] == mNum) {
                tBeats = (float)[spine numBeats];
                if (tBeats < [sSwitch switchBPos]) {
                    [sSwitch setSwitchBPos:tBeats];
                }
                [sSwitch setSwitchXPos:x1 + [spine getStaffBeatPos:[sSwitch switchBPos]]];
            }
        }
    }
}
/*******************************/
- (void) clearSwitchList
{
    if (switchList == nil) return;
    else {
        [switchList removeAllObjects];
        switchList = nil;
    }
}
#define LABEL_INSET 8.0
#define LABEL_UP 3.0

/*******************************/
- (void)drawLabels
{
    float labelY;
    id nextStaff;
    
// just try this...
//    mainFont = [NSFont systemFontOfSize:14.0];
//   secondFont = [NSFont systemFontOfSize:14.0];
// to here...
    
    
    
    int just = [system staffLabelJust];
 	if ([mainString length] > 0 ) {
        labelY = [self midLine];
        if (!mainFont || ![mainFont fontName] || [mainFont pointSize] == 0.0) {
            mainFont = [CONTROLLER staffFont];
        }
		[self drawMultiLabel:mainFont :just :labelY :mainString];
    }
 	if ([secondString length] > 0 && staffNum + 1 < [[system staffList] count]) {
        nextStaff = [[system staffList] objectAtIndex:staffNum + 1];
        if (nextStaff) {
            labelY = (([self midLine] + [nextStaff midLine]) / BYHALF);
            if (!secondFont || ![secondFont fontName] || [secondFont pointSize] == 0.0) {
                 secondFont = [CONTROLLER staffFont];
            }
            [self drawMultiLabel:secondFont :just :labelY :secondString];
        }
    }
    if (![score isPrinting] && [score totalNumberOfStaves] > 2 && [score shouldDrawButtons]) {
        CGRect visibleRect = [(ScoreView *)score documentVisibleRect];
        float staffWidth = x2 - x1;
        int numLabels = ceil(staffWidth / visibleRect.size.width);
        if (numLabels > 3 || numLabels < 0)numLabels = 1;
        float xPos = x1;
        float yPos = [self topLine] + LABEL_UP;
        float xInc = staffWidth / (float)(numLabels + 1);
        
        for (int i = 0; i < numLabels; i++) {
            xPos += xInc;
            if ([mainString length] > 0) {
                //                [DRAWER placeColouredStringAt:mainString : xPos : yPos + LABEL_UP : [CONTROLLER staffFont] : [NSColor colorWithCalibratedRed:1.0 green:0.2 blue:0.2 alpha:0.5]];
                [DRAWER placeColouredStringAt:mainString : xPos - [CONTROLLER widthOfString:mainFont :mainString] / 2.0 : yPos + LABEL_UP : mainFont : [NSColor colorWithCalibratedRed:1.0 green:0.2 blue:0.2 alpha:0.5]];
            }
            else if ([secondString length] > 0) {
                //              [DRAWER placeColouredStringAt:secondString : xPos : yPos + LABEL_UP : [CONTROLLER staffFont] : [NSColor colorWithCalibratedRed:1.0 green:0.2 blue:0.2 alpha:0.5]];
                [DRAWER placeColouredStringAt:secondString : xPos - [CONTROLLER widthOfString:mainFont :secondString] / 2.0 : yPos + LABEL_UP : mainFont : [NSColor colorWithCalibratedRed:1.0 green:0.2 blue:0.2 alpha:0.5]];
            }
        }
    }
}
/*******************************/
- (void)drawMultiLabel:(NSFont *)font :(int)just :(float)labelY :(NSString *)string
{
    float labelX;
    BOOL shift = NO;
    float height = [font pointSize];
 	NSArray *array = [string componentsSeparatedByString:@"\\"];
 	NSString *subString;
	NSEnumerator *enum1 = [array objectEnumerator];
	if (font == nil) font = [NSFont fontWithName:@"Helvetica" size:12.0];
    
    
	while ((subString = [enum1 nextObject])) {
		if ([subString length]) {
			if (just == LEFT_JUST) labelX = x1 - [system staffLabelOffset];
			else labelX = x1 - ([system staffLabelOffset] + [CONTROLLER widthOfString:font :subString]);
			if ([array count] > 1 && !shift) {
				labelY += (height * 0.5);
				shift = YES;
			}			
            [DRAWER placeColouredStringAt:subString : labelX : labelY - (height * HEIGHT_OFFSET) : font : [NSColor blackColor]];
			labelY -= height;
		}
	}
}
/*******************************/
- (void)drawReference
{
    char theNum[4];
    NSColor *kColor = [NSColor colorWithCalibratedRed:1.0 green:.89 blue:.784 alpha:1.0];
    if ([NSGraphicsContext currentContextDrawingToScreen]  && [score shouldDrawButtons]) {
        sprintf((char *)theNum,"%d", gStaffNum + 1);
        [DRAWER placeColouredCharAt:(char *)theNum : x2 + REFNUM_OFFSET_H : y1 + (pointSize * REFNUM_OFFSET_V) : [NSFont fontWithName:@"Helvetica" size:pointSize * REFNUM_SIZE] : kColor];
        if ([CONTROLLER shouldAlignDynamics]) {
            [kColor set];
            float yPos = [self getDynamicLine];
            [DRAWER drawThinLine:x1 : yPos : x2 : yPos];
            [[NSColor blackColor] set];
        }
    }
    
}
/*******************************/
- (float)getDynamicLine
{
    return y1 + [CONTROLLER dynamicSteps] * [self staffSpace];
}
/*******************************/
/*******************************/ /* USED FOR LEDGER LINES */
/*******************************/
- (float)topLineAt:(int)mNum :(float)bPos
{
    int staffType = routineCode;
    StaffSwitch *sSwitch;
    NSEnumerator *enumerator;
    if (switchList == nil || [switchList count] == 0) return [self topLine];
    else {
        enumerator = [switchList objectEnumerator];
        while ((sSwitch = [enumerator nextObject])) {
            if ([sSwitch switchMNum] > mNum ||
                ([sSwitch switchMNum] == mNum && [sSwitch switchBPos] > bPos))
                return [self topLineWith:staffType];
            else staffType = [sSwitch switchType];
        }
    }
    return [self topLineWith:staffType];
}
/*******************************/
- (float)topLine
{
	CustomStaff *cStaff = nil;
    switch (routineCode) {
        case STAFF: 
		case STAFF_DASH: 
			return (y1 + pointSize);
		case NO_LINE_STAFF:
		case NO_LINE_STAFF_DASH: 
			return (y1 + (pointSize * .5));
        case ONE_LINE_STAFF: 
		case ONE_LINE_STAFF_DASH:
			return (y1 + (pointSize * .5));
        case TWO_LINE_STAFF: 
		case TWO_LINE_STAFF_DASH: 
			return (y1 + (pointSize * .75));
        case THREE_LINE_STAFF: 
		case THREE_LINE_STAFF_DASH: 
			return (y1 + (pointSize * .75));
        case FOUR_LINE_STAFF: 
		case FOUR_LINE_STAFF_DASH: 
			return (y1 + pointSize * .75);
        case SIX_LINE_STAFF: 
        case SIX_LINE_STAFF_DASH: 
			return (y1 + (pointSize * 1.25));
        case ONE_SIX_STAFF: 
		case ONE_SIX_STAFF_DASH: 
			return (y1 + (pointSize * 1.25));
		case ONE_FIVE_STAFF: 
		case ONE_FIVE_STAFF_DASH: 
			return (y1 + pointSize);
		case ONE_FOUR_STAFF: 
		case ONE_FOUR_STAFF_DASH: 
			return (y1 + pointSize * .75);
		case TWO_FOUR_STAFF: 
		case TWO_FOUR_STAFF_DASH: 
			return (y1 + pointSize * .75);
		case ONE_THREE_FIVE_STAFF: 
		case ONE_THREE_FIVE_STAFF_DASH: 
			return (y1 + pointSize);
		case ONE_TWO_FIVE_STAFF: 
		case ONE_TWO_FIVE_STAFF_DASH: 
			return (y1 + pointSize);
		case ONE_FOUR_FIVE_STAFF: 
		case ONE_FOUR_FIVE_STAFF_DASH: 
			return (y1 + pointSize);
		case ONE_TWO_THREE_FIVE_STAFF: 
		case ONE_TWO_THREE_FIVE_STAFF_DASH: 
			return (y1 + pointSize);
		case ONE_TWO_FOUR_FIVE_STAFF: 
		case ONE_TWO_FOUR_FIVE_STAFF_DASH: 
			return (y1 + pointSize);
		case ONE_THREE_FOUR_FIVE_STAFF:
		case ONE_THREE_FOUR_FIVE_STAFF_DASH:
			return (y1 + pointSize);
		case ONE_THREE_FIVE_SEVEN_STAFF: 
		case ONE_THREE_FIVE_SEVEN_STAFF_DASH: 
			return (y1 + (pointSize * 1.5));
		case SOUND_STAFF: 
		case SOUND_STAFF_DASH: 
			return (y1 + (pointSize * 1.5));
		case CUSTOM_STAFF_TYPE1: 
		case CUSTOM_STAFF_TYPE1_DASH: 
			cStaff = [score customStaff1];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
			break;
		case CUSTOM_STAFF_TYPE2:
		case CUSTOM_STAFF_TYPE2_DASH:		
			cStaff = [score customStaff2];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
		case CUSTOM_STAFF_TYPE3:
		case CUSTOM_STAFF_TYPE3_DASH:		
			cStaff = [score customStaff3];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
 		case CUSTOM_STAFF_TYPE4:
		case CUSTOM_STAFF_TYPE4_DASH:		
			cStaff = [score customStaff4];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
		case CYPHER_STAFF:
		case CYPHER_STAFF_DASH:
			return y1 + pointSize;
        case ANCIENT_STAFF:
        case ANCIENT_STAFF_DASH:
            return y1 + (pointSize * 0.5);
		default: return (y1 + pointSize);
    }
    return (y1 + pointSize);
}
/*******************************/
- (float)topLineWith:(int)rCode
{
	CustomStaff *cStaff;
    switch (rCode) {
        case STAFF: return (y1 + pointSize);
        case NO_LINE_STAFF: return (y1 + (pointSize * .5));
        case ONE_LINE_STAFF: return (y1 + (pointSize * .5));
        case TWO_LINE_STAFF: return (y1 + (pointSize * .75));
        case THREE_LINE_STAFF: return (y1 + (pointSize * .75));
        case FOUR_LINE_STAFF: return (y1 + pointSize * .75);
        case SIX_LINE_STAFF: return (y1 + (pointSize * 1.25));
        case ONE_SIX_STAFF: return (y1 + (pointSize * 1.25));
		case ONE_FIVE_STAFF: return (y1 + pointSize);
		case ONE_FOUR_STAFF: return (y1 + pointSize * .75);
		case TWO_FOUR_STAFF: return (y1 + pointSize * .75);
		case ONE_THREE_FIVE_STAFF: return (y1 + pointSize);
		case ONE_TWO_FIVE_STAFF: return (y1 + pointSize);
		case ONE_FOUR_FIVE_STAFF: return (y1 + pointSize);
		case ONE_TWO_THREE_FIVE_STAFF: return (y1 + pointSize);
		case ONE_TWO_FOUR_FIVE_STAFF: return (y1 + pointSize);
		case ONE_THREE_FOUR_FIVE_STAFF: return (y1 + pointSize);
		case ONE_THREE_FIVE_SEVEN_STAFF: return (y1 + (pointSize * 1.5));
		case SOUND_STAFF: return (y1 + (pointSize * 1.5));
		case STAFF_DASH: return (y1 + pointSize);
        case NO_LINE_STAFF_DASH: return (y1 + (pointSize * .5));
        case ONE_LINE_STAFF_DASH: return (y1 + (pointSize * .5));
        case TWO_LINE_STAFF_DASH: return (y1 + (pointSize * .75));
        case THREE_LINE_STAFF_DASH: return (y1 + (pointSize * .75));
        case FOUR_LINE_STAFF_DASH: return (y1 + pointSize * .75);
        case SIX_LINE_STAFF_DASH: return (y1 + (pointSize * 1.25));
        case ONE_SIX_STAFF_DASH: return (y1 + (pointSize * 1.25));
		case ONE_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_FOUR_STAFF_DASH: return (y1 + pointSize * .75);
		case TWO_FOUR_STAFF_DASH: return (y1 + pointSize * .75);
		case ONE_THREE_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_TWO_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_FOUR_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_TWO_THREE_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_TWO_FOUR_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_THREE_FOUR_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_THREE_FIVE_SEVEN_STAFF_DASH: return (y1 + (pointSize * 1.5));
		case SOUND_STAFF_DASH: return (y1 + (pointSize * 1.5));
		case CUSTOM_STAFF_TYPE1:
		case CUSTOM_STAFF_TYPE1_DASH: 
			cStaff = [score customStaff1];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
		case CUSTOM_STAFF_TYPE2:
		case CUSTOM_STAFF_TYPE2_DASH:		
			cStaff = [score customStaff2];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
		case CUSTOM_STAFF_TYPE3:
		case CUSTOM_STAFF_TYPE3_DASH:		
			cStaff = [score customStaff3];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
		case CUSTOM_STAFF_TYPE4:
		case CUSTOM_STAFF_TYPE4_DASH:		
			cStaff = [score customStaff4];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);			
        case CYPHER_STAFF:
        case CYPHER_STAFF_DASH: return (y1 + pointSize);
        case ANCIENT_STAFF:
        case ANCIENT_STAFF_DASH:
            return y1 + (pointSize * 0.5);
		default: return (y1 + pointSize);
    }
    return (y1 + pointSize);
}
/*******************************/ /* USED FOR LEDGER LINES */
- (float)bottomLineAt:(int)mNum :(float)bPos
{
    int staffType = routineCode;
    StaffSwitch *sSwitch;
    NSEnumerator *enumerator;
    if (switchList == nil || [switchList count] == 0) return [self bottomLine];
    else {
        enumerator = [switchList objectEnumerator];
        while ((sSwitch = [enumerator nextObject])) {
            if ([sSwitch switchMNum] > mNum ||
                ([sSwitch switchMNum] == mNum && [sSwitch switchBPos] > bPos))
                return [self bottomLineWith:staffType];
            else staffType = [sSwitch switchType];
        }
    }
    return [self bottomLineWith:staffType];
}
/*******************************/
- (float)bottomLine
{
	CustomStaff *cStaff;
    switch (routineCode) {
        case STAFF: return y1;
        case NO_LINE_STAFF: return (y1 + (pointSize * .5));
        case ONE_LINE_STAFF: return (y1 + (pointSize * .5));
        case TWO_LINE_STAFF: return (y1 + (pointSize * .5));
        case THREE_LINE_STAFF: return (y1 + (pointSize * .25));
        case FOUR_LINE_STAFF: return y1;
        case SIX_LINE_STAFF: return y1;
        case ONE_SIX_STAFF: return y1;
		case ONE_FIVE_STAFF: return y1;
		case ONE_FOUR_STAFF: return y1;
		case TWO_FOUR_STAFF: return (y1 + (pointSize * .25));
		case ONE_THREE_FIVE_STAFF: return y1;
		case ONE_TWO_FIVE_STAFF: return y1;
		case ONE_FOUR_FIVE_STAFF: return y1;
		case ONE_TWO_THREE_FIVE_STAFF: return y1;
		case ONE_TWO_FOUR_FIVE_STAFF: return y1;
		case ONE_THREE_FOUR_FIVE_STAFF: return y1;
		case ONE_THREE_FIVE_SEVEN_STAFF: return y1;
		case SOUND_STAFF: return y1;
        case STAFF_DASH: return y1;
        case NO_LINE_STAFF_DASH: return (y1 + (pointSize * .5));
        case ONE_LINE_STAFF_DASH: return (y1 + (pointSize * .5));
        case TWO_LINE_STAFF_DASH: return (y1 + (pointSize * .5));
        case THREE_LINE_STAFF_DASH: return (y1 + (pointSize * .25));
        case FOUR_LINE_STAFF_DASH: return y1;
        case SIX_LINE_STAFF_DASH: return y1;
        case ONE_SIX_STAFF_DASH: return y1;
		case ONE_FIVE_STAFF_DASH: return y1;
		case ONE_FOUR_STAFF_DASH: return y1;
		case TWO_FOUR_STAFF_DASH: return (y1 + (pointSize * .25));
		case ONE_THREE_FIVE_STAFF_DASH: return y1;
		case ONE_TWO_FIVE_STAFF_DASH: return y1;
		case ONE_FOUR_FIVE_STAFF_DASH: return y1;
		case ONE_TWO_THREE_FIVE_STAFF_DASH: return y1;
		case ONE_TWO_FOUR_FIVE_STAFF_DASH: return y1;
		case ONE_THREE_FOUR_FIVE_STAFF_DASH: return y1;
		case ONE_THREE_FIVE_SEVEN_STAFF_DASH: return y1;
		case SOUND_STAFF_DASH: return y1;
		case CUSTOM_STAFF_TYPE1:
		case CUSTOM_STAFF_TYPE1_DASH: 
			cStaff = [score customStaff1];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CUSTOM_STAFF_TYPE2:
		case CUSTOM_STAFF_TYPE2_DASH:		
			cStaff = [score customStaff2];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CUSTOM_STAFF_TYPE3:
		case CUSTOM_STAFF_TYPE3_DASH:		
			cStaff = [score customStaff3];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CUSTOM_STAFF_TYPE4:
		case CUSTOM_STAFF_TYPE4_DASH:		
			cStaff = [score customStaff4];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
        case CYPHER_STAFF: return y1;
        case CYPHER_STAFF_DASH: return y1;
        case ANCIENT_STAFF:
        case ANCIENT_STAFF_DASH:
            return y1 + (pointSize * 0.5);
			
		default: return y1;
    }
    return (y1 + pointSize);
}
/*******************************/
- (float)bottomLineWith:(int)rCode
{
	CustomStaff *cStaff;
    switch (rCode) {
        case STAFF: return y1;
        case NO_LINE_STAFF: return (y1 + (pointSize * .5));
        case ONE_LINE_STAFF: return (y1 + (pointSize * .5));
        case TWO_LINE_STAFF: return (y1 + (pointSize * .5));
        case THREE_LINE_STAFF: return (y1 + (pointSize * .25));
        case FOUR_LINE_STAFF: return y1;
        case SIX_LINE_STAFF: return y1;
        case ONE_SIX_STAFF: return y1;
		case ONE_FIVE_STAFF: return y1;
		case ONE_FOUR_STAFF: return y1;
		case TWO_FOUR_STAFF: return (y1 + (pointSize * .25));
		case ONE_THREE_FIVE_STAFF: return y1;
		case ONE_TWO_FIVE_STAFF: return y1;
		case ONE_FOUR_FIVE_STAFF: return y1;
		case ONE_TWO_THREE_FIVE_STAFF: return y1;
		case ONE_TWO_FOUR_FIVE_STAFF: return y1;
		case ONE_THREE_FOUR_FIVE_STAFF: return y1;
		case ONE_THREE_FIVE_SEVEN_STAFF: return y1;
		case SOUND_STAFF: return y1;
        case STAFF_DASH: return y1;
        case NO_LINE_STAFF_DASH: return (y1 + (pointSize * .5));
        case ONE_LINE_STAFF_DASH: return (y1 + (pointSize * .5));
        case TWO_LINE_STAFF_DASH: return (y1 + (pointSize * .5));
        case THREE_LINE_STAFF_DASH: return (y1 + (pointSize * .25));
        case FOUR_LINE_STAFF_DASH: return y1;
        case SIX_LINE_STAFF_DASH: return y1;
        case ONE_SIX_STAFF_DASH: return y1;
		case ONE_FIVE_STAFF_DASH: return y1;
		case ONE_FOUR_STAFF_DASH: return y1;
		case TWO_FOUR_STAFF_DASH: return (y1 + (pointSize * .25));
		case ONE_THREE_FIVE_STAFF_DASH: return y1;
		case ONE_TWO_FIVE_STAFF_DASH: return y1;
		case ONE_FOUR_FIVE_STAFF_DASH: return y1;
		case ONE_TWO_THREE_FIVE_STAFF_DASH: return y1;
		case ONE_TWO_FOUR_FIVE_STAFF_DASH: return y1;
		case ONE_THREE_FOUR_FIVE_STAFF_DASH: return y1;
		case ONE_THREE_FIVE_SEVEN_STAFF_DASH: return y1;
		case SOUND_STAFF_DASH: return y1;
		case CUSTOM_STAFF_TYPE1:
		case CUSTOM_STAFF_TYPE1_DASH: 
			cStaff = [score customStaff1];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CUSTOM_STAFF_TYPE2:
		case CUSTOM_STAFF_TYPE2_DASH:		
			cStaff = [score customStaff2];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CUSTOM_STAFF_TYPE3:
		case CUSTOM_STAFF_TYPE3_DASH:		
			cStaff = [score customStaff3];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CUSTOM_STAFF_TYPE4:
		case CUSTOM_STAFF_TYPE4_DASH:		
			cStaff = [score customStaff4];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CYPHER_STAFF:
		case CYPHER_STAFF_DASH:
			return y1;
        case ANCIENT_STAFF:
        case ANCIENT_STAFF_DASH:
            return y1 + (pointSize * 0.5);
		default: return y1;
    }
    return (y1 + pointSize);
}
/****************************/
/****************************/ /* BARINE AND BRACE POSITION */
/****************************/
- (float)topAt:(int)mNum
{
    int staffType = routineCode;
    StaffSwitch *sSwitch;
    NSEnumerator *enumerator;
    if (switchList == nil || [switchList count] == 0) return [self top];
    else {
        enumerator = [switchList objectEnumerator];
        while ((sSwitch = [enumerator nextObject])) {
            if ([sSwitch switchMNum] > mNum) return [self topWith:staffType];
            else staffType = [sSwitch switchType];
        }
    }
    return [self topWith:staffType];
}
/****************************/
- (float)topWith:(int)rCode
{
	CustomStaff *cStaff;
    switch (rCode) {
        case STAFF: return (y1 + pointSize);
        case ONE_LINE_STAFF: return (y1 + (pointSize * .75));
        case TWO_LINE_STAFF: return (y1 + pointSize);
        case THREE_LINE_STAFF: return (y1 + pointSize);
        case FOUR_LINE_STAFF: return (y1 + pointSize * .75);
        case SIX_LINE_STAFF: return (y1 + (pointSize * 1.25));
        case ONE_SIX_STAFF: return (y1 + (pointSize * 1.25));
		case ONE_FIVE_STAFF: return (y1 + pointSize);
		case ONE_FOUR_STAFF: return (y1 + pointSize * .75);
		case TWO_FOUR_STAFF: return (y1 + pointSize);
		case ONE_THREE_FIVE_STAFF: return (y1 + pointSize);
		case ONE_TWO_FIVE_STAFF: return (y1 + pointSize);
		case ONE_FOUR_FIVE_STAFF: return (y1 + pointSize);
		case ONE_TWO_THREE_FIVE_STAFF: return (y1 + pointSize);
		case ONE_TWO_FOUR_FIVE_STAFF: return (y1 + pointSize);
		case ONE_THREE_FOUR_FIVE_STAFF: return (y1 + pointSize);
		case ONE_THREE_FIVE_SEVEN_STAFF: return (y1 + (pointSize * 1.5));
		case SOUND_STAFF: return (y1 + (pointSize * 1.5));
        case STAFF_DASH: return (y1 + pointSize);
        case ONE_LINE_STAFF_DASH: return (y1 + (pointSize * .75));
        case TWO_LINE_STAFF_DASH: return (y1 + pointSize);
        case THREE_LINE_STAFF_DASH: return (y1 + pointSize);
        case FOUR_LINE_STAFF_DASH: return (y1 + pointSize * .75);
        case SIX_LINE_STAFF_DASH: return (y1 + (pointSize * 1.25));
        case ONE_SIX_STAFF_DASH: return (y1 + (pointSize * 1.25));
		case ONE_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_FOUR_STAFF_DASH: return (y1 + pointSize * .75);
		case TWO_FOUR_STAFF_DASH: return (y1 + pointSize);
		case ONE_THREE_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_TWO_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_FOUR_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_TWO_THREE_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_TWO_FOUR_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_THREE_FOUR_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_THREE_FIVE_SEVEN_STAFF_DASH: return (y1 + (pointSize * 1.5));
		case SOUND_STAFF_DASH: return (y1 + (pointSize * 1.5));
		case CUSTOM_STAFF_TYPE1:
		case CUSTOM_STAFF_TYPE1_DASH: 
			cStaff = [score customStaff1];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
		case CUSTOM_STAFF_TYPE2:
		case CUSTOM_STAFF_TYPE2_DASH:		
			cStaff = [score customStaff2];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
		case CUSTOM_STAFF_TYPE3:
		case CUSTOM_STAFF_TYPE3_DASH:		
			cStaff = [score customStaff3];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
		case CUSTOM_STAFF_TYPE4:
		case CUSTOM_STAFF_TYPE4_DASH:		
			cStaff = [score customStaff4];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
		case CYPHER_STAFF:
		case CYPHER_STAFF_DASH:
			return (y1 + pointSize);
        case ANCIENT_STAFF:
        case ANCIENT_STAFF_DASH:
            return y1 + (pointSize * 0.5);
        default: return (y1 + pointSize);

    }
    return (y1 + pointSize);
}
/****************************/
- (float)top
{
	CustomStaff *cStaff;
    switch (routineCode) {
        case STAFF: return (y1 + pointSize);
        case ONE_LINE_STAFF: return (y1 + (pointSize * .75));
        case TWO_LINE_STAFF: return (y1 + pointSize);
        case THREE_LINE_STAFF: return (y1 + pointSize);
        case FOUR_LINE_STAFF: return (y1 + pointSize * .75);
        case SIX_LINE_STAFF: return (y1 + (pointSize * 1.25));
        case ONE_SIX_STAFF: return (y1 + (pointSize * 1.25));
		case ONE_FIVE_STAFF: return (y1 + pointSize);
		case ONE_FOUR_STAFF: return (y1 + pointSize * .75);
		case TWO_FOUR_STAFF: return (y1 + pointSize);
		case ONE_THREE_FIVE_STAFF: return (y1 + pointSize);
		case ONE_TWO_FIVE_STAFF: return (y1 + pointSize);
		case ONE_FOUR_FIVE_STAFF: return (y1 + pointSize);
		case ONE_TWO_THREE_FIVE_STAFF: return (y1 + pointSize);
		case ONE_TWO_FOUR_FIVE_STAFF: return (y1 + pointSize);
		case ONE_THREE_FOUR_FIVE_STAFF: return (y1 + pointSize);
		case ONE_THREE_FIVE_SEVEN_STAFF: return (y1 + (pointSize * 1.5));
		case SOUND_STAFF: return (y1 + (pointSize * 1.5));
		case STAFF_DASH: return (y1 + pointSize);
        case ONE_LINE_STAFF_DASH: return (y1 + (pointSize * .75));
        case TWO_LINE_STAFF_DASH: return (y1 + pointSize);
        case THREE_LINE_STAFF_DASH: return (y1 + pointSize);
        case FOUR_LINE_STAFF_DASH: return (y1 + pointSize * .75);
        case SIX_LINE_STAFF_DASH: return (y1 + (pointSize * 1.25));
        case ONE_SIX_STAFF_DASH: return (y1 + (pointSize * 1.25));
		case ONE_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_FOUR_STAFF_DASH: return (y1 + pointSize * .75);
		case TWO_FOUR_STAFF_DASH: return (y1 + pointSize);
		case ONE_THREE_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_TWO_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_FOUR_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_TWO_THREE_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_TWO_FOUR_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_THREE_FOUR_FIVE_STAFF_DASH: return (y1 + pointSize);
		case ONE_THREE_FIVE_SEVEN_STAFF_DASH: return (y1 + (pointSize * 1.5));
		case SOUND_STAFF_DASH: return (y1 + (pointSize * 1.5));
		case CUSTOM_STAFF_TYPE1:
		case CUSTOM_STAFF_TYPE1_DASH: 
			cStaff = [score customStaff1];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
		case CUSTOM_STAFF_TYPE2:
		case CUSTOM_STAFF_TYPE2_DASH:		
			cStaff = [score customStaff2];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
		case CUSTOM_STAFF_TYPE3:
		case CUSTOM_STAFF_TYPE3_DASH: 
			cStaff = [score customStaff3];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
		case CUSTOM_STAFF_TYPE4:
		case CUSTOM_STAFF_TYPE4_DASH: 
			cStaff = [score customStaff4];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
			else return (y1 + pointSize);
		case CYPHER_STAFF:
		case CYPHER_STAFF_DASH:
			return (y1 + pointSize);
        case ANCIENT_STAFF:
        case ANCIENT_STAFF_DASH:
            return y1 + (pointSize * 0.5);
		default: return (y1 + pointSize);
    }
    return (y1 + pointSize);
}
/****************************/
- (float)braceTop
{
    CustomStaff *cStaff;
    switch (routineCode) {
        case STAFF: return (y1 + pointSize);
        case ONE_LINE_STAFF: return (y1 + (pointSize * .75));
        case TWO_LINE_STAFF: return (y1 + pointSize);
        case THREE_LINE_STAFF: return (y1 + pointSize);
        case FOUR_LINE_STAFF: return (y1 + pointSize * .75);
        case SIX_LINE_STAFF: return (y1 + (pointSize * 1.25));
        case ONE_SIX_STAFF: return (y1 + (pointSize * 1.25));
        case ONE_FIVE_STAFF: return (y1 + pointSize);
        case ONE_FOUR_STAFF: return (y1 + pointSize * .75);
        case TWO_FOUR_STAFF: return (y1 + pointSize);
        case ONE_THREE_FIVE_STAFF: return (y1 + pointSize);
        case ONE_TWO_FIVE_STAFF: return (y1 + pointSize);
        case ONE_FOUR_FIVE_STAFF: return (y1 + pointSize);
        case ONE_TWO_THREE_FIVE_STAFF: return (y1 + pointSize);
        case ONE_TWO_FOUR_FIVE_STAFF: return (y1 + pointSize);
        case ONE_THREE_FOUR_FIVE_STAFF: return (y1 + pointSize);
        case ONE_THREE_FIVE_SEVEN_STAFF: return (y1 + (pointSize * 1.5));
        case SOUND_STAFF: return (y1 + (pointSize * 1.5));
        case STAFF_DASH: return (y1 + pointSize);
        case ONE_LINE_STAFF_DASH: return (y1 + (pointSize * .75));
        case TWO_LINE_STAFF_DASH: return (y1 + pointSize);
        case THREE_LINE_STAFF_DASH: return (y1 + pointSize);
        case FOUR_LINE_STAFF_DASH: return (y1 + pointSize * .75);
        case SIX_LINE_STAFF_DASH: return (y1 + (pointSize * 1.25));
        case ONE_SIX_STAFF_DASH: return (y1 + (pointSize * 1.25));
        case ONE_FIVE_STAFF_DASH: return (y1 + pointSize);
        case ONE_FOUR_STAFF_DASH: return (y1 + pointSize * .75);
        case TWO_FOUR_STAFF_DASH: return (y1 + pointSize);
        case ONE_THREE_FIVE_STAFF_DASH: return (y1 + pointSize);
        case ONE_TWO_FIVE_STAFF_DASH: return (y1 + pointSize);
        case ONE_FOUR_FIVE_STAFF_DASH: return (y1 + pointSize);
        case ONE_TWO_THREE_FIVE_STAFF_DASH: return (y1 + pointSize);
        case ONE_TWO_FOUR_FIVE_STAFF_DASH: return (y1 + pointSize);
        case ONE_THREE_FOUR_FIVE_STAFF_DASH: return (y1 + pointSize);
        case ONE_THREE_FIVE_SEVEN_STAFF_DASH: return (y1 + (pointSize * 1.5));
        case SOUND_STAFF_DASH: return (y1 + (pointSize * 1.5));
        case CUSTOM_STAFF_TYPE1:
        case CUSTOM_STAFF_TYPE1_DASH:
            cStaff = [score customStaff1];
            if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
            else return (y1 + pointSize);
        case CUSTOM_STAFF_TYPE2:
        case CUSTOM_STAFF_TYPE2_DASH:
            cStaff = [score customStaff2];
            if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
            else return (y1 + pointSize);
        case CUSTOM_STAFF_TYPE3:
        case CUSTOM_STAFF_TYPE3_DASH:
            cStaff = [score customStaff3];
            if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
            else return (y1 + pointSize);
        case CUSTOM_STAFF_TYPE4:
        case CUSTOM_STAFF_TYPE4_DASH:
            cStaff = [score customStaff4];
            if (cStaff) return y1 + ([self staffLine] * [cStaff getTopLine]);
            else return (y1 + pointSize);
        case CYPHER_STAFF:
        case CYPHER_STAFF_DASH:
            return (y1 + pointSize);
        case ANCIENT_STAFF:
        case ANCIENT_STAFF_DASH:
            return (y1 + pointSize);
        default: return (y1 + pointSize);
    }
    return (y1 + pointSize);
}

/****************************/
- (float)bottomAt:(int)mNum
{
    int staffType = routineCode;
    StaffSwitch *sSwitch;
    NSEnumerator *enumerator;
    if (switchList == nil || [switchList count] == 0) return [self bottom];
    else {
        enumerator = [switchList objectEnumerator];
        while ((sSwitch = [enumerator nextObject])) {
            if ([sSwitch switchMNum] > mNum)
                return [self bottomWith:staffType];
            else staffType = [sSwitch switchType];
        }
    }
    return [self bottomWith:staffType];
}
/*******************************/
- (float)bottomWith:(int)rCode
{
	CustomStaff *cStaff;
    switch (rCode) {
        case STAFF: return y1;
        case ONE_LINE_STAFF: return (y1 + (pointSize * .25));
        case TWO_LINE_STAFF: return (y1 + (pointSize * .25));
        case THREE_LINE_STAFF: return y1;
        case FOUR_LINE_STAFF: return y1;
        case SIX_LINE_STAFF: return y1;
        case ONE_SIX_STAFF: return y1;
		case ONE_FIVE_STAFF: return y1;
		case ONE_FOUR_STAFF: return y1;
		case TWO_FOUR_STAFF: return y1;
		case ONE_THREE_FIVE_STAFF: return y1;
		case ONE_TWO_FIVE_STAFF: return y1;
		case ONE_FOUR_FIVE_STAFF: return y1;
		case ONE_TWO_THREE_FIVE_STAFF: return y1;
		case ONE_TWO_FOUR_FIVE_STAFF: return y1;
		case ONE_THREE_FOUR_FIVE_STAFF: return y1;
		case ONE_THREE_FIVE_SEVEN_STAFF: return y1;
		case SOUND_STAFF: return y1;
        case STAFF_DASH: return y1;
        case ONE_LINE_STAFF_DASH: return (y1 + (pointSize * .25));
        case TWO_LINE_STAFF_DASH: return (y1 + (pointSize * .25));
        case THREE_LINE_STAFF_DASH: return y1;
        case FOUR_LINE_STAFF_DASH: return y1;
        case SIX_LINE_STAFF_DASH: return y1;
        case ONE_SIX_STAFF_DASH: return y1;
		case ONE_FIVE_STAFF_DASH: return y1;
		case ONE_FOUR_STAFF_DASH: return y1;
		case TWO_FOUR_STAFF_DASH: return y1;
		case ONE_THREE_FIVE_STAFF_DASH: return y1;
		case ONE_TWO_FIVE_STAFF_DASH: return y1;
		case ONE_FOUR_FIVE_STAFF_DASH: return y1;
		case ONE_TWO_THREE_FIVE_STAFF_DASH: return y1;
		case ONE_TWO_FOUR_FIVE_STAFF_DASH: return y1;
		case ONE_THREE_FOUR_FIVE_STAFF_DASH: return y1;
		case ONE_THREE_FIVE_SEVEN_STAFF_DASH: return y1;
		case SOUND_STAFF_DASH: return y1;
		case CUSTOM_STAFF_TYPE1:
		case CUSTOM_STAFF_TYPE1_DASH: 
			cStaff = [score customStaff1];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CUSTOM_STAFF_TYPE2:
		case CUSTOM_STAFF_TYPE2_DASH:		
			cStaff = [score customStaff2];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CUSTOM_STAFF_TYPE3:
		case CUSTOM_STAFF_TYPE3_DASH: 
			cStaff = [score customStaff3];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CUSTOM_STAFF_TYPE4:
		case CUSTOM_STAFF_TYPE4_DASH: 
			cStaff = [score customStaff4];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CYPHER_STAFF:
		case CYPHER_STAFF_DASH:
			return y1;
        case ANCIENT_STAFF:
        case ANCIENT_STAFF_DASH:
            return y1 + (pointSize * 0.5);
        default: return y1;
    }
    return y1;
}
/*******************************/
- (float)bottom
{
	CustomStaff *cStaff;
    switch (routineCode) {
        case STAFF: return y1;
        case ONE_LINE_STAFF: return (y1 + (pointSize * .25));
        case TWO_LINE_STAFF: return (y1 + (pointSize * .25));
        case THREE_LINE_STAFF: return y1;
        case FOUR_LINE_STAFF: return y1;
        case SIX_LINE_STAFF: return y1;
        case ONE_SIX_STAFF: return y1;
		case ONE_FIVE_STAFF: return y1;
		case ONE_FOUR_STAFF: return y1;
		case TWO_FOUR_STAFF: return y1;
		case ONE_THREE_FIVE_STAFF: return y1;
		case ONE_TWO_FIVE_STAFF: return y1;
		case ONE_FOUR_FIVE_STAFF: return y1;
		case ONE_TWO_THREE_FIVE_STAFF: return y1;
		case ONE_TWO_FOUR_FIVE_STAFF: return y1;
		case ONE_THREE_FOUR_FIVE_STAFF: return y1;
		case ONE_THREE_FIVE_SEVEN_STAFF: return y1;
		case SOUND_STAFF: return y1;
		case STAFF_DASH: return y1;
        case ONE_LINE_STAFF_DASH: return (y1 + (pointSize * .25));
        case TWO_LINE_STAFF_DASH: return (y1 + (pointSize * .25));
        case THREE_LINE_STAFF_DASH: return y1;
        case FOUR_LINE_STAFF_DASH: return y1;
        case SIX_LINE_STAFF_DASH: return y1;
        case ONE_SIX_STAFF_DASH: return y1;
		case ONE_FIVE_STAFF_DASH: return y1;
		case ONE_FOUR_STAFF_DASH: return y1;
		case TWO_FOUR_STAFF_DASH: return y1;
		case ONE_THREE_FIVE_STAFF_DASH: return y1;
		case ONE_TWO_FIVE_STAFF_DASH: return y1;
		case ONE_FOUR_FIVE_STAFF_DASH: return y1;
		case ONE_TWO_THREE_FIVE_STAFF_DASH: return y1;
		case ONE_TWO_FOUR_FIVE_STAFF_DASH: return y1;
		case ONE_THREE_FOUR_FIVE_STAFF_DASH: return y1;
		case ONE_THREE_FIVE_SEVEN_STAFF_DASH: return y1;
		case SOUND_STAFF_DASH: return y1;
		case CUSTOM_STAFF_TYPE1:
		case CUSTOM_STAFF_TYPE1_DASH: 
			cStaff = [score customStaff1];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CUSTOM_STAFF_TYPE2:
		case CUSTOM_STAFF_TYPE2_DASH:		
			cStaff = [score customStaff2];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CUSTOM_STAFF_TYPE3:
		case CUSTOM_STAFF_TYPE3_DASH: 
			cStaff = [score customStaff3];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CUSTOM_STAFF_TYPE4:
		case CUSTOM_STAFF_TYPE4_DASH: 
			cStaff = [score customStaff4];
			if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
			else return y1;
		case CYPHER_STAFF:
		case CYPHER_STAFF_DASH:
			return y1;
        case ANCIENT_STAFF:
        case ANCIENT_STAFF_DASH:
            return y1 + (pointSize * 0.5);
		default: return y1;
    }
    return y1;
}
/*******************************/
- (float)braceBottom
{
    CustomStaff *cStaff;
    switch (routineCode) {
        case STAFF: return y1;
        case ONE_LINE_STAFF: return (y1 + (pointSize * .25));
        case TWO_LINE_STAFF: return (y1 + (pointSize * .25));
        case THREE_LINE_STAFF: return y1;
        case FOUR_LINE_STAFF: return y1;
        case SIX_LINE_STAFF: return y1;
        case ONE_SIX_STAFF: return y1;
        case ONE_FIVE_STAFF: return y1;
        case ONE_FOUR_STAFF: return y1;
        case TWO_FOUR_STAFF: return y1;
        case ONE_THREE_FIVE_STAFF: return y1;
        case ONE_TWO_FIVE_STAFF: return y1;
        case ONE_FOUR_FIVE_STAFF: return y1;
        case ONE_TWO_THREE_FIVE_STAFF: return y1;
        case ONE_TWO_FOUR_FIVE_STAFF: return y1;
        case ONE_THREE_FOUR_FIVE_STAFF: return y1;
        case ONE_THREE_FIVE_SEVEN_STAFF: return y1;
        case SOUND_STAFF: return y1;
        case STAFF_DASH: return y1;
        case ONE_LINE_STAFF_DASH: return (y1 + (pointSize * .25));
        case TWO_LINE_STAFF_DASH: return (y1 + (pointSize * .25));
        case THREE_LINE_STAFF_DASH: return y1;
        case FOUR_LINE_STAFF_DASH: return y1;
        case SIX_LINE_STAFF_DASH: return y1;
        case ONE_SIX_STAFF_DASH: return y1;
        case ONE_FIVE_STAFF_DASH: return y1;
        case ONE_FOUR_STAFF_DASH: return y1;
        case TWO_FOUR_STAFF_DASH: return y1;
        case ONE_THREE_FIVE_STAFF_DASH: return y1;
        case ONE_TWO_FIVE_STAFF_DASH: return y1;
        case ONE_FOUR_FIVE_STAFF_DASH: return y1;
        case ONE_TWO_THREE_FIVE_STAFF_DASH: return y1;
        case ONE_TWO_FOUR_FIVE_STAFF_DASH: return y1;
        case ONE_THREE_FOUR_FIVE_STAFF_DASH: return y1;
        case ONE_THREE_FIVE_SEVEN_STAFF_DASH: return y1;
        case SOUND_STAFF_DASH: return y1;
        case CUSTOM_STAFF_TYPE1:
        case CUSTOM_STAFF_TYPE1_DASH:
            cStaff = [score customStaff1];
            if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
            else return y1;
        case CUSTOM_STAFF_TYPE2:
        case CUSTOM_STAFF_TYPE2_DASH:
            cStaff = [score customStaff2];
            if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
            else return y1;
        case CUSTOM_STAFF_TYPE3:
        case CUSTOM_STAFF_TYPE3_DASH:
            cStaff = [score customStaff3];
            if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
            else return y1;
        case CUSTOM_STAFF_TYPE4:
        case CUSTOM_STAFF_TYPE4_DASH:
            cStaff = [score customStaff4];
            if (cStaff) return y1 + ([self staffLine] * [cStaff getBottomLine]);
            else return y1;
        case CYPHER_STAFF:
        case CYPHER_STAFF_DASH:
            return y1;
        case ANCIENT_STAFF:
        case ANCIENT_STAFF_DASH:
            return y1;
        default: return y1;
    }
    return y1;
}
/****************************/
- (float)midLine
{
	CustomStaff *cStaff;
    switch (routineCode) {
        case STAFF: return (y1 + (pointSize *.5));
        case ONE_LINE_STAFF: return (y1 + (pointSize * .5));
        case TWO_LINE_STAFF: return (y1 + (pointSize * .5));
        case THREE_LINE_STAFF: return (y1 + (pointSize * .5));
        case FOUR_LINE_STAFF: return (y1 + (pointSize * .5));
        case SIX_LINE_STAFF: return (y1 + (pointSize * .5));
        case ONE_SIX_STAFF: return (y1 + (pointSize * .5));
		case ONE_FIVE_STAFF: return (y1 + (pointSize * .5));
		case ONE_FOUR_STAFF: return (y1 + (pointSize * .5));
		case TWO_FOUR_STAFF: return (y1 + (pointSize * .5));
		case ONE_THREE_FIVE_STAFF: return (y1 + (pointSize * .5));
		case ONE_TWO_FIVE_STAFF: return (y1 + (pointSize * .5));
		case ONE_FOUR_FIVE_STAFF: return (y1 + (pointSize * .5));
		case ONE_TWO_THREE_FIVE_STAFF: return (y1 + (pointSize * .5));
		case ONE_TWO_FOUR_FIVE_STAFF: return (y1 + (pointSize * .5));
		case ONE_THREE_FOUR_FIVE_STAFF: return (y1 + (pointSize * .5));
		case ONE_THREE_FIVE_SEVEN_STAFF: return (y1 + (pointSize * .625));
 		case SOUND_STAFF: return (y1 + (pointSize * .625));
        case STAFF_DASH: return (y1 + (pointSize *.5));
        case ONE_LINE_STAFF_DASH: return (y1 + (pointSize * .5));
        case TWO_LINE_STAFF_DASH: return (y1 + (pointSize * .5));
        case THREE_LINE_STAFF_DASH: return (y1 + (pointSize * .5));
        case FOUR_LINE_STAFF_DASH: return (y1 + (pointSize * .5));
        case SIX_LINE_STAFF_DASH: return (y1 + (pointSize * .5));
        case ONE_SIX_STAFF_DASH: return (y1 + (pointSize * .5));
		case ONE_FIVE_STAFF_DASH: return (y1 + (pointSize * .5));
		case ONE_FOUR_STAFF_DASH: return (y1 + (pointSize * .5));
		case TWO_FOUR_STAFF_DASH: return (y1 + (pointSize * .5));
		case ONE_THREE_FIVE_STAFF_DASH: return (y1 + (pointSize * .5));
		case ONE_TWO_FIVE_STAFF_DASH: return (y1 + (pointSize * .5));
		case ONE_FOUR_FIVE_STAFF_DASH: return (y1 + (pointSize * .5));
		case ONE_TWO_THREE_FIVE_STAFF_DASH: return (y1 + (pointSize * .5));
		case ONE_TWO_FOUR_FIVE_STAFF_DASH: return (y1 + (pointSize * .5));
		case ONE_THREE_FOUR_FIVE_STAFF_DASH: return (y1 + (pointSize * .5));
		case ONE_THREE_FIVE_SEVEN_STAFF_DASH: return (y1 + (pointSize * .625));
 		case SOUND_STAFF_DASH: return (y1 + (pointSize * .625));
		case CUSTOM_STAFF_TYPE1:
		case CUSTOM_STAFF_TYPE1_DASH: 
			cStaff = [score customStaff1];
			if (cStaff) return y1 + ([self staffLine] * (([cStaff getTopLine]+[cStaff getBottomLine])/2.0));
			else return (y1 + (pointSize * .5));
		case CUSTOM_STAFF_TYPE2:
		case CUSTOM_STAFF_TYPE2_DASH:		
			cStaff = [score customStaff2];
			if (cStaff) return y1 + ([self staffLine] * (([cStaff getTopLine]+[cStaff getBottomLine])/2.0));
			else return (y1 + (pointSize * .5));
		case CUSTOM_STAFF_TYPE3:
		case CUSTOM_STAFF_TYPE3_DASH:		
			cStaff = [score customStaff3];
			if (cStaff) return y1 + ([self staffLine] * (([cStaff getTopLine]+[cStaff getBottomLine])/2.0));
			else return (y1 + (pointSize * .5));
		case CUSTOM_STAFF_TYPE4:
		case CUSTOM_STAFF_TYPE4_DASH:		
			cStaff = [score customStaff4];
			if (cStaff) return y1 + ([self staffLine] * (([cStaff getTopLine]+[cStaff getBottomLine])/2.0));
			else return (y1 + (pointSize * .5));
		case CYPHER_STAFF:
		case CYPHER_STAFF_DASH:
			return (y1 + (pointSize * .5));
        case ANCIENT_STAFF:
        case ANCIENT_STAFF_DASH:
            return y1 + (pointSize * 0.5);
		default: return (y1 + (pointSize * .5));
    }
    return (y1 + (pointSize *.5));
}
/****************************/
/****************************/
- (void)setStaffNum:(int)theNum
{
    staffNum = theNum;
}
/****************************/
- (int)staffNum
{
    return staffNum;
}
/****************************/
- (float)staffSpace
{
    return pointSize / 8;
}
/****************************/
- (float)staffLine
{
    return pointSize / 4;
}
/****************************/
- (void)setMainLabelFromString:(NSString *)string
{
//	const char *cStr = [string cStringUsingEncoding:NSUTF8StringEncoding];
	mainString = [NSString stringWithString:string];
//	strcpy((char *)mainLabel,(char *)cStr);
}	
/****************************/
- (void)setSecondLabelFromString: (NSString *)string
{
//	const char *cStr = [string cStringUsingEncoding:NSUTF8StringEncoding];
	secondString = [NSString stringWithString:string];
//    strcpy((char *)secondLabel,(char *)cStr);
}	
/****************************/
- (void)setMainLabel:(staffLabel *)theLabel
{
	NSLog(@"Deprecated NWStaff setMainLabel");
    strcpy((char *)mainLabel,(char *)theLabel);
}
/****************************/
- (void)setSecondLabel:(staffLabel *)theLabel;
{
	NSLog(@"Deprecated NWStaff setSecondLabel");
    strcpy((char *)secondLabel,(char *)theLabel);
}
- (NSString *)mainString { return mainString; }
- (NSString *)secondString { return secondString; }

/****************************/
- (void)setGStaffNum:(int)theNum
{
    gStaffNum = theNum;
}
/****************************/
- (int)gStaffNum;
{
    return gStaffNum;
}
/****************************/
- (void)setSystem:(System *)theSystem
{
    system = theSystem;
}
/****************************/
- (void)setMainTextSize:(float)newSize
{
//	[mainFont release];
    mainFont = [NSFont fontWithName:[mainFont fontName] size:newSize];
}
/****************************/
- (void)setSecondTextSize:(float)newSize
{
//	[secondFont release];
    secondFont = [NSFont fontWithName:[secondFont fontName] size:newSize];
}
/****************************/
- (float)mainTextSize
{
    return [mainFont pointSize];
}
/****************************/
- (float)secondTextSize
{
    return [secondFont pointSize];
}
/****************************/
- (void)setCType:(int)theClefType
{
    clefType = theClefType;
}
/****************************/
- (int)clefType
{
    return clefType;
}
/****************************/
- (staffLabel *)mainLabel
{
	NSLog(@"Deprecated NWStaff mainLabel");
    return &mainLabel;
}
/****************************/
- (staffLabel *)secondLabel
{
	NSLog(@"Deprecated NWStaff secondLabel");
    return &secondLabel;
}
/****************************/
- (void)setMainFont:(NSFont *)theFont
{
    mainFont = theFont;
}
/****************************/
- (void)setSecondFont:(NSFont *)theFont
{
    secondFont = theFont;
}
- (float)width { return x2 - x1; }
/****************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
    int labelX1, labelY1, labelX2, labelY2, tSize, tJust, tLength;
    id nextStaff;
    writeNWStaff((short)(nWGrid(nWXCoord((int)x1))),
                 (short)(nWGrid([CONVERTER nWYCoord:(int)[self top]])),
                 (short)(nWGrid(nWXCoord((int)x2))), outStream);
    if ([mainString length] > 0) {
        tSize = (int)([mainFont pointSize] * NW_TEXT / NA_TEXT);
        if ([system staffLabelJust] == LEFT_JUST) {
            labelX1 = (int)x1 - [system staffLabelOffset];
            labelX2 = labelX1 + (int)([CONTROLLER widthOfString:mainFont :mainString] * NW_TEXT / NA_TEXT);
            tJust = NW_LEFT_JUSTIFY;
        }
        else {
            labelX2 = (int)x1 - [system staffLabelOffset];
            labelX1 = labelX2 - (int)([CONTROLLER widthOfString:mainFont :mainString]* NW_TEXT / NA_TEXT);
            tJust = NW_RIGHT_JUSTIFY;
        }
        labelY2 = (int)([self midLine] - (tSize * HEIGHT_OFFSET));
        labelY1 = labelY2 + tSize;
        labelY1 = [CONVERTER nWYCoord:labelY1];
        labelY2 = [CONVERTER nWYCoord:labelY2];
        labelX1 = (nWGrid(nWXCoord(labelX1)));
        labelX2 = (nWGrid(nWXCoord(labelX2)));
        tLength = (int)[mainString length];
        writeNWText((short)labelX1,(short)labelY1, (short)labelX2,
                    (short)labelY2,(short)tSize,(short)tLength,
                    (short)[CONVERTER getNWFont:mainFont],
                    (short)[CONVERTER getNWFace:mainFont], (short)tJust, outStream);
        writeTextData(outStream, (char *)[mainString cStringUsingEncoding:NSUTF8StringEncoding], tLength);
    }
    if (strlen((char *)secondLabel) > 0) {
        tSize = (int)([secondFont pointSize] * NW_TEXT / NA_TEXT);
        nextStaff = [[system staffList] objectAtIndex:staffNum + 1];
        if (nextStaff) {
            if ([system staffLabelJust] == LEFT_JUST) {
                labelX1 = (int)x1 - [system staffLabelOffset];
                labelX2 = labelX1 + (int)([CONTROLLER widthOfString:secondFont :[NSString stringWithCString:secondLabel encoding:NSUTF8StringEncoding]] * NW_TEXT / NA_TEXT);
                tJust = NW_LEFT_JUSTIFY;
            }
            else {
                labelX2 = (int)x1 - [system staffLabelOffset];
                labelX1 = labelX2 - (int)([CONTROLLER widthOfString:secondFont :[NSString stringWithCString:secondLabel encoding:NSUTF8StringEncoding]] * NW_TEXT / NA_TEXT);
                tJust = NW_RIGHT_JUSTIFY;
            }
            labelY2 = ((([self midLine] - [nextStaff midLine]) / BYHALF)
                       + [nextStaff midLine]) - (tSize * HEIGHT_OFFSET);
            labelY1 = labelY2 + tSize;
            labelY1 = [CONVERTER nWYCoord:labelY1];
            labelY2 = [CONVERTER nWYCoord:labelY2];
            labelX1 = (nWGrid(nWXCoord(labelX1)));
            labelX2 = (nWGrid(nWXCoord(labelX2)));
            tLength = (int)strlen((char *)secondLabel);
            writeNWText((short)labelX1,(short)labelY1, (short)labelX2,
                        (short)labelY2,(short)tSize,(short)tLength,
                        (short)[CONVERTER getNWFont:secondFont],
                        (short)[CONVERTER getNWFace:secondFont],(short)tJust, outStream);
            writeTextData(outStream, (char *)[secondString cStringUsingEncoding:NSUTF8StringEncoding], tLength);
        }
    }
}
/*******************************/
- (void)buildGuido:(NSMutableString *)stream
{
    if ([mainString length] > 0) {
        sprintf((char *)guidoString, "\\instr<\"%s\">\n",(char *)[mainString cStringUsingEncoding:NSUTF8StringEncoding]);
        [stream appendFormat:@"%s", (char *)guidoString];
    }
    else if ([secondString length] > 0) {
        sprintf((char *)guidoString, "\\instr<\"%s\">\n",(char *)[secondString cStringUsingEncoding:NSUTF8StringEncoding]);
        [stream appendFormat:@"%s", (char *)guidoString];
    }
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x1Pos;
    [self getExtendedEraseRect];
}
/*******************************/
- (void)setx2:(float)x2Pos
{
    x2 = x2Pos;
    [self getExtendedEraseRect];
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y1Pos;
    [self getExtendedEraseRect];
}
/*******************************/
- (void)sety2:(float)y2Pos
{
    y2 = y2Pos;
    [self getExtendedEraseRect];
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(0.0, [self bottom] - 4.0, x2 + pointSize, [self top] - [self bottom] + 8.0);
// 	NSInsetRect(theRect, pointSize * -.25, pointSize*-.25);
   return theRect;
}
/*******************************/
- (NSRect)getExtendedEraseRect
{
	imageBounds = NSMakeRect(0.0, [self bottom] - 4.0, x2 + pointSize, [self top] - [self bottom] + 8.0);
    return imageBounds;
}
/*******************************/
/* score, system, mainFont, and secondFont needs to be properly connected */
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
    
    const char *fName1 = [[mainFont fontName] UTF8String];
    const char *fName2 = [[secondFont fontName] UTF8String];
   
    
    float pSize1 = 12.0;
    float pSize2 = 12.0;
    if (fName1) pSize1 = [mainFont pointSize];
    if (fName2) pSize2 = [secondFont pointSize];
    [super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeInt:staffNum forKey:@"staffNum"];
		[aCoder encodeInt:gStaffNum forKey:@"gStaffNum"];
		[aCoder encodeInt:clefType forKey:@"clefType"];
		[aCoder encodeBytes:(const uint8_t *)&mainLabel length:SINGLESL forKey:@"mainLabel"];
		[aCoder encodeBytes:(const uint8_t *)&secondLabel length:SINGLESL forKey:@"secondLabel"];
		[aCoder encodeBytes:(const uint8_t *)fName1 length:strlen(fName1) forKey:@"fName1"];
		[aCoder encodeBytes:(const uint8_t *)fName2 length:strlen(fName2) forKey:@"fName2"];
		[aCoder encodeFloat:pSize1 forKey:@"pSize1"];
		[aCoder encodeFloat:pSize2 forKey:@"pSize2"];
		[aCoder encodeObject:switchList forKey:@"switchList"];
		[aCoder encodeObject:mainString forKey:@"mainString"];
		[aCoder encodeObject:secondString forKey:@"secondString"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"iii",&staffNum, &gStaffNum, &clefType];
		[aCoder encodeArrayOfObjCType:"c" count:SINGLESL at:&mainLabel];
		[aCoder encodeArrayOfObjCType:"c" count:SINGLESL at:&secondLabel];
		[aCoder encodeValuesOfObjCTypes:"**ff", &fName1, &fName2, &pSize1, &pSize2];
		[aCoder encodeObject:switchList];
		[aCoder encodeObject:mainString];
		[aCoder encodeObject:secondString];
	}	
}
/*******************************/
#define DEFAULT_FONTSIZE 12.0
- (id)initWithCoder:(NSCoder *)aDecoder
{
    char *fName1, *fName2;
    float pSize1, pSize2;
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
    if (!(self = [super initWithCoder:aDecoder])) return nil;
	if ([CONTROLLER importFromIPad] == YES) {
		char fName1[256];
		char fName2[256];
		int i;
		staffNum = [aDecoder decodeIntForKey:@"staffNum"];
		gStaffNum = [aDecoder decodeIntForKey:@"gStaffNum"];
		clefType = [aDecoder decodeIntForKey:@"clefType"];
		NSUInteger length;
		const uint8_t *data = [aDecoder decodeBytesForKey:@"mainLabel" returnedLength:&length];
		for (i = 0; i < length && i < SINGLESL; ++i) mainLabel[i] = data[i];
		const uint8_t *data1 = [aDecoder decodeBytesForKey:@"secondLabel" returnedLength:&length];
		for (i = 0; i < length && i < SINGLESL; ++i) secondLabel[i] = data1[i];
		const uint8_t *data2 = [aDecoder decodeBytesForKey:@"fName1" returnedLength:&length];
		for (i = 0; i < length ; ++i) fName1[i] = data2[i];
		fName1[length] = 0;
		
		const uint8_t *data3 = [aDecoder decodeBytesForKey:@"fName1" returnedLength:&length];
		for (i = 0; i < length ; ++i) fName2[i] = data3[i];
		fName2[length] = 0;
		pSize1 = [aDecoder decodeFloatForKey:@"pSize1"];
		pSize2 = [aDecoder decodeFloatForKey:@"pSize2"];
		if (pSize1 <= 0.0 || pSize1 > 40.0) pSize1 = DEFAULT_FONTSIZE;
		if (pSize2 <= 0.0 || pSize1 > 40.0) pSize2 = DEFAULT_FONTSIZE;
		if (fName1[0]) mainFont = [NSFont fontWithName:[NSString stringWithCString:(char *)fName1 encoding:NSUTF8StringEncoding] size:pSize1];
		else mainFont = [CONTROLLER staffFont];
		if (fName2[0]) secondFont = [NSFont fontWithName:[NSString stringWithCString:(char *)fName2 encoding:NSUTF8StringEncoding] size:pSize2];
		else secondFont = [CONTROLLER staffFont];
        
        
		if (activity == OPENING_FILE && rVersion < 152) switchList = nil;
		else switchList = [aDecoder decodeObjectForKey:@"switchList"];
		system = nil;
		if (activity == OPENING_FILE && rVersion < 281) {
			mainString = [NSString stringWithCString:(char *)mainLabel encoding:NSUTF8StringEncoding];
			secondString = [NSString stringWithCString:(char *)secondLabel encoding:NSUTF8StringEncoding];
		}
		else {
			mainString = [aDecoder decodeObjectForKey:@"mainString"];
			secondString = [aDecoder decodeObjectForKey:@"secondString"];
		}
	}
	else {
		[aDecoder decodeValuesOfObjCTypes:"iii",&staffNum, &gStaffNum, &clefType];
		[aDecoder decodeArrayOfObjCType:"c" count:SINGLESL at:&mainLabel];
		[aDecoder decodeArrayOfObjCType:"c" count:SINGLESL at:&secondLabel];
		[aDecoder decodeValuesOfObjCTypes:"**ff", &fName1, &fName2, &pSize1, &pSize2];
		if (pSize1 <= 0.0) pSize1 = DEFAULT_FONTSIZE;
		if (pSize2 <= 0.0) pSize2 = DEFAULT_FONTSIZE;
		if (fName1) mainFont = [NSFont fontWithName:[NSString stringWithCString:fName1 encoding:NSUTF8StringEncoding] size:pSize1];
		else mainFont = [CONTROLLER staffFont];
		if (fName2) secondFont = [NSFont fontWithName:[NSString stringWithCString:fName2 encoding:NSUTF8StringEncoding] size:pSize2];
		else secondFont = [CONTROLLER staffFont];

/*
        if ([[mainFont fontName] isEqualToString:@"EurostileRegular"]) {
            mainFont = [NSFont fontWithName:@"Helvetica" size:pSize1];
        }
        if ([[secondFont fontName] isEqualToString:@"EurostileRegular"]) {
            secondFont = [NSFont fontWithName:@"Helvetica" size:pSize2];
        }
        if ([[mainFont fontName] isEqualToString:@"TimesNewRomanPSMT"]) {
            mainFont = [NSFont fontWithName:@"Helvetica" size:pSize1];
        }
        if ([[secondFont fontName] isEqualToString:@"TimesNewRomanPSMT"]) {
            secondFont = [NSFont fontWithName:@"Helvetica" size:pSize2];
        }
*/
 		if (activity == OPENING_FILE && rVersion < 152) switchList = nil;
		else switchList = [aDecoder decodeObject];
		system = nil;
		if (activity == OPENING_FILE && rVersion < 281) {
			mainString = [NSString stringWithCString:(char *)mainLabel encoding:NSUTF8StringEncoding];
			secondString = [NSString stringWithCString:(char *)secondLabel encoding:NSUTF8StringEncoding];
		}
		else {
			mainString = [aDecoder decodeObject];
			secondString = [aDecoder decodeObject];
		}
	}
    return self;
}
/*******************************/
- (void)copySwitchList:(NSMutableArray *)oldList
{
    StaffSwitch *sSwitch, *nSwitch;
    NSEnumerator *enumerator;
    if (oldList) {
        switchList = [[NSMutableArray allocWithZone:nil] initWithCapacity:[oldList count]];
        enumerator = [oldList objectEnumerator];
        while ((sSwitch = [enumerator nextObject])) {
            nSwitch = [[StaffSwitch allocWithZone:nil] init];
            [nSwitch setSwitch:[sSwitch switchType] :[sSwitch switchMNum] :[sSwitch switchBPos]
                             :[sSwitch switchXPos]];
            [switchList addObject:nSwitch];
        }
    }
    else switchList = nil;
}
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
//    [newObj setMainLabel:&mainLabel];
//    [newObj setSecondLabel:&secondLabel];
    [newObj setMainFont:mainFont];
    [newObj setSecondFont:secondFont];
    [newObj setStaffNum:staffNum];
    [newObj setGStaffNum:gStaffNum];
    [newObj setCType:clefType];
    [newObj setSystem:system];
    [newObj copySwitchList:switchList];
	[newObj setMainString:mainString];
	[newObj setSecondString:secondString];	
}
/*******************************/
- (void)setMainString:(NSString *)str
{
	mainString = [NSString stringWithString:str];
}	
/*******************************/
- (void)setSecondString:(NSString *)str
{
	secondString = [NSString stringWithString:str];
}	
/*******************************/
- (id)switchList
{
    return switchList;
}
/*******************************/
- (id)system
{
    return system;
}
/*******************************/
- (int)lastStaffType
{
	if (switchList != nil && [switchList count])
		return [[switchList lastObject] switchType];
	else return routineCode;
}		
/*******************************/
- (int)firstStaffType
{
	return routineCode;
}
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWStaff *newObj = [[NWStaff allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWStaff\n");
#endif	
    {  return; };
}
/*******************************/
@end



