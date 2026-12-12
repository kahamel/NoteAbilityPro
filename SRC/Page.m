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
#import "buttonDefs.h"
#import "NWNoteWriterStaff.h"
/*********************************************************************/
@implementation Page
/*********************************************************************/

- (id)init
{
    self = [super init];
    if (self) {
        systemList = [[NSMutableArray alloc] initWithCapacity:4];
        pageHeight = INCH * 11;
        pageWidth = INCH * 8.5;
        leftMargin = INCH * .75;
        rightMargin = INCH * 8;
        topMargin = INCH * 10;
        bottomMargin = INCH;
        nwStaffList = [[NSMutableArray alloc] initWithCapacity:4];
        cursorPos = 120.0;
    }
    return self;
}
/*********************************************************************/
/*
 int *ptr;
 ptr = malloc(10 * sizeof (*ptr)); // Without a cast
 ptr = (int*)malloc(10 * sizeof (int)); // With a cast
 */
//id fastAccessArray[6][15];   
/*********************************************************************/
- (void)buildFastAccess 
{
}
- (void)clearFastAccess 
{
}

/*** ALSO SET UP FORMAT BUTTONS ON PAGE (AT MARGIN LOCATIONS) ***/
/*********************************/
- (void)setMargins:(float)tM :(float)bM :(float)lM :(float)rM
{
    topMargin = tM;
    bottomMargin = bM;
    rightMargin = rM;
    leftMargin = lM;
}
/*********************************/
- (void)createPageNumber
{
    pNumber = [[PageNumber alloc] init];
    [pNumber setNAScore:score];
    [pNumber setThePage:self];
    [pNumber setPageNumberData
                :(int)[[[score controller] pNumLocOutlet] selectedTag]
                              :(int)[[[score controller] pNumCornerOutlet] selectedTag]
                              :[[score controller] pNumX]
                              :[[score controller] pNumY]];
}
/*********************************/
- (PageNumber *)pNumber
{
    return pNumber;
}
/*********************************/
- (void)createPageButtons:(id)theView
{
    NSRect bRect;
    bRect = NSMakeRect(pageWidth - SYSBUTTONV_WIDTH, topMargin -
                       SYSBUTTONV_HALFHEIGHT, SYSBUTTONV_WIDTH, SYSBUTTONV_HEIGHT);
    pageButtonT = [[PageButtonV alloc] initFrame:bRect title:@"" tag:0 enabled:YES]; // THESE WERE CHANGED
    [theView addSubview:pageButtonT];
    [pageButtonT setContinuous:NO];
    [pageButtonT setTransparent:YES];
    [pageButtonT setButtonRect];
    [pageButtonT setPage:self];
    bRect = NSMakeRect(pageWidth - SYSBUTTONV_WIDTH, bottomMargin - SYSBUTTONV_HALFHEIGHT, SYSBUTTONV_WIDTH, SYSBUTTONV_HEIGHT);
    pageButtonB = [[PageButtonV alloc] initFrame:bRect title:@"" tag:0  enabled:YES];
    [theView addSubview:pageButtonB];
    [pageButtonB setContinuous:NO];
    [pageButtonB setTransparent:YES];
    [pageButtonB setButtonRect];
    [pageButtonB setPage:self];
    bRect = NSMakeRect(leftMargin - SYSBUTTONH_HALFWIDTH, pageHeight - SYSBUTTONH_HEIGHT, SYSBUTTONH_WIDTH, SYSBUTTONH_HEIGHT);
    pageButtonL = [[PageButtonH alloc] initFrame:bRect title:@"" tag:0 enabled:YES];
    [theView addSubview:pageButtonL];
    [pageButtonL setContinuous:NO];
    [pageButtonL setTransparent:YES];
    [pageButtonL setButtonRect];
    [pageButtonL setPage:self];
    bRect = NSMakeRect(rightMargin - SYSBUTTONH_HALFWIDTH, pageHeight - SYSBUTTONH_HEIGHT, SYSBUTTONH_WIDTH, SYSBUTTONH_HEIGHT);
    pageButtonR = [[PageButtonH alloc] initFrame:bRect title:@"" tag:0 enabled:YES];
    [theView addSubview:pageButtonR];
    [pageButtonR setContinuous:NO];
    [pageButtonR setTransparent:YES];
    [pageButtonR setButtonRect];
    [pageButtonR setPage:self];
}
/*********************************/
- (void)setSize:(float)width :(float)height
{
    pageHeight = height;
    pageWidth = width;
}
/*********************************/
- (void)newSize:(float)width :(float)height
{
    float topInset = pageHeight - topMargin;
    float rightInset = pageWidth - rightMargin;
    pageWidth = width;
    pageHeight = height;
    [self doTopMargin:height - topInset];
    [self doRightMargin:width - rightInset];
    [pageButtonT moveButton:pageWidth - SYSBUTTONV_WIDTH
                                         :topMargin - SYSBUTTONV_HALFHEIGHT];
    [pageButtonB moveButton:pageWidth - SYSBUTTONV_WIDTH
                                         :bottomMargin - SYSBUTTONV_HALFHEIGHT];
    [pageButtonR moveButton:rightMargin - SYSBUTTONH_HALFWIDTH
                                         :pageHeight - SYSBUTTONH_HEIGHT];
    [pageButtonL moveButton:leftMargin - SYSBUTTONH_HALFWIDTH
                                         :pageHeight - SYSBUTTONH_HEIGHT];
}
/*********************************/
- (void)adjustMarginH:(SystemButton *)button
{
    if (button == pageButtonR) [self adjustRightMargin];
    else if (button == pageButtonL) [self adjustLeftMargin];
}
/*********************************/
- (void)adjustRightMargin
{
    NSEvent *theEvent = [NSApp currentEvent];
    if ([theEvent modifierFlags] & NSEventModifierFlagOption) {
        [score adjustRightMarginsFromPage:pageNumber :[pageButtonR xPos]];
    }
    else [self doRightMargin:[pageButtonR xPos]];
    
    if ([score multiPageDisplay]) {
        [[score pageView] setNeedsDisplay:YES];
    
    }
    else {
        [score clearCache];
        [score flushCache];
    }
}
/*********************************/
- (void)doRightMargin:(float)newRight
{
    NSEnumerator *enum1 = [systemList objectEnumerator];
    id system;
    rightMargin = newRight;
    [pageButtonR setXPos:newRight];
    while ((system = [enum1 nextObject])) {
        [system setSysRightMargin:rightMargin];
    }
    if ([score multiPageDisplay]) {
        [[score pageView] setNeedsDisplay:YES];
    
    }
    else {
        [score clearCache];
        [score flushCache];
    }

}
/*********************************/
- (void)doRightMarginNoRedraw:(float)newRight
{
    rightMargin = newRight;
    [pageButtonR setXPos:newRight];
    for (id system in systemList) {
        [system setSysRightMargin:rightMargin];
    }
}
/*********************************/
- (void)adjustLeftMargin
{
    NSEvent *theEvent = [NSApp currentEvent];
    if ([theEvent modifierFlags] & NSEventModifierFlagOption) {
        [score adjustLeftMarginsFromPage:pageNumber :[pageButtonL xPos]];
    }
    else [self doLeftMargin:[pageButtonL xPos]];
}
/*********************************/
- (void)doLeftMarginNoRedraw:(float)newLeft
{
    leftMargin = newLeft;
    [pageButtonL setXPos:newLeft];
    for (id system in systemList) {
        [system setSysLeftMargin:leftMargin];
    }
    
}
/*********************************/
- (void)doLeftMargin:(float)newLeft
{
    leftMargin = newLeft;
    [pageButtonL setXPos:newLeft];
    for (id system in systemList) {
        [system setSysLeftMargin:leftMargin];
    }
    if ([score multiPageDisplay]) {
        [[score pageView] setNeedsDisplay:YES];
    
    }
    else {
        [score clearCache];
        [score flushCache];
    }

}
/*********************************/
- (void)adjustMarginV:(SystemButton *)button
{
    if (button == pageButtonT) [self adjustTopMargin];
    else if (button == pageButtonB) [self adjustBottomMargin];
}
/*********************************/
- (void)adjustBottomMargin
{
    NSEvent *theEvent = [NSApp currentEvent];
    if ([theEvent modifierFlags] & NSEventModifierFlagOption) {
        [score adjustBottomMarginsFromPage:pageNumber :[pageButtonB yPos]];
    }
    else [self doBottomMargin:[pageButtonB yPos]];
}
/*********************************/
- (void)doBottomMargin:(float)newBottom
{
    if (newBottom < 0.0) newBottom = 0.0;
    [pageButtonB setYPos:newBottom];
    bottomMargin = newBottom;
    [self centreSystems];
	[score quickSmartSlurCheck];
    if ([score multiPageDisplay]) {
        [[score pageView] setNeedsDisplay:YES];
    }
    else {
        [score clearCache];
        [score flushCache];
    }
}
/*********************************/
- (void)doBottomMarginNoRedraw:(float)newBottom
{
    if (newBottom < 0.0) newBottom = 0.0;
    [pageButtonB setYPos:newBottom];
    bottomMargin = newBottom;
    [self centreSystems];
	[score quickSmartSlurCheck];
}
/*********************************/
- (void)doTopMarginNoRedraw:(float)newTop
{
	[pageButtonT setYPos:newTop];
	topMargin = newTop;
	[self centreSystems];
	[score quickSmartSlurCheck];
}
/*********************************/
- (void)adjustTopMargin
{
    NSEvent *theEvent = [NSApp currentEvent];

    if ([theEvent modifierFlags] & NSEventModifierFlagOption) {
        [score adjustTopMarginsFromPage:pageNumber :[pageButtonT yPos]];
    }
    else [self doTopMargin:[pageButtonT yPos]];
}
/*********************************/
- (void)doTopMargin:(float)newTop
{
    [pageButtonT setYPos:newTop];
    topMargin = newTop;
    [self centreSystems];
	[score quickSmartSlurCheck];
    if ([score multiPageDisplay]) {
        [[score pageView] setNeedsDisplay:YES];
    }
    else {
        [score clearCache];
        [score flushCache];
    }
}
/*********************************/
- (NWStaff *)staffFromMeasure:(int)measure num:(int)sNum
{
    int fMeasure;
    for (id system in systemList) {
        fMeasure = [system firstMeasure];
        if ((measure >= fMeasure) &&
            (measure <= [system lastMeasure])) {
            if (sNum > [[system staffList] count])
                return nil;
            else return [[system staffList] objectAtIndex:sNum];
        }
    }
    return nil;
}
/*********************************/
- (NWStaff *)gStaffFromMeasure:(int)measure num:(int)gNum
{
    NWStaff *staff;
    int fMeasure;
    for (id system in systemList) {
        fMeasure = [system firstMeasure];
        if ((measure >= fMeasure) &&
            (measure <= [system lastMeasure])) {
                staff = [system getGlobalStaff:gNum];
                return staff;
            }
    }
    return nil;
}
/*********************************/
-(int)numStavesFromMeasure:(int)measure
{
    id system;
    NSEnumerator *enum1 = [systemList objectEnumerator];
    int fMeasure;
    while ((system = [enum1 nextObject])) {
        fMeasure = [system firstMeasure];
        if ((measure >= fMeasure) &&
            (measure <= [system lastMeasure]))
            return (int)[[system staffList] count];
    }
    return 0;
}
/*********************************/
- (NWStaff *)bottomStaffFromMeasure:(int)measure
{
    id system;
    NSEnumerator *enum1 = [systemList objectEnumerator];
    int fMeasure;
    while ((system = [enum1 nextObject])) {
        fMeasure = [system firstMeasure];
        if ((measure >= fMeasure) &&
            (measure <= [system lastMeasure]))
            return [system bottomStaff];
    }
    return nil;
}
/*********************************/
- (System *)systemFromMeasure:(int)measure
{
    id system;
    NSEnumerator *enum1 = [systemList objectEnumerator];
    int fMeasure;
    while ((system = [enum1 nextObject])) {
        fMeasure = [system firstMeasure];
        if ((measure >= fMeasure) &&
            (measure <= [system lastMeasure]))
            return system;
    }
    return nil;
}
/*********************************/
- (int)findMeasureFromSpine:(MSpine *)mSpine
{
    int fMeasure, count;
    MSpine *theSpine;
    NSEnumerator *enum2;
    NSEnumerator *enum1 = [systemList objectEnumerator];
    System *theSystem;
    while ((theSystem = [enum1 nextObject])) {
        fMeasure = [theSystem firstMeasure];
        enum2 = [[theSystem systemSpine] objectEnumerator];
        count = 0;
        while ((theSpine = [enum2 nextObject])) {
            if (mSpine == theSpine) return (fMeasure + count);
            count++;
        }
    }
    return 0;
}
/*********************************/
- (BOOL)firstInSystem:(int)mNum
{
    NSEnumerator *enum1 = [systemList objectEnumerator];
    System *system;
    while ((system = [enum1 nextObject])) {
        if ([system firstMeasure] == mNum) return YES;
        else if ([system firstMeasure] > mNum) return NO;
    }
    return NO;
}
/*********************************/
- (BOOL)lastInSystem:(int)mNum
{
    NSEnumerator *enum1 = [systemList objectEnumerator];
    System *system;
    while ((system = [enum1 nextObject])) {
        if ([system lastMeasure] == mNum) return YES;
        else if ([system lastMeasure] > mNum) return NO;
    }
    return NO;
}
/*********************************/
- (MSpine *)getMSpine:(int)measure
{
    NSEnumerator *enum1 = [systemList objectEnumerator];
    System *system;
    int fMeasure;
    
     while ((system = [enum1 nextObject])) {
        fMeasure = [system firstMeasure];
//      NSLog(@"searching for %d start %d end %d",  measure, fMeasure, [system lastMeasure] );
        if ((measure >= fMeasure) &&
            (measure <= [system lastMeasure])) {
            return( [[system systemSpine] objectAtIndex:(measure-fMeasure)]);
        }
    }
    return nil;
}
/*********************************/
- (void)insertSystemAfter:(System *)whichSystem :(int)numMeasures
{
    System *newSystem;
	float yPos;
	int mCounter;
//	MSpine *spine;
	PageView *pView;
	setupBlock *cBlock;
	NSInteger index = [systemList indexOfObject:whichSystem];
	if (index != NSNotFound) {
		pView = [[score pageViewList] objectAtIndex:pageNumber];
		newSystem = [[System alloc] init];
		[systemList insertObject:newSystem atIndex:index+1];
		[newSystem initSystemSpine:numMeasures inScore:score];
		yPos = [[whichSystem bottomStaff] bottomLine];
		mCounter = [whichSystem lastMeasure] + 1;
		[score updateCBlockFrom:[whichSystem lastMeasure]];
		cBlock = [score getCBlock];
		[score buildStaves:&yPos :(int)mCounter inSystem:newSystem onPage:self];
		[newSystem setFirstMeasure:mCounter];
		[newSystem setMInSystem:numMeasures];
		[newSystem buildSystemSpine:cBlock->numBeats:cBlock->typeBeats :cBlock->barlineType:pView];
		[newSystem createBrace:[score defaultBraceType]];
		[score buildExistingKeySigInMeasure:[newSystem firstMeasure]];		  
	}
}
/***************************/
- (void)insertSystemAtTop:(int)numMeasures
{
    System *newSystem;
	float yPos;
	System *whichSystem = [systemList objectAtIndex:0];
	int mNum = [whichSystem firstMeasure];
	int mCounter;
	PageView *pView = [[score pageViewList] objectAtIndex:pageNumber];
	setupBlock *cBlock;
	newSystem = [[System alloc] init];
	[systemList insertObject:newSystem atIndex:0];
	[newSystem initSystemSpine:numMeasures inScore:score];
	yPos = [[whichSystem topStaff] bottomLine];
	mCounter = mNum;
	[score updateCBlockFrom:[whichSystem firstMeasure]];
	cBlock = [score getCBlock];
	[score buildStaves:&yPos :(int)mCounter inSystem:newSystem onPage:self];
	[newSystem setFirstMeasure:mCounter];
	[newSystem setMInSystem:numMeasures];
	[newSystem buildSystemSpine:cBlock->numBeats:cBlock->typeBeats :cBlock->barlineType:pView];
	[newSystem createBrace:[score defaultBraceType]];
	[whichSystem setFirstMeasure:mNum + numMeasures];
	[whichSystem resetMeasures];
	[score buildExistingKeySigInMeasure:[newSystem firstMeasure]];		  
}
/*********************************/
- (void)addSystem
{
    System *newSystem = [[System alloc] init];
    [systemList addObject:newSystem];
}
/*********************************/
- (void)addStaffToSystem:(NWStaff *)theStaff
{
    [[systemList lastObject] addThisStaff:theStaff];
}
/*********************************/
- (void)addClefToSystem:(NWClef *)theClef
{
    [[systemList lastObject] addClef:theClef];
}
/*********************************/
- (void)setFirstMeasure:(int)measure
{
    firstMeasure = measure;
}
/*********************************/
- (void)setLastMeasure:(int)measure
{
    lastMeasure = measure;
}
/*********************************/
- (int)firstMeasure
{
    return firstMeasure;
}
/*********************************/
- (int)totalMeasures { return lastMeasure - firstMeasure + 1; }
/*********************************/
- (int)lastMeasure
{
    return lastMeasure;
}
/*********************************/
- (void)setStartMeasure:(int)measure
{
    [[systemList lastObject] setFirstMeasure:measure];
}
/*********************************/
- (void)setMeasuresPer:(int)measures
{
    [[systemList lastObject] setMInSystem:measures];
}
/*********************************/
- (NSMutableArray *)systemList
{
    return systemList;
}
/*********************************/
- (void)drawScoreDurations
{
    NSEnumerator *enum1 = [systemList objectEnumerator];
    System *system;
	MeasureInfo *mInfo;
	int i;
	int sd = [PREFS showScoreDuration];
	if ([score shouldDrawButtons]) {
        if (sd == 1) {
            while ((system = [enum1 nextObject])) {
                mInfo = [[score mInfoList] objectAtIndex:[system lastMeasure]];
                [mInfo drawScoreDuration];
            }
        }
        else if (sd == 2) {
            while ((system = [enum1 nextObject])) {
                for (i = [system firstMeasure]; i <= [system lastMeasure]; ++i) {
                    mInfo = [[score mInfoList] objectAtIndex:i];
                    [mInfo drawScoreDuration];
                }
            }
        }
    }
}
/*********************************/
- (void)resetMeasureRects
{
    register int i;
    NSEnumerator *enum1 = [systemList objectEnumerator];
    System *system;
    for (i = firstMeasure; i <= lastMeasure; i++) {
        [[[score mInfoList] objectAtIndex:i] setMeasureRect];
    }
    while ((system = [enum1 nextObject])) {
        [system calcSystemRect];
    }
}
/*********************************/
/*********************************/
- (void)drawSystemStructure
{
    NSEnumerator *enumerator = [systemList objectEnumerator];
	NSEnumerator *sEnumerator;
	System *aSystem;
	MSpine *spine;
    while ((aSystem = [enumerator nextObject])) {
		[aSystem drawConductor];
        [aSystem drawSystemStaves];
        [[aSystem brace] drawImage];
        [aSystem drawSystemClefs];
        [aSystem drawSystemKeySig];
		[aSystem drawCautionaries];
        if ([NSGraphicsContext currentContextDrawingToScreen]) {
            int gType = [score paulGridType];
            if (gType) [aSystem drawPaulGrid:gType];
        }
		sEnumerator = [[aSystem systemSpine] objectEnumerator];
		while ((spine = [sEnumerator nextObject])) [spine drawBarline];
	}
}		
/*********************************/
/*********************************/
- (void)drawBraces
{
    NSEnumerator *enumerator = [systemList objectEnumerator];
    System *aSystem;
    while ((aSystem = [enumerator nextObject])) {
        [[aSystem brace] drawImage];
    }
}
/*********************************/
- (void)drawStaves
{
    NSEnumerator *enumerator = [systemList objectEnumerator];
    System *aSystem;
    while ((aSystem = [enumerator nextObject])) {
        [aSystem drawConductor];
        [aSystem drawSystemStaves];
    }
}
/*********************************/
- (void)drawCautionaries
{
    NSEnumerator *enumerator = [systemList objectEnumerator];
    System *aSystem;
    while ((aSystem = [enumerator nextObject])) {
        [aSystem drawCautionaries];
    }
}	
/*********************************/
- (void)drawClefs
{
    NSEnumerator *enumerator = [systemList objectEnumerator];
    System *aSystem;
    while ((aSystem = [enumerator nextObject])) {
        [aSystem drawSystemClefs];
    }
}
/*********************************/
- (void)drawKeySignature
{
    NSEnumerator *enumerator = [systemList objectEnumerator];
    System *aSystem;
    while ((aSystem = [enumerator nextObject])) {
        [aSystem drawSystemKeySig];
    }
}
/*********************************/
- (void)drawSymbolText:(id)pView
{
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
    NSMutableArray *aVoice;
    NSEnumerator *mEnumerator;
    Measure *measure;
//    MeasureInfo *mInfo;
    int countM = 0;
    register int i;
    while ((aVoice = [enumerator nextObject])) {
        mEnumerator = [aVoice objectEnumerator];
        for (i = 0; i < firstMeasure; i++) measure = [mEnumerator nextObject];
        countM = firstMeasure;
        while (countM <= lastMeasure && (measure = [mEnumerator nextObject])) {
            [measure drawSymbolText:pView];
            countM++;
       }
    }
}
/*********************************/
- (void)drawImages //redo this with enumerators 
{
    NSEnumerator *enumerator = [[score voices] objectEnumerator];
    NSMutableArray *aVoice;
    NSEnumerator *mEnumerator, *mIEnumerator;
    Measure *measure;
    MeasureInfo *mInfo;
    int countM = 0;
    register int i;
//	int maxMeasures = lastMeasure-firstMeasure + 1;
	while ((aVoice = [enumerator nextObject])) {
		mEnumerator = [aVoice objectEnumerator];
		for (i = 0; i < firstMeasure; i++) measure = [mEnumerator nextObject];
		countM = firstMeasure;
		while (countM <= lastMeasure && (measure = [mEnumerator nextObject])) {
			[measure drawMeasure];
			countM++;
	   }
	}
    mIEnumerator = [[score mInfoList] objectEnumerator];
    for (i = 0; i < firstMeasure; i++) mInfo = [mIEnumerator nextObject];
    countM = firstMeasure;
    while (countM <= lastMeasure && (mInfo = [mIEnumerator nextObject])) {
         [mInfo drawMeasureNumber];
         countM++;
    }
#ifdef SMART_CRESC

	[score drawCrescOnPage:self];
    
    if (firstMeasure > 0) {
		[score drawExtendedSlursCrossing:firstMeasure];
        
     }
    
    
    
//	[score drawCrescFromPreviousPage:firstMeasure-1];	
//	[score drawCrescFromNextPage:lastMeasure+1];
#endif
}
/*********************************/
- (void)adjustCrescAndTrillsCrossing:(int)mNum
{
	NSLog(@"DEPRECATED adjustCrescAndTrillsCrossing");
//	NSEnumerator *enumerator = [systemList objectEnumerator];
//    System *aSystem;
//    while ((aSystem = [enumerator nextObject])) {
//		[aSystem adjustCrescTrillCrossing:mNum];
//	}
}

/*********************************/
- (void)drawCrescAndTrillsCrossing:(int)mNum
{
	NSLog(@"DEPRECATED drawCrescAndTrillsCrossing");
	NSEnumerator *enumerator = [systemList objectEnumerator];
    System *aSystem;
    while ((aSystem = [enumerator nextObject])) {
		[aSystem drawCrescTrillCrossing:mNum];
	}
}
/*********************************/
- (void)drawSpine
{
    NSEnumerator *enumerator = [systemList objectEnumerator];
    System *aSystem;
    while ((aSystem = [enumerator nextObject])) {
        [aSystem redrawButtons];
    }
}
/*********************************/
- (void)drawBarlines
{
    MSpine *spine;
    NSEnumerator *enumerator = [systemList objectEnumerator];
    NSEnumerator *sEnumerator;
    System *aSystem;
    while ((aSystem = [enumerator nextObject])) {
        sEnumerator = [[aSystem systemSpine] objectEnumerator];
        while ((spine = [sEnumerator nextObject])) {
            [spine drawBarline];
        }
    }
}
/*********************************/
- (void)drawBackGroundGraphics
    // KAH - I REMOVED THIS FOR NOW - TOO INEFFICIENT
    // IT SHOULD BE REPLACED WITH A SEPARATE LIST ON THE PAGE JULY 99
{
//    [score drawBGraphicsFromMeasure:firstMeasure to:lastMeasure];
}
extern NSColor *keithColor;
static NSFont *font = nil; 
/*********************************/
- (void)drawBackgroundNumber:(int)num in:(NSRect)bounds
{
	NSString *string = [NSString stringWithFormat:@"%d", pageNumber+1];
	float sWidth;
	if (!font) font = [NSFont fontWithName:@"Helvetica" size:200.0];
    
	sWidth = [CONTROLLER widthOfString:font :string];
	if ([score shouldDrawButtons] || [[CONTROLLER getPreferences] inPerformanceMode]) {
        [DRAWER placeColouredCharAt:(char *)[string UTF8String] : NSMidX(bounds)-(sWidth/2.0) :NSMidY(bounds)-80.0 :font :keithColor];
	}
}
/*********************************/
#define SYSTEMDIV_OFF (pSize * .75)
#define SD_YOFF (pSize * .1)

- (void)drawSystemDividers
{
    register int i;
    float xPos1, xPos2, yPos1, yPos2, pSize;
    if (hasSystemDividers) {
        for (i = 0; i < [systemList count] - 1; i++) {
            pSize = [[[systemList objectAtIndex:i] topStaff] pointSize] * .75;
            xPos1 = [[[systemList objectAtIndex:i+1] topStaff] x1];
            xPos2	= [[[systemList objectAtIndex:i] bottomStaff] x1];
            xPos1 = (xPos2 < xPos1 ? xPos2 - SYSTEMDIV_OFF :
                     xPos1 - SYSTEMDIV_OFF);
            yPos1 = [[[systemList objectAtIndex:i] bottomStaff] bottomLine];
            yPos2 = [[[systemList objectAtIndex:i+1] topStaff] topLine];
            [DRAWER PSSystemDivider:xPos1 :((yPos1 - yPos2) / 2) + yPos2 + SD_YOFF :xPos1 + (pSize * SYSTEMDIV_LENGTH) :pSize];
        }
    }
}
/*********************************/
- (void)drawPageButtons
{
    [pageButtonT display];
    [pageButtonB display];
    [pageButtonL display];
    [pageButtonR display];
}
/*********************************/
- (void)removePageButtons
{
    [pageButtonT removeFromSuperview];
    [pageButtonB removeFromSuperview];
    [pageButtonL removeFromSuperview];
    [pageButtonR removeFromSuperview];
}
/*********************************/
- (void)addPageButtonsToView:(id)pView
{
    [pView addSubview:pageButtonT];
    [pView addSubview:pageButtonB];
    [pView addSubview:pageButtonL];
    [pView addSubview:pageButtonR];
}
/*********************************/
- (void)drawButtons
{
    NSEnumerator *enum1 = [systemList objectEnumerator];
    NSEnumerator *enum2, *enum3;
    id button, lButton;
    System *system;
    [self drawPageButtons];
    while ((system = [enum1 nextObject])) {
        enum2 = [[system staffButtons] objectEnumerator];
        enum3 = [[system lyricButtons] objectEnumerator];
        while ((button = [enum2 nextObject])){
            [button display];
            lButton = [enum3 nextObject];
            [lButton display];
        }
        [[system systemButtonV] display];
        [[system systemButtonH] display];
    }
}
/*********************************/
- (System *)nextSystem:(System *)prevSystem
{
    NSInteger item = [systemList indexOfObject:prevSystem];
    if (item >= [systemList count] - 1) return nil;
    else return [systemList objectAtIndex:item + 1];
}
/*********************************/
- (System *)prevSystem:(System *)nextSystem
{
    NSInteger item = [systemList indexOfObject:nextSystem];
    if (item == 0) return nil;
    else return [systemList objectAtIndex:item - 1];
}
/*********************************/
- (int)pageNumber
{
    return pageNumber;
}
/*********************************/
- (void)setPageNumber:(int)pNum
{
    pageNumber = pNum;
}
/*********************************/
- (void)setNAScore:(ScoreView *)theScore
{
    score = theScore;
}
/*********************************/
- (System *)findSystemAboveFromY:(float)yPos  // uses the top of the system as a marker
{
    int i;
    float divider;
    if ([systemList count] < 2) return [systemList objectAtIndex:0];
    for (i = 1 ; i <[systemList count]; i++) {
        divider = [[[systemList objectAtIndex:i] topStaff] top];
        if (yPos > divider) return [systemList objectAtIndex:i-1];
    }
    return [systemList lastObject];
}
/*********************************/
- (System *)findSystemFromY:(float)yPos
{
    int i;
    float divider;
    if ([systemList count] < 2) return [systemList objectAtIndex:0];
    for (i = 1 ; i <[systemList count]; i++) {
        divider = [[[systemList objectAtIndex:i-1] bottomStaff] y1] -
        (([[[systemList objectAtIndex:i-1] bottomStaff] y1] -
          [[[systemList objectAtIndex:i] topStaff] top]) / 2);
        if (yPos > divider) return [systemList objectAtIndex:i-1];
    }
    return [systemList lastObject];
}
/*********************************/
- (System *)systemFromStaff:(NWStaff *)theStaff
{
    NSEnumerator *enum1 = [systemList objectEnumerator];
    System *system;
    while ((system = [enum1 nextObject])) {
        if ([[system staffList] indexOfObject:theStaff] != NSNotFound) return system;
    }
    return nil;
}
/*********************************/
- (BOOL)hasStaff:(NWStaff *)theStaff
{
    NSEnumerator *enum1 = [systemList objectEnumerator];
    System *system;
    while ((system = [enum1 nextObject])) {
        if ([[system staffList] indexOfObject:theStaff] != NSNotFound) return YES;
    }
    return NO;
}
/*********************************/
- (float)lyricPositionOnStaff:(NWStaff *)theStaff
{
    System *theSystem = [self systemFromStaff:theStaff];
    return [[theSystem lyricButtonOn:theStaff] yPos];
}
/*********************************/
- (void)resetPageMeasures
{
    firstMeasure = [[systemList objectAtIndex:0] firstMeasure];
    lastMeasure = [[systemList lastObject] lastMeasure];
}
/*********************************/
- (void)checkMeasures
{
    NSEnumerator *enum1 = [systemList objectEnumerator];
    System *system;
	NSLog(@"CHECK MEASURES on Page %d %d to %d", pageNumber, firstMeasure, lastMeasure);
    while ((system = [enum1 nextObject])) {
		NSLog(@"system %d to %d", [system firstMeasure], [system lastMeasure]);
	}
}
/*********************************/
-(int)countStaves
{
    NSEnumerator *enum1 = [systemList objectEnumerator];
    System *system;
    int counter = 0;
    while ((system = [enum1 nextObject])) {
        counter += [[system staffList] count];
    }
    return counter;
}
/*********************************/
- (void)repositionSystems
{
    NSEnumerator *enum1 = [systemList objectEnumerator];
    NSEnumerator *enum2;
    System *system;
    NWStaff *staff;
    float startY = (topMargin - [[[systemList objectAtIndex:0] topStaff] pointSize]);
    int staves = [self countStaves];
    float staffAdd = (startY - bottomMargin) / (staves - 1);
    while ((system = [enum1 nextObject])) {
        enum2 = [[system staffList] objectEnumerator];
        while ((staff = [enum2 nextObject])) {
            [score adjustToPointSize:&startY :[staff pointSize]];
            [staff sety1:startY];
            startY -= staffAdd;
        }
        [system recalcBrace];
        [system recalcClefs];
        [system recalcBarlines];
        [system recalcSpine];
        [system recalcStaffButtons];
        [system recalcSystemButtons];
        [system recalcImagesToStaves];
        [system recalcMeasureRects];
    }
    [self resetBottomMargin];
}
/*********************************/  
- (void)centreSystems
{
    int j;
    NSEnumerator *enum1 = [systemList objectEnumerator];
    System *system;
    float staffY;
    float staffDiff = 0.0;
    float systemY = (topMargin-[[[systemList objectAtIndex:0] topStaff] pointSize]);
    float systemAdd = ((systemY - bottomMargin) - ([[[systemList lastObject]
        topStaff] y1] - [[[systemList lastObject] bottomStaff] y1])) / ([systemList count] - 1);
    while ((system = [enum1 nextObject])) {
        staffY = systemY;
        for (j = 0; j < [[system staffList] count]; j++) {
            if (j < [[system staffList] count] - 1)
                staffDiff = [[[system staffList] objectAtIndex:j] y1] - [[[system staffList] objectAtIndex:j+1] y1];
            [score adjustToPointSize:&staffY :[(NWStaff *)[[system staffList] objectAtIndex:j] pointSize]];
            [[[system staffList] objectAtIndex:j] sety1:staffY];
            staffY -= staffDiff;
        }
        [system recalcBrace];
        [system recalcClefs];
        [system recalcBarlines];
        [system recalcSpine];
        [system recalcStaffButtons];
        [system recalcSystemButtons];
        [system recalcImagesToStaves];
        [system recalcMeasureRects];
        systemY -= systemAdd;
    }
    [self resetBottomMargin];
}
/*********************************/
- (void)resetBottomMargin
{
    bottomMargin = [[[[systemList lastObject] staffList] lastObject] y1];
    if (bottomMargin < 0.0) bottomMargin = 0.0;
    [pageButtonB setYPos:bottomMargin];
}
/*********************************/
- (void)setBottomMargin
{
    [pageButtonB erasure];
    [self resetBottomMargin];
    [pageButtonB display];
}
/*********************************/
- (System *)removeFirstSystem:(BOOL)centre
{
    System *firstSystem;
    if ([systemList count]) {
        firstSystem = [systemList objectAtIndex:0]; // we are going to move it..
        [systemList removeObjectAtIndex:0];
        [firstSystem removeButtonsFromView];
        if (centre) [self repositionSystems];
        else [self centreSystems];
        return firstSystem;
    }
    else return nil;
}
/*********************************/
- (void)insertLastSystem:(System *)lastSystem :(BOOL)centre
{
    [systemList addObject:lastSystem];
    [lastSystem addButtonsToView:[[score pageViewList] objectAtIndex:pageNumber]];
    [score checkSystemShift:lastSystem on:self];
    if (centre) [self repositionSystems];
    else [self centreSystems];
}
/*********************************/
- (System *)removeLastSystem :(BOOL)centre
{
    System *lastSystem = [systemList lastObject];  // we are going to move it...
    [systemList removeLastObject];
    [lastSystem removeButtonsFromView];
    if (centre) [self repositionSystems];
    else [self centreSystems];
    return lastSystem;
}
/*********************************/
- (void)insertFirstSystem:(System *)firstSystem :(BOOL)centre
{
    [systemList insertObject:firstSystem atIndex:0];
    [firstSystem addButtonsToView:[[score pageViewList] objectAtIndex:pageNumber]];
    [score checkSystemShift:firstSystem on:self];
    if (centre) [self repositionSystems];
    else [self centreSystems];
}
/*********************************/
- (void)deleteSystems:(int)delSystems :(BOOL)centre
{
    register int i;
    for (i = 0; i < delSystems; i ++) {
        [[systemList lastObject] removeButtonsFromView];
        [systemList removeLastObject];
    }
    if (centre) [self repositionSystems];
    else [self centreSystems];
}
/*********************************/
- (void)insertSystems:(int)addSystems :(BOOL)centre
{
    register int i;
    float startY = [[[[systemList lastObject] staffList] lastObject] y1]
        - [score systemSpacing];
    int mCounter = lastMeasure + 1;
    for (i = 0; i < addSystems; i ++) {
        startY = [score addSystemOnPage:self :startY :mCounter];
        mCounter += [score measuresPerSystem];
        startY += [score staffSpacing];
        startY -= [score systemSpacing];
    }
    [self resetPageMeasures];
    if (centre) [self repositionSystems];
    else [self centreSystems];
}
/*********************************/
- (void)refreshPage
{
    NSEnumerator *enum1 = [systemList objectEnumerator];
    System *system;
    while ((system = [enum1 nextObject])) {
        [system refreshSingleSystem];
    }
}
/*********************************/
- (ScoreView *)score
{
    return score;
}
/*********************************/
- (float)pageHeight
{
    return pageHeight;
}
/*********************************/
- (float)pageWidth
{
    return pageWidth;
}
/*********************************/
- (float)leftMargin
{
    return leftMargin;
}
/*********************************/
- (float)rightMargin
{
    return rightMargin;
}
/*********************************/
- (float)topMargin
{
    return topMargin;
}
/*********************************/
- (float)bottomMargin
{
    return bottomMargin;
}
/*********************************/
- (void)drawPageNumber
{
    [pNumber drawImage];
}
/*********************************/
- (void)setSpaceAfterSystem:(int)sysNum :(float)distance
{
    float newPos;
    System *nSystem;
    if (sysNum < [systemList count] - 1) {
        newPos = [[[systemList objectAtIndex:sysNum] bottomStaff] y1] - distance;
        nSystem = [systemList objectAtIndex:sysNum + 1];
        [nSystem adjustSystemVTo:newPos];
        [nSystem recalcImages];
        [nSystem updateSingleSystem];
        [nSystem recalcMeasureRects];
    }
}
/*********************************/
- (void)setSpaceNoDraw:(int)sysNum :(float)distance
{
    float newPos;
    id nSystem;
    if (sysNum < [systemList count] - 1) {
        newPos = [[[systemList objectAtIndex:sysNum] bottomStaff] y1] - distance;
        nSystem = [systemList objectAtIndex:sysNum + 1];
        [nSystem moveSystemVTo:newPos];
        [nSystem recalcImages];
        [nSystem recalcMeasureRects];
    }
}
/*********************************/
- (void)setSpaceNoDrawWith:(id)system :(float)distance
{
    float newPos;
    id nSystem;
    NSInteger sysNum = [systemList indexOfObject:system];
    if (sysNum != NSNotFound && sysNum < [systemList count] - 1) {
        newPos = [[[systemList objectAtIndex:sysNum] bottomStaff] y1] - distance;
        nSystem = [systemList objectAtIndex:sysNum + 1];
        [nSystem moveSystemVTo:newPos];
        [nSystem recalcImages];
        [nSystem recalcMeasureRects];
    }
}
/*********************************/
- (int)countStavesTo:(NWStaff *)theStaff
{
    NSEnumerator *enum1 = [systemList objectEnumerator];
    NSEnumerator *enum2;
    System *system;
    int counter = 1;
    NWStaff *checkStaff;
    while ((system = [enum1 nextObject])) {
        enum2 = [[system staffList] objectEnumerator];
        while ((checkStaff = [enum2 nextObject])) {
            if (checkStaff == theStaff) return counter;
            else counter++;
        }
    }
    return 0;
}
/*********************************/
- (void)addTimeSignatures
{
    MSpine *fSpine;
    MeasureInfo *mInfo;
    SpineButton *lButton;
    System *nextSystem;
    NSEnumerator *enum1 = [systemList objectEnumerator];
    System *firstSystem = [enum1 nextObject];
    MSpine *lSpine = [[firstSystem systemSpine] lastObject];
    while ((nextSystem = [enum1 nextObject])) {
        fSpine = [[nextSystem systemSpine] objectAtIndex:0];
        mInfo = [[score mInfoList] objectAtIndex:[fSpine measureNum]];
        if ([mInfo displayTimeSig]) {
            lButton = [[lSpine spineButtons] lastObject];
            [self addTSTo:firstSystem with:mInfo at:[lButton xPos]];
            [lButton setXPos:[lButton xPos] - TS_WIDTH];
            [lSpine adjustOneMeasure];
        }
        firstSystem = nextSystem;
        lSpine = [[firstSystem systemSpine] lastObject];
    }
}
/*********************************/
- (void)addTSTo:(System *)theSystem with:(MeasureInfo *)mInfo at:(float)xPos
{
    NWStaff *staff;
    NWMoveableTimeSig *theImage;
    int mNum;
    float yPos;
    NSEnumerator *enum1 = [[theSystem staffList] objectEnumerator];
    xPos += TS_XOFFSET;
    while ((staff = [enum1 nextObject])) {
        yPos = [staff midLine];
        theImage = [[NWMoveableTimeSig alloc] init];
        [theImage setRoutineCode:MOVETIMESIG];
        [theImage setStaffAssoc:staff];
        [theImage setx1:xPos];
        [theImage sety1:yPos];
        [theImage setNum:[mInfo encodeNum]];
        [theImage setTSType:[mInfo encodeDenom]];
        [theImage setNAScore:score];
        [theImage setImageID:[score nextID]];
        [theImage setPointSize:[staff pointSize]];
        mNum = [theSystem lastMeasure];
        [[[[score voices] objectAtIndex:([staff gStaffNum] * [score voicesPerStaff])] objectAtIndex:mNum]
                        addImage:theImage :[score getBeatPosFromX:xPos inMeasure:mNum]];
    }
}
/*********************************/
- (void)linkObjects:(ScoreView *)theScore
{
    NSEnumerator *enum1 = [systemList objectEnumerator];
    System *system;
    score = theScore;
    [pNumber setNAScore:theScore];
    [pNumber setThePage:self];
    while ((system = [enum1 nextObject])) [system linkObjects:theScore];
    [pageButtonT setPage:self];
    [pageButtonB setPage:self];
    [pageButtonL setPage:self];
    [pageButtonR setPage:self];
}
/*******************************/
- (BOOL)hasSystemDividers
{
    return hasSystemDividers;
}
/*******************************/
- (void)setHasSystemDividers:(BOOL)yesOrNo
{
    hasSystemDividers = yesOrNo;
}
/*********************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
		[aCoder encodeInt:pageNumber forKey:@"pageNumber"];
		[aCoder encodeInt:firstMeasure forKey:@"firstMeasure"];
		[aCoder encodeInt:lastMeasure forKey:@"lastMeasure"];
		[aCoder encodeFloat:pageHeight forKey:@"pageHeight"];
		[aCoder encodeFloat:pageWidth forKey:@"pageWidth"];
		[aCoder encodeFloat:topMargin forKey:@"topMargin"];
		[aCoder encodeFloat:bottomMargin forKey:@"bottomMargin"];
		[aCoder encodeFloat:leftMargin forKey:@"leftMargin"];
		[aCoder encodeFloat:rightMargin forKey:@"rightMargin"];
		[aCoder encodeObject:pageButtonT forKey:@"pageButtonT"];
		[aCoder encodeObject:pageButtonB forKey:@"pageButtonB"];
		[aCoder encodeObject:pageButtonL forKey:@"pageButtonL"];
		[aCoder encodeObject:pageButtonR forKey:@"pageButtonR"];
		[aCoder encodeObject:pNumber forKey:@"pNumber"];
		[aCoder encodeObject:systemList forKey:@"systemList"];
		[aCoder encodeBool:hasSystemDividers forKey:@"hasSystemDividers"];
	}
	else {
		[aCoder encodeValuesOfObjCTypes:"iiiffffff",&pageNumber, &firstMeasure, &lastMeasure,
			&pageHeight, &pageWidth, &topMargin, &bottomMargin, &leftMargin,
			&rightMargin];
		[aCoder encodeObject:pageButtonT];
		[aCoder encodeObject:pageButtonB];
		[aCoder encodeObject:pageButtonL];
		[aCoder encodeObject:pageButtonR];
		[aCoder encodeObject:pNumber];
		[aCoder encodeObject:systemList];
		[aCoder encodeValueOfObjCType:"c" at:&hasSystemDividers];
	}
}
/*******************************/
extern BOOL STOPREADING;
- (id)initWithCoder:(NSCoder *)aDecoder
{
    int rVersion = [CONTROLLER readVersion];
	if ([CONTROLLER importFromIPad] == YES) {
		pageNumber = [aDecoder decodeIntForKey:@"pageNumber"];
		firstMeasure = [aDecoder decodeIntForKey:@"firstMeasure"];
		lastMeasure = [aDecoder decodeIntForKey:@"lastMeasure"];
		pageHeight = [aDecoder decodeFloatForKey:@"pageHeight"];  	//WAS IOS_MULT
		pageWidth = [aDecoder decodeFloatForKey:@"pageWidth"];		//WAS IOS_MULT
		topMargin = [aDecoder decodeFloatForKey:@"topMargin"];		//WAS IOS_MULT
		bottomMargin = [aDecoder decodeFloatForKey:@"bottomMargin"];//WAS IOS_MULT
		leftMargin = [aDecoder decodeFloatForKey:@"leftMargin"];	//WAS IOS_MULT
		rightMargin = [aDecoder decodeFloatForKey:@"rightMargin"];	//WAS IOS_MULT
		pageButtonT = [aDecoder decodeObjectForKey:@"pageButtonT"];
		pageButtonB = [aDecoder decodeObjectForKey:@"pageButtonB"];
		pageButtonL = [aDecoder decodeObjectForKey:@"pageButtonL"];
		pageButtonR = [aDecoder decodeObjectForKey:@"pageButtonR"];
		pNumber = [aDecoder decodeObjectForKey:@"pNumber"];
		systemList = [aDecoder decodeObjectForKey:@"systemList"];
		if (rVersion < 100) hasSystemDividers = NO;
		else hasSystemDividers = [aDecoder decodeBoolForKey:@"hasSystemDividers"];
	}
	else {
	    [aDecoder decodeValuesOfObjCTypes:"iiiffffff",&pageNumber, &firstMeasure, &lastMeasure,
        &pageHeight, &pageWidth, &topMargin, &bottomMargin, &leftMargin,
        &rightMargin];
		pageButtonT = [aDecoder decodeObject];
		pageButtonB = [aDecoder decodeObject];
		pageButtonL = [aDecoder decodeObject];
		pageButtonR = [aDecoder decodeObject];
		pNumber = [aDecoder decodeObject];
		systemList = [aDecoder decodeObject];
		if (rVersion < 100) {
			hasSystemDividers = NO;
		}
		else [aDecoder decodeValueOfObjCType:"c" at:&hasSystemDividers];
	}
	score = nil;
	nwStaffList = [[NSMutableArray alloc] initWithCapacity:4];
    return self;

}
/*******************************/
- (BOOL)isRightMargin:(id)button
{
	if (button == pageButtonR) return YES;
	else return NO;
}
/*******************************/
- (BOOL)isTopMargin:(id)button
{
	if (button == pageButtonT) return YES;
	else return NO;
}
/*********************************/
- (float)undoPageRButton:(float)bLoc
{
	float originalPos = [pageButtonR xPos];
	[self doRightMargin:bLoc];	
	return originalPos;
}
/*********************************/
- (float)undoPageLButton:(float)bLoc
{
	float originalPos = [pageButtonL xPos];
	[self doLeftMargin:bLoc];	
	return originalPos;
}
/*********************************/
- (float)undoPageTButton:(float)bLoc
{
	float originalPos = [pageButtonT yPos];
	[self doTopMargin:bLoc];	
	return originalPos;
}
/*********************************/
- (float)undoPageBButton:(float)bLoc
{
	float originalPos = [pageButtonB yPos];
	[self doBottomMargin:bLoc];	
	return originalPos;
}
/*******************************/
- (void)updateAfterDelete:(int)delMeasures
{
    NSEnumerator *sEnumerator = [systemList objectEnumerator];
	int sMeasure = firstMeasure;
    System *aSystem;
	pageNumber--;
	[pNumber resetPageTo:self];
	firstMeasure -= delMeasures;
	sMeasure = [[systemList objectAtIndex:0] firstMeasure] - delMeasures;
    while ((aSystem = [sEnumerator nextObject])) {
		[aSystem updateMeasuresStartingAt:sMeasure];
		lastMeasure = [aSystem lastMeasure];
		sMeasure = lastMeasure + 1;
	}
}
/*******************************/
static int convertNWPos(int yPos, int pHeight)
{
	return iRound((pHeight * 3.0 / 4.0) - (yPos * 3.0 / 4.0));
}
/*******************************/
- (void)loadNWStaffData:(PageFileData *) nwData
{
	int i;
	for (i = 0; i < StdArraySize+1; i++) {
		if (nwData->StaffPosition[i]) {
			nwPageStaffPos[i] =  convertNWPos(nwData->StaffPosition[i], nwData->PageHeight);
		}
		else {
			nwPageStaffPos[i] = 0;
		}
	}
}
/*******************************/
- (void)oldLoadNWStaffDataFromScore
{
	int i;
	for (i = 0; i < StdArraySize+1; i++) {
		nwPageStaffPos[i] = [score getNWGlobalStaffPosAt:i];
	}
}
/*******************************/
- (void)addNWStaff:(NWNoteWriterStaff *)staff
{
	int i; 
	float pos = [staff y1];
	for (i = 0; i < StdArraySize+1; i++) {
		if (pos == nwPageStaffPos[i]) {
			[staff setNWIndex:i+1];
			break;
		}
	}
	[nwStaffList addObject:staff];
}
/*******************************/
- (void)removeNWStaff:(NWNoteWriterStaff *)staff
{
	[nwStaffList removeObject:staff];
}
/*******************************/
- (NWNoteWriterStaff *)findNWStaffOnLoad:(int)staffNum
{
	NWNoteWriterStaff *staff;
	NSEnumerator *enum1 = [nwStaffList objectEnumerator];
	if (![nwStaffList count]) return nil;
	if (staffNum == 0) return [nwStaffList objectAtIndex:0];
	while ((staff = [enum1 nextObject])) {
		if (staffNum == [staff index]) return staff;
	}	
//	return [nwStaffList lastObject];
	return nil;
}
/*******************************/
- (NWNoteWriterStaff *)findNWStaffWithNum:(int)sNum
{
	NSEnumerator *enum1 = [nwStaffList objectEnumerator];
	id image;
	while ((image = [enum1 nextObject])) {
		if ([image staffNum] == sNum) return image;
	}
	if ([nwStaffList count]) return [nwStaffList objectAtIndex:0];
	return nil;
}
/*******************************/
- (NWNoteWriterStaff *)findNWStaffFrom:(int)sNum
{
	NSEnumerator *enum1 = [nwStaffList objectEnumerator];
	id image;
	while ((image = [enum1 nextObject])) {
		if ([image staffNum] == sNum) return image;
	}
	return nil;
}
/*******************************/
- (NWNoteWriterStaff *)currentNWStaff { return currentNWStaff; }
- (float) cursorPos { return cursorPos; }
- (void)setCursorPos:(float)cPos { cursorPos = cPos; }
/*******************************/
- (NWNoteWriterStaff *)findNextNWStaff
{
	NSEnumerator *enum1 = [nwStaffList objectEnumerator];
	id image;
	id saveImage = nil;
	float dist = 10000.0;
	float cPos = 10000.0;
	if (currentNWStaff) cPos = [currentNWStaff top];
	while ((image = [enum1 nextObject])) {
		if ([(NWStaff *)image top] < cPos && cPos - [(NWStaff *)image top] < dist) {
			saveImage = image;
			dist = cPos - [(NWStaff *)saveImage top];
		}
	}
	currentNWStaff = saveImage;
	return currentNWStaff;
}
/*******************************/
- (NWNoteWriterStaff *)findPreviousNWStaff
{
	NSEnumerator *enum1 = [nwStaffList objectEnumerator];
	id image;
	id saveImage = nil;
	float dist = 10000.0;
	float cPos = 0.0;
	if (currentNWStaff) cPos = [currentNWStaff top];
	while ((image = [enum1 nextObject])) {
		if ([(NWStaff *)image top] > cPos && [(NWStaff *)image top] - cPos < dist) {
			saveImage = image;
			dist = [(NWStaff *)saveImage top] - cPos;
		}
	}
	currentNWStaff = saveImage;
	return currentNWStaff;
}
/*******************************/
- (NWNoteWriterStaff *)shiftToNextStaff:(NWNoteWriterStaff *)cStaff
{
	float dist = 10000.0;
	float cPos = [cStaff midLine];
	NSEnumerator *enum1 = [nwStaffList objectEnumerator];
	id image;
	id saveImage = nil;
	while ((image = [enum1 nextObject])) {
		if (image != cStaff) {
			if ([image midLine] < cPos && cPos - [image midLine] < dist) {
				saveImage = image;
				dist = cPos - [saveImage midLine];
			}			
		}
	}
	if (saveImage) return saveImage;
	return cStaff;
}
/*******************************/
- (NWNoteWriterStaff *)shiftToPreviousStaff:(NWNoteWriterStaff *)cStaff
{
	float dist = 10000.0;
	float cPos = [cStaff midLine];
	NSEnumerator *enum1 = [nwStaffList objectEnumerator];
	id image;
	id saveImage = nil;
	while ((image = [enum1 nextObject])) {
		if (image != cStaff) {
			if ([image midLine] > cPos && [image midLine] - cPos < dist) {
				saveImage = image;
				dist = [saveImage midLine] - cPos;
			}
		}
	}
	if (saveImage) return saveImage;
	return cStaff;
}
/*******************************/
- (NWNoteWriterStaff *)findNWStaff:(int)yPos
{
	NSEnumerator *enum1 = [nwStaffList objectEnumerator];
	id image;
	id saveImage = nil;
	int cDist = 0;
	int dist = 10000;
	while ((image = [enum1 nextObject])) {
		cDist = fabsf([image midLine] - yPos);
		if (cDist < dist) {
			dist = cDist;
			saveImage = image;
		}
	}
	currentNWStaff = saveImage;
	return saveImage;
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC Page\n");
#endif
//  [systemList removeAllObjects];
//	[nwStaffList removeAllObjects];
}
/*******************************/
@end
