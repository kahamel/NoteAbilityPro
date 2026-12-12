/*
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
 */
/************
CONTENTS OF FILE:	implementation of Extracter (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
#ifdef NA_VERSION_3
#import "ScoreWindow.h"
#endif
/****************************************/
@implementation Extracter
/****************************************/
/****************************************/
/****************************************/
- (id)init
{
    self = [super init];
    return self;    
}
/****************************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/****************************************/
- (void)extractPart:(float)width :(float)height :(int)imageSize :(int)numSystems :(int)numStaves :(int)startGNum
{
    if ([controller shouldExtractMultiple]) {
        [self extractAllFiles:width :height :imageSize :numSystems :numStaves :startGNum];
    }
    else [self extractSingleFile:width :height :imageSize :numSystems :numStaves :startGNum];
}
/****************************************/
- (void)extractAllFiles:(float)width :(float)height :(int)imageSize
                              :(int)numSystems :(int)numStaves :(int)startGNum
{
    NSInteger count;
    int i,oldGNum;
    id window;
    id document;
    NSArray *windowList;
    NSMutableArray *mInfoCopy = nil;
    NSMutableArray *masterMInfo = [[NSMutableArray alloc] initWithCapacity:4];
    NSMutableArray *masterScore = [[NSMutableArray alloc] initWithCapacity:4];
    NSEnumerator *enum1, *enum2;
    MeasureInfo *mInfo;
    id partScore = nil;
    id oldScore = [controller scoreView];
    NSMutableArray *sDList = [oldScore staffDataList];
    NSString  *filePath;
    windowList = [NSApp windows];
    count = [windowList count];
    enum1 = [windowList objectEnumerator];
    while ((window = [enum1 nextObject])) {
#ifdef NA_VERSION_2
		document = [window contentView];
        if (document && ([document isKindOfClass:[ScoreView class]])) {
            filePath = [document scoreName];
            [masterScore addObject:document];
            mInfoCopy = [[document mInfoList] mutableCopy]; // make a copy of mInfoList
            enum2 = [mInfoCopy objectEnumerator];
            while ((mInfo = [enum2 nextObject])) {
                [masterMInfo addObject:mInfo];	// add to masterList
            }
        }
#else		
		if ([window isKindOfClass:[ScoreWindow class]]) {
			document = [window scoreDocument];
			if (document && ([document isKindOfClass:[ScoreView class]])) {
				filePath = [document scoreName];
				[masterScore addObject:document];
				mInfoCopy = [[document mInfoList] mutableCopy]; // make a copy of mInfoList
				enum2 = [mInfoCopy objectEnumerator];
				while ((mInfo = [enum2 nextObject])) {
					[masterMInfo addObject:mInfo];	// add to masterList
				}
			}
        }
#endif
    }
    if ([masterScore count]) {
        sDList = [[masterScore objectAtIndex:0] staffDataList];
        partScore = [controller createPartDocument:width :height];
        [partScore setGNumArray:sDList :startGNum :numStaves];
        [partScore buildSetupBlock:numSystems :numStaves :width
                                                       :height :imageSize :[[masterMInfo objectAtIndex:0] numBeats]
                                                       :[[masterMInfo objectAtIndex:0] typeBeats]
                                                       :height - [controller exMarginTop]
                                                       :[controller exMarginBottom] :[controller exMarginLeft]
                                                       :width - [controller exMarginRight] :mInfoCopy
                                                       :[masterScore objectAtIndex:0]];
        [partScore createMorePagesFrom:masterMInfo :masterScore];
    }
    if (partScore) {
		if ([partScore multiPageDisplay]) [partScore loadMultiPages];
		[partScore setDocumentView];
		if ([partScore multiPageDisplay]) [partScore locatePage:0];
		[partScore setCursorInMode:INSERT];

        oldGNum = [[masterScore objectAtIndex:0] getGNumArrayAt:0];
        [[controller editor] extractPartMultFrom:masterScore to:partScore :oldGNum :numStaves :masterMInfo at:imageSize];     
        for (i = 0; i < numStaves; i++) {
            [self multMeasureCompression:partScore :i];
        }
//		[[controller formatter] formatAllPages];
        [controller changeMode:INSERT];
        [partScore setCursorInMode:INSERT];
        [partScore updateCache];
        [partScore setDirty:YES];
        [partScore setCursor];
        [[partScore window] display];
        [partScore startCursor];
        [[controller controlPanel] orderFront:self];
        [[controller chooser] setClearCommand:YES];
		[[partScore window] makeKeyAndOrderFront:self];   
		[partScore loadTempViews];
		[partScore checkCautionaryTimeSigs];
		[partScore checkCautionaryKeySigs];
		[[controller formatter] formatAllPages];
		[[partScore lockCrescButton] setState:YES];

    }
    [self saveOrMiniaturize:oldScore :partScore];
    [masterMInfo removeAllObjects];
    [masterScore removeAllObjects];
}
/****************************************/
/*
 this has been changed to capture all staves at the same time -- beams across staves were not working previously
-- KH Jan 20 / 2000
*/
/****************************************/
- (void)extractSingleFile:(float)width :(float)height :(int)imageSize
                                :(int)numSystems :(int)numStaves :(int)startGNum
{
    id partScore;
    int oldGNum;
    register int i;
    id oldScore = SCORE;
    NSMutableArray *mInfoCopy = [[oldScore mInfoList] mutableCopy];
    NSMutableArray *sDList = [oldScore staffDataList];
//    [[controller undoer] clearUndo];
    partScore = [controller createPartDocument:width :height];
    [partScore setGNumArray:sDList :startGNum :numStaves];
    [partScore buildSetupBlock:numSystems :numStaves :width
                                            :height :imageSize :[[mInfoCopy objectAtIndex:0] numBeats]
                                            :[[mInfoCopy objectAtIndex:0] typeBeats]
                                            :height - [controller exMarginTop]
                                            :[controller exMarginBottom] :[controller exMarginLeft]
                                            :width - [controller exMarginRight] :mInfoCopy :oldScore];
    [partScore createPagesFrom:mInfoCopy :oldScore];
    oldGNum = [oldScore getGNumArrayAt:0];
    [[controller editor] extractPartFrom:oldScore to:partScore :oldGNum :numStaves :mInfoCopy at:imageSize];
	if ([partScore multiPageDisplay]) [partScore loadMultiPages];
	[partScore setDocumentView];
	if ([partScore multiPageDisplay]) [partScore locatePage:0];
	[partScore setCursorInMode:INSERT];
    for (i = 0; i < numStaves; i++) {
        [self multMeasureCompression:partScore :i];
    }
//    [[controller formatter] formatAllPagesInScore:partScore];
    [partScore updateCache];
    [partScore setDirty:YES];
//	[[partScore window] display];
	[partScore startCursor];
    [[controller controlPanel] orderFront:self];
    [[controller chooser] setClearCommand:YES];
    [mInfoCopy removeAllObjects];
    [partScore setTitle];
    [[partScore window] display];
    [[partScore window] makeKeyAndOrderFront:self];  
	[partScore loadTempViews];
	[partScore checkCautionaryTimeSigs];
	[partScore checkCautionaryKeySigs];
    [[controller formatter] formatAllPages];
	[[partScore lockCrescButton] setState:YES];
    [self saveOrMiniaturize:oldScore :partScore];
}
/****************************************/
enum {CREATE_ONLY, CREATE_AND_MINIATURIZE, CREATE_AND_SAVE, CREATE_SAVE_AND_CLOSE};
/****************************************/
- (void)saveOrMiniaturize:(id)oldScore :(id)newScore
{
    switch ([controller exCreateType]) {
        case CREATE_ONLY: break;
        case CREATE_AND_MINIATURIZE:
            [[newScore window] miniaturize:self];
            break;
        case CREATE_AND_SAVE:
            [controller saveDocument:self];
            //fprintf(stderr, "doneSave\n");
//            [[oldScore window] makeKeyAndOrderFront:self];
            break;
        case CREATE_SAVE_AND_CLOSE:
            [controller saveDocument:self];
            [controller close:self];
//            [[oldScore window] makeKeyAndOrderFront:self];
            break;
    }
}
/****************************************/
#define NO_MEASURE -1
/****************************************/
- (void)multMeasureCompression:(id)partScore :(int)gNum
{
    register int i, j;
    BOOL hasNotes;
    int firstMeasure = NO_MEASURE;
    int lastMeasure = NO_MEASURE;
    NSMutableArray *voices;
    NSEnumerator *enum1;
    id image;
    int vNum = gNum * [partScore voicesPerStaff];
    if ([[controller exCompressRestsOutlet] intValue]) {
		voices = [partScore voices];
        for (i = 0; i < [[partScore mInfoList] count]; i++) {
            hasNotes = NO;
            for (j = vNum; j < vNum + [partScore voicesPerStaff]; j++) {
                enum1 = [[[[voices objectAtIndex:j] objectAtIndex:i] noteList] objectEnumerator];               
                while ((image = [enum1 nextObject])) {
                    if (isAnyNoteOrCypher([image routineCode]) ||
                        isATextImage([image routineCode])) {
                        hasNotes = YES;
                        break;
                    }
                }
            }
            if (!hasNotes) {
                if (firstMeasure == NO_MEASURE) firstMeasure = i;
                else lastMeasure = i;
            }
            else {
                if (firstMeasure != NO_MEASURE && lastMeasure != NO_MEASURE) {
                    [[controller editor] compressMRest:firstMeasure :lastMeasure in:partScore :gNum];
                }
                firstMeasure = NO_MEASURE;
                lastMeasure = NO_MEASURE;
            }
        }
        if (firstMeasure != NO_MEASURE && lastMeasure != NO_MEASURE) {
            [[controller editor] compressMRest:firstMeasure :lastMeasure in:partScore :gNum];
        }
    }
}
/****************************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC Extractor\n");
#endif
}

/****************************************/
@end
