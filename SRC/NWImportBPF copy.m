/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import "NWAll.h"
#import "RenderingView.h"
#import "NWImportBPF.h"
#import "BreakPoint.h"
#import "MiniLockButton.h"
#import "KHMarker.h"
#import "NetConnector.h"

extern char guidoString[];
extern NSColor *nathanColor;
extern NSOpenPanel *openReq;

#define EDITOR [[NSApp delegate] editor]
#define BPF_MIN 24.0
#define BPF_BOX_WIDTH 124.0
#define BPF_DRAG_WIDTH 8.0
#define BPF_BOX_HEIGHT 32.0
#define HEIGHT_DIF 24.0
#define HEIGHT_SUB 12.0
#define WIDTH_ADD 24.0
#define LABEL_START 30.0
#define HALF_WIDTH_ADD 30.0
#define BPF_FONT_SIZE 12.0
#define SLIDER_OFFSET 4.0
#define SLIDER_WIDTH 12.0
#define DEFAULT_SF_VOLUME 80.0
#define MAX_SF_VOLUME 100.0
#define MIN_SF_VOLUME 0.0
#define SLIDER_TICKS 11
#define SLIDER_HEIGHT 36.0
#define BEAT_TEXT_SIZE 1.0
#define BEATPOS_OFF 56.0
#define TITLE_OFF 56.0
#define OVAL_WIDTH 4.0
#define OVAL_HWIDTH 2.0
#define LWIDTH 0.5
#define MAX_GAP_WIDTH 100000.0

static NSColor *lightColor = nil;
static NSColor *lightGreenColor = nil;
static NSColor *gapColor = nil;


/*******************************/
/*******************************/
@implementation NWImportBPF : NWGraphics

/*******************************/
+ (BOOL)canInitWithPasteboard:(NSPasteboard *)pboard
{
    return [NSSound canInitWithPasteboard:pboard];
}
/*******************************/
- (id)init
{
    [super init];
	numCP = 2;
	path = nil;
	bounds.size = NSMakeSize(BPF_BOX_WIDTH, BPF_BOX_HEIGHT);
	bpfHeight = BPF_BOX_HEIGHT;
	lost = NO;
	shouldPlayBPF = NO;
	shouldPlayMarkers = NO;
	bpfArray = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
	bpf2Array = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
	bpf3Array = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
	bpf4Array = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
	markerArray = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
	if (!lightColor) {
		lightColor = [[NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:0.35] retain];
		lightGreenColor = [[NSColor colorWithCalibratedRed:0.50 green:1.0 blue:0.50 alpha:0.35] retain];
		gapColor = [[NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:0.35] retain];
	}
	numGaps = 0;
	bpfIsSplit = NO;
    return self;
}
/*******************************/
- (id)initWithPasteboard:(NSPasteboard *)pboard
{
    [self init];
    [self release];
    return nil;
}
/*******************************/
- (id)initWithContentsOfFile:(NSString *)file
{
    [super init];
	numCP = 2;
	path = [NSString stringWithString:file];
	[path retain];
	bounds.size = NSMakeSize(BPF_BOX_WIDTH, BPF_BOX_HEIGHT);
	lost = NO;
	bpfArray = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
	bpf2Array = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
	bpf3Array = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
	bpf4Array = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
	markerArray = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
	if (!lightColor) {
		lightColor = [[NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:0.35] retain];
		lightGreenColor = [[NSColor colorWithCalibratedRed:0.50 green:1.0 blue:0.50 alpha:0.35] retain];
		gapColor = [[NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:0.35] retain];
	}
	[self parseFile:path];
	bpfID = -1;
	return self;
}
/*******************************/
- (void)passDataToNetwork:(NetConnector *)nc
{
	int depth = 1;
	BreakPoint *breakPoint1, *breakPoint2, *breakPoint3, *breakPoint4;
	NSEnumerator *enum1 = [bpfArray objectEnumerator];
	NSEnumerator *enum2 = [bpf2Array objectEnumerator];
	NSEnumerator *enum3 = [bpf3Array objectEnumerator];
	NSEnumerator *enum4 = [bpf4Array objectEnumerator];
	if ([bpf4Array count]) depth = 4;
	else if ([bpf3Array count]) depth = 3;
	else if ([bpf2Array count]) depth = 2;
	if ([bpfArray count]) {
		while ((breakPoint1 = [enum1 nextObject])) {
			switch (depth) {
				case 1:
					if (breakPoint1) 
						[nc setNetMessage:[NSString stringWithFormat:@"bpfData %f", [breakPoint1 getY]] onChannel: 1];
					break;
				case 2:
					breakPoint2 =[enum2 nextObject];
					if (breakPoint1 && breakPoint2) 
						[nc setNetMessage:[NSString stringWithFormat:@"bpfData %f %f", [breakPoint1 getY], [breakPoint2 getY]] 
						onChannel: 1];
					break;
				case 3:
					breakPoint2 =[enum2 nextObject];
					breakPoint3 =[enum3 nextObject];
					if (breakPoint1 && breakPoint2 && breakPoint3) 
						[nc setNetMessage:[NSString stringWithFormat:@"bpfData %f %f %f", [breakPoint1 getY], [breakPoint2 getY],
						[breakPoint3 getY]] onChannel: 1];
					break;
				case 4:
					breakPoint2 =[enum2 nextObject];
					breakPoint3 =[enum3 nextObject];
					breakPoint4 =[enum4 nextObject];
					if (breakPoint2 && breakPoint3 && breakPoint4) 
						[nc setNetMessage:[NSString stringWithFormat:@"bpfData %f %f %f %f", [breakPoint1 getY], [breakPoint2 getY],
						[breakPoint3 getY], [ breakPoint4 getY]] onChannel: 1];
					break;
				}
				usleep(5000);	
		}
	}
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
	while ([readString characterAtIndex:counter] <= 32) counter++;		
	if (!isANumber([readString characterAtIndex:counter])) {
		[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&title];
	}
	else title = [NSString stringWithFormat:@"message_%d", [[[NSApp delegate] scoreView] nextID]];
	[title retain];
	
	counter = [netScan scanLocation];
	while ([readString characterAtIndex:counter] <= 32) counter++;		
	if (!isANumber([readString characterAtIndex:counter])) {
		[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&message];
		if ([message isEqualToString:@"numLayers"]) {
			[netScan scanInt:&depth];
		}
		if (depth > 4 || depth < 1) depth = 1;
	}
	while (![netScan isAtEnd]) { 
		[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&xNumber];
		[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&yNumber];
		breakPoint = [[BreakPoint allocWithZone:[self zone]] init];
		[breakPoint setCoords:atof((char*)[xNumber cString]) :atof((char*)[yNumber cString])];
		[bpfArray addObject:breakPoint];
		if (depth > 1) {
			[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&yNumber];
			breakPoint = [[BreakPoint allocWithZone:[self zone]] init];
			[breakPoint setCoords:atof((char*)[xNumber cString]) :atof((char*)[yNumber cString])];
			[bpf2Array addObject:breakPoint];
		}
		if (depth > 2) {
			[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&yNumber];
			breakPoint = [[BreakPoint allocWithZone:[self zone]] init];
			[breakPoint setCoords:atof((char*)[xNumber cString]) :atof((char*)[yNumber cString])];
			[bpf3Array addObject:breakPoint];
		}
		if (depth > 3) {
			[netScan scanUpToCharactersFromSet:[NSCharacterSet whitespaceAndNewlineCharacterSet] intoString:&yNumber];
			breakPoint = [[BreakPoint allocWithZone:[self zone]] init];
			[breakPoint setCoords:atof((char*)[xNumber cString]) :atof((char*)[yNumber cString])];
			[bpf4Array addObject:breakPoint];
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
			mark = [[KHMarker allocWithZone:[self zone]] init];
			[mark setMarkerName:label];
			[mark setStartPos:atof((char*)[xNumber cString])];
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
	if (beatDistance > 4.0 && beatDistance < 20.0) {
		xPos2 = [[score editor] calcXPositionStartingAt:measureNum :beatPos with:beatDistance inScore:score];
		[self setx2:xPos2 + [staffAssoc x1]];
		[self calcOffsets];
		bpfDuration = beatDistance;
	}
}
/*******************************/
- (void)setNAScore:(ScoreView *)theScore
{
	score = theScore;
}	
/*******************************/
// we need height & steps to calculate the frame.....
- (void)drawImage
{
	NSRect frame, drag;
	float xPos2, xPos1;
	NSLog(@"beatDur %f\n", bpfDuration);
	NWStaff *nextStaff;
	if (NSIntersectsRect(imageBounds,updateRect)) {
		if (!lost) {
			if (![lockButton superview]) [self attachButton];
			if (bpfIsSplit) {
				NSLog(@"THE BPF IS SPLIT  %f\n", bpfHeight);
				xPos2 = [staffAssoc x2];  // this should really be the last barline....
				frame = NSMakeRect(x1, y1, xPos2 - x1, bpfHeight);
				if (shouldPlayBPF) [lightGreenColor set];
				else [lightColor set];
				NSRectFillUsingOperation(frame, NSCompositePlusDarker);
				[[NSColor blackColor] set];
				NSFrameRect(frame);
				if (shouldPlayBPF) [[NSColor greenColor] set];
				else [[NSColor blueColor] set];
				nextStaff = [score findStaffOfMeasure:measureNum2 :[staffAssoc gStaffNum]];
				xPos1 = [nextStaff x1];
				frame = NSMakeRect(xPos1, [nextStaff y1] + (steps * [nextStaff staffSpace]), x2 - xPos1, bpfHeight);
				if (shouldPlayBPF) [lightGreenColor set];
				else [lightColor set];
				NSRectFillUsingOperation(frame, NSCompositePlusDarker);
				[[NSColor blackColor] set];
				NSFrameRect(frame);
			}
			else {
				frame = NSMakeRect(x1, y1, x2 - x1, bpfHeight);
//				frame = bounds;
				if (shouldPlayBPF) [lightGreenColor set];
				else [lightColor set];
				NSRectFillUsingOperation(frame, NSCompositePlusDarker);
				if (shouldPlayBPF) [[NSColor greenColor] set];
				else [[NSColor blueColor] set];
				drag = NSMakeRect(NSMaxX(frame) - BPF_DRAG_WIDTH, frame.origin.y, BPF_DRAG_WIDTH, frame.size.height); 
				NSRectFill(drag);
				[[NSColor blackColor] set];
				NSFrameRect(frame);
				frame.size.width -= BPF_DRAG_WIDTH;
				if (title) {
					PSDrawTitle(bounds.origin.x, NSMinY(bounds)-BPF_FONT_SIZE, NSMaxX(bounds), pointSize, title, beatPos);
				}
				PSDrawBpfID(frame, pointSize, bpfID);
				frame = NSInsetRect(frame, 2.0, 2.0);
				[[NSColor blackColor] set];
				[self drawBPFInFrame:frame];
				[[NSColor blackColor] set];
				if ([score cPOn]) [self drawCP];
				[lockButton display];
			}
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
	NSRect bRect = NSMakeRect(bounds.origin.x , NSMaxY(bounds), LOCK_WIDTH, LOCK_HEIGHT);
    lockButton = [[MiniLockButton allocWithZone:[self zone]] initWithFrame:bRect];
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
	[lockButton setButtonType: NSToggleButton];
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
- (void)adjustFrameToNextSystem:(int)mNum :(int)vNum :(NSRect *)frame
{
	
}
- (void)drawBPFInFrame:(NSRect)frame
{
	BreakPoint *bp;
	NSRect gapRect;
	int i, whichGap;
	float adjustedWidth, currentXStart;
	float width = frame.size.width;
	float height = frame.size.height;
	float xStart = frame.origin.x;
	float yStart = frame.origin.y;
	float xPos, yPos, toX, toY,diff;
	float startGap = MAX_GAP_WIDTH;
	float endGap = MAX_GAP_WIDTH;
	NSEnumerator *enum1 = [bpfArray objectEnumerator];
	adjustedWidth = width;
	currentXStart = xStart;
	if (numGaps) {
		[gapColor set];
		for (i = 0; i < numGaps; ++i) {
			gapRect = NSMakeRect(bpfGapList[i].indentStart, frame.origin.y-1.0, bpfGapList[i].indentWidth,frame.size.height+2.0);
			NSRectFillUsingOperation(gapRect, NSCompositeXOR);
			adjustedWidth -= bpfGapList[i].indentWidth;
		}
	}
	whichGap = 0;
	if (whichGap < numGaps) {
		startGap = bpfGapList[whichGap].indentStart;
		endGap = startGap + bpfGapList[whichGap].indentWidth;
		whichGap++;
	}
	if ([bpfArray count]) {
		[[NSColor redColor] set];
		bp = [enum1 nextObject];
		xPos = (([bp getX] / domain) * adjustedWidth) + currentXStart;
		yPos = ((([bp getY] - rangeOffset) / range) * height) + yStart;
		while ((bp = [enum1 nextObject])) { 
			toX = (([bp getX] / domain) * adjustedWidth) + currentXStart;	
			toY = ((([bp getY] - rangeOffset) / range) * height) + yStart;
			if (toX > startGap) {
				diff = toX - startGap;
				currentXStart += (endGap - startGap);
				toX = endGap;
				[[NSColor blackColor] set];
				drawLineWithWidth(xPos, yPos, toX, yPos, LWIDTH);
				[[NSColor redColor] set];
				xPos = toX;
				toX += diff;
				if (whichGap < numGaps) {
					startGap = bpfGapList[whichGap].indentStart;
					endGap = startGap + bpfGapList[whichGap].indentWidth;
					whichGap++;
				}
				else startGap = MAX_GAP_WIDTH;
			}
			drawLineWithWidth(xPos, yPos, toX, toY, LWIDTH);
			xPos = toX;
			yPos = toY;
		}		
	}
	currentXStart = xStart;
	whichGap = 0;
	if (whichGap < numGaps) {
		startGap = bpfGapList[whichGap].indentStart;
		endGap = startGap + bpfGapList[whichGap].indentWidth;
		whichGap++;
	}
	if ([bpf2Array count]) {
		enum1 = [bpf2Array objectEnumerator];
		[[NSColor blueColor] set];
		bp = [enum1 nextObject];
		xPos = (([bp getX] / domain) * adjustedWidth) + currentXStart;
		yPos = ((([bp getY] - rangeOffset) / range) * height) + yStart;
		while ((bp = [enum1 nextObject])) { 
			toX = (([bp getX] / domain) * adjustedWidth) + currentXStart;	
			toY = ((([bp getY] - rangeOffset) / range) * height) + yStart;
			if (toX > startGap) {
				diff = toX - startGap;
				currentXStart += (endGap - startGap);
				toX = endGap;
				[[NSColor blackColor] set];
				drawLineWithWidth(xPos, yPos, toX, yPos, LWIDTH);
				[[NSColor blueColor] set];
				xPos = toX;
				toX += diff;
				if (whichGap < numGaps) {
					startGap = bpfGapList[whichGap].indentStart;
					endGap = startGap + bpfGapList[whichGap].indentWidth;
					whichGap++;
				}
				else startGap = MAX_GAP_WIDTH;
			}
			drawLineWithWidth(xPos, yPos, toX, toY, LWIDTH);
			xPos = toX;
			yPos = toY;
		}		
	}
	currentXStart = xStart;
	whichGap = 0;
	if (whichGap < numGaps) {
		startGap = bpfGapList[whichGap].indentStart;
		endGap = startGap + bpfGapList[whichGap].indentWidth;
		whichGap++;
	}
	if ([bpf3Array count]) {
		enum1 = [bpf3Array objectEnumerator];
		[[NSColor greenColor] set];
		bp = [enum1 nextObject];
		xPos = (([bp getX] / domain) * adjustedWidth) + currentXStart;
		yPos = ((([bp getY] - rangeOffset) / range) * height) + yStart;
		while ((bp = [enum1 nextObject])) { 
			toX = (([bp getX] / domain) * adjustedWidth) + currentXStart;	
			toY = ((([bp getY] - rangeOffset) / range) * height) + yStart;
			if (toX > startGap) {
				diff = toX - startGap;
				currentXStart += (endGap - startGap);
				toX = endGap;
				[[NSColor blackColor] set];
				drawLineWithWidth(xPos, yPos, toX, yPos, LWIDTH);
				[[NSColor greenColor] set];
				xPos = toX;
				toX += diff;
				if (whichGap < numGaps) {
					startGap = bpfGapList[whichGap].indentStart;
					endGap = startGap + bpfGapList[whichGap].indentWidth;
					whichGap++;
				}
				else startGap = MAX_GAP_WIDTH;
			}
			drawLineWithWidth(xPos, yPos, toX, toY, LWIDTH);
			xPos = toX;
			yPos = toY;
		}		
	}
	currentXStart = xStart;
	whichGap = 0;
	if (whichGap < numGaps) {
		startGap = bpfGapList[whichGap].indentStart;
		endGap = startGap + bpfGapList[whichGap].indentWidth;
		whichGap++;
	}
	if ([bpf4Array count]) {
		enum1 = [bpf4Array objectEnumerator];
		[[NSColor yellowColor] set];
		bp = [enum1 nextObject];
		xPos = (([bp getX] / domain) * adjustedWidth) + currentXStart;
		yPos = ((([bp getY] - rangeOffset) / range) * height) + yStart;
		while ((bp = [enum1 nextObject])) { 
			toX = (([bp getX] / domain) * adjustedWidth) + currentXStart;	
			toY = ((([bp getY] - rangeOffset) / range) * height) + yStart;
			if (toX > startGap) {
				diff = toX - startGap;
				currentXStart += (endGap - startGap);
				toX = endGap;
				[[NSColor blackColor] set];
				drawLineWithWidth(xPos, yPos, toX, yPos, LWIDTH);
				[[NSColor yellowColor] set];
				xPos = toX;
				toX += diff;
				if (whichGap < numGaps) {
					startGap = bpfGapList[whichGap].indentStart;
					endGap = startGap + bpfGapList[whichGap].indentWidth;
					whichGap++;
				}
				else startGap = MAX_GAP_WIDTH;
			}
			drawLineWithWidth(xPos, yPos, toX, toY, LWIDTH);
			xPos = toX;
			yPos = toY;
		}		
	}	
	[self drawMarkers:frame];
}
/*******************************/
- (int)numLayers
{
	if ([bpf4Array count]) return 4;
	else if ([bpf3Array count]) return 3;
	else if ([bpf2Array count]) return 2;
	else return 1;
}
/*******************************/
#define TEXT_OFF 3.0
#define TEXT_OFF2 5.0
#define TEXT_SIZE 8.0
#define CHAR_WIDTH 2.0
- (void)drawMarkers:(NSRect)frame
{
	KHMarker *mark;
	float xPos = 0.0;
	float yBot = frame.origin.y;
	float yTop = NSMaxY(frame);
	float width = frame.size.width;
	float xStart = frame.origin.x;
 	NSEnumerator *enum1;;
	[[NSColor blackColor] set];
	if ([markerArray count]) {
		enum1 = [markerArray objectEnumerator];
		while ((mark = [enum1 nextObject])) {
			xPos = (([mark startPos] / domain) * width) + xStart;
			drawLineWithWidth(xPos, yBot, xPos, yTop, 0.5);
			PSFillOval(xPos-OVAL_HWIDTH, yBot - OVAL_HWIDTH, OVAL_WIDTH, OVAL_WIDTH);
			if ([mark markerName]) {
				placeColouredStringAt([mark markerName], xPos - ([[mark markerName] length] * CHAR_WIDTH), yTop + TEXT_OFF, [NSFont fontWithName:@"Helvetica" size:TEXT_SIZE], [NSColor redColor]);

			}
		}
	}
	
	[[NSColor blackColor] set];
}
/*******************************/
- (void)displayBeatPos:(float)originX :(float)originY
{
    float convBeat = roundThree(beatPos);
    PSMaxBeat(originX, originY, convBeat, pointSize * BEAT_TEXT_SIZE);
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
	[self calcBeatInsets];
}
/*******************************/
- (void)calcValuesInMove
{
    [self calcOffsets];
}
/*******************************/
- (void)calcBeatInsets
{
	MSpine *spine;
	float insetStart = 0.0;
	float insetWidth = 0.0;
	int mNum = measureNum;
	numGaps = 0;
	if (mNum != measureNum2) {
		mNum++;
		while (mNum <= measureNum2) {
			spine = [score spineFromMeasure:mNum];
			insetStart = [spine startMeasure];
			insetWidth = [spine firstBeatPos];
			bpfGapList[numGaps].indentStart = insetStart;
			bpfGapList[numGaps].indentWidth = insetWidth;
			numGaps++;
			mNum++;
		}
		if ([score findSystemFromMeasure:measureNum] != [score findSystemFromMeasure:measureNum2]) bpfIsSplit = YES;
		else bpfIsSplit = NO;
	}
}
/*******************************/
- (void)calcOffsets
{
    [self setCoordsFromBounds];
//    [score checkInSameMeasure:self];	
    beatPos = [score getBeatPosFromX:x1 inMeasure:measureNum];
    [self countSteps];
	[self calcOffsets2];
	[self calcBeatInsets];
	[self getExtendedEraseRect];
}
/*******************************/
- (void)calcOffsets2
{
	measureNum2 = [score findMeasureFromCoords:x2 :y2];
    beatPos2 = [score getBeatPosFromX:x2 inMeasure:measureNum2];
    [self countSteps2];
	bpfHeight = (steps2 - steps) * [staffAssoc staffSpace];
	[self calcBeatInsets];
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
- (NSRect)bounds
{
    return bounds;
}
/*******************************/
- (void)sety1:(float)y1Pos
{
    y1 = y1Pos;
    bounds.origin.y = y1Pos;
	[lockButton setFrameOrigin:NSMakePoint(bounds.origin.x, NSMaxY(bounds) )];
	[lockButton setButtonRect];
}
/*******************************/
- (void)setx1:(float)x1Pos
{
    x1 = x1Pos;
    bounds.origin.x = x1Pos;
	[lockButton setFrameOrigin:NSMakePoint(bounds.origin.x, NSMaxY(bounds) )];
	[lockButton setButtonRect];
}
/*******************************/
- (void)sety2:(float)y2Pos
{
    float height = y2Pos - y1;
    if (height < BPF_MIN){
        height = BPF_MIN;
        y2 = y1 + BPF_MIN;
    }
    y2 = y2Pos;
	bpfHeight = height;
    bounds.size.height = height;
	[lockButton setFrameOrigin:NSMakePoint(bounds.origin.x, NSMaxY(bounds))];
	[lockButton setButtonRect];
}
/*******************************/
- (void)setx2:(float)x2Pos
{
    float width = x2Pos - x1;
    if (width < BPF_MIN){
        width = BPF_MIN;
        x2 = x1 + BPF_MIN;
    }
    else x2 = x2Pos;
    bounds.size.width = width; // change original size now????
	[lockButton setFrameOrigin:NSMakePoint(bounds.origin.x, NSMaxY(bounds))];
	[lockButton setButtonRect];
	
}
/*******************************/
- (void)setCoordsFromBounds
{
    x1 = bounds.origin.x;
    y1 = bounds.origin.y;
    x2 = NSMaxX(bounds);
    y2 = NSMaxY(bounds);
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
	[self calcBeatInsets];
    [self getExtendedEraseRect];
}
/*******************************/
- (void)setX2FromBeatPos
{
    MSpine *spine2 = [score spineFromMeasure:measureNum2];
	[self setx2:[spine2 getBeatPos:[self beatPos2]] + [staffAssoc x1]];
//    [score checkSecondPoint:self];
	[self calcBeatInsets];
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
    y2 = y1 + bounds.size.height;
}
/*******************************/
- (void)setX2FromWidth
{
    x2 = x1 + bounds.size.width;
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
	if (path) [path release];
	path = [[NSString stringWithString:oldPath] retain];
}
/*******************************/
- (void)setBPFTitle:(NSString *)oldTitle
{
	if (title) [title release];
	title = [[NSString stringWithString:oldTitle] retain];
}
/*******************************/
- (void)setBounds:(NSRect)aRect
{
    bounds = aRect;
    x1 = bounds.origin.x;
    y1 = bounds.origin.y;
    x2 = NSMaxX(bounds);
    y2 = NSMaxY(bounds);
	bpfHeight = aRect.size.height;
}
/*******************************/
- (NSRect)getEraseRect
{
    NSRect theRect = NSMakeRect(bounds.origin.x, bounds.origin.y - BPF_FONT_SIZE, 
								bounds.size.width, bounds.size.height+(BPF_FONT_SIZE * 2));
	return NSInsetRect(theRect, -4.0, -4.0);
}
/*******************************/
- (void)buildQList:(NSMutableString *)stream
{
}
/*******************************/
- (void)writeNWImage
{
}
/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	[super encodeWithCoder:aCoder];
	[aCoder encodeObject:path];
	[aCoder encodeRect:bounds];
	[aCoder encodeValuesOfObjCTypes:"ccff", &isHidden, &lost, &domain, &range];
	[aCoder encodeObject:bpfArray];
	[aCoder encodeObject:title];
	[aCoder encodeValuesOfObjCTypes:"cf", &isLocked, &rangeOffset];
	[aCoder encodeObject:markerArray];
	[aCoder encodeObject:bpf2Array];
	[aCoder encodeObject:bpf3Array];
	[aCoder encodeObject:bpf4Array];
	[aCoder encodeValuesOfObjCTypes:"i", &bpfID];
	[aCoder encodeValuesOfObjCTypes:"cc", &shouldPlayBPF, &shouldPlayMarkers];
	[aCoder encodeValuesOfObjCTypes:"cff", &bpfIsSplit, &bpfHeight, &bpfDuration];
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int activity = [[NSApp delegate] activity];
    int rVersion = [[NSApp delegate] readVersion];
    [super initWithCoder:aDecoder];
    path = [[aDecoder decodeObject] retain];
    bounds = [aDecoder decodeRect];
    [aDecoder decodeValuesOfObjCTypes:"ccff", &isHidden, &lost, &domain, &range];	
	bpfArray = [[aDecoder decodeObject] retain];
    title = [[aDecoder decodeObject] retain];
	if (activity == OPENING_FILE && rVersion < 252) {
		isLocked = NO;	
		rangeOffset = 0.0;
	}
	else [aDecoder decodeValuesOfObjCTypes:"cf", &isLocked, &rangeOffset];
	if (activity == OPENING_FILE && rVersion < 254) {
		// it should already be initialized...
	}
	else markerArray = [[aDecoder decodeObject] retain];	
	if (activity == OPENING_FILE && rVersion < 255) {
		// it should already be initialized...
	}
	else {
		bpf2Array = [[aDecoder decodeObject] retain];
		bpf3Array = [[aDecoder decodeObject] retain];
		bpf4Array = [[aDecoder decodeObject] retain];
	}
	if (activity == OPENING_FILE && rVersion < 264) bpfID = -1;
	else [aDecoder decodeValuesOfObjCTypes:"i", &bpfID];
	if (activity == OPENING_FILE && rVersion < 266) {
		shouldPlayBPF = NO;
		shouldPlayMarkers = NO;
	}
	else [aDecoder decodeValuesOfObjCTypes:"cc", &shouldPlayBPF, &shouldPlayMarkers];
	if (activity == OPENING_FILE && rVersion < 267) {
		bpfIsSplit = NO;
		bpfHeight = BPF_BOX_HEIGHT;
		bpfDuration = -1.0;
	}
	else [aDecoder decodeValuesOfObjCTypes:"cf", &bpfIsSplit, &bpfHeight, &bpfDuration];
	[self initLockButton];
	if (!lightColor) {
		lightColor = [[NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:0.35] retain];
		lightGreenColor = [[NSColor colorWithCalibratedRed:0.50 green:1.0 blue:0.50 alpha:0.35] retain];
		gapColor = [[NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:0.35] retain];
	}
    return self;
}
/*******************************/
- (BOOL)findMissingFile:(NSString *)pathName
{
    NSArray *fNames;
	if (!openReq) {
        openReq = [[NSOpenPanel openPanel] retain];
        [openReq setDirectory:pathName];
    }	
    [openReq setTitle:[NSString stringWithFormat:@"Locate soundfile: %@", [pathName lastPathComponent]]];
    [openReq setAllowsMultipleSelection:NO];
    if ([openReq runModalForDirectory:pathName file:@"" types:[NSSound soundUnfilteredFileTypes]]) {
        fNames = [openReq filenames];
        path = [fNames objectAtIndex:0];
		[path retain];
		return YES;
    }
	return NO;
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
/*******************************/
- (void)copyDataTo:(id)newObj
{
    [super copyDataTo:newObj];
    if (isHidden) [newObj toggleIsHidden];
    [newObj setBounds:bounds];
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
		[bpfArray release];
	}
	bpfArray = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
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
		[bpf2Array release];
	}
	bpf2Array = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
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
		[bpf3Array release];
	}
	bpf3Array = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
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
		[bpf4Array release];
	}
	bpf4Array = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
	enum1 = [oldArray objectEnumerator];
	while ((bp = [enum1 nextObject])) [bpf4Array addObject:[bp copy]];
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
	steps2 = iRound((y2-[staffAssoc y1]) / ([staffAssoc pointSize]/ 8));
}
/*******************************/
- (NSRect)getControlRect1;
{
	NSRect cRect = bounds;
	cRect.size.width -= BPF_DRAG_WIDTH;
    return cRect;
}
/*******************************/
- (NSRect)getControlRect2;
{
	NSRect drag = NSMakeRect(NSMaxX(bounds) - BPF_DRAG_WIDTH, bounds.origin.y, BPF_DRAG_WIDTH, bounds.size.height); 
    return drag;
}
/*******************************/
#define MIN_RESOLUTION ((tempo/60.0) / 20.0)
#define SPEEDLIM ((tempo/60.0) / 30.0)
#define SCHEDULING ((tempo/60.0) / 20.0)
/*******************************/
- (void)scheduleBPFInPlaybackinVoice:(int)vNum :(float)delay :(float)tempo :(float)startBeat withPlayer:(Player *)player
{
	NSString *message;
	NSEnumerator *enum1;
	KHMarker *mark;
	float startPos, endPos, bPos, xVal, scorePos, beatDif, startScorePos ;
	float startX = x1 + 2.0;
	float endX = x2 - (BPF_DRAG_WIDTH + 2.0);
	startPos = [score getBeatPosFromX:startX inMeasure:measureNum];
	endPos = [score getBeatPosFromX:endX inMeasure:measureNum2];
	beatDif = [EDITOR calcDurFrom:measureNum :startPos to:measureNum2 :endPos inScore:score];
	bPos = startPos;
	startScorePos = [EDITOR calcDurFrom:0 :0.0 to:measureNum :bPos inScore:score] - startBeat;
	if ([markerArray count] && shouldPlayMarkers) {
		enum1 = [markerArray objectEnumerator];
		while ((mark = [enum1 nextObject])) {
			xVal = [mark startPos];
			scorePos = startScorePos + ((xVal / domain) * beatDif);
			if ([mark markerName]) 
				message = [NSString stringWithFormat:@"%@ bang", [mark markerName]];
			else message = [NSString stringWithString:@"marker bang"];
			[player addMaxBPF:message inVoice:voiceNum at:scorePos+(delay) - SCHEDULING];
		}
	}
	if ([bpfArray count] && shouldPlayBPF) {
		[self passBPFArray:bpfArray :[NSString stringWithString:title] :startScorePos :beatDif :delay :tempo withPlayer:player];
	}
	if ([bpf2Array count] && shouldPlayBPF) {
		[self passBPFArray:bpf2Array :[NSString stringWithFormat:@"%@_1", title] :startScorePos :beatDif :delay :tempo withPlayer:player];
		
	}
	if ([bpf3Array count] && shouldPlayBPF) {
		[self passBPFArray:bpf3Array :[NSString stringWithFormat:@"%@_2", title] :startScorePos :beatDif :delay :tempo withPlayer:player];
		
	}
	if ([bpf4Array count] && shouldPlayBPF) {
		[self passBPFArray:bpf4Array :[NSString stringWithFormat:@"%@_3", title] :startScorePos :beatDif :delay :tempo withPlayer:player];
		
	}
}	
/*******************************/
- (void)passBPFArray:(NSMutableArray *)bArray :(NSString *)name :(float)startScorePos :(float)beatDif :(float)delay :(float)tempo withPlayer:(Player *)player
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
	message = [NSString stringWithFormat:@"%@ %.3f\n", name, yVal];
	scorePos = startScorePos;
	prevPos = scorePos;
	[player addMaxBPF:message inVoice:voiceNum at:scorePos+delay];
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
					message = [NSString stringWithFormat:@"%@ %.3f\n", name, (prevY + (interpY * (i+1)))];
					[player addMaxBPF:message inVoice:voiceNum at:scorePos+delay];
				}				
			}
			else {
				message = [NSString stringWithFormat:@"%@ %.3f\n", name, yVal];
				[player addMaxBPF:message inVoice:voiceNum at:scorePos+delay];
			}
			prevPos = scorePos;
			prevY = yVal;
		}
	}
	
}
/*******************************/
- (BOOL)findAndAdjustMarker:(NSPoint)mLoc :(NSEvent *)cEvent
{
	KHMarker *mark;
	float xPos;
	float yBot, width, xStart;
	NSRect frame = NSInsetRect(bounds, 2.0, 2.0);
	frame.size.width -= BPF_DRAG_WIDTH;
	yBot = frame.origin.y;
	width = frame.size.width;
	xStart = frame.origin.x;	
	NSRect checkRect;
	NSEnumerator *enum1;
	int index = 0;
	if ([markerArray count]) {
		enum1 = [markerArray objectEnumerator];
		while ((mark = [enum1 nextObject])) {
			xPos = ([mark startPos] / domain * width) + xStart;
			checkRect = NSMakeRect(xPos-OVAL_HWIDTH, yBot-OVAL_HWIDTH, OVAL_WIDTH, OVAL_WIDTH);
			if (NSPointInRect(mLoc, checkRect)) {
				[self adjustTheMarker:mark :index :mLoc :cEvent :xStart :width];
				return YES;
			}
			index++;
		}
	}
	return NO;
}
/*******************************/
- (void)adjustTheMarker:(KHMarker *)mark :(int)index :(NSPoint)mLoc :(NSEvent *)event :(float)xStart :(float)width
{
	BOOL waiting = YES;
	NSPoint nextPos;
    int theMask = (NSLeftMouseDraggedMask | NSLeftMouseUpMask | NSLeftMouseDownMask);
	[[score pageView] lockFocus];
	while (waiting) {
		 event = [[score window] nextEventMatchingMask:theMask];
		 nextPos = [event locationInWindow];
		 nextPos = [[score pageView] convertPoint:nextPos fromView:nil];
		 if (nextPos.x != mLoc.x) {
			 [self adjustMarker:mark at:index from:mLoc.x to:nextPos.x using:xStart :width];
			 [score doCache:[self getEraseRect]];
			 mLoc = nextPos;
		}
		waiting = ([event type] != NSLeftMouseUp);
	 }
	[[score pageView] unlockFocus];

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
}
/*******************************/
- (float)calcBeatDuration
{
	float startX = x1 + 2.0;
//	float endX = x2 - (BPF_DRAG_WIDTH + 2.0);
	float endX = x2 - (BPF_DRAG_WIDTH + 2.0);
	float startPos = [score getBeatPosFromX:startX inMeasure:measureNum];
	float endPos = [score getBeatPosFromX:endX inMeasure:measureNum2];
	return [EDITOR calcDurFrom:measureNum :startPos to:measureNum2 :endPos inScore:score];
}
/*******************************/
- (void)linkObjects:(ScoreView *)theScore
{
	score = theScore;
	if (bpfID == -1) bpfID = [score nextID];
	[self attachButton];
	[self calcBeatInsets];
	if (bpfDuration = -1.0) bpfDuration = [self calcBeatDuration];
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
		[markerArray release];
	}
	markerArray = [[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8];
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
- (BOOL)bpfIsSplit { return bpfIsSplit; }
- (void)setBPFIsSplit:(BOOL)yesOrNo { bpfIsSplit = yesOrNo; }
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
    {
        [super dealloc]; 
		[path release];
		[lockButton release];	
		return;
    };
}
/*******************************/
@end