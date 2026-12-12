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
#import "RenderingView.h"
#import "NWImportBPF.h"
#import "BreakPoint.h"
#import "MiniLockButton.h"
#import "KHMarker.h"
#import "NetConnector.h"

extern char guidoString[];
extern NSColor *nathanColor;
extern int drawingPage;


static NSColor *lightColor = nil;
static NSColor *lightGreenColor = nil;
static NSColor *gapColor = nil;
#define LARGE_XPOS 10000.0
#define BPF_FRAME_WIDTH 0.5
#define MIDI_MAX 127.0

/*******************************/
/*******************************/
@implementation NWImportBPF : NWGraphics

/*******************************/
+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pboard
{
    return NO;
}
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        numCP = 2;
        path = nil;
        bpfHeight = BPF_BOX_HEIGHT;
        lost = NO;
        shouldPlayBPF = YES;
        shouldPlayMarkers = YES;
        bpfArray = [[NSMutableArray alloc] initWithCapacity:8];
        bpf2Array = [[NSMutableArray alloc] initWithCapacity:8];
        bpf3Array = [[NSMutableArray alloc] initWithCapacity:8];
        bpf4Array = [[NSMutableArray alloc] initWithCapacity:8];
        bpf5Array = [[NSMutableArray alloc] initWithCapacity:8];
        bpf6Array = [[NSMutableArray alloc] initWithCapacity:8];
        markerArray = [[NSMutableArray alloc] initWithCapacity:8];
        if (!lightColor) {
            lightColor = [NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:0.35];
            lightGreenColor = [NSColor colorWithCalibratedRed:0.50 green:0.75 blue:0.50 alpha:0.35];
            gapColor = [NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:0.35];
        }
    }
    return self;
}
/*******************************/
- (id)initWithContentsOfURL:(NSURL *)file
{
    self = [super init];
    if (self) {
        numCP = 2;
        path = [NSString stringWithString:[file path]];
        lost = NO;
        bpfArray = [[NSMutableArray alloc] initWithCapacity:8];
        bpf2Array = [[NSMutableArray alloc] initWithCapacity:8];
        bpf3Array = [[NSMutableArray alloc] initWithCapacity:8];
        bpf4Array = [[NSMutableArray alloc] initWithCapacity:8];
        bpf5Array = [[NSMutableArray alloc] initWithCapacity:8];
        bpf6Array = [[NSMutableArray alloc] initWithCapacity:8];
        markerArray = [[NSMutableArray alloc] initWithCapacity:8];
        if (!lightColor) {
            lightColor = [NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:0.35] ;
            lightGreenColor = [NSColor colorWithCalibratedRed:0.50 green:0.75 blue:0.50 alpha:0.35];
            gapColor = [NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:0.35];
        }
        [self parseFile:path];
        bpfID = -1;
    }
    return self;
}

/*******************************/
- (id)initWithContentsOfFile:(NSString *)file
{
    self = [super init];
    if (self) {
        numCP = 2;
        path = [NSString stringWithString:file];
        lost = NO;
        bpfArray = [[NSMutableArray alloc] initWithCapacity:8];
        bpf2Array = [[NSMutableArray alloc] initWithCapacity:8];
        bpf3Array = [[NSMutableArray alloc] initWithCapacity:8];
        bpf4Array = [[NSMutableArray alloc] initWithCapacity:8];
        bpf5Array = [[NSMutableArray alloc] initWithCapacity:8];
        bpf6Array = [[NSMutableArray alloc] initWithCapacity:8];
        markerArray = [[NSMutableArray alloc] initWithCapacity:8];
        if (!lightColor) {
            lightColor = [NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:0.35] ;
            lightGreenColor = [NSColor colorWithCalibratedRed:0.50 green:0.75 blue:0.50 alpha:0.35];
            gapColor = [NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:0.35];
        }
        [self parseFile:path];
        bpfID = -1;
    }
	return self;
}
/*******************************/
// THIS NEEDS to BE ADJUSTD DEPENDING ON THE TEMPO OF THE BPF.....
- (void)buildHighResBPF:(int)whichArray withArray:(NSMutableArray *)array
{
	int i;
	float yPos, prevY, diffY;
	int xPos, prevX, diffX;
	BreakPoint *breakPoint1;
	NSEnumerator *enum1;
	NSMutableArray *whichBPF, *subArray;
	int numPoints;
	switch (whichArray) {
		case 0: whichBPF = bpfArray; break;
		case 1: whichBPF = bpf2Array; break;
		case 2: whichBPF = bpf3Array; break;
		case 3: whichBPF = bpf4Array; break;
		case 4: whichBPF = bpf5Array; break;
		case 5: whichBPF = bpf6Array; break;
		default:  whichBPF = bpfArray; break;
	}
	
	numPoints = (int)[whichBPF count];
	if ([whichBPF count]) {
		enum1 = [whichBPF objectEnumerator];
		subArray = [array objectAtIndex:whichArray];
		breakPoint1 = [enum1 nextObject];
		xPos = iRound([breakPoint1 getX]);
		yPos = [breakPoint1 getY];
		prevY = yPos;
		prevX = 0;
		while ((breakPoint1 = [enum1 nextObject])) {
			xPos = iRound([breakPoint1 getX]);
			yPos = [breakPoint1 getY];
			diffX = xPos - prevX;
			diffY = (yPos - prevY) / diffX;
			for (i = 0; i < diffX; i++) {   // was i++
				[subArray addObject:[NSNumber numberWithFloat:prevY + (diffY * i)]];
			}
			prevY = yPos;
			prevX = xPos;
		}
		[subArray addObject:[NSNumber numberWithFloat:yPos]];
	}
}
/*******************************/
#define WAIT_ONE 500
/*******************************/
- (void)passDataToNetwork:(NetConnector *)nc
{
	int depth = 1;
	int i;
	NSEnumerator *enum1;
	KHMarker *mark;
	NSNumber *breakPoint1, *breakPoint2, *breakPoint3, *breakPoint4, *breakPoint5, *breakPoint6;
	NSMutableArray *masterArray = [[NSMutableArray alloc] initWithCapacity:depth];
	NSMutableArray *enumArray = [[NSMutableArray alloc] initWithCapacity:depth];
	if ([bpf6Array count]) depth = 6;
	else if ([bpf5Array count]) depth = 5;
	else if ([bpf4Array count]) depth = 4;
	else if ([bpf3Array count]) depth = 3;
	else if ([bpf2Array count]) depth = 2;
	
	masterArray = [[NSMutableArray alloc] initWithCapacity:depth];
	for (i = 0; i < depth; ++i) {
		[masterArray addObject:[[NSMutableArray alloc] initWithCapacity:32]];
		[self buildHighResBPF:i withArray:masterArray];	
		[enumArray addObject:[[masterArray objectAtIndex:i] objectEnumerator]];
	}
	[nc setNetMessage:[NSString stringWithFormat:@"bpfTransfer dataSize %d ", (int)[[masterArray objectAtIndex:0] count]]
            onChannel: 1 inScore:score];
	usleep(WAIT_ONE);	
	switch (depth) {
		case 1:
			while ((breakPoint1 = [[enumArray objectAtIndex:0] nextObject])) {	
				if (breakPoint1) 
					[nc setNetMessage:[NSString stringWithFormat:@"bpfData %f", [breakPoint1 floatValue]] onChannel: 1 inScore:score];
				usleep(WAIT_ONE);	
			}
			break;
		case 2:
			while ((breakPoint1 = [[enumArray objectAtIndex:0] nextObject])) {	
				breakPoint2 = [[enumArray objectAtIndex:1] nextObject];
			if (breakPoint1 && breakPoint2)				
				[nc setNetMessage:[NSString stringWithFormat:@"bpfData %f %f", [breakPoint1 floatValue], [breakPoint2 floatValue]] 
							onChannel: 1 inScore:score];

				usleep(WAIT_ONE);	
			}
			break;
			case 3:
			while ((breakPoint1 = [[enumArray objectAtIndex:0] nextObject])) {	
				breakPoint2 = [[enumArray objectAtIndex:1] nextObject];
				breakPoint3 = [[enumArray objectAtIndex:2] nextObject];
				if (breakPoint1 && breakPoint2 && breakPoint3) 
					[nc setNetMessage:[NSString stringWithFormat:@"bpfData %f %f %f", [breakPoint1 floatValue], [breakPoint2 floatValue],
									   [breakPoint3 floatValue]] onChannel: 1 inScore:score];
				usleep(WAIT_ONE);	
			}
			break;
			case 4:
			while ((breakPoint1 = [[enumArray objectAtIndex:0] nextObject])) {	
				breakPoint2 = [[enumArray objectAtIndex:1] nextObject];
				breakPoint3 = [[enumArray objectAtIndex:2] nextObject];
				breakPoint4 = [[enumArray objectAtIndex:3] nextObject];
				if (breakPoint2 && breakPoint3 && breakPoint4) 
					[nc setNetMessage:[NSString stringWithFormat:@"bpfData %f %f %f %f", [breakPoint1 floatValue], [breakPoint2 floatValue],
									   [breakPoint3 floatValue], [breakPoint4 floatValue]] onChannel: 1 inScore:score];
				usleep(WAIT_ONE);	
			}
			break;
			case 5:
			while ((breakPoint1 = [[enumArray objectAtIndex:0] nextObject])) {	
				breakPoint2 = [[enumArray objectAtIndex:1] nextObject];
				breakPoint3 = [[enumArray objectAtIndex:2] nextObject];
				breakPoint4 = [[enumArray objectAtIndex:3] nextObject];
				breakPoint5 = [[enumArray objectAtIndex:4] nextObject];
				if (breakPoint2 && breakPoint3 && breakPoint4 && breakPoint5) 
					[nc setNetMessage: [NSString stringWithFormat:@"bpfData %f %f %f %f %f", [breakPoint1 floatValue], [breakPoint2 floatValue],
									   [breakPoint3 floatValue],  [breakPoint4 floatValue], [breakPoint5 floatValue]] onChannel: 1 inScore:score];
				usleep(WAIT_ONE);	
			}
			break;
			case 6:
			while ((breakPoint1 = [[enumArray objectAtIndex:0] nextObject])) {	
				breakPoint2 = [[enumArray objectAtIndex:1] nextObject];
				breakPoint3 = [[enumArray objectAtIndex:2] nextObject];
				breakPoint4 = [[enumArray objectAtIndex:3] nextObject];
				breakPoint5 = [[enumArray objectAtIndex:4] nextObject];
				breakPoint6 = [[enumArray objectAtIndex:5] nextObject];
				if (breakPoint2 && breakPoint3 && breakPoint4 && breakPoint5 && breakPoint6) 
					[nc setNetMessage:[NSString stringWithFormat:@"bpfData %f %f %f %f %f %f", [breakPoint1 floatValue], [breakPoint2 floatValue],
									   [breakPoint3 floatValue], [breakPoint4 floatValue], [breakPoint5 floatValue], [breakPoint6 floatValue]] onChannel: 1 inScore:score];
				usleep(WAIT_ONE);	
				break;
			}
	}
	if ([markerArray count]) {
		enum1 = [markerArray objectEnumerator];
		while ((mark = [enum1 nextObject])) {
			[nc setNetMessage:[NSString stringWithFormat:@"bpfTransfer markerData %f %@", ([mark startPos] / domain), [mark markerName]] onChannel: 1 inScore:score];
			usleep(WAIT_ONE);	
		}
	}
	for (i = depth - 1; i >= 0; --i) {
		[[masterArray objectAtIndex:i] removeAllObjects];
	}
	[masterArray removeAllObjects];
	[enumArray removeAllObjects];
}
/*******************************/
- (void)parseFile:(NSString *)lPath
{

    unichar buff[12];
	int counter = 0;
	BreakPoint *breakPoint;
	NSString *message;
	int depth = 1;
	NSString *readString = [NSString stringWithContentsOfFile:lPath encoding:NSASCIIStringEncoding error:NULL];
	NSArray *stringArray = [readString componentsSeparatedByString:@"markers"];
	NSScanner *netScan;
	NSString *xNumber, *yNumber, *label;
	KHMarker *mark;	
	netScan = [NSScanner scannerWithString:[stringArray objectAtIndex:0]];
    
    NSString *localTitle;
	while ([readString characterAtIndex:counter] <= 32) counter++;		
	if (!isANumber([readString characterAtIndex:counter])) {
		[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&localTitle];
        title = [NSString stringWithString:localTitle];
	}
	else title = [NSString stringWithFormat:@"message_%d", [SCORE nextID]];
	
	counter = (int)[netScan scanLocation];
	while ([readString characterAtIndex:counter] <= 32) counter++;		
	if (!isANumber([readString characterAtIndex:counter])) {
		[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&message];
		if ([message isEqualToString:@"numLayers"]) {
			[netScan scanInt:&depth];
		}
		if (depth > 6 || depth < 1) depth = 1;
	}
	while (![netScan isAtEnd]) { 
		[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&xNumber];
		[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&yNumber];
		breakPoint = [[BreakPoint alloc] init];
		[breakPoint setCoords:atof((char*)[xNumber UTF8String]) :atof((char*)[yNumber UTF8String])];
		[bpfArray addObject:breakPoint];
		if (depth > 1) {
			[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&yNumber];
			breakPoint = [[BreakPoint alloc] init];
			[breakPoint setCoords:atof((char*)[xNumber UTF8String]) :atof((char*)[yNumber UTF8String])];
			[bpf2Array addObject:breakPoint];
		}
		if (depth > 2) {
			[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&yNumber];
			breakPoint = [[BreakPoint alloc] init];
			[breakPoint setCoords:atof((char*)[xNumber UTF8String]) :atof((char*)[yNumber UTF8String])];
			[bpf3Array addObject:breakPoint];
		}
		if (depth > 3) {
			[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&yNumber];
			breakPoint = [[BreakPoint alloc] init];
			[breakPoint setCoords:atof((char*)[xNumber UTF8String]) :atof((char*)[yNumber UTF8String])];
			[bpf4Array addObject:breakPoint];
		}
		if (depth > 4) {
			[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&yNumber];
			breakPoint = [[BreakPoint alloc] init];
			[breakPoint setCoords:atof((char*)[xNumber UTF8String]) :atof((char*)[yNumber UTF8String])];
			[bpf5Array addObject:breakPoint];
		}
		if (depth > 5) {
			[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&yNumber];
			breakPoint = [[BreakPoint alloc] init];
			[breakPoint setCoords:atof((char*)[xNumber UTF8String]) :atof((char*)[yNumber UTF8String])];
			[bpf6Array addObject:breakPoint];
		}
	}
	if ([stringArray count] > 1) {
		netScan = [NSScanner scannerWithString:[stringArray objectAtIndex:1]];
		while (![netScan isAtEnd]) { 
			[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&xNumber];
			[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&yNumber];
			[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&label];
			[label getCharacters:(unichar *)buff range:NSMakeRange(0,1)];
			if (buff[0] == '"') label = [label substringWithRange:NSMakeRange(1, [label length] - 2)];
			mark = [[KHMarker alloc] init];
			[mark setMarkerName:label];
			[mark setStartPos:atof((char*)[xNumber UTF8String])];
			[markerArray addObject:mark];
		}
	}
	range = 1.0;
	domain = [[bpfArray lastObject] getX];
	rangeOffset = 0.0;
}
/*******************************/
- (void)autoAdjustAfterInsert
{
	float beatDistance = (domain / 100.0);
	float xPos2 = x2;
	int mNum2 = measureNum;
	System *system;
	xPos2 = [[score editor] calcXPositionStartingAt:&mNum2 :beatPos with:beatDistance inScore:score];
	measureNum2 = mNum2;
	[self setx2:xPos2 + [staffAssoc x1]];
	system = [score findSystemFromMeasure:measureNum2];
	y2 = [[system findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]) + bpfHeight;
	[self calcOffsets];
	bpfDuration = beatDistance;
}
/*******************************/
// NO STAFF ASSOC...//
- (void)adjustNewBPF
{
	int mNum2 = measureNum;
	float xPos2 = x2;
	System *system;
	xPos2 = [[score editor] calcXPositionStartingAt:&mNum2 :beatPos with:bpfDuration inScore:score];
	measureNum2 = mNum2;
	[self setx2:xPos2 + [staffAssoc x1]];
	system = [score findSystemFromMeasure:measureNum2];
	y2 = [[system findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]) + bpfHeight;
	[self calcOffsets];
}	
/*******************************/
- (void)adjustBPFDuration:(float)beatDuration
{
	float xPos2 = x2;
	int mNum2 = measureNum;
	System *system;
	xPos2 = [[score editor] calcXPositionStartingAt:&mNum2 :beatPos with:beatDuration inScore:score];
	measureNum2 = mNum2;
	[self setx2:xPos2 + [staffAssoc x1]];
	system = [score findSystemFromMeasure:measureNum2];
	y2 = [[system findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]) + bpfHeight;
	[self calcOffsets];
	bpfDuration = beatDuration;
}	
/*******************************/
- (void)setNAScore:(ScoreView *)theScore
{
	score = theScore;
}	
/*******************************/
// check to see if it is on the same page....
- (void)drawPartialBPFFrom:(int)mNum
{
	NSRect frame, drag, inter;
	BOOL isExtended = NO;
	float xPos2, xPos1, ratioStart, ratioEnd, tDur, cBeatPos, yPos1;
	System *system;
	int mCounter = measureNum;	
	float saveX = LARGE_XPOS;
	if (!lost) {
		ratioStart = 0.0;
		ratioEnd = 1.0;
		cBeatPos = beatPos;
		while (mCounter < mNum) {
			tDur = [[[score mInfoList] objectAtIndex:mCounter] fullMeasureDur];
			ratioEnd = (tDur - cBeatPos) / bpfDuration;		
			mCounter++;
			ratioStart += ratioEnd;
			cBeatPos = 0.0;
		}
		system = [score findSystemFromMeasure:mCounter];
		yPos1 = [[system findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]);
		while (mCounter < measureNum2) {
			xPos1 = [[score spineFromMeasure:mCounter] realFirstBeatPos];
			if ([score findSystemFromMeasure:mCounter] != system) {
				system = [score findSystemFromMeasure:mCounter];
				yPos1 = [[system findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]);
			}	
			xPos2 = [score barlinePositionInMeasure:mCounter];
			frame = NSMakeRect(xPos1, yPos1, xPos2 - xPos1, bpfHeight);
			tDur = [[[score mInfoList] objectAtIndex:mCounter] fullMeasureDur];
			ratioEnd = (tDur - cBeatPos) / bpfDuration;
			if ([score measuresOnSamePage:mNum :mCounter]) {
				if (shouldPlayBPF) [lightGreenColor set];
				else [lightColor set];
				NSRectFillUsingOperation(frame, NSCompositingOperationPlusDarker);
				if (xPos1 > (saveX - 1.0)) {
					inter = NSMakeRect(saveX, yPos1, xPos1 - saveX, bpfHeight);
                    NSRectFillUsingOperation(inter, NSCompositingOperationXOR);
				}
				else if (saveX != LARGE_XPOS) {
					saveX = [[system topStaff] x1];
					if (xPos1 > (saveX - 1.0)) {
						inter = NSMakeRect(saveX, yPos1, xPos1 - saveX, bpfHeight);
                        NSRectFillUsingOperation(inter, NSCompositingOperationXOR);
					}
				}						
				[[NSColor blackColor] set];
				NSFrameRectWithWidth(frame, BPF_FRAME_WIDTH);
				[self drawBPFFragment:frame :ratioStart :ratioEnd + ratioStart];
				saveX = xPos2;
			}
			else {
				isExtended = YES;
			}
			mCounter++;
			ratioStart += ratioEnd;
			cBeatPos = 0.0;
		}
		xPos1 = [[score spineFromMeasure:measureNum2] realFirstBeatPos];
		if ([score findSystemFromMeasure:measureNum2] != system) {
			system = [score findSystemFromMeasure:measureNum2];
			yPos1 = [[system findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]);
		}
		xPos2 = x2;
		frame = NSMakeRect(xPos1, yPos1, xPos2 - xPos1, bpfHeight);
		if ([score measuresOnSamePage:mNum :mCounter]) {
			y2 = yPos1 + bpfHeight; // RESET y2 to align...
			if (shouldPlayBPF) [lightGreenColor set];
			else [lightColor set];
			NSRectFillUsingOperation(frame, NSCompositingOperationPlusDarker);
			if (xPos1 > (saveX - 1.0)) {
				inter = NSMakeRect(saveX, yPos1, xPos1 - saveX, bpfHeight);
				NSRectFillUsingOperation(inter, NSCompositingOperationXOR);
			}			
			else if (saveX != LARGE_XPOS) {
				saveX = [[system topStaff] x1];
				if (xPos1 > (saveX - 1.0)) {
					inter = NSMakeRect(saveX, yPos1, xPos1 - saveX, bpfHeight);
					NSRectFillUsingOperation(inter, NSCompositingOperationXOR);
				}
			}						
			[[NSColor blackColor] set];
			NSFrameRectWithWidth(frame, BPF_FRAME_WIDTH);
			[self drawBPFFragment:frame :ratioStart :1.0];
			if (shouldPlayBPF) [nathanColor set];
			else [[NSColor blueColor] set];
			drag = NSMakeRect(NSMaxX(frame), frame.origin.y, BPF_DRAG_WIDTH, frame.size.height); 
			NSRectFill(drag);				
			[[NSColor blackColor] set];
            [DRAWER PSDrawBeatDuration:NSMakePoint(NSMaxX(frame) + BPF_DRAG_WIDTH, frame.origin.y) :bpfDuration :pointSize];
		}
		else {
			isExtended = YES;
		}
		[[NSColor blackColor] set];
		if (!isExtended) [self drawCP];
	}
}
/*******************************/
- (void)drawImage
{
	NSRect frame, drag, inter;
	BOOL isExtended = NO;
	float saveX = LARGE_XPOS;
	float xPos2, xPos1, ratioStart, ratioEnd, tDur, cBeatPos, yPos1;
	System *system;
	int mCounter = measureNum;
	if (NSIntersectsRect(imageBounds, updateRect)) {

		if (!lost) {
			system = [score findSystemFromMeasure:measureNum];
			if (![lockButton superview]) [self attachButton];
			if (shouldPlayBPF) [nathanColor set];
			else [[NSColor blueColor] set];
			drag = NSMakeRect(x1-BPF_DRAG_WIDTH, y1, BPF_DRAG_WIDTH, bpfHeight); 
			NSRectFill(drag);
			ratioStart = 0.0;
			ratioEnd = 1.0;
			cBeatPos = beatPos;
			yPos1 = y1;			
            if (yPos1 + bpfHeight < [staffAssoc bottomLine]) {
                    [[NSColor cyanColor] set];
                    [DRAWER drawLineWithWidth:x1 : yPos1+bpfHeight : x1 : [staffAssoc bottomLine] : 2.0];
                }
                else if (yPos1 > [staffAssoc topLine]) {
                    [[NSColor cyanColor] set];
                    [DRAWER drawLineWithWidth:x1 : y1 : x1 : [staffAssoc topLine] : 2.0];
                }
			while (mCounter < measureNum2) {
				if (measureNum == mCounter) xPos1 = x1;
				else {
					xPos1 = [[score spineFromMeasure:mCounter] realFirstBeatPos];
					if ([score findSystemFromMeasure:mCounter] != system) {
						system = [score findSystemFromMeasure:mCounter];
						yPos1 = [[system findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]);
					}
				}	
				xPos2 = [score barlinePositionInMeasure:mCounter];
				frame = NSMakeRect(xPos1, yPos1, xPos2 - xPos1, bpfHeight);
				if (measureNum == mCounter) {
                    if (title) {
                        [DRAWER PSDrawTitle2:x1 :y1-BPF_FONT_SIZE :pointSize :title :beatPos];
                    }
                    [DRAWER PSDrawBpfID:frame :pointSize :bpfID];
				}
				tDur = [[[score mInfoList] objectAtIndex:mCounter] fullMeasureDur];
				ratioEnd = (tDur - cBeatPos) / bpfDuration;
				if ([score measuresOnSamePage:measureNum :mCounter]) {
					if (shouldPlayBPF) [lightGreenColor set];
					else [lightColor set];
					NSRectFillUsingOperation(frame, NSCompositingOperationPlusDarker);
					if (measureNum != mCounter) {
						if (xPos1 > (saveX - 1.0)) {
							inter = NSMakeRect(saveX, yPos1, xPos1 - saveX, bpfHeight);
							NSRectFillUsingOperation(inter, NSCompositingOperationXOR);
						}
						else if (saveX != LARGE_XPOS) {
							saveX = [[system topStaff] x1];
							inter = NSMakeRect(saveX, yPos1, xPos1 - saveX, bpfHeight);
							NSRectFillUsingOperation(inter, NSCompositingOperationXOR);
						}						
					}					
					[[NSColor blackColor] set];
					NSFrameRectWithWidth(frame, BPF_FRAME_WIDTH);
					[self drawBPFFragment:frame :ratioStart :ratioEnd + ratioStart];
					saveX = xPos2;
				}
				else {
					isExtended = YES;
				}
				mCounter++;
				ratioStart += ratioEnd;
				cBeatPos = 0.0;
			}
			xPos1 = [[score spineFromMeasure:measureNum2] realFirstBeatPos];
			if ([score findSystemFromMeasure:measureNum2] != system) {
				system = [score findSystemFromMeasure:measureNum2];
				yPos1 = [[system findGlobalStaff:[staffAssoc gStaffNum]] y1] + (steps * [staffAssoc staffSpace]);
			}
			xPos2 = x2;
			frame = NSMakeRect(xPos1, yPos1, xPos2 - xPos1, bpfHeight);
			if ([score measuresOnSamePage:measureNum :mCounter]) {
				y2 = yPos1 + bpfHeight; 
				if (shouldPlayBPF) [lightGreenColor set];
				else [lightColor set];
					NSRectFillUsingOperation(frame, NSCompositingOperationPlusDarker);				
				if (measureNum != mCounter) {
					if (xPos1 > (saveX - 1.0)) {
						inter = NSMakeRect(saveX, yPos1, xPos1 - saveX, bpfHeight);
						NSRectFillUsingOperation(inter, NSCompositingOperationXOR);
					}
					else if (saveX != LARGE_XPOS) {
						saveX = [[system topStaff] x1];
						if (xPos1 > (saveX - 1.0)) {
							inter = NSMakeRect(saveX, yPos1, xPos1 - saveX, bpfHeight);
						}
					}						
				}				
				[[NSColor blackColor] set];
				NSFrameRectWithWidth(frame, BPF_FRAME_WIDTH);
				ratioEnd = (tDur - cBeatPos) / bpfDuration;
				[self drawBPFFragment:frame :ratioStart :1.0];
				if (shouldPlayBPF) [nathanColor set];
				else [[NSColor blueColor] set];
				drag = NSMakeRect(NSMaxX(frame), frame.origin.y, BPF_DRAG_WIDTH, frame.size.height); 
				NSRectFill(drag);
				[[NSColor blackColor] set];
                [DRAWER PSDrawBeatDuration:NSMakePoint(NSMaxX(frame) + BPF_DRAG_WIDTH, frame.origin.y) :bpfDuration :pointSize];
				if (measureNum == measureNum2) {
                    if (title) {
                        [DRAWER PSDrawTitle2:x1 :y1-BPF_FONT_SIZE :pointSize :title :beatPos];
                    }
                    [DRAWER PSDrawBpfID:frame :pointSize :bpfID];
				}
			}
			else {
				isExtended = YES;
			}
			[[NSColor blackColor] set];
            if (isExtended) [self drawCP];
            if ([NSGraphicsContext currentContextDrawingToScreen]) [lockButton setNeedsDisplay:YES];			
		}
	}
}
/*******************************/
- (void)displayBPFTitle:(float)originX :(float)originY {}

#define LOCK_HALFWIDTH 5.0
#define LOCK_HALFHEIGHT 5.0
#define LOCK_WIDTH 10.0
#define LOCK_HEIGHT 10.0
/*******************************/
- (void)initLockButton
{
	NSRect bRect = NSMakeRect(x1 , y1 + (steps * [staffAssoc staffSpace]) + bpfHeight, LOCK_WIDTH, LOCK_HEIGHT);
    
     lockButton = [[MiniLockButton alloc] initWithFrame:bRect];
    [lockButton setTitle:@""];
    [lockButton setTag:0];
    [lockButton setEnabled:YES];
    [[score pageView] addSubview:lockButton];
    [lockButton setContinuous:YES];
    [lockButton setTransparent:YES];
    [lockButton setBordered:NO];
    [lockButton setButtonRect];
	[lockButton setImage:[NSImage imageNamed:@"sysLockOpen3.tiff"]];
	[lockButton setAlternateImage:[NSImage imageNamed:@"sysLockClosed3.tiff"]];
    [lockButton setButtonType: NSButtonTypeToggle];
	[lockButton setState:isLocked];	
	[lockButton setAction:@selector(toggleLock:)];
	[lockButton setTarget:self];
}
/*******************************/
- (void)toggleLock:(id)sender
{
	isLocked = !isLocked;
	[sender display];
}
/*******************************/
// should the domain and range just be calculated or included in the file...
/*******************************/
- (void)drawAtBeginning:(float)xs1 :(float)ys1 :(float)xs2 :(float)ys2 :(float)ratio
{
	float x1Pos = xs2 - ((xs2 - xs1) * ratio);
	float y1Pos = ys2 - ((ys2 - ys1) * ratio);
    [DRAWER drawLineWithWidth:x1Pos : y1Pos : xs2 : ys2 : LWIDTH];
}
/*******************************/
- (void)drawAtEnd:(float)xs1 :(float)ys1 :(float)xs2 :(float)ys2 :(float)ratio
{
	float x2Pos = ((xs2 - xs1) * ratio) + xs1;
	float y2Pos = ((ys2 - ys1) * ratio) + ys1;
    [DRAWER drawLineWithWidth:xs1 : ys1 : x2Pos : y2Pos : LWIDTH];
    
}
/*******************************/
- (void)drawMiddle:(float)xs1 :(float)ys1 :(float)xs2 :(float)ys2 :(float)ratio1 :(float)ratio2
{
	float x1Pos = xs1 + ((xs2 - xs1) * ratio1);
	float y1Pos = ys1 + ((ys2 - ys1) * ratio1);
	float x2Pos = xs2 - ((xs2 - xs1) * ratio2);
	float y2Pos = ys2 - ((ys2 - ys1) * ratio2);
    [DRAWER drawLineWithWidth:x1Pos : y1Pos : x2Pos : y2Pos : LWIDTH];
}
/*******************************/
- (void)drawBPFFragment:(NSRect)frame :(float)ratioStart :(float)ratioEnd
{
	float xPos, yPos, toX, toY;
	float adjustedDomain, startDomain, endDomain;
	float width = frame.size.width;
	float height = frame.size.height;
	float xStart = frame.origin.x;
	float yStart = frame.origin.y;
	BreakPoint *bp;
	NSEnumerator *enum1 = [bpfArray objectEnumerator];
	adjustedDomain = (ratioEnd - ratioStart) * domain;
	startDomain = ratioStart * domain;
	endDomain = ratioEnd * domain;
	if ([bpfArray count]) {
		[[NSColor redColor] set];
		bp = [enum1 nextObject];
		xPos = ((([bp getX] - startDomain) / adjustedDomain) * width) + xStart;
		yPos = ((([bp getY] - rangeOffset) / range) * height) + yStart;
		while ((bp = [enum1 nextObject])) {
			toX = ((([bp getX] - startDomain) / adjustedDomain) * width) + xStart;
			toY = ((([bp getY] - rangeOffset) / range) * height) + yStart;
			if (xPos < NSMinX(frame) && toX > NSMinX(frame)) {
				if (toX > NSMaxX(frame)) 
					[self drawMiddle:xPos :yPos :toX :toY :(NSMinX(frame) - xPos) / (toX - xPos) :(toX - NSMaxX(frame)) / (toX - xPos)];
				else 
					[self drawAtBeginning:xPos :yPos :toX :toY :(toX - NSMinX(frame)) / (toX - xPos)];
			}
			else if (xPos < NSMaxX(frame) && toX > NSMaxX(frame)) {
				[self drawAtEnd:xPos :yPos :toX :toY :(NSMaxX(frame) - xPos) / (toX - xPos)];
			}
			else if (toX <= NSMaxX(frame) && toX >= NSMinX(frame)  && xPos <= NSMaxX(frame) && xPos >= NSMinX(frame)) 			
                [DRAWER drawLineWithWidth:xPos : yPos : toX : toY : LWIDTH];
			xPos = toX;
			yPos = toY;
		}
	}
	if ([bpf2Array count]) {
		[[NSColor blueColor] set];
		enum1 = [bpf2Array objectEnumerator];
		bp = [enum1 nextObject];
		xPos = ((([bp getX] - startDomain) / adjustedDomain) * width) + xStart;
		yPos = ((([bp getY] - rangeOffset) / range) * height) + yStart;
		while ((bp = [enum1 nextObject])) {
			toX = ((([bp getX] - startDomain) / adjustedDomain) * width) + xStart;
			toY = ((([bp getY] - rangeOffset) / range) * height) + yStart;
			if (xPos < NSMinX(frame) && toX > NSMinX(frame)) {
				if (toX > NSMaxX(frame)) 
					[self drawMiddle:xPos :yPos :toX :toY :(NSMinX(frame) - xPos) / (toX - xPos) :(toX - NSMaxX(frame)) / (toX - xPos)];
				else 
					[self drawAtBeginning:xPos :yPos :toX :toY :(toX - NSMinX(frame)) / (toX - xPos)];
			}
			else if (xPos < NSMaxX(frame) && toX > NSMaxX(frame)) {
				[self drawAtEnd:xPos :yPos :toX :toY :(NSMaxX(frame) - xPos) / (toX - xPos)];
			}
			else if (toX <= NSMaxX(frame) && toX >= NSMinX(frame)  && xPos <= NSMaxX(frame) && xPos >= NSMinX(frame)) 			
                [DRAWER drawLineWithWidth:xPos : yPos : toX : toY : LWIDTH];
			xPos = toX;
			yPos = toY;
		}
	}
	if ([bpf3Array count]) {
		[[NSColor greenColor] set];
		enum1 = [bpf3Array objectEnumerator];
		bp = [enum1 nextObject];
		xPos = ((([bp getX] - startDomain) / adjustedDomain) * width) + xStart;
		yPos = ((([bp getY] - rangeOffset) / range) * height) + yStart;
		while ((bp = [enum1 nextObject])) {
			toX = ((([bp getX] - startDomain) / adjustedDomain) * width) + xStart;
			toY = ((([bp getY] - rangeOffset) / range) * height) + yStart;
			if (xPos < NSMinX(frame) && toX > NSMinX(frame)) {
				if (toX > NSMaxX(frame)) 
					[self drawMiddle:xPos :yPos :toX :toY :(NSMinX(frame) - xPos) / (toX - xPos) :(toX - NSMaxX(frame)) / (toX - xPos)];
				else 
					[self drawAtBeginning:xPos :yPos :toX :toY :(toX - NSMinX(frame)) / (toX - xPos)];
			}
			else if (xPos < NSMaxX(frame) && toX > NSMaxX(frame)) {
				[self drawAtEnd:xPos :yPos :toX :toY :(NSMaxX(frame) - xPos) / (toX - xPos)];
			}
			else if (toX <= NSMaxX(frame) && toX >= NSMinX(frame)  && xPos <= NSMaxX(frame) && xPos >= NSMinX(frame)) 			
                [DRAWER drawLineWithWidth:xPos : yPos : toX : toY : LWIDTH];
			xPos = toX;
			yPos = toY;
		}
	}
	if ([bpf4Array count]) {
		[[NSColor orangeColor] set];
		enum1 = [bpf4Array objectEnumerator];
		bp = [enum1 nextObject];
		xPos = ((([bp getX] - startDomain) / adjustedDomain) * width) + xStart;
		yPos = ((([bp getY] - rangeOffset) / range) * height) + yStart;
		while ((bp = [enum1 nextObject])) {
			toX = ((([bp getX] - startDomain) / adjustedDomain) * width) + xStart;
			toY = ((([bp getY] - rangeOffset) / range) * height) + yStart;
			if (xPos < NSMinX(frame) && toX > NSMinX(frame)) {
				if (toX > NSMaxX(frame)) 
					[self drawMiddle:xPos :yPos :toX :toY :(NSMinX(frame) - xPos) / (toX - xPos) :(toX - NSMaxX(frame)) / (toX - xPos)];
				else 
					[self drawAtBeginning:xPos :yPos :toX :toY :(toX - NSMinX(frame)) / (toX - xPos)];
			}
			else if (xPos < NSMaxX(frame) && toX > NSMaxX(frame)) {
				[self drawAtEnd:xPos :yPos :toX :toY :(NSMaxX(frame) - xPos) / (toX - xPos)];
			}
			else if (toX <= NSMaxX(frame) && toX >= NSMinX(frame)  && xPos <= NSMaxX(frame) && xPos >= NSMinX(frame)) 			
                [DRAWER drawLineWithWidth:xPos : yPos : toX : toY : LWIDTH];
			xPos = toX;
			yPos = toY;
		}
	}
	if ([bpf5Array count]) {
		[[NSColor brownColor] set];
		enum1 = [bpf5Array objectEnumerator];
		bp = [enum1 nextObject];
		xPos = ((([bp getX] - startDomain) / adjustedDomain) * width) + xStart;
		yPos = ((([bp getY] - rangeOffset) / range) * height) + yStart;
		while ((bp = [enum1 nextObject])) {
			toX = ((([bp getX] - startDomain) / adjustedDomain) * width) + xStart;
			toY = ((([bp getY] - rangeOffset) / range) * height) + yStart;
			if (xPos < NSMinX(frame) && toX > NSMinX(frame)) {
				if (toX > NSMaxX(frame)) 
					[self drawMiddle:xPos :yPos :toX :toY :(NSMinX(frame) - xPos) / (toX - xPos) :(toX - NSMaxX(frame)) / (toX - xPos)];
				else 
					[self drawAtBeginning:xPos :yPos :toX :toY :(toX - NSMinX(frame)) / (toX - xPos)];
			}
			else if (xPos < NSMaxX(frame) && toX > NSMaxX(frame)) {
				[self drawAtEnd:xPos :yPos :toX :toY :(NSMaxX(frame) - xPos) / (toX - xPos)];
			}
			else if (toX <= NSMaxX(frame) && toX >= NSMinX(frame)  && xPos <= NSMaxX(frame) && xPos >= NSMinX(frame)) 			
                [DRAWER drawLineWithWidth:xPos : yPos : toX : toY : LWIDTH];
			xPos = toX;
			yPos = toY;
		}
	}
	if ([bpf6Array count]) {
		[[NSColor purpleColor] set];
		enum1 = [bpf6Array objectEnumerator];
		bp = [enum1 nextObject];
		xPos = ((([bp getX] - startDomain) / adjustedDomain) * width) + xStart;
		yPos = ((([bp getY] - rangeOffset) / range) * height) + yStart;
		while ((bp = [enum1 nextObject])) {
			toX = ((([bp getX] - startDomain) / adjustedDomain) * width) + xStart;
			toY = ((([bp getY] - rangeOffset) / range) * height) + yStart;
			if (xPos < NSMinX(frame) && toX > NSMinX(frame)) {
				if (toX > NSMaxX(frame)) 
					[self drawMiddle:xPos :yPos :toX :toY :(NSMinX(frame) - xPos) / (toX - xPos) :(toX - NSMaxX(frame)) / (toX - xPos)];
				else 
					[self drawAtBeginning:xPos :yPos :toX :toY :(toX - NSMinX(frame)) / (toX - xPos)];
			}
			else if (xPos < NSMaxX(frame) && toX > NSMaxX(frame)) {
				[self drawAtEnd:xPos :yPos :toX :toY :(NSMaxX(frame) - xPos) / (toX - xPos)];
			}
			else if (toX <= NSMaxX(frame) && toX >= NSMinX(frame)  && xPos <= NSMaxX(frame) && xPos >= NSMinX(frame)) 			
                [DRAWER drawLineWithWidth:xPos : yPos : toX : toY : LWIDTH];
			xPos = toX;
			yPos = toY;
		}
	}
	if ([markerArray count]) {
		[self drawMarkers:frame :ratioStart :ratioEnd];
	}
}
/*******************************/
- (int)numLayers
{
	if ([bpf6Array count]) return 6;
	else if ([bpf5Array count]) return 5;
	else if ([bpf4Array count]) return 4;
	else if ([bpf3Array count]) return 3;
	else if ([bpf2Array count]) return 2;
	else return 1;
}
/*******************************/
#define TEXT_OFF 3.0
#define TEXT_OFF2 5.0
#define TEXT_SIZE 8.0
#define CHAR_WIDTH 2.0
- (void)drawMarkers:(NSRect)frame :(float)ratioStart :(float)ratioEnd
{
	KHMarker *mark;
	float xPos = 0.0;
	float yBot = frame.origin.y;
	float yTop = NSMaxY(frame);
	float width = frame.size.width;
	float xStart = frame.origin.x;
	float adjustedDomain, startDomain, endDomain;	
 	NSEnumerator *enum1;
	adjustedDomain = (ratioEnd - ratioStart) * domain;
	startDomain = ratioStart * domain;
	endDomain = ratioEnd * domain;
	[[NSColor darkGrayColor] set];
	if ([markerArray count]) {
		enum1 = [markerArray objectEnumerator];
		while ((mark = [enum1 nextObject])) {
			xPos = ((([mark startPos] - startDomain) / adjustedDomain) * width) + xStart;
			if (xPos >= NSMinX(frame) && xPos <= NSMaxX(frame)) {
                [DRAWER drawLineWithWidth:xPos : yBot : xPos : yTop : BPF_FRAME_WIDTH];
                [DRAWER PSFillOval:xPos-OVAL_HWIDTH :yBot - OVAL_HWIDTH :OVAL_WIDTH :OVAL_WIDTH];
                [mark setCoord:CGPointMake(xPos, yBot)];
                if ([mark markerName]) {
                    [DRAWER placeColouredStringAt:[mark markerName] :xPos - ([[mark markerName] length] * CHAR_WIDTH) :yTop + TEXT_OFF :[NSFont fontWithName:@"Helvetica" size:TEXT_SIZE]:[NSColor darkGrayColor]];
                }
			}
		}
	}	
	[[NSColor blackColor] set];
}
/*******************************/
- (void)displayBeatPos:(float)originX :(float)originY
{
    float convBeat = roundThree(beatPos);
    [DRAWER PSMaxBeat:originX :originY :convBeat :pointSize * BEAT_TEXT_SIZE];
}
/*******************************/
- (void)adjustToNewPoint:(NSPoint)pos
{
	if (!isLocked) {
		[self setx1:pos.x];
		[self sety1:pos.y];
	}
}
/*******************************/
- (void)adjustToNewPoint2:(NSPoint)pos
{
 	if (!isLocked) {
		[self setx2:pos.x];
		[self sety2:pos.y];
	}
	[self calcOffsets];
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
- (void)calcOffsets
{
    [score checkInSameMeasureRestrictSystem:self];  
//    [score checkInSameMeasure:self];  
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
    [self countSteps];
	[self calcOffsets2];
	[self getExtendedEraseRect];
}
/*******************************/
- (void)calcOffsets2
{
	measureNum2 = [score findMeasureSameSystemFromCoords:measureNum2 :x2 :y2];
    beatPos2 = [score getBeatPosFromX:x2 inMeasure:measureNum2];
    [self countSteps2];
	bpfHeight = (steps2 - steps) * [staffAssoc staffSpace];
	bpfDuration = [self calcBeatDuration];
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
- (void)sety1:(float)y1Pos
{
	float diff = y1Pos - y1;
    y1 = y1Pos;
	y2 += diff;
	[self countSteps];
	[lockButton setFrameOrigin:NSMakePoint(x1, [staffAssoc y1] + (steps * [staffAssoc staffSpace]) + bpfHeight)];
	[lockButton setButtonRect];
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x1Pos;
	[lockButton setFrameOrigin:NSMakePoint(x1, [staffAssoc y1] + (steps * [staffAssoc staffSpace])+ bpfHeight)];
	[lockButton setButtonRect];
}
/*******************************/
- (void)sety2:(float)y2Pos
{
	float height = y2Pos - y1;
	System *system1 = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];

    if (system1 == system2 && height < BPF_MIN) {
        y2 = y1 + BPF_MIN;
    }
    else y2 = y2Pos;
    [self countSteps2];
	bpfHeight = (steps2 - steps) * [staffAssoc staffSpace];
	[lockButton setFrameOrigin:NSMakePoint(x1, [staffAssoc y1] + (steps *[staffAssoc staffSpace]) + bpfHeight)];
	[lockButton setButtonRect];
}
/*******************************/
- (void)setx2:(float)x2Pos
{
    float width = x2Pos - x1;
	System *system1 = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];
    if (system1 == system2 && width < BPF_MIN) {
        width = BPF_MIN;
        x2 = x1 + BPF_MIN;


    }
    else x2 = x2Pos;	
}
 /*******************************/
- (void)adjustToStaff
{
    [self sety1:[staffAssoc y1] + (steps * [staffAssoc staffSpace])];
    [self setY2FromHeight];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)adjustToSpine
{
    id spine = [score spineFromMeasure:measureNum];
    [self setx1:[spine getBeatPos:[self beatPos]] + [staffAssoc x1]];
    [self setX2FromBeatPos];
	[self setY2FromHeight];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)setX2FromBeatPos
{
    MSpine *spine2 = [score spineFromMeasure:measureNum2];
	System *system = [score findSystemFromMeasure:measureNum2];
	[self setx2:[spine2 getBeatPos:[self beatPos2]] + [[system findGlobalStaff:[staffAssoc gStaffNum]] x1]];
}
/*******************************/
- (void)setBeatPosFromX2
{
    measureNum2 = [score findMeasureFromCoords:x2 :y2];
    beatPos2 = [score getBeatPosFromX:x2 inMeasure:measureNum2];
}
/*******************************/
- (void)setY2FromHeight
{
	System *system = [score findSystemFromMeasure:measureNum2];
	NWStaff *staff = [system findGlobalStaff:[staffAssoc gStaffNum]];
    y2 = [staff y1] + (steps * [staff staffSpace]) + bpfHeight;
}
/*******************************/
- (void)setX2FromWidth
{
//	NSLog(@"setX2FromWidth not used");
}
/*******************************/
- (void)toggleIsHidden
{
    isHidden = (isHidden == YES ? NO : YES);
}
/*******************************/
- (BOOL)isHidden
{
    return isHidden;
}
/*******************************/
- (NSString *)path
{
	return path;
}
/*******************************/
- (void)setBPFPath:(NSString *)oldPath
{
	path = [NSString stringWithString:oldPath];
}
/*******************************/
- (void)setBPFTitle:(NSString *)oldTitle
{
	title = [NSString stringWithString:oldTitle];
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect;
	float leftEdge, rightEdge, topEdge, bottomEdge;
	System *system1 = [score findSystemFromMeasure:measureNum];
	System *system2 = [score findSystemFromMeasure:measureNum2];
	if (system1 == system2) {
		leftEdge = 	x1 - BPF_DRAG_WIDTH;
		bottomEdge = y1 - BPF_FONT_SIZE;
		rightEdge = x2 + BPF_DRAG_WIDTH;
		topEdge = y1 + bpfHeight + BPF_FONT_SIZE;
		if ([staffAssoc bottomLine] > topEdge) topEdge = [staffAssoc bottomLine];
		if ([staffAssoc topLine] < bottomEdge) bottomEdge = [staffAssoc topLine];
		theRect = NSMakeRect(leftEdge, bottomEdge, rightEdge - leftEdge, topEdge-bottomEdge);
	}
	else if ([score findPageOfSystem:system1] == [score findPageOfSystem:system2]) {
		leftEdge = [system2 leftEdge];
		rightEdge = [system1 rightEdge];
		topEdge = y1 + bpfHeight + (BPF_FONT_SIZE * 2);
		bottomEdge = y2 - (bpfHeight + BPF_FONT_SIZE);
		if ([staffAssoc bottomLine] > topEdge) topEdge = [staffAssoc bottomLine];
		if ([staffAssoc topLine] < bottomEdge) bottomEdge = [staffAssoc topLine];
		theRect = NSMakeRect(leftEdge, bottomEdge, rightEdge - leftEdge, topEdge - bottomEdge);
	}
	else {
		leftEdge = [system2 leftEdge];
		rightEdge = [system1 rightEdge];
		topEdge =  [[score topStaffOnThisPage] y1] + bpfHeight + (BPF_FONT_SIZE * 2);
		bottomEdge = 0.0;
		theRect = NSMakeRect(leftEdge, bottomEdge, rightEdge - leftEdge, topEdge - bottomEdge);
	}
	return NSInsetRect(theRect, -4.0, -4.0);
}
/*******************************/
- (BOOL)buildQList:(NSMutableString *)stream
{
	return NO;
}
/*******************************/
- (void)writeNWImage:(NSMutableData *)outStream
{
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	[super encodeWithCoder:aCoder];
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeObject:path forKey:@"path"];
		[aCoder encodeBool:isHidden forKey:@"isHidden"];
		[aCoder encodeBool:lost forKey:@"lost"];
		[aCoder encodeFloat:domain forKey:@"domain"];
		[aCoder encodeFloat:range forKey:@"range"];
		[aCoder encodeObject:bpfArray forKey:@"bpfArray"];
		[aCoder encodeObject:title forKey:@"title"];
		[aCoder encodeBool:isLocked forKey:@"isLocked"];
		[aCoder encodeFloat:rangeOffset forKey:@"rangeOffset"];
		[aCoder encodeObject:markerArray forKey:@"markerArray"];
		[aCoder encodeObject:bpf2Array forKey:@"bpf2Array"];
		[aCoder encodeObject:bpf3Array forKey:@"bpf3Array"];
		[aCoder encodeObject:bpf4Array forKey:@"bpf4Array"];
		[aCoder encodeObject:bpf5Array forKey:@"bpf5Array"];
		[aCoder encodeObject:bpf6Array forKey:@"bpf6Array"];
		[aCoder encodeInt:bpfID forKey:@"bpfID"];
		[aCoder encodeBool:shouldPlayBPF forKey:@"shouldPlayBPF"];
		[aCoder encodeBool:shouldPlayMarkers forKey:@"shouldPlayMarkers"];
		[aCoder encodeFloat:bpfHeight forKey:@"bpfHeight"];
		[aCoder encodeFloat:bpfDuration forKey:@"bpfDuration"];
	}
	else {
		[aCoder encodeObject:path];
		[aCoder encodeValuesOfObjCTypes:"ccff", &isHidden, &lost, &domain, &range];
		[aCoder encodeObject:bpfArray];
		[aCoder encodeObject:title];
		[aCoder encodeValuesOfObjCTypes:"cf", &isLocked, &rangeOffset];
		[aCoder encodeObject:markerArray];
		[aCoder encodeObject:bpf2Array];
		[aCoder encodeObject:bpf3Array];
		[aCoder encodeObject:bpf4Array];
		[aCoder encodeObject:bpf5Array];
		[aCoder encodeObject:bpf6Array];
		[aCoder encodeValuesOfObjCTypes:"i", &bpfID];
		[aCoder encodeValuesOfObjCTypes:"cc", &shouldPlayBPF, &shouldPlayMarkers];
		[aCoder encodeValuesOfObjCTypes:"ff", &bpfHeight, &bpfDuration];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super initWithCoder:aDecoder];
    NSRect bounds;
    BOOL bpfIsSplit;
    int activity = [CONTROLLER activity];
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		path = [aDecoder decodeObject];
		isHidden = [aDecoder decodeBoolForKey:@"isHidden"];
		lost = [aDecoder decodeBoolForKey:@"lost"];
		domain = [aDecoder decodeFloatForKey:@"domain"];
		range = [aDecoder decodeFloatForKey:@"range"];
		bpfArray = [aDecoder decodeObjectForKey:@"bpfArray"];
		title = [aDecoder decodeObjectForKey:@"title"];
		if (activity == OPENING_FILE && rVersion < 252) {
			isLocked = NO;	
			rangeOffset = 0.0;
		}
		else {
			isLocked = [aDecoder decodeBoolForKey:@"isLocked"];
			rangeOffset = [aDecoder decodeFloatForKey:@"rangeOffset"];      
		}
		if (activity == OPENING_FILE && rVersion < 254) {
		}
		else markerArray = [aDecoder decodeObjectForKey:@"markerArray"];
		if (activity == OPENING_FILE && rVersion < 255) {
		}
		else {
			bpf2Array = [aDecoder decodeObjectForKey:@"bpf2Array"];
			bpf3Array = [aDecoder decodeObjectForKey:@"bpf3Array"];
			bpf4Array = [aDecoder decodeObjectForKey:@"bpf4Array"];
		}
		if (activity == OPENING_FILE && rVersion < 269) {
			if (!bpf5Array) bpf5Array = [[NSMutableArray alloc] initWithCapacity:8];
			if (!bpf6Array) bpf6Array = [[NSMutableArray alloc] initWithCapacity:8];
		}
		else {
			bpf5Array = [aDecoder decodeObjectForKey:@"bpf5Array"];
			bpf6Array = [aDecoder decodeObjectForKey:@"bpf6Array"] ;
		}
		
		if (activity == OPENING_FILE && rVersion < 264) bpfID = -1;
		else bpfID = [aDecoder decodeIntForKey:@"bpfID"];
		if (activity == OPENING_FILE && rVersion < 266) {
			shouldPlayBPF = YES;
			shouldPlayMarkers = YES;
		}
		else {
			shouldPlayBPF = [aDecoder decodeBoolForKey:@"shouldPlayBPF"];
			shouldPlayMarkers = [aDecoder decodeBoolForKey:@"shouldPlayMarkers"];
		}
		if (activity == OPENING_FILE && rVersion < 267) {
			bpfIsSplit = NO;
			bpfHeight = BPF_BOX_HEIGHT;
			bpfDuration = -1.0;
		}
		else if (activity == OPENING_FILE && rVersion < 268) {
			bpfIsSplit = [aDecoder decodeBoolForKey:@"bpfIsSplit"];
			bpfHeight = [aDecoder decodeFloatForKey:@"bpfHeight"];
			bpfDuration = [aDecoder decodeFloatForKey:@"bpfDuration"];
		}
		else {
			bpfHeight = [aDecoder decodeFloatForKey:@"bpfHeight"];
			bpfDuration = [aDecoder decodeFloatForKey:@"bpfDuration"];
		}
	}
	else {
		path = [aDecoder decodeObject] ;
		if (activity == OPENING_FILE && rVersion < 268) {
			bounds = [aDecoder decodeRect];
		}
		[aDecoder decodeValuesOfObjCTypes:"ccff", &isHidden, &lost, &domain, &range];	
		bpfArray = [aDecoder decodeObject];
		title = [aDecoder decodeObject];
		if (activity == OPENING_FILE && rVersion < 252) {
			isLocked = NO;	
			rangeOffset = 0.0;
		}
		else [aDecoder decodeValuesOfObjCTypes:"cf", &isLocked, &rangeOffset];
		if (activity == OPENING_FILE && rVersion < 254) {
			// it should already be initialized...
		}
		else markerArray = [aDecoder decodeObject];
		if (activity == OPENING_FILE && rVersion < 255) {
			// it should already be initialized...
		}
		else {
			bpf2Array = [aDecoder decodeObject];
			bpf3Array = [aDecoder decodeObject];
			bpf4Array = [aDecoder decodeObject];
		}
		if (activity == OPENING_FILE && rVersion < 269) {
			if (!bpf5Array) bpf5Array = [[NSMutableArray alloc] initWithCapacity:8];
			if (!bpf6Array) bpf6Array = [[NSMutableArray alloc] initWithCapacity:8];
		}
		else {
			bpf5Array = [aDecoder decodeObject] ;
			bpf6Array = [aDecoder decodeObject];
		}

		if (activity == OPENING_FILE && rVersion < 264) bpfID = -1;
		else [aDecoder decodeValuesOfObjCTypes:"i", &bpfID];
		if (activity == OPENING_FILE && rVersion < 266) {
			shouldPlayBPF = YES;
			shouldPlayMarkers = YES;
		}
		else [aDecoder decodeValuesOfObjCTypes:"cc", &shouldPlayBPF, &shouldPlayMarkers];
		if (activity == OPENING_FILE && rVersion < 267) {
			bpfIsSplit = NO;
			bpfHeight = BPF_BOX_HEIGHT;
			bpfDuration = -1.0;
		}
		else if (activity == OPENING_FILE && rVersion < 268) {
			[aDecoder decodeValuesOfObjCTypes:"cff", &bpfIsSplit, &bpfHeight, &bpfDuration];
		}
		else {
			[aDecoder decodeValuesOfObjCTypes:"ff", &bpfHeight, &bpfDuration];	
		}
		if (!lightColor) {
			lightColor = [NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:0.35];
			lightGreenColor = [NSColor colorWithCalibratedRed:0.50 green:0.75 blue:0.50 alpha:0.35];
			gapColor = [NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:0.35];
		}
	}
	if (activity == PASTING || activity == EXACT_PASTING || activity == UNDO) {
		score = SCORE;
		[score addBPF:self];
		[self initLockButton];  // this attaches the button...
	}	
    return self;
}
/*******************************/  
- (void)attachToScore:(id)theScore
{
	score = theScore;
	[score addBPF:self];
}	
/*******************************/
- (void)setLost:(BOOL)isLost { lost = isLost; }
- (void)setDomain:(float)d { domain = d; }
- (void)setRange:(float)r { range = r; }
- (float)range { return range; }
- (float)domain { return domain; }
- (NSString *)title { return title; }
- (NSMutableArray *)bpfArray { return bpfArray; }
- (NSMutableArray *)bpf2Array { return bpf2Array; }
- (NSMutableArray *)bpf3Array { return bpf3Array; }
- (NSMutableArray *)bpf4Array { return bpf4Array; }
- (NSMutableArray *)bpf5Array { return bpf5Array; }
- (NSMutableArray *)bpf6Array { return bpf6Array; }
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    if (isHidden) [newObj toggleIsHidden];
	[newObj setBPFPath:path];
	[newObj setLost:lost];
	[newObj setRange:range];
	[newObj setDomain:domain];
	[newObj setBPFTitle:title];
	[newObj copyBPFArrayFrom:bpfArray];
	[newObj setIsLocked:isLocked];
	[newObj setRangeOffset:rangeOffset];
	[newObj copyMarkerArrayFrom:markerArray];
	[newObj copyBPF2ArrayFrom:bpf2Array];
	[newObj copyBPF3ArrayFrom:bpf3Array];
	[newObj copyBPF4ArrayFrom:bpf4Array];
	[newObj copyBPF5ArrayFrom:bpf5Array];
	[newObj copyBPF6ArrayFrom:bpf6Array];
	[newObj setbpfID:bpfID];
	[newObj setShouldPlayBPF:shouldPlayBPF];
	[newObj setShouldPlayMarkers:shouldPlayMarkers];
	[newObj setBPFHeight:bpfHeight];
	[newObj setBPFDuration:bpfDuration];
}
/*******************************/
- (void)copyBPFArrayFrom:(NSMutableArray *)oldArray
{
	NSEnumerator *enum1;
	BreakPoint *bp;
	if (bpfArray) {
		[bpfArray removeAllObjects];
	}
	bpfArray = [[NSMutableArray alloc] initWithCapacity:8];
	enum1 = [oldArray objectEnumerator];
	while ((bp = [enum1 nextObject])) [bpfArray addObject:[bp copy]];
}	
/*******************************/
- (void)copyBPF2ArrayFrom:(NSMutableArray *)oldArray
{
	NSEnumerator *enum1;
	BreakPoint *bp;
	if (bpf2Array) {
		[bpf2Array removeAllObjects];
	}
	bpf2Array = [[NSMutableArray alloc] initWithCapacity:8];
	enum1 = [oldArray objectEnumerator];
	while ((bp = [enum1 nextObject])) [bpf2Array addObject:[bp copy]];
}	
/*******************************/
- (void)copyBPF3ArrayFrom:(NSMutableArray *)oldArray
{
	NSEnumerator *enum1;
	BreakPoint *bp;
	if (bpf3Array) {
		[bpf3Array removeAllObjects];
	}
	bpf3Array = [[NSMutableArray alloc] initWithCapacity:8];
	enum1 = [oldArray objectEnumerator];
	while ((bp = [enum1 nextObject])) [bpf3Array addObject:[bp copy]];
}	
/*******************************/
- (void)copyBPF4ArrayFrom:(NSMutableArray *)oldArray
{
	NSEnumerator *enum1;
	BreakPoint *bp;
	if (bpf4Array) {
		[bpf4Array removeAllObjects];
    }
	bpf4Array = [[NSMutableArray alloc] initWithCapacity:8];
	enum1 = [oldArray objectEnumerator];
	while ((bp = [enum1 nextObject])) [bpf4Array addObject:[bp copy]];
}	
/*******************************/
- (void)copyBPF5ArrayFrom:(NSMutableArray *)oldArray
{
	NSEnumerator *enum1;
	BreakPoint *bp;
	if (bpf5Array) {
		[bpf5Array removeAllObjects];
	}
	bpf5Array = [[NSMutableArray alloc] initWithCapacity:8];
	enum1 = [oldArray objectEnumerator];
	while ((bp = [enum1 nextObject])) [bpf5Array addObject:[bp copy]];
}							
/*******************************/
- (void)copyBPF6ArrayFrom:(NSMutableArray *)oldArray
{
	NSEnumerator *enum1;
	BreakPoint *bp;
	if (bpf6Array) {
		[bpf6Array removeAllObjects];
	}
	bpf6Array = [[NSMutableArray alloc] initWithCapacity:8];
	enum1 = [oldArray objectEnumerator];
	while ((bp = [enum1 nextObject])) [bpf6Array addObject:[bp copy]];
}							
/*******************************/
- (id)copyWithZone:(NSZone *)zone
{
    NWImportBPF *newObj = [[NWImportBPF allocWithZone:zone] init];
    [self copyDataTo:newObj];
    return newObj;
}
/*******************************/
/************ SPECIAL CASE *************/
- (BOOL)gotSecondCP
{
    if (selectedCP & SELECT_SECOND) {
		if (!(selectedCP & SELECT_FIRST)) return YES;
    }
    return NO;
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
	System *system = [score findSystemFromMeasure:measureNum2];
	NWStaff *staff = [system findGlobalStaff:[staffAssoc gStaffNum]];	
	steps2 = iRound((y2-[staff y1]) / ([staffAssoc pointSize]/ 8));
}
/*******************************/
- (NSRect)getControlRect1;
{
	NSRect drag = NSMakeRect(x1 - BPF_DRAG_WIDTH, y1, BPF_DRAG_WIDTH, bpfHeight); 
    return drag;
}
/*******************************/
- (NSRect)getControlRect2;
{
	NSRect drag = NSMakeRect(x2, y2 - bpfHeight, BPF_DRAG_WIDTH, bpfHeight); 
    return drag;
}
/*******************************/
#define MIN_RESOLUTION ((tempo/60.0) / 20.0)
#define SPEEDLIM ((tempo/60.0) / 30.0)
#define SCHEDULING ((tempo/60.0) / 20.0)
/*******************************/
- (NSString *)generateGFWDAtResolution:(float)resolution inLayer:(int)whichLayer
{
	int i, numInc;
	NSMutableArray *bArray = nil;
	NSString *name = @"";
	float yVal, domainInc;
	NSMutableString *data = [NSMutableString stringWithString:@""];  // no retain
	switch(whichLayer) {
		case 0: 
			bArray = bpfArray;
			name = [NSString stringWithString:title];
			break;
		case 1: 
			bArray = bpf2Array;
			name = [NSString stringWithFormat:@"%@_1", title];
			break;
		case 2: 
			bArray = bpf3Array;
			name = [NSString stringWithFormat:@"%@_2", title];
			break;
		case 3: 
			bArray = bpf4Array;
			name = [NSString stringWithFormat:@"%@_3", title];
			break;
		case 4: 
			bArray = bpf5Array;
			name = [NSString stringWithFormat:@"%@_4", title];
			break;
		case 5: 
			bArray = bpf6Array;
			name = [NSString stringWithFormat:@"%@_5", title];
			break;
	}
	if (bArray && [bArray count] && shouldPlayBPF) {
		numInc = round(bpfDuration / resolution);
		domainInc = domain / numInc;
		yVal = [self getYValueAtPos:0.0 inArray:bArray];
		[data appendString:[NSString stringWithFormat:@"%@ %.4f\n", name, yVal]];
		for (i = 1; i <= numInc; ++i) {
			yVal = [self getYValueAtPos:(i * domainInc) inArray:bArray];
			[data appendString:[NSString stringWithFormat:@"%.4f %@ %.4f \n", resolution, name, yVal]];
		}
	}
	return data;
}
/*******************************/
- (float)getYValueAtPos:(float)xPos inArray:(NSMutableArray *)bArray
{
	BreakPoint *bpf;
	NSEnumerator *enum1 = [bArray objectEnumerator];
	float xVal, yVal, x2Val, y2Val;
	if ([bArray count]) {
		bpf = [enum1 nextObject];
		xVal = [bpf getX];
		y2Val = yVal = [bpf getY];
		if (xVal >= xPos) return yVal;
		while ((bpf = [enum1 nextObject])) {
			x2Val = [bpf getX];
			y2Val = [bpf getY];
			if (x2Val >= xPos) {
				return (xPos - xVal)/(x2Val - xVal) * (y2Val - yVal) + yVal;
			}
			yVal = y2Val;
			xVal = x2Val;
		}
		return y2Val;  // return the last value
	}
	return 0.0;
}
/*******************************/
/*- (void)makeGFWD:(NSMutableArray *)bArray :(NSString *)name :(float)beatDif :(float)resolution intoString:(NSMutableString *)data
{
	int i, numInc;
	float yVal, domainInc;
	numInc = round(beatDif / resolution);
	domainInc = domain / numInc;
	yVal = [self getYValueAtPos:0.0 inArray:bArray];
	[data appendString:[NSString stringWithFormat:@"%@name %.f4 \n", resolution, name, yVal]];
	for (i = 1; i <= numInc; ++i) {
		yVal = [self getYValueAtPos:(i * domainInc) inArray:bArray];
		[data appendString:[NSString stringWithFormat:@"%f %@name %.f4 \n", resolution, name, yVal]];
	}
}*/
/*******************************/
- (void)scheduleBPFInPlaybackinVoice:(int)vNum :(float)delay :(float)tempo :(float)startBeat withPlayer:(Player *)player
{
	NSString *message, *subString;
	NSEnumerator *enum1;
	int controlNum = 0;
	KHMarker *mark;
	float startPos, endPos, bPos, xVal, scorePos, startScorePos ;
	float startX = x1;
	float endX = x2;
	int type = MAX_MESSAGE;
	startPos = [score getBeatPosFromX:startX inMeasure:measureNum];
	endPos = [score getBeatPosFromX:endX inMeasure:measureNum2];
	bPos = startPos;
	startScorePos = [EDITOR calcDurFrom:0 :0.0 to:measureNum :bPos inScore:score] - startBeat;
	if (!shouldPlayMarkers) {
		message = [NSString stringWithFormat:@"loadBPF %d %f", bpfID, tempo];
		[player addMaxBPF:message inVoice:voiceNum at:startScorePos+(delay) - SCHEDULING];
	}
	message = [NSString stringWithString:title];	
	if ([message isEqualToString:@"vol"]) type = VOLUME_MESSAGE;
	else if ([message isEqualToString:@"pan"]) type = PAN_MESSAGE;
	else if ([message isEqualToString:@"mod"]) type = MOD_MESSAGE;
	else if ([message isEqualToString:@"bend"]) type = BEND_MESSAGE;
	//for other controllers -- using cc1 cc23 cc127 etc.
	else if ([message hasPrefix:@"cc"]) {
		subString = [message substringWithRange:NSMakeRange(2, [message length] - 2)];
		controlNum = [subString intValue];
		type = CONTROLLER_MESSAGE;
	}
	if ([markerArray count] && shouldPlayMarkers) {
		enum1 = [markerArray objectEnumerator];
		while ((mark = [enum1 nextObject])) {
			xVal = [mark startPos];
			scorePos = startScorePos + ((xVal / domain) * bpfDuration);
			if ([mark markerName]) 
				message = [NSString stringWithFormat:@"%@ bang", [mark markerName]];
			else message = @"marker bang";
			[player addMaxBPF:message inVoice:voiceNum at:scorePos+(delay) - SCHEDULING];
		}
	}
	if ([bpfArray count] && shouldPlayBPF) {
		[self passBPFArray:bpfArray :[NSString stringWithString:title] :startScorePos :bpfDuration :delay :tempo withPlayer:player :type :controlNum];
	}
	if ([bpf2Array count] && shouldPlayBPF && type == MAX_MESSAGE) {
		[self passBPFArray:bpf2Array :[NSString stringWithFormat:@"%@_1", title] :startScorePos :bpfDuration :delay :tempo withPlayer:player :type :controlNum];
	}
	if ([bpf3Array count] && shouldPlayBPF && type == MAX_MESSAGE) {
		[self passBPFArray:bpf3Array :[NSString stringWithFormat:@"%@_2", title] :startScorePos :bpfDuration :delay :tempo withPlayer:player :type :controlNum];
	}
	if ([bpf4Array count] && shouldPlayBPF && type == MAX_MESSAGE) {
		[self passBPFArray:bpf4Array :[NSString stringWithFormat:@"%@_3", title] :startScorePos :bpfDuration :delay :tempo withPlayer:player :type :controlNum];		
	}
	if ([bpf5Array count] && shouldPlayBPF && type == MAX_MESSAGE) {
		[self passBPFArray:bpf5Array :[NSString stringWithFormat:@"%@_4", title] :startScorePos :bpfDuration :delay :tempo withPlayer:player :type :controlNum];		
	}
	if ([bpf6Array count] && shouldPlayBPF && type == MAX_MESSAGE) {
		[self passBPFArray:bpf6Array :[NSString stringWithFormat:@"%@_5", title] :startScorePos :bpfDuration :delay :tempo withPlayer:player :type :controlNum];		
	}
}	
/*******************************/
- (void)passBPFArray:(NSMutableArray *)bArray :(NSString *)name :(float)startScorePos :(float)beatDif :(float)delay :(float)tempo withPlayer:(Player *)player :(int)type :(int)cNum
{
	NSString *message;
	NSEnumerator *enum1;
	BreakPoint *bpf;
	int i, numInterp;
	float prevPos, xVal, yVal, prevY, scorePos, interp, interpY;
	enum1 = [bArray objectEnumerator];
	bpf = [enum1 nextObject];
	xVal = [[bArray objectAtIndex:0] getX];
	yVal = [[bArray objectAtIndex:0] getY];
	prevY = yVal;
	scorePos = startScorePos;
	prevPos = scorePos;	
	if (type == MAX_MESSAGE) {
		message = [NSString stringWithFormat:@"%@ %.3f\n", name, yVal];
		[player addMaxBPF:message inVoice:voiceNum at:scorePos+delay];
	}
	else [player addControlBPF:((yVal/ range) * MIDI_MAX) inVoice:voiceNum at:scorePos+delay :type :cNum];
	while ((bpf = [enum1 nextObject])) {
		xVal = [bpf getX];
		yVal = [bpf getY];
		scorePos = startScorePos + ((xVal / domain) * beatDif);
		if (scorePos - prevPos < SPEEDLIM) {
		} 
		else {
			if (scorePos - prevPos > MIN_RESOLUTION) {
				numInterp = (60.0/tempo) * 32.0 * (scorePos - prevPos);
				if (numInterp <= 0) numInterp = 1;
				interp = (scorePos - prevPos) / (float)numInterp;
				interpY = (yVal - prevY) / (float)numInterp;
				for (i = 0; i < numInterp; i++) {
					scorePos = prevPos + (interp * (i+1));
					if (type == MAX_MESSAGE) {
						message = [NSString stringWithFormat:@"%@ %.3f\n", name, (prevY + (interpY * (i+1)))];
						[player addMaxBPF:message inVoice:voiceNum at:scorePos+delay];
					}
					else [player addControlBPF:(prevY + (interpY * (i+1))) / range * MIDI_MAX inVoice:voiceNum at:scorePos+delay :type :cNum];
				}				
			}
			else {
				if (type == MAX_MESSAGE) {
					message = [NSString stringWithFormat:@"%@ %.3f\n", name, yVal];
					[player addMaxBPF:message inVoice:voiceNum at:scorePos+delay];
				}
				else [player addControlBPF:yVal / range * MIDI_MAX inVoice:voiceNum at:scorePos+delay :type :cNum];
			}
			prevPos = scorePos;
			prevY = yVal;
		}
	}
}
/*******************************/
- (BOOL)mark:(KHMarker *)mark isOnPage:(int)pNum
{
	float startPos = [mark startPos];
	int mCounter = measureNum;
	float tDur;
	float cBeatPos = beatPos;
	float ratioStart = 0.0;
	float ratioEnd = 1.0;
	float domainStart = domain * ratioStart;
	while (mCounter < measureNum2) {		
		tDur = [[[score mInfoList] objectAtIndex:mCounter] fullMeasureDur];
		ratioEnd = (tDur - cBeatPos) / bpfDuration;		
		ratioStart += ratioEnd;
		domainStart = domain * ratioStart;
		if (startPos < domainStart) {
			if ([[score findPageOfMeasure:mCounter] pageNumber] == pNum)  return YES;
			else return NO;
		}
		cBeatPos = 0.0;
		mCounter++;
	}
	ratioEnd = beatPos2 / bpfDuration;
	ratioStart += ratioEnd;
	domainStart = domain * ratioStart;
	if (startPos < domainStart) {
		if ([[score findPageOfMeasure:mCounter] pageNumber] == pNum)  return YES;
		else return NO;
	}
	return NO;
}	 
/*******************************/
- (BOOL)findAndAdjustMarker:(NSPoint)mLoc :(NSEvent *)cEvent onPage:(int)pNum
{
	KHMarker *mark;
	NSPoint currentPoint;
	int mNum = [score findMeasureFromCoords:mLoc.x :mLoc.y];
    float cBeat = [score getBeatPosFromX:mLoc.x inMeasure:mNum];
	NSRect checkRect;
	NSEnumerator *enum1;
	int index = 0;
	if ([markerArray count]) {
		enum1 = [markerArray objectEnumerator];
		while ((mark = [enum1 nextObject])) {
			currentPoint = [mark coord];
			checkRect = NSMakeRect(currentPoint.x-OVAL_HWIDTH, currentPoint.y-OVAL_HWIDTH, OVAL_WIDTH, OVAL_WIDTH);
			if (NSPointInRect(mLoc, checkRect)) {
				if ([self mark:mark isOnPage:pNum]) {
					[self adjustTheMarker2:mark :index :mLoc :cEvent :cBeat :mNum];
					return YES;
				}
			}
			index++;
		}
	}
	return NO;
}
/*******************************/
enum { NO_STOP, STOP_LEFT, STOP_RIGHT };
/*******************************/
- (void)adjustTheMarker2:(KHMarker *)mark :(int)index :(NSPoint)mLoc :(NSEvent *)event :(float)cBeat :(int)mNum
{
	BOOL waiting = YES;
	NSPoint nextPos;
	int prevM = mNum;
	float prevBeat = cBeat;
    int theMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp | NSEventMaskLeftMouseDown);
//	[[score pageView] lockFocus];
	while (waiting) {
		event = [[score window] nextEventMatchingMask:theMask];
		nextPos = [event locationInWindow];
		nextPos = [[score pageView] convertPoint:nextPos fromView:nil];
		if (nextPos.x != mLoc.x) {
			mNum = [score findMeasureFromCoords:nextPos.x :mLoc.y];
			cBeat = [score getBeatPosFromX:nextPos.x inMeasure:mNum];
			if (cBeat < 0.0) cBeat = 0.0;
			if (mNum < prevM) {
				prevBeat += [[[score mInfoList] objectAtIndex:mNum] fullMeasureDur];
			}
			if (mNum > prevM) {
				prevBeat -= [[[score mInfoList] objectAtIndex:prevM] fullMeasureDur];
			}
			if (![self doMarkerAdjust:mark :index :cBeat - prevBeat]) { }
			mLoc = nextPos;
			prevBeat = cBeat;
			prevM = mNum;
			[score doCache:[self getEraseRect]];
		}
		waiting = ([event type] != NSEventTypeLeftMouseUp);
	}
//	[[score pageView] unlockFocus];
}
/*******************************/
#define MIN_MARKER_DIST 5.0
/*******************************/
- (BOOL)doMarkerAdjust:(KHMarker *)mark :(int)index :(float)bDiff
{
	NSEnumerator *enum1;
	BreakPoint *bpf;
	float startX, endX, cx;
	float domainShift = (bDiff / bpfDuration) * domain;
	float prevX = [mark startPos];
	float newX = prevX + domainShift;
	if (index == 0) startX = 0.0;
	else startX = [[markerArray objectAtIndex:index-1] startPos];
	if (index == [markerArray count] - 1) endX = domain;
	else endX = [[markerArray objectAtIndex:index+1] startPos];
	if (endX > [[ bpfArray lastObject] getX]) endX = [[bpfArray lastObject] getX];
	if ((newX < startX + MIN_MARKER_DIST) ||  (newX > endX - MIN_MARKER_DIST)) {
		return NO;
	}
	if (newX > startX + MIN_MARKER_DIST && newX < endX - MIN_MARKER_DIST) {
		enum1 = [bpfArray objectEnumerator];
		while ((bpf = [enum1 nextObject])) {
			cx = [bpf getX];
			if (cx > startX && cx <= prevX) {
				cx +=  (cx - startX) / (prevX - startX) * domainShift;
				[bpf setX:cx];
			}
			else if (cx > prevX && cx < endX) {
				cx +=  (endX - cx) / (endX - prevX) * domainShift;
				[bpf setX:cx];
			}
		}
		if ([bpf2Array count]) {
			enum1 = [bpf2Array objectEnumerator];
			while ((bpf = [enum1 nextObject])) {
				cx = [bpf getX];
				if (cx > startX && cx <= prevX) {
					cx +=  (cx - startX) / (prevX - startX) * domainShift;
					[bpf setX:cx];
				}
				else if (cx > prevX && cx < endX) {
					cx +=  (endX - cx) / (endX - prevX) * domainShift;
					[bpf setX:cx];
				}
			}
		}
		if ([bpf3Array count]) {
			enum1 = [bpf3Array objectEnumerator];
			while ((bpf = [enum1 nextObject])) {
				cx = [bpf getX];
				if (cx > startX && cx <= prevX) {
					cx +=  (cx - startX) / (prevX - startX) * domainShift;
					[bpf setX:cx];
				}
				else if (cx > prevX && cx < endX) {
					cx +=  (endX - cx) / (endX - prevX) * domainShift;
					[bpf setX:cx];
				}
			}
		}
		if ([bpf4Array count]) {
			enum1 = [bpf4Array objectEnumerator];
			while ((bpf = [enum1 nextObject])) {
				cx = [bpf getX];
				if (cx > startX && cx <= prevX) {
					cx +=  (cx - startX) / (prevX - startX) * domainShift;
					[bpf setX:cx];
				}
				else if (cx > prevX && cx < endX) {
					cx +=  (endX - cx) / (endX - prevX) * domainShift;
					[bpf setX:cx];
				}
			}
		}
		if ([bpf5Array count]) {
			enum1 = [bpf5Array objectEnumerator];
			while ((bpf = [enum1 nextObject])) {
				cx = [bpf getX];
				if (cx > startX && cx <= prevX) {
					cx +=  (cx - startX) / (prevX - startX) * domainShift;
					[bpf setX:cx];
				}
				else if (cx > prevX && cx < endX) {
					cx +=  (endX - cx) / (endX - prevX) * domainShift;
					[bpf setX:cx];
				}
			}
		}
		if ([bpf6Array count]) {
			enum1 = [bpf6Array objectEnumerator];
			while ((bpf = [enum1 nextObject])) {
				cx = [bpf getX];
				if (cx > startX && cx <= prevX) {
					cx +=  (cx - startX) / (prevX - startX) * domainShift;
					[bpf setX:cx];
				}
				else if (cx > prevX && cx < endX) {
					cx +=  (endX - cx) / (endX - prevX) * domainShift;
					[bpf setX:cx];
				}
			}
		}
	}
	[mark setStartPos:newX];
	return YES;
}
/*******************************/
- (void)adjustTheMarker:(KHMarker *)mark :(int)index :(NSPoint)mLoc :(NSEvent *)event :(float)xStart :(float)width
{
	BOOL waiting = YES;
	NSPoint nextPos;
    int theMask = (NSEventMaskLeftMouseDragged | NSEventMaskLeftMouseUp | NSEventMaskLeftMouseDown);
//	[[score pageView] lockFocus];
	while (waiting) {
		 event = [[score window] nextEventMatchingMask:theMask];
		 nextPos = [event locationInWindow];
		 nextPos = [[score pageView] convertPoint:nextPos fromView:nil];
		 if (nextPos.x != mLoc.x) {
			 [self adjustMarker:mark at:index from:mLoc.x to:nextPos.x using:xStart :width];
			 [score doCache:[self getEraseRect]];
			 mLoc = nextPos;
		}
		waiting = ([event type] != NSEventTypeLeftMouseUp);
	 }
//	[[score pageView] unlockFocus];

}
/**********************************/
- (void)adjustMarker:(KHMarker *)mark at:(int)index from:(float)previousX to:(float)currentX using:(float)xStart :(float)width
{
	float oldX = ((float)(previousX - xStart) / width) * domain;
	float newX = ((float)(currentX - xStart) / width) * domain;
	[self adjustBeatPointsFrom:oldX to:newX withMarker:index];
	[mark setStartPos:newX];	
}
/**********************************/
- (void)adjustBeatPointsFrom:(float)prevX to:(float)currentX withMarker:(int)index
{
	float startX, endX, diff, cx;
	BreakPoint *bpf;
	NSEnumerator *enum1;
	if (index == 0) startX = 0.0;
	else startX = [[markerArray objectAtIndex:index-1] startPos];
	if (index == [markerArray count] - 1) endX = domain;
	else endX = [[markerArray objectAtIndex:index+1] startPos];
	if (endX > [[ bpfArray lastObject] getX]) endX = [[bpfArray lastObject] getX];
	
	diff = (currentX - prevX);
	enum1 = [bpfArray objectEnumerator];
	while ((bpf = [enum1 nextObject])) {
		cx = [bpf getX];
		if (cx > startX && cx <= prevX) {
			cx +=  (cx - startX) / (prevX - startX) * diff;
			[bpf setX:cx];
		}
		else if (cx > prevX && cx < endX) {
			cx +=  (endX - cx) / (endX - prevX) * diff;
			[bpf setX:cx];
		}
	}
	if ([bpf2Array count]) {
		enum1 = [bpf2Array objectEnumerator];
		while ((bpf = [enum1 nextObject])) {
			cx = [bpf getX];
			if (cx > startX && cx <= prevX) {
				cx +=  (cx - startX) / (prevX - startX) * diff;
				[bpf setX:cx];
			}
			else if (cx > prevX && cx < endX) {
				cx +=  (endX - cx) / (endX - prevX) * diff;
				[bpf setX:cx];
			}
		}
	}
	if ([bpf3Array count]) {
		enum1 = [bpf3Array objectEnumerator];
		while ((bpf = [enum1 nextObject])) {
			cx = [bpf getX];
			if (cx > startX && cx <= prevX) {
				cx +=  (cx - startX) / (prevX - startX) * diff;
				[bpf setX:cx];
			}
			else if (cx > prevX && cx < endX) {
				cx +=  (endX - cx) / (endX - prevX) * diff;
				[bpf setX:cx];
			}
		}
	}
	if ([bpf4Array count]) {
		enum1 = [bpf4Array objectEnumerator];
		while ((bpf = [enum1 nextObject])) {
			cx = [bpf getX];
			if (cx > startX && cx <= prevX) {
				cx +=  (cx - startX) / (prevX - startX) * diff;
				[bpf setX:cx];
			}
			else if (cx > prevX && cx < endX) {
				cx +=  (endX - cx) / (endX - prevX) * diff;
				[bpf setX:cx];
			}
		}
	}
	if ([bpf5Array count]) {
		enum1 = [bpf5Array objectEnumerator];
		while ((bpf = [enum1 nextObject])) {
			cx = [bpf getX];
			if (cx > startX && cx <= prevX) {
				cx +=  (cx - startX) / (prevX - startX) * diff;
				[bpf setX:cx];
			}
			else if (cx > prevX && cx < endX) {
				cx +=  (endX - cx) / (endX - prevX) * diff;
				[bpf setX:cx];
			}
		}
	}
	if ([bpf6Array count]) {
		enum1 = [bpf6Array objectEnumerator];
		while ((bpf = [enum1 nextObject])) {
			cx = [bpf getX];
			if (cx > startX && cx <= prevX) {
				cx +=  (cx - startX) / (prevX - startX) * diff;
				[bpf setX:cx];
			}
			else if (cx > prevX && cx < endX) {
				cx +=  (endX - cx) / (endX - prevX) * diff;
				[bpf setX:cx];
			}
		}
	}
}
/*******************************/
- (float)calcBeatDuration
{
	float startX = x1;
	float endX = x2;
	float startPos = [score getBeatPosFromX:startX inMeasure:measureNum];
	float endPos = [score getBeatPosFromX:endX inMeasure:measureNum2];
	return [EDITOR calcDurFrom:measureNum :startPos to:measureNum2 :endPos inScore:score];
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
	score = theScore;
	if (bpfID == -1) bpfID = [score nextID];
	[self initLockButton];
	[self attachButton];
	if (bpfDuration == -1.0) bpfDuration = [self calcBeatDuration];
	[theScore addBPF:self];
}
/*******************************/
- (void)attachButton
{
	if (score && !lost) [[score findPageViewOfMeasure:measureNum] addSubview:lockButton];
}
/*******************************/
- (void)detachButton
{
	if (lockButton && [lockButton superview]) [lockButton removeFromSuperview];
}
/*******************************/
- (void)setIsLocked:(BOOL)yesOrNo { isLocked = yesOrNo; }
- (BOOL)isLocked { return isLocked; }
- (void)setRangeOffset:(float)off {rangeOffset = off; }
- (float)rangeOffset { return rangeOffset; }
- (MiniLockButton *)lockButton { return lockButton; }
/*******************************/
- (void)copyMarkerArrayFrom:(NSMutableArray *)oldArray
{
	NSEnumerator *enum1;
	KHMarker *mk;
	if (markerArray) {
		[markerArray removeAllObjects];
	}
	markerArray = [[NSMutableArray alloc] initWithCapacity:8];
	enum1 = [oldArray objectEnumerator];
	while ((mk = [enum1 nextObject])) [markerArray addObject:[mk copy]];	
}
/*******************************/
- (NSMutableArray *)markerArray { return markerArray; }
- (int)bpfID { return bpfID; }
- (void)setbpfID:(int)newID { bpfID = newID; }
- (BOOL)shouldPlayBPF { return shouldPlayBPF; }
- (BOOL)shouldPlayMarkers { return shouldPlayMarkers; }
- (void)setShouldPlayBPF:(BOOL)yesOrNo { shouldPlayBPF = yesOrNo; }
- (void)setShouldPlayMarkers:(BOOL)yesOrNo { shouldPlayMarkers = yesOrNo; }
- (float)bpfHeight { return bpfHeight; }
- (void)setBPFHeight:(float)h { bpfHeight = h; }
- (float)bpfDuration { return bpfDuration; }
- (void)setBPFDuration:(float)d { bpfDuration = d; }

/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NWImportBPF\n");
#endif
}
/*******************************/
@end
