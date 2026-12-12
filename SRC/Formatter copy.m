/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
/************
CONTENTS OF FILE:      implementation of formatter (subClass of Object)
*************/
/*********************************************************************/
#import <strings.h>
#import "NWAll.h"

/**************************/
@implementation Formatter
/**************************/
#define SCORE [controller scoreView]
#define EDITOR [controller editor]
#define HOR_UNIT ([SCORE currentImageSize] * .75)
#define HOR_UNIT2 ([SCORE currentImageSize] * .5)
#define MINIMUM_SPACE 2.0
#define MINIMUM_LYRIC_SPACE 4.0
#define SINGLE_BEAT 1.00
#define EXTRA_BEAT 1.75
#define DOUBLE_BEAT 2.425
#define NUM_STAFF_TYPES 23
#define MAX_COMPRESSION 3.2
/******************************/
enum {KS_THIS_MEASURE,KS_TO_NEXT,KS_TO_END};
;/**************************/
static staffLabel *mainLabel;
static staffLabel *secondLabel;
static NSString *mainString;
static NSString *secondString;
static int staffTypes[NUM_STAFF_TYPES] = {SIX_LINE_STAFF,STAFF,FOUR_LINE_STAFF,
    THREE_LINE_STAFF,TWO_LINE_STAFF,ONE_LINE_STAFF, NO_LINE_STAFF,
    ONE_SIX_STAFF,ONE_FIVE_STAFF,ONE_FOUR_STAFF,
    TWO_FOUR_STAFF,ONE_THREE_FIVE_STAFF,ONE_TWO_FIVE_STAFF,
    ONE_FOUR_FIVE_STAFF,ONE_TWO_THREE_FIVE_STAFF,ONE_TWO_FOUR_FIVE_STAFF,
    ONE_THREE_FOUR_FIVE_STAFF,ONE_THREE_FIVE_SEVEN_STAFF, SOUND_STAFF, CUSTOM_STAFF_TYPE1, CUSTOM_STAFF_TYPE2, 
	CUSTOM_STAFF_TYPE3, CUSTOM_STAFF_TYPE4
 };

static float beatCounter[256];  /*** NOT USED ****/
static int formatArray[64];
static int counterArray[64];
static float calcArray[64];
static float minDistArray[64];
static float formatDistArray[64];
static float beatDistanceArray[64];
static float globalBeatDistanceArray[1024];  // stores ALL the beats in the system....
static float globalMinDistanceArray[1024]; // stores ALL the minimum distances in the system...
static int measureIndexArray[64];  //will allow 64 measures in the system...

/*
Incoming Compression Factor is between 1.2 and 4.0
	1.5 gives maximum compression
	2.2 gives moderate compression
	3.0 gives very little compression
 */
/**************************/
/*
A NOTE: CURRENTLY, THE SYSTEM IS FORMATTED AND IF ROOM IS NEED IN THE
	LAST MEASURE, PREVIOUS MEASURES ARE ADJUSTED PROPORTIONALLY - AN
	ALTERNATIVE IS TO PARSE THE SYSTEM A SECOND TIME AND ADJUST FOR ANY
	NEW COLLISIONS THAT HAVE ARRISEN DUE TO THE COMPRESSION.  RIGHT NOW
	EVERY TIME THE SYSTEM IS FORMATTED, THE ADJUSTMENT GETS BETTER.
 */
/*******************************/
/* SOMEWHERE THE START OF THE MEASURE SHOULD BE RECALUCLATED TO MAKE SURE
IT IS PAST THE KEYSIG AND TIME SIG */
/*******************************/
/*
	This is called when the system is completed or a menu item is called.
	1) for each measure in the system, format all Beats
	2) stretch each Measure proportionally
	3) check and adjust for accidental or note collisions
 */
/**************************/
/**************************/
- (id)init
{
    [super init];
    sysWrapType = 0;
    staffType = 0;
    clefType = 0;
    barlineItem = 0;
    braceItem = 0;
    return self;
}
/*******************************/
/*******************************/
/*
	Format the page by recalculating each system
 */
/*******************************/
/*******************************/
- (void)formatAllPagesInScore:(ScoreView *)score
{
	NSEnumerator *enum1 = [[score pageList] objectEnumerator];
	id page;
	while ((page = [enum1 nextObject])) {
		[self forceFormatPage:page];
	}
}
/*******************************/
- (void)formatAllPages  /* called by extraction and by MidiRecorder */
{
    NSEnumerator *enum1 = [[SCORE pageList] objectEnumerator];
    id page;
    while ((page = [enum1 nextObject])) {
        [self forceFormatPage:page];
    }
}
/*******************************/
- (void)formatPage:(Page *)page
{
    if ([controller autoFormat]) [self forceFormatPage:page];
}
/*******************************/
- (void)forceFormatPage:(Page *)page
{
    NSEnumerator *enum1 = [[page systemList] objectEnumerator];
    id system;
    while ((system = [enum1 nextObject])) {
        [self singleFormatSystem:system];
    }
}
/*******************************/
- (void)singleFormatSystem:(System *)system
{
    register int i;
    float blPosition = [system lastBarline];
	if (![system isLocked]) {
	
		[self countSystemDensity:system]; 
	
		for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
			[self formatAllBeats:i usingIndex:i-[system firstMeasure]];
		}
		[system recalcSystem];
		[system stretchMeasuresTo:blPosition];
		[system adjustImages];
		if ([controller shouldFormatNotes]) {
			for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
				[self checkCollisions:i];
			}
		}
		if ([controller shouldFormatLyrics]) {
			for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
				[self checkLyricCollisons:i];
			}
		}
//		[system checkAllTimeSigs];
		if ([SCORE multiPageDisplay]) [system refreshSystem];
		else if ([SCORE onThisPage:[system firstMeasure]]) [system refreshSingleSystem];
		else [system recalcImages];
		[system checkStaffBreaks];
	}
}
/*******************************/
/*******************************/
/*******************************/
- (void)formatSystemsFrom:(int)startSystem
{
    register int i;
    NSMutableArray *pList = [SCORE pageList];
    NSMutableArray *sList = [[SCORE page] systemList];
    for (i = startSystem; i < [sList count]; i++) {
        [self formatTheSystem:[sList objectAtIndex:i]];
    }
    for (i = [SCORE cPage] + 1; i < [pList count]; i++) {
        [self formatPage:[pList objectAtIndex:i]];
    }
}
/*******************************/
/*******************************/
- (void)forceFormatSystemsFrom:(int)startSystem
{
    register int i;
    NSMutableArray *pList = [SCORE pageList];
    NSMutableArray *sList = [[SCORE page] systemList];
     for (i = startSystem; i < [sList count]; i++) {
        [self forceFormatSystem:[sList objectAtIndex:i]];
    }
    for (i = [SCORE cPage] + 1; i < [pList count]; i++) {
        [self forceFormatPage:[pList objectAtIndex:i]];
    }
}
/*******************************/
- (void)formatTheSystem:(System *)system
{
    if ([controller autoFormat]) [self forceFormatSystem:system];
}
/*******************************/
// UNDER NEW UPDATE METHODS, cause a redraw of the systemRect
- (void)forceFormatSystem:(System *)system
{
    register int i;
	
    float blPosition = [system lastBarline];
	if (![system isLocked]) {
	
		[self countSystemDensity:system];
	
		for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
			[self formatAllBeats:i usingIndex:i-[system firstMeasure]];
		}
		[system recalcSystem];
		[system stretchMeasuresTo:blPosition];
		[system adjustImages];
		
		if ([controller shouldFormatNotes]) {
			for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
				[self checkCollisions:i];
			}
		}
		if ([controller shouldFormatLyrics]) {
			for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
				[self checkLyricCollisons:i];
			}
		}

		if ([SCORE multiPageDisplay]) [system refreshSystem];
		else if ([SCORE onThisPage:[system firstMeasure]]) [system refreshSystem];
		else [system recalcImages];
		[system checkStaffBreaks];
		
		
	}
}
/*******************************/
/*******************************/
/*******************************/
- (void)formatPageToEnd:(Page *)page
{
    if ([controller autoFormat]) [self forceFormatPageToEnd:page];
}
/*******************************/
- (void)forceFormatPageToEnd:(Page *)page
{
    NSEnumerator *enum1 = [[page systemList] objectEnumerator];
    id system;
    while ((system = [enum1 nextObject])) {
        [self singleFormatSystemToEnd:system];
    }
}
/*******************************/
- (void)formatSystemsToEndFrom:(int)startSystem
{
    if ([controller autoFormat]) [self forceFormatSystemsToEndFrom:startSystem];
}
/*******************************/
- (void)forceFormatSystemsFrom:(System *)startSystem to:(System *)endSystem
{
	ScoreView *score = SCORE;
	while (startSystem && startSystem != endSystem) {
		[self forceFormatSystem:startSystem];
		startSystem = [score nextSystem:startSystem];
	}
	if (startSystem) [self forceFormatSystem:startSystem];
}
/*******************************/
- (void)forceFormatSystemsFrom:(System *)startSystem upTo:(System *)endSystem
{
	ScoreView *score = SCORE;
	while (startSystem && startSystem != endSystem) {
		[self forceFormatSystem:startSystem];
		startSystem = [score nextSystem:startSystem];
	}
}
/*******************************/
- (void)forceFormatSystemsToEndFrom:(int)startSystem
{
    register int i;
    NSMutableArray *pList = [SCORE pageList];
    NSMutableArray *sList = [[SCORE page] systemList];
    for (i = startSystem; i < [sList count]; i++) {
        [self forceFormatSystem:[sList objectAtIndex:i]];
    }
    for (i = [SCORE cPage] + 1; i < [pList count]; i++) {
        [self forceFormatPage:[pList objectAtIndex:i]];
    }
}
/*******************************/
- (void)formatSystemToEnd:(System *)system
{
    if ([controller autoFormat]) [self forceFormatSystemToEnd:system];
}
/*******************************/
- (void)singleFormatSystemToEnd:(System *)system
{
    register int i;	
	[self countSystemDensity:system]; 
	for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
		[self formatAllBeats:i usingIndex:i-[system firstMeasure]];
	}
    [system recalcSystem];
    [system stretchMeasures];
    [system adjustImages];
    if ([controller shouldFormatNotes]) {
        for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
            [self checkCollisions:i];
        }
    }
    if ([controller shouldFormatLyrics]) {
        for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
            [self checkLyricCollisons:i];
        }
    }
//	[system checkAllTimeSigs];
	if ([SCORE multiPageDisplay]) [system refreshSingleSystem];
	else if ([SCORE onThisPage:[system firstMeasure]]) [system refreshSingleSystem];
    else [system recalcImages];
    [system checkStaffBreaks];
}
/*******************************/
- (void)forceFormatSystemToEnd:(System *)system
{
    register int i;
	[self countSystemDensity:system]; 	
	for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
		[self formatAllBeats:i usingIndex:i-[system firstMeasure]];
	}
    [system recalcSystem];
    [system stretchMeasures];
    [system adjustImages];
    if ([controller shouldFormatNotes]) {
        for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
            [self checkCollisions:i];
        }
    }
    if ([controller shouldFormatLyrics]) {
        for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
            [self checkLyricCollisons:i];
        }
    }
//	[system checkAllTimeSigs];
	if ([SCORE multiPageDisplay]) [system refreshSystem];
    else if ([SCORE onThisPage:[system firstMeasure]]) [system refreshSystem];
    else [system recalcImages];
    [system checkStaffBreaks];
}
/*******************************/
/*******************************/
/*******************************/
- (void)formatSystemsNoRefreshFrom:(int)startSystem
{
    register int i;
    for (i = startSystem; i < [[[SCORE page] systemList] count]; i++) {
        [self formatSystemNoRefresh:[[[SCORE page] systemList] objectAtIndex:i]];
    }
}
/*******************************/
- (void)formatSystemNoRefresh:(System *)system
{
    register int i;
    float blPosition = [system lastBarline];
	if (![system isLocked]) {
		if ([controller autoFormat]) {
			[self countSystemDensity:system]; 
			
			for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
				[self formatAllBeats:i usingIndex:i-[system firstMeasure]];
			}
			[system recalcSystem];
			[system stretchMeasuresTo:blPosition];
			[system adjustImages];
			if ([controller shouldFormatNotes]) {
				for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
					[self checkCollisions:i];
				}
			}
			if ([controller shouldFormatLyrics]) {
				for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
					[self checkLyricCollisons:i];
				}
			}
			[system recalcImages];
			[system checkStaffBreaks];
		}
	}
}
/*******************************/
/*******************************/
/*******************************/
- (void)formatMeasuresWithinSystem:system
{
    register int i;
    float blPosition = [system lastBarline];
	if (![system isLocked]) {
		for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
			[self formatBeatsInMeasure:i];
		}
		[system recalcSystem];
		[system stretchMeasuresTo:blPosition];
		[system adjustImages];
		if ([controller shouldFormatNotes]) {
			for (i = [system firstMeasure]; i <= [system lastMeasure]; i++) {
				[self checkLocalCollisions:i];
			}
		}
		if ([SCORE multiPageDisplay]) [system refreshSystem];
		else if ([SCORE onThisPage:[system firstMeasure]]) [system refreshSystem];
		else [system recalcImages];
		[system checkStaffBreaks];
	}
}
/*******************************/
/*******************************/
/*******************************/
/*
	This is checks each voice for accidental or note collisions
	and adjusts the beatPoint if necessary. Since the measures have
	already been stretched, the extra space needed must be borrowed from
	somewhere else.
 */
/*******************************/
- (void)checkCollisions:(int)mNum
{
    int j,start;
    NWImage *note;
    float x1,x2;
    NSRect theRect;
    NSMutableArray *notes, *aVoice;
    NSMutableArray *voices = [SCORE voices];
    NSEnumerator *enum1 = [voices objectEnumerator];
    BOOL includeG = [controller shouldCountGraphicNotes];
    while ((aVoice = [enum1 nextObject])) {
        notes = [[aVoice objectAtIndex:mNum] noteList];
        if ([notes count] > 1) {
            start = [self firstNoteOrRest:notes];
            if (start != NO_NOTES_FOUND) {
                theRect = [[notes objectAtIndex:start] getImageRect];
                for (j = start + 1; j < [notes count]; j++) {
                    note = [notes objectAtIndex:j];
                    if (isAnyNoteOrRestNotWhole([note routineCode])) {
                        if ((includeG && isAGraceImage([note routineCode])) ||
                            isANoteOrRest([note routineCode])) {
                            x1 = theRect.origin.x;
                            x2 = x1 + theRect.size.width + MINIMUM_SPACE;
                            theRect = [note getImageRect];
                            if (theRect.origin.x < x2) {
                                [self fixCollisionOf:note by:(x2 - theRect.origin.x)];
                            }
                        }
                    }
                }
            }
        }
    }
}
/*******************************/
- (void)checkLyricCollisons:(int)mNum
{
    int j,start,verseNum;
    float x1,x2;
    id image;
    NSMutableArray *notes, *aVoice;
    NSMutableArray *voices = [SCORE voices];
    NSEnumerator *enum1 = [voices objectEnumerator];
    NSRect theRect;
    while ((aVoice = [enum1 nextObject])) {
        notes = [[aVoice objectAtIndex:mNum] noteList];
        if ([notes count] > 1) {
            start = [self firstLyric:notes];
            if (start != NO_NOTES_FOUND) {
                theRect = [[notes objectAtIndex:start] getImageRect];
                verseNum = [[notes objectAtIndex:start] verse];
                for (j = start + 1; j < [notes count]; j++) {
                    image = [notes objectAtIndex:j];
                    if ([image routineCode] == LYRICS) {
                        if (verseNum == [image verse]) {
                            x1 = theRect.origin.x;
                            x2 = x1 + theRect.size.width + MINIMUM_LYRIC_SPACE;
                            theRect = [image getImageRect];
                            if (theRect.origin.x < x2) {
                                [self fixCollisionOf:image by:(x2 - theRect.origin.x)];
                            }
                        }
                        verseNum = [image verse];
                    }
                }
            }
        }
    }
}
/*******************************/
- (void)checkLocalCollisions:(int)mNum
{
    int j,start;
    float x1,x2;
    NSMutableArray *notes, *aVoice;
    NSMutableArray *voices = [SCORE voices];
    NWImage *note;
    BOOL includeG = [controller shouldCountGraphicNotes];
    NSRect theRect;
    NSEnumerator *enum1 = [voices objectEnumerator];
    while ((aVoice = [enum1 nextObject])) {
        notes = [[aVoice objectAtIndex:mNum] noteList];
        if ([notes count] > 1) {
            start = [self firstNoteOrRest:notes];
            if (start != NO_NOTES_FOUND) {
                theRect = [[notes objectAtIndex:start] getImageRect];
                for (j = start + 1; j < [notes count]; j++) {
                    note = [notes objectAtIndex:j];
                    if (isAnyNoteOrRestNotWhole([note routineCode])) {
                        if ((includeG && isAnyGraceNote([note routineCode])) ||
                            isANoteOrRest([note routineCode])) {
                            x1 = theRect.origin.x;
                            x2 = x1 + theRect.size.width + MINIMUM_SPACE;
                            theRect = [note getImageRect];
                            if (theRect.origin.x < x2) {
                                [self fixLocalCollisionOf:note by:(x2 - theRect.origin.x)];
                            }
                        }
                    }
                }
            }
        }
    }
}
/*******************************/
- (void)fixLocalCollisionOf:(id)note by:(float)distance
{
    id theSpine = [SCORE spineFromMeasure:[note measureNum]];
    float bPos = [note beatPos];
    [theSpine changeLocalBeatPoint:bPos by:distance];
}
/*******************************/
- (int)firstNoteOrRest:(NSMutableArray *)nList
{
    id image;
    NSEnumerator *enum1 = [nList objectEnumerator];
    int count = 0;
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRestNotWhole([image routineCode])) {
            return count;
        }
        count++;
    }
    return NO_NOTES_FOUND;
}
/*******************************/
- (int)firstLyric:(NSMutableArray *)nList
{
    id image;
    int count = 0;
    NSEnumerator *enum1 = [nList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == LYRICS) {
            return count;
        }
        count++;
    }
    return NO_NOTES_FOUND;
}
/*******************************/
/*
	Fix the collision by adjusting the rest of the images to the right.
 */
/*******************************/
- (void)fixCollisionOf:(id)note by:(float)distance
{
    id theSpine = [SCORE spineFromMeasure:[note measureNum]];
    float bPos = [note beatPos];

//	[theSpine changeBeatPoint:bPos by:distance];

	[theSpine changeLocalBeatPoint:bPos by:distance];
	
}
/*******************************/
/*
	This is called when the system is completed.
	1) for each Beat, count the number of rhythmic events
	2) calculate the default size for the number of events
 */
/*******************************/

/*******************************/
- (void)formatAllBeats:(int)mNum usingIndex:(int)measureIndex
{
	int startIndex = measureIndexArray[measureIndex];
	MeasureInfo *mInfo = [[SCORE mInfoList] objectAtIndex:mNum];
	MSpine *mSpine = [SCORE spineFromMeasure:mNum];
	int numBeats = (int)[mInfo numBeats];
	float distance;
	int i;
	float stretchFactor = [controller getCompressionFactor];
	if (stretchFactor >= MAX_COMPRESSION) {
        for (i = 0; i < numBeats; i++) {
            distance = HOR_UNIT * 2;
            distance = distance * [mInfo rigidBeatFormatter];
            [mSpine changeBeatSize:i to:distance];
        }
    }
    else {
		for (i = 0; i < numBeats; ++i) {
			distance = globalBeatDistanceArray[startIndex + i];
			[mSpine changeBeatSize:i to:distance];
		}
	}
}
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
- (void)formatAllBeats:(int)mNum
{
    int beatNotes,by2;
    register int i;
    int totalNotes = [self countNotes:mNum];
    MeasureInfo *mInfo = [[SCORE mInfoList] objectAtIndex:mNum];
    MSpine *mSpine = [SCORE spineFromMeasure:mNum];
    int numBeats = (int)[mInfo numBeats];
    float distance, numberBeats;
    float stretchFactor = [controller getCompressionFactor];
    if (stretchFactor >= MAX_COMPRESSION) {
        for (i = 0; i < numBeats; i++) {
            distance = HOR_UNIT * 2;
            distance = distance * [mInfo rigidBeatFormatter];
            [mSpine changeBeatSize:i to:distance];
        }
    }
    else {
        if (totalNotes < 2) {
            numberBeats = 0.25;  // this could be altered to make empty measures smaller.....  (if totalNotes == 0) 
            for (i = 0; i < numBeats; i++) {
                numberBeats = numberBeats * stretchFactor;
                by2 = khlog2(stretchFactor, &numberBeats);
                distance = (by2 + numberBeats) * HOR_UNIT;
                distance = distance * [mInfo beatFormatter];
                [mSpine changeBeatSize:i to:distance];
            }
        }
        else {
            for (i = 0; i < numBeats; i++) {
                beatNotes = formatArray[i];
				distance = beatDistanceArray[i];
                [mSpine changeBeatSize:i to:distance];
            }
        }
    }
    [mSpine resetAllBeats];
}
/*******************************/
/*
 Count the number of notes in the measure - mNum.  If the note is at
 a unique beat position, increment the counter and place the beatPos
 in the global array beatCounter. The total number of beat positions
 is returned and the beatCounter array is filled.
 */
/*******************************/
/** IMPROVED COUNT NOTES ROUTINE **/
/*******************************/
- (void)countSystemDensity:(System *)sys
{
    MeasureInfo *mInfo;
	int numBeats, totalNotes;
	int i;
	int measureCounter = 0;
	int indexStart = 0;
	float availableWidth = [sys availableWidth]; 
	float distance = 0.0;
	float steal, calc, steal1, steal2, steal3;
	int stealCountMain, stealCountSec, stealCountTer;
	float systemBeatCount = 0.0;
	
	[sys rebuildSystemSpineExceptIndent];
	
	for (i = [sys firstMeasure]; i <= [sys lastMeasure]; i++) {
		totalNotes = [self countNotes:i startingAt:indexStart];
		measureIndexArray[measureCounter] = indexStart;
		mInfo = [[SCORE mInfoList] objectAtIndex:i];
		numBeats = (int)[mInfo numBeats];		
		indexStart += numBeats;
		measureCounter++;
	}
	measureIndexArray[measureCounter] = indexStart;  // this is the last one...
	measureIndexArray[measureCounter+1] = -1;
	
	for (i = 0; i < indexStart; ++i) { 
		systemBeatCount += globalBeatDistanceArray[i];
	}
	calc = availableWidth / systemBeatCount;
	for (i = 0; i < indexStart; ++i) {
		globalBeatDistanceArray[i] = globalBeatDistanceArray[i] * calc;
		if (globalBeatDistanceArray[i] < globalMinDistanceArray[i]) globalBeatDistanceArray[i] = globalMinDistanceArray[i];
	}		
	systemBeatCount = 0.0;
	for (i = 0; i < indexStart; ++i) { 
		distance = globalBeatDistanceArray[i];
		systemBeatCount += distance;
	}
	calc = availableWidth / systemBeatCount;
	for (i = 0; i < indexStart; ++i)  globalBeatDistanceArray[i] *= calc;  // scale it one more time....
	if (systemBeatCount - availableWidth > 4.0) {
		steal = systemBeatCount - availableWidth;
		stealCountMain = stealCountSec = stealCountTer = 0;
		steal1 = steal2 = steal3 = 0.0;
		for (i = 0; i < indexStart; ++i) {
			if (globalMinDistanceArray[i] == 0.0) stealCountSec++;
			else {
				calc = globalMinDistanceArray[i] / globalBeatDistanceArray[i];
				if (calc < 0.25) stealCountMain++;
				else if (calc < 0.5) stealCountSec++;
				else if (calc < 0.85) stealCountTer++;
			}	
		}
		if (stealCountMain > 0 && stealCountSec > 0 && stealCountTer > 0){
			steal1 = (steal * 0.75) / stealCountMain;
			steal2 = (steal * 0.15) / stealCountSec;
			steal3 = (steal * 0.10) / stealCountTer;
		}
		else if (stealCountMain > 0 && stealCountSec > 0 && stealCountTer == 0) {
			steal1 = (steal * 0.75) / stealCountMain;
			steal2 = (steal * 0.25) / stealCountSec;
			steal3 = 0.0;
		}
		else if (stealCountMain > 0 && stealCountSec == 0 && stealCountTer > 0) {
			steal1 = (steal * 0.75) / stealCountMain;
			steal2 = 0.0;
			steal3 = (steal * 0.25) / stealCountTer;
		}
		else if (stealCountMain == 0 && stealCountSec > 0 && stealCountTer > 0) {
			steal1 = 0.0;
			steal2 = (steal * 0.6) / stealCountSec;
			steal3 = (steal * 0.4) / stealCountTer;
		}
		else if (stealCountMain > 0 && stealCountSec == 0 && stealCountTer == 0) {
			steal1 = steal / stealCountMain;
			steal2 = 0.0;
			steal3 = 0.0;
		}
		else if (stealCountMain == 0 && stealCountSec > 0 && stealCountTer == 0) {
			steal1 = 0.0;
			steal2 = steal  / stealCountSec;
			steal3 = 0.0;
		}
		else if (stealCountMain == 0 && stealCountSec == 0 && stealCountTer > 0) {
			steal1 = 0.0;
			steal2 = 0.0;
			steal3 = steal  / stealCountTer;
		}
		for (i = 0; i < indexStart; ++i) {
			if (globalMinDistanceArray[i] == 0.0) {
				if (steal2 > globalBeatDistanceArray[i] + 4.0)  globalBeatDistanceArray[i] -= steal2;
				else globalBeatDistanceArray[i] = 4.0;
			}
			else {
				calc = globalMinDistanceArray[i] / globalBeatDistanceArray[i];
				if (calc < 0.25) {
					if (steal1 < globalBeatDistanceArray[i] + 4.0)  globalBeatDistanceArray[i] -= steal1;
					else globalBeatDistanceArray[i] = 4.0;
				}
				else if (calc < 0.5) {
					if (steal2 < globalBeatDistanceArray[i] + 4.0)  globalBeatDistanceArray[i] -= steal2;
					else globalBeatDistanceArray[i] = 4.0;
				}
				else if (calc < 0.85) {
					if (steal3 < globalBeatDistanceArray[i] + 4.0)  globalBeatDistanceArray[i] -= steal3;
					else globalBeatDistanceArray[i] = 4.0;
				}
			}	
		}
	}
}
/*******************************/
- (int)countNotes:(int)mNum startingAt:(int)indexStart
{
    NSMutableArray *notes, *aVoice;
    NSMutableArray *voices = [SCORE voices];
    NSEnumerator *enum1 = [voices objectEnumerator];
    NSEnumerator *enum2;
    id note;
	float stretchFactor, beatNotes, numberBeats, distance, by2, aWidth;
    register int i,j, k;
    int whichBeat;
    int maxNotes = 0;
	float maxDist = 0.0;
	MeasureInfo *mInfo = [[SCORE mInfoList] objectAtIndex:mNum];
	MSpine *mSpine = [SCORE spineFromMeasure:mNum];

    int numBeats = [mInfo numBeats];   
    for (i = 0; i < numBeats; i++) {
		formatArray[i] = 0;
		formatDistArray[i] = 0.0;
		beatDistanceArray[i] = 0.0;
	}
    while ((aVoice = [enum1 nextObject])) {
        for (j = 0; j < numBeats; j++) {
			counterArray[j] = 0;
			minDistArray[j] = 0.0;
		}
        notes = [[aVoice objectAtIndex:mNum] noteList];
        enum2 = [notes objectEnumerator];
        while ((note = [enum2 nextObject])) {
			if ([controller shouldCountGraphicNotes]) {
                if (isAnyNoteOrRest ([note routineCode])) {
                    whichBeat = (int)[note beatPos];
                    counterArray[whichBeat] += 1;
					if (isAnyNote([note routineCode]) && whichBeat > 0 && [note accidental] != NOACC && [note accOn] && fmod([note beatPos], 1.0) == 0.0) {
						aWidth = [note accidentalWidth];
						if (whichBeat > 0) minDistArray[whichBeat-1] += aWidth;
						minDistArray[whichBeat] += ([note imageWidth] - aWidth);			
					}
					else {
						if (whichBeat > 0) minDistArray[whichBeat] += [note imageWidth];
						else minDistArray[whichBeat] += ([note imageWidth] - [note accidentalWidth]);
					}
				}
            }
            else {
                if (isANoteOrRest ([note routineCode])) {
                    whichBeat = (int)[note beatPos];
                    counterArray[whichBeat] += 1;
					if (isAnyNote([note routineCode]) && whichBeat > 0 && [note accidental] != NOACC && [note accOn] && fmod([note beatPos], 1.0) == 0.0) {
						aWidth = [note accidentalWidth];
						if (whichBeat > 0) minDistArray[whichBeat-1] += aWidth;
						minDistArray[whichBeat] += ([note imageWidth] - aWidth);			
					}
					else {
						if (whichBeat > 0) minDistArray[whichBeat] += [note imageWidth];
						else minDistArray[whichBeat] += ([note imageWidth] - [note accidentalWidth]);
					}
				}
            }
        }
        for (k = 0; k < numBeats; k++) {
            if (counterArray[k] > formatArray[k])
                formatArray[k] = counterArray[k];
			if (minDistArray[k] > formatDistArray[k]) 
				formatDistArray[k] = minDistArray[k];
        }
    }
    stretchFactor = [controller getCompressionFactor];	
	for (k = 0; k < numBeats; ++k) {
		maxNotes += formatArray[k];
		maxDist += formatDistArray[k];
	}
	for (k = 0; k < numBeats; k++) {
		if ([mSpine compressionFactor] > 0) {
			numberBeats = (SINGLE_BEAT / numBeats) / ([mSpine compressionFactor]);
		}
		else if (maxNotes < 2) numberBeats = (SINGLE_BEAT / numBeats);  // this was 0.25...
		else {
			beatNotes = formatArray[k]; // this is the max notes in the beat
			if (beatNotes == 0) numberBeats = SINGLE_BEAT;
			else if (beatNotes == 1) numberBeats = EXTRA_BEAT;
			else if (beatNotes == 2) numberBeats = DOUBLE_BEAT;
			else numberBeats = (float)beatNotes;
		}
		numberBeats = numberBeats * stretchFactor;
		by2 = khlog2(stretchFactor, &numberBeats);
		distance = (by2 + numberBeats) * HOR_UNIT;
// KAH WORKING HERE>..		
		if ([mSpine compressionFactor] == 0)	
			distance = distance * [mInfo beatFormatter];
		else {
			distance = (HOR_UNIT * 1.5) / [mSpine compressionFactor]; // should be about 1.5 * standard measure size....
		}
		
// KAH working here...		
		globalBeatDistanceArray[indexStart + k] = distance;
		globalMinDistanceArray[indexStart + k] = formatDistArray[k];
    }
    return maxNotes;
}
/*******************************/
- (int)countNotes:(int)mNum
{		
    NSMutableArray *notes, *aVoice;
    NSMutableArray *voices = [SCORE voices];
    NSEnumerator *enum1 = [voices objectEnumerator];
    NSEnumerator *enum2;
    id note;
	float stretchFactor, beatNotes, numberBeats, distance, by2, aWidth;
    register int i,j, k;
    int whichBeat;
    int maxNotes = 0;
	float maxDist = 0.0;
	MeasureInfo *mInfo = [[SCORE mInfoList] objectAtIndex:mNum];
    int numBeats = [mInfo numBeats];   
    for (i = 0; i < numBeats; i++) {
		formatArray[i] = 0;
		formatDistArray[i] = 0.0;
		beatDistanceArray[i] = 0.0;
	}
    while ((aVoice = [enum1 nextObject])) {
        for (j = 0; j < numBeats; j++) {
			counterArray[j] = 0;
			minDistArray[j] = 0.0;
		}
        notes = [[aVoice objectAtIndex:mNum] noteList];
        enum2 = [notes objectEnumerator];
        while ((note = [enum2 nextObject])) {
            if ([controller shouldCountGraphicNotes]) {
                if (isAnyNoteOrRest ([note routineCode])) {
                    whichBeat = (int)[note beatPos];
                    counterArray[whichBeat] += 1;
					if (isAnyNote([note routineCode]) && whichBeat > 0 && [note accidental] != NOACC && [note accOn] && fmod([note beatPos], 1.0) == 0.0) {
						aWidth = [note accidentalWidth];
						if (whichBeat > 0) minDistArray[whichBeat-1] += aWidth;
						minDistArray[whichBeat] += ([note imageWidth] - aWidth);			
					}
					else {
						minDistArray[whichBeat] += [note imageWidth];
					}
				}
            }
            else {
                if (isANoteOrRest ([note routineCode])) {
                    whichBeat = (int)[note beatPos];
                    counterArray[whichBeat] += 1;
					if (isAnyNote([note routineCode]) && whichBeat > 0 && [note accidental] != NOACC && [note accOn] && fmod([note beatPos], 1.0) == 0.0) {
						aWidth = [note accidentalWidth];
						if (whichBeat > 0) minDistArray[whichBeat-1] += aWidth;
						minDistArray[whichBeat] += ([note imageWidth] - aWidth);			
					}
					else {
						minDistArray[whichBeat] += [note imageWidth];
					}
				}
            }
        }
        for (k = 0; k < numBeats; k++) {
            if (counterArray[k] > formatArray[k])
                formatArray[k] = counterArray[k];
			if (minDistArray[k] > formatDistArray[k]) 
				formatDistArray[k] = minDistArray[k];
        }
    }
    stretchFactor = [controller getCompressionFactor];
    for (k = 0; k < numBeats; k++) {
        maxNotes += formatArray[k];
		maxDist += formatDistArray[k];
		beatNotes = formatArray[k]; // this is the max notes in the beat
		if (formatArray[k] < 2) numberBeats = 0.25;
		else {
			if (beatNotes == 0) numberBeats = SINGLE_BEAT;
			else if (beatNotes == 1) numberBeats = EXTRA_BEAT;
			else if (beatNotes == 2) numberBeats = DOUBLE_BEAT;
			else numberBeats = (float)beatNotes;
		}
		numberBeats = numberBeats * stretchFactor;
		by2 = khlog2(stretchFactor, &numberBeats);
		distance = (by2 + numberBeats) * HOR_UNIT;
		distance = distance * [mInfo beatFormatter];
		if (distance < formatDistArray[k]) {
			distance = formatDistArray[k];
		}
		beatDistanceArray[k] = distance;
		//ADDED...
    }
    return maxNotes;
}
/*******************************/
/*******************************/
/*******************************/
/*******************************/
/*******************************/
- (void)oldFormatAllBeats:(int)mNum
{
    int beatNotes,by2;
    register int i;
    int totalNotes = [self countNotes:mNum];
    MeasureInfo *mInfo = [[SCORE mInfoList] objectAtIndex:mNum];
    MSpine *mSpine = [SCORE spineFromMeasure:mNum];
    int numBeats = (int)[mInfo numBeats];
    float distance, numberBeats;
    float stretchFactor = [controller getCompressionFactor];
    if (stretchFactor >= MAX_COMPRESSION) {
        for (i = 0; i < numBeats; i++) {
            distance = HOR_UNIT * 2;
			distance = distance * [mInfo rigidBeatFormatter];
            [mSpine changeBeatSize:i to:distance];
        }
    }
    else {
        if (totalNotes < 2) {
            numberBeats = 0.25;
            for (i = 0; i < numBeats; i++) {
                numberBeats = numberBeats * stretchFactor;
                by2 = khlog2(stretchFactor, &numberBeats);
                distance = (by2 + numberBeats) * HOR_UNIT;
                distance = distance * [mInfo beatFormatter];
                [mSpine changeBeatSize:i to:distance];
            }
        }
        else {
            for (i = 0; i < numBeats; i++) {
                beatNotes = formatArray[i];
                if (beatNotes == 0) numberBeats = SINGLE_BEAT;
                else if (beatNotes == 1) numberBeats = EXTRA_BEAT;
                else if (beatNotes == 2) numberBeats = DOUBLE_BEAT;
                else numberBeats = (float)beatNotes;
				numberBeats = numberBeats * stretchFactor;
				by2 = khlog2(stretchFactor, &numberBeats);
				distance = (by2 + numberBeats) * HOR_UNIT;
				distance = distance * [mInfo beatFormatter];
				[mSpine changeBeatSize:i to:distance];
            }
        }
    }
    [mSpine resetAllBeats];
}

/*******************************/
/*
	formats the Beats only inside the Measure
	collision checks may still cause the beat positions to alter
 */
/*******************************/
- (void)formatBeatsInMeasure:(int)mNum
{
    int beatNotes,by2;
    register int i;
    int totalNotes = [self countNotes:mNum];
    MeasureInfo *mInfo = [[SCORE mInfoList] objectAtIndex:mNum];
    MSpine *mSpine = [SCORE spineFromMeasure:mNum];
    float tWidth = [mSpine mWidth];
    int numBeats = (int)[mInfo numBeats];
    float distance, numberBeats, totalDistance;
    float stretchFactor = [controller getCompressionFactor];
    totalDistance = 0.0;
    if (stretchFactor >= MAX_COMPRESSION) {
        for (i = 0; i < numBeats; i++) {
            distance = HOR_UNIT * 2;
            distance = distance * [mInfo rigidBeatFormatter];
            calcArray[i] = distance;
            totalDistance += distance;
        }
    }
    else {
        if (totalNotes < 2) {
            numberBeats = 0.25;
            for (i = 0; i < numBeats; i++) {
                numberBeats = numberBeats * stretchFactor;
                by2 = khlog2(stretchFactor, &numberBeats);
                distance = (by2 + numberBeats) * HOR_UNIT * [mInfo beatFormatter];
                calcArray[i] = distance;
                totalDistance += distance;
            }
        }
        else {
            for (i = 0; i < numBeats; i++) {
                beatNotes = formatArray[i];
                if (beatNotes == 0) numberBeats = SINGLE_BEAT;
                else if (beatNotes == 1) numberBeats = EXTRA_BEAT;
                else if (beatNotes == 2) numberBeats = DOUBLE_BEAT;
                else numberBeats = (float)beatNotes;
                numberBeats = numberBeats * stretchFactor;
                by2 = khlog2(stretchFactor, &numberBeats);
                distance = (by2 + numberBeats) * HOR_UNIT * [mInfo beatFormatter];
                calcArray[i] = distance;
                totalDistance += distance;
            }
        }
    }
    for (i = 0; i < numBeats; i++)
        [mSpine changeBeatSize:i to:tWidth * (calcArray[i]/totalDistance)];
    [mSpine resetAllBeats];
}

/*******************************/
/*
	checks the beatCounter up to counter and returns YES
	if the beatPos is unique.
 */
/*******************************/
- (BOOL)isNewBeatPos:(float)bPos :(int)counter
{
    int i;
    for (i = 0; i < counter; i++) {
        if (beatCounter[i] == bPos) return NO;
    }
    return YES;
}
/*******************************/
/*
	set the Controller (called from Controller when Application
                     has initialized).
 */
/**************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/**************************/
/*
	This routine passes measures from the current system through to the
	end of the document.  The last addNum measures are deleted from the
	last system of the document.  This is done to avoid continually adding
	another page every time the number of measures in a system is reduced.
 */
/**********************************************************/
/******* WRAPPING MEASURES FROM SYSTEM TO SYSTEM  *********/
/**********************************************************/
// this looks for locked systems and sets that as the final system... to alter
/******************/
- (System *)findLastSystemStarting:(System *)firstSystem
{
	ScoreView *score = SCORE;
	System *cSystem = firstSystem;
	System *prevSystem = cSystem;
	System *lastSystem = [[[[SCORE pageList] lastObject] systemList] lastObject];
	if ([cSystem isLocked]) return cSystem;
	while (cSystem && cSystem != lastSystem) {
		prevSystem = cSystem;
		cSystem = [score nextSystem:cSystem];
		if ([cSystem isLocked]) return prevSystem;
	}
	return lastSystem; 
}
/******************/
- (void)sendMeasuresNoFormat:(int)addNum fromSystem:system 
{
	ScoreView *score = SCORE;
    System *firstSystem = system;
	System *lastSystemInScore = [[[[score pageList] lastObject] systemList] lastObject];
	System *lastSystem = [self findLastSystemStarting:firstSystem];
	while (system && system != lastSystem) {
        system = [self wrapDown:system :addNum];
    }
    if (system == lastSystemInScore) {
		addNum = [system lastMeasuresAreEmpty:addNum];
		if (addNum > 0) {
			[system deleteLastMeasures:addNum];
			[SCORE deleteMeasures:addNum];
		}
	}
    [[score findPageOfSystem:lastSystem] resetPageMeasures];
    if ([score measureNumberType] == SYSTEM_START)
        [score rebuildMeasureNumbersFrom:[firstSystem firstMeasure] to:[lastSystem lastMeasure]];
    [score rebuildKeySigFrom:[firstSystem firstMeasure] to:[lastSystem lastMeasure]];
    [score checkClefsFrom:firstSystem to:lastSystem];
	[score checkCautionaryTimeSigsFrom:firstSystem to:lastSystem];
	[score checkCautionaryKeySigsFrom:firstSystem to:lastSystem];
    if ([score cMeasure] > [[score page] lastMeasure])
        [score setCMeasure:[[score page] lastMeasure]];	
}

/******************/
- (void)sendMeasures:(int)addNum fromSystem:system
{
	ScoreView *score = SCORE;
    System *firstSystem = system;
	System *lastSystemInScore = [[[[score pageList] lastObject] systemList] lastObject];
	System *lastSystem = [self findLastSystemStarting:firstSystem];
	[controller setActivity:FORMATTING];
	while (system && system != lastSystem) {
        system = [self wrapDown:system :addNum];
    }
    if (system == lastSystemInScore) {
		addNum = [system lastMeasuresAreEmpty:addNum];
		if (addNum > 0) {
			[system deleteLastMeasures:addNum];
			[SCORE deleteMeasures:addNum];
		}
	}
    [[score findPageOfSystem:lastSystem] resetPageMeasures];
    if ([score measureNumberType] == SYSTEM_START)
        [score rebuildMeasureNumbersFrom:[firstSystem firstMeasure] to:[lastSystem lastMeasure]];
    [score rebuildKeySigFrom:[firstSystem firstMeasure] to:[lastSystem lastMeasure]];
    [score checkClefsFrom:firstSystem to:lastSystem];
	[score checkCautionaryTimeSigsFrom:firstSystem to:lastSystem];
	[score checkCautionaryKeySigsFrom:firstSystem to:lastSystem];
	
    [self forceFormatSystemsFrom:firstSystem to:lastSystem];
	
    if ([score cMeasure] > [[score page] lastMeasure]) [score setCMeasure:[[score page] lastMeasure]];
	[controller setActivity:NULL_ACTIVITY];

}
/**************************/
/*
	This routine takes measures from the next system through to the
	end of the document.  The last addNum measures are inserted at the
	end of thelast system of the document.
 */
/**************************/
- (void)getMeasuresNoFormat:(int)addNum toSystem:system
{
	ScoreView *score = SCORE;
    System *cSystem = [self findLastSystemStarting:system]; 
	System *lastSystemInScore = [score lastSystemInScore];
    System *lastSystem = cSystem;
	[controller setActivity:FORMATTING];
    if (lastSystemInScore == cSystem) {
		[score addNewMeasures:addNum];
		[cSystem createLastMeasures:addNum];
	}
	if ([cSystem mInSystem] > 1) {
		while (cSystem != system) {
			cSystem = [self wrapUp:cSystem :addNum];
		}
		[[score findPageOfSystem:cSystem] resetPageMeasures];

	}
	if ([score measureNumberType] == SYSTEM_START)
		[score rebuildMeasureNumbersFrom:[system firstMeasure]
									  to:[lastSystem lastMeasure]];
	[score rebuildKeySigFrom:[system firstMeasure]
						  to:[lastSystem lastMeasure]];
	[score checkClefsFrom:system to:lastSystem];
	[score checkCautionaryTimeSigsFrom:system to:lastSystem];
	[score checkCautionaryKeySigsFrom:system to:lastSystem];
	[controller setActivity:NULL_ACTIVITY];
}

/**************************/
- (void)getMeasures:(int)addNum toSystem:system
{
	ScoreView *score = SCORE;
    System *cSystem = [self findLastSystemStarting:system]; 
	System *lastSystemInScore = [score lastSystemInScore];
    System *lastSystem = cSystem;
    if (lastSystemInScore == cSystem) {
		[score addNewMeasures:addNum];
		[cSystem createLastMeasures:addNum];
	}
	if ([cSystem mInSystem] > 1) {
		while (cSystem != system) {
			cSystem = [self wrapUp:cSystem :addNum];
		}
		[[score findPageOfSystem:cSystem] resetPageMeasures];
	}
	if ([score measureNumberType] == SYSTEM_START)
		[score rebuildMeasureNumbersFrom:[system firstMeasure]
									  to:[lastSystem lastMeasure]];
	[score rebuildKeySigFrom:[system firstMeasure]
						  to:[lastSystem lastMeasure]];
	[score checkClefsFrom:system to:lastSystem];
	[score checkCautionaryTimeSigsFrom:system to:lastSystem];
	[score checkCautionaryKeySigsFrom:system to:lastSystem];
	[self forceFormatSystemsFrom:system to:lastSystem];

}
/**************************/
- (void)adjustLastPageFrom:system :(int)addNum
{
    register int i;
    Page *page = [SCORE findPageOfSystem:system];
    NSMutableArray *sList = [page systemList];
    int startSystem = [SCORE systemNumOf:system];
    for (i = startSystem; i < [sList count] - 1; i++) {
        system = [self wrapDown:system :addNum];
    }
	addNum = [system lastMeasuresAreEmpty:addNum];
	if (addNum > 0) {
		[system deleteLastMeasures:addNum];
		[SCORE deleteMeasures:addNum];
	}
}
/**************************/
- (System *)wrapDown:(System *)system :(int)numMeasures
{
    register int i, j;
    id lastSpine;
    id nextSystem = nil;
	int mNum1, mNum2;
	int cFactor = 0;
	for (i = 0; i < numMeasures; i++) {
        if ([system moveableMeasuresInSystem] > 1) {
			nextSystem = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
			cFactor = [[[system systemSpine] lastObject] compressionFactor];
			if (cFactor == 0 || cFactor < [system mInSystem]) {
				mNum2 = [system lastMeasure];
				lastSpine = [system removeLastMeasureOnly];
				[nextSystem insertFirstMeasureOnly:lastSpine];
				[system spineRecalc];
				[nextSystem recalcFirstInsert:lastSpine];
				mNum1 = [nextSystem firstMeasure];
				[self transferStaffTypes:[lastSpine measureNum] :system :nextSystem];   					
				for (j = 0; j < cFactor- 1; ++j) {
					if ([system mInSystem] > 0) {
						lastSpine = [system removeLastMeasureOnly];
						[nextSystem insertFirstMeasureOnly:lastSpine];
						[system spineRecalc];
						[nextSystem recalcFirstInsert:lastSpine];
						mNum1 = [nextSystem firstMeasure];
						[self transferStaffTypes:[lastSpine measureNum] :system :nextSystem]; 
					}
				}
            	[[SCORE findPageOfSystem:system] resetPageMeasures];
            	[[SCORE findPageOfSystem:nextSystem] resetPageMeasures];
            	[SCORE checkHiddenStavesIn:nextSystem :[nextSystem firstMeasure]];
				if (mNum2 > mNum1) [EDITOR stretchMeasureRests:mNum1 :mNum2];
			}
        }
    }
    return nextSystem;
}
/**************************/
/*
	move the num Of measures from current system to the previous system and
	return the previous system
 */
/**************************/
- (System *)wrapUp:(System *)system :(int)numMeasures
{
    register int i, j;
    id firstSpine;
    id prevSystem = nil;
	int mNum1, mNum2;
	int cFactor = 0;
    for (i = 0; i < numMeasures; i++) {
      	prevSystem = [SCORE findSystemFromMeasure:[system firstMeasure] - 1];
		cFactor = [[[system systemSpine] objectAtIndex:0] compressionFactor];
		if (cFactor == 0 || cFactor < [system mInSystem]) {
			mNum1 = [system firstMeasure];		
			firstSpine = [system removeFirstMeasureOnly];
			[prevSystem insertLastMeasureOnly:firstSpine];
			[system spineRecalc];
			[prevSystem recalcLastInsert:firstSpine];
			mNum2 = [prevSystem lastMeasure];
			[self transferStaffTypes:[firstSpine measureNum] :system :prevSystem];
			for (j = 0; j < cFactor - 1; ++j) {
				if ([system mInSystem] > 0) {
					firstSpine = [system removeFirstMeasureOnly];
					[prevSystem insertLastMeasureOnly:firstSpine];
					[system spineRecalc];
					[prevSystem recalcLastInsert:firstSpine];
					mNum2 = [prevSystem lastMeasure];
					[self transferStaffTypes:[firstSpine measureNum] :system :prevSystem];
				}
			}
			[[SCORE findPageOfSystem:system] resetPageMeasures];
			[[SCORE findPageOfSystem:prevSystem] resetPageMeasures];
			[SCORE checkHiddenStavesIn:prevSystem :[prevSystem lastMeasure]];
			if (mNum2 > mNum1) [EDITOR stretchMeasureRests:mNum1 :mNum2];
		}
    }
    return prevSystem;
}
/**************************/
//DONE...
- (System *)wrapFromNext:(System *)system :(int)numMeasures
{
    register int i, j;
    id firstSpine;
    id nextSystem = nil;
	int mNum1, mNum2;
	int cFactor = 0;
	mNum1 = mNum2 = 0;
    for (i = 0; i < numMeasures; i++) {
        nextSystem = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
		cFactor = [[[nextSystem systemSpine] objectAtIndex:0] compressionFactor];
		if (cFactor < [nextSystem mInSystem] + 1 || [nextSystem mInSystem] == 1) {
            [self wrapFromBottomTo:nextSystem];
        }
		// THIS SHOULD MAKE SURE THERE ARE AT LEAST 2 MEASURES (include mRESTS) in nextSystem...
		mNum1 = [nextSystem firstMeasure];		
       	firstSpine = [nextSystem removeFirstMeasure];
        [system insertLastMeasure:firstSpine];
		mNum2 = [system lastMeasure];
		[self transferStaffTypes:[firstSpine measureNum] :nextSystem :system];
		for (j = 0; j < cFactor - 1; ++j) {
			if ([nextSystem mInSystem] > 0) {
				firstSpine = [nextSystem removeFirstMeasure];
				[system insertLastMeasure:firstSpine];
				mNum2 = [system lastMeasure];
				[self transferStaffTypes:[firstSpine measureNum] :nextSystem :system];
			}
		}
		[[SCORE findPageOfSystem:system] resetPageMeasures];
        [[SCORE findPageOfSystem:nextSystem] resetPageMeasures];
        [SCORE checkHiddenStavesIn:system :[system lastMeasure]];
		if (mNum2 > mNum1) [EDITOR stretchMeasureRests:mNum1 :mNum2];
   }
    return nextSystem;
}
/**************************/
// THIS PUSHES EXTRA MEASURES ON THE SYSTEM TO THE END...

- (System *)wrapOutOf:(System *)system :(int)numMeasures
{
    register int i, j;
	int addNum = 0;
    id lastSpine;
    id nextSystem = nil;
    id lSystem = [SCORE lastSystemInScore];
	int mNum1, mNum2;
	int cFactor = 0;
	mNum1 = mNum2 = 0;
    if (lSystem == system) {
		addNum = [system lastMeasuresAreEmpty:numMeasures];
		if (addNum > 0) {
			[system deleteLastMeasures:addNum];
			[SCORE deleteMeasures:addNum];
		}
        [[SCORE findPageOfSystem:system] resetPageMeasures];
    }
    else {
        for (i = 0; i < numMeasures; i++) {
            nextSystem = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
			// if this is the last system on the page -- wrap to the bottom...
            if ([SCORE findPageOfSystem:nextSystem] != [SCORE findPageOfSystem:system]) {
                [self wrapToBottomFrom:system];
            }
            else {
				cFactor = [[[system systemSpine] lastObject] compressionFactor];
				mNum2 = [system lastMeasure];
                lastSpine = [system removeLastMeasure];
                [nextSystem insertFirstMeasure:lastSpine];
				mNum1 = [nextSystem firstMeasure];
                [self transferStaffTypes:[lastSpine measureNum] :system :nextSystem];
				for (j = 0; j < cFactor- 1; ++j) {
					if ([system mInSystem] > 0) {
						lastSpine = [system removeLastMeasureOnly];
						[nextSystem insertFirstMeasureOnly:lastSpine];
						[system spineRecalc];
						[nextSystem recalcFirstInsert:lastSpine];
						mNum1 = [nextSystem firstMeasure];
						[self transferStaffTypes:[lastSpine measureNum] :system :nextSystem]; 
					}
				}
				[[SCORE findPageOfSystem:system] resetPageMeasures];
                [SCORE checkHiddenStavesIn:nextSystem :[nextSystem firstMeasure]];
				if (mNum2 > mNum1) [EDITOR stretchMeasureRests:mNum1 :mNum2];
           }
        }
    }
    return nextSystem;
}
/**************************/
// THIS BRINGS NEEDED MEASURES ONTO THE END OF THE SYSTEM
- (System *)wrapInto:(System *)system :(int)numMeasures
{
    register int i, j;
    id firstSpine;
    id nextSystem = nil;
    id lSystem = [SCORE lastSystemInScore];
	int mNum1, mNum2;
	int cFactor = 0;
	mNum1 = mNum2 = 0;
    if (lSystem == system) {
        [SCORE addNewMeasures:numMeasures];
        [system createLastMeasures:numMeasures];
        [[SCORE findPageOfSystem:system] resetPageMeasures];
    }
    else {
        for (i = 0; i < numMeasures; i++) {
            nextSystem = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
			cFactor = [[[nextSystem systemSpine] objectAtIndex:0] compressionFactor];
            if ([SCORE findPageOfSystem:nextSystem] != [SCORE findPageOfSystem:system] ||
                [nextSystem mInSystem] == 1 || cFactor < [nextSystem mInSystem] + 1) {
                [self wrapFromBottomTo:nextSystem];
            }
			mNum1 = [nextSystem firstMeasure];		
			firstSpine = [nextSystem removeFirstMeasure];
			[system insertLastMeasure:firstSpine];
			mNum2 = [system lastMeasure];
			[self transferStaffTypes:[firstSpine measureNum] :nextSystem :system];
			for (j = 0; j < cFactor - 1; ++j) {
				if ([nextSystem mInSystem] > 0) {
					firstSpine = [nextSystem removeFirstMeasure];
					[system insertLastMeasure:firstSpine];
					mNum2 = [system lastMeasure];
					[self transferStaffTypes:[firstSpine measureNum] :nextSystem :system];
				}
			}
            [self transferStaffTypes:[firstSpine measureNum] :nextSystem :system];
            [[SCORE findPageOfSystem:system] resetPageMeasures];
            [SCORE checkHiddenStavesIn:system :[system lastMeasure]];
			if (mNum2 > mNum1) [EDITOR stretchMeasureRests:mNum1 :mNum2];
        }
    }
    return nextSystem;
}
/**************************/
- (System *)wrapToBottomFrom:(System *)system
{
	int j;
    id nextSystem = nil;
    id lastSpine;
    id lSystem = [SCORE lastSystemInScore];
	int addNum;
	int mNum1, mNum2;
	int cFactor = 0;
	mNum1 = mNum2 = 0;
    while (system != lSystem) {
        nextSystem = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
		cFactor = [[[system systemSpine] lastObject] compressionFactor];
		mNum2 = [system lastMeasure];		
        lastSpine = [system removeLastMeasure];
        [nextSystem insertFirstMeasure:lastSpine];
  		mNum1 = [nextSystem firstMeasure];
      	[self transferStaffTypes:[lastSpine measureNum] :system :nextSystem];
		for (j = 0; j < cFactor- 1; ++j) {
			if ([system mInSystem] > 0) {
				lastSpine = [system removeLastMeasureOnly];
				[nextSystem insertFirstMeasureOnly:lastSpine];
				[system spineRecalc];
				[nextSystem recalcFirstInsert:lastSpine];
				mNum1 = [nextSystem firstMeasure];
				[self transferStaffTypes:[lastSpine measureNum] :system :nextSystem]; 
			}
		}
		[[SCORE findPageOfSystem:system] resetPageMeasures];
		[SCORE checkHiddenStavesIn:nextSystem :[nextSystem firstMeasure]];
		if (mNum2 > mNum1) [EDITOR stretchMeasureRests:mNum1 :mNum2];
        system = nextSystem;
    }
	addNum = [system lastMeasuresAreEmpty:1];
	if (addNum > 0) {
		[system deleteLastMeasures:addNum];
		[SCORE deleteMeasures:addNum];
	}
    [[SCORE findPageOfSystem:system] resetPageMeasures];
    return nextSystem;
}
/**************************/
- (System *)wrapFromBottomTo:(System *)system
{
	int j;
    id prevSystem = nil;
    id firstSpine;
	int cFactor = 0;
	int mNum1 = 0;
	int mNum2 = 0;
	int mNum;
    id cSystem = [SCORE lastSystemInScore];
    [SCORE addNewMeasures:1];
    [cSystem createLastMeasures:1];
    [[SCORE findPageOfSystem:cSystem] resetPageMeasures];
    if (system != cSystem) {
        do {
 			mNum1 = [cSystem firstMeasure];	
			mNum = [cSystem firstMeasure];		
            prevSystem = [SCORE findSystemFromMeasure:mNum - 1];
			cFactor = [[[cSystem systemSpine] objectAtIndex:0] compressionFactor];
            firstSpine = [cSystem removeFirstMeasure];
            [prevSystem insertLastMeasure:firstSpine];
 			mNum2 = [prevSystem lastMeasure];
            [self transferStaffTypes:[firstSpine measureNum] :cSystem :prevSystem];
			for (j = 0; j < cFactor - 1; ++j) {
				if ([cSystem mInSystem] > 0) {
					firstSpine = [cSystem removeFirstMeasure];
					[prevSystem insertLastMeasure:firstSpine];
					mNum2 = [prevSystem lastMeasure];
					[self transferStaffTypes:[firstSpine measureNum] :cSystem :prevSystem];
				}
			}
			if (mNum2 > mNum1) [EDITOR stretchMeasureRests:mNum1 :mNum2];
            cSystem = prevSystem;
        }
        while (cSystem != system);
    }
    return prevSystem;
}
/**************************/
/*
As long as there is at least one measure in the system, push the last
	measure onto the next system,
 */

/**************************/
// WRAP ONE MEASURE FORWARD....
- (void)wrapMeasureForward
{
	int j;
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    System *nextSystem;
    MSpine *lastSpine;
    MeasureInfo *mInfo1, *mInfo2;
    NWTimeSig *ts;
 	int cFactor = 0;
	int mNum1 = 0;
	int mNum2 = 0;
	int lastM = [system lastMeasure];
    if (lastM == [[SCORE mInfoList] count] - 1) [SCORE addANewPage];
    mInfo1 =  [[SCORE mInfoList] objectAtIndex:lastM];	
    mInfo2 =  [[SCORE mInfoList] objectAtIndex:lastM + 1];	
    ts = [[[mInfo1 timeSig] timeSigList] objectAtIndex:0];
	cFactor = [[[system systemSpine] lastObject] compressionFactor];
    if ([system mInSystem] > 1) {
		if (cFactor == 0 || cFactor < [system mInSystem] + 1) {
			lastSpine = [system removeLastMeasure];
			mNum2 = [system lastMeasure];		
			nextSystem = [SCORE findSystemFromMeasure:lastM + 1];
			[nextSystem insertFirstMeasure:lastSpine];
			[self transferStaffTypes:[lastSpine measureNum] :system :nextSystem];
			mNum1 = [nextSystem firstMeasure];
			for (j = 0; j < cFactor- 1; ++j) {
				if ([system mInSystem] > 0) {
					lastSpine = [system removeLastMeasure];
					[nextSystem insertFirstMeasure:lastSpine];
					mNum1 = [nextSystem firstMeasure];
					[self transferStaffTypes:[lastSpine measureNum] :system :nextSystem]; 
				}
			}
			if (mNum2 > mNum1) [EDITOR stretchMeasureRests:mNum1 :mNum2];
			[[SCORE findPageOfSystem:system] resetPageMeasures];
			[[SCORE findPageOfSystem:nextSystem] resetPageMeasures];
			[SCORE checkHiddenStavesIn:nextSystem :[nextSystem firstMeasure]];
			[mInfo1 recalcMeasureRect];
			[mInfo2 recalcMeasureRect];
			if ([SCORE measureNumberType] == SYSTEM_START)
				[SCORE rebuildMeasureNumbersFrom:[system firstMeasure] to:[nextSystem lastMeasure]];
			[SCORE rebuildKeySigFrom:[system firstMeasure] to:[nextSystem lastMeasure]];
			[SCORE checkClefsFrom:system to:nextSystem];
			[SCORE checkCautionaryTimeSigs];
			[SCORE checkCautionaryKeySigs];
			[self forceFormatSystemToEnd:system];
			[self forceFormatSystemToEnd:nextSystem];
		}
    }
    [SCORE quickTextCheck];
#ifdef SMART_SLUR
	[SCORE quickSmartSlurCheck];
#endif
    if ([SCORE cMeasure] > [[SCORE page] lastMeasure]) {
        [SCORE goToPreviousMeasure];
    }
}
/**************************/
/*
As long as there is at least one measure in the system, push the first
	measure onto the previous system,
 */
 // WRAP ONE MEASURE BACKWARD....
/**************************/
- (void)wrapMeasureBackward
{
	int j;
	MSpine *firstSpine;
    System *prevSystem;
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    int firstM = [system firstMeasure];
	int mNum1 = 0;
	int mNum2 = 0;	
	int cFactor = [[[system systemSpine] objectAtIndex:0] compressionFactor];
    if (firstM > 0 && [system mInSystem] > 1) {
		if (cFactor == 0 || cFactor < [system mInSystem] + 1) {
			prevSystem = [SCORE findSystemFromMeasure:firstM - 1];
			mNum1 = [system firstMeasure];		
			firstSpine = [system removeFirstMeasure];
			[prevSystem insertLastMeasure:firstSpine];		
			[self transferStaffTypes:firstM :system :prevSystem];
 			mNum2 = [prevSystem lastMeasure];
  			for (j = 0; j < cFactor - 1; ++j) {
				if ([system mInSystem] > 0) {
					firstSpine = [system removeFirstMeasure];
					[prevSystem insertLastMeasure:firstSpine];
					mNum2 = [prevSystem lastMeasure];
					[self transferStaffTypes:[firstSpine measureNum] :system :prevSystem];
				}
			}
			if (mNum2 > mNum1) [EDITOR stretchMeasureRests:mNum1 :mNum2];
			[[SCORE findPageOfSystem:prevSystem] resetPageMeasures];
			[[SCORE findPageOfSystem:system] resetPageMeasures];
			[SCORE checkHiddenStavesIn:prevSystem :[prevSystem lastMeasure]];
			[[[SCORE mInfoList] objectAtIndex:firstM] recalcMeasureRect];
			[[[SCORE mInfoList] objectAtIndex:firstM-1] recalcMeasureRect];
			if ([SCORE measureNumberType] == SYSTEM_START)
				[SCORE rebuildMeasureNumbersFrom:[prevSystem firstMeasure] to:[system lastMeasure]];
			[SCORE rebuildKeySigFrom:[prevSystem firstMeasure] to:[system lastMeasure]];
			[SCORE checkClefsFrom:prevSystem to:system];
			[SCORE checkCautionaryTimeSigs];
			[SCORE checkCautionaryKeySigs];

			[self forceFormatSystemToEnd:system];
			[self forceFormatSystemToEnd:prevSystem];
			if ([SCORE cMeasure] < [[SCORE page] firstMeasure]) {
				[SCORE goToNextMeasure];
			}
		}
    }
    [SCORE quickTextCheck];
#ifdef SMART_SLUR
	[SCORE quickSmartSlurCheck];
#endif
}
/**************************/
- (void)formatMeasuresInSystem:(int)wrapType
{
	[controller setActivity:FORMATTING];
    switch (wrapType) {
        case THIS_SYSTEM_ONLY:
            [self alterMeasuresInSystem]; break;
        case THIS_PAGE_ONLY:
            [self setPageMeasuresInSystem]; break;
        case REST_OF_SYSTEMS:
            [self changeMeasuresFromSystem]; break;
    }
	[controller setActivity:NULL_ACTIVITY];
}
/**************************/
/* USE THIS METHOD FOR ALL SYSTEM CHANGES */
/**************************/
- (void)alterMeasures:(System *)system toCount:(int)mCount
{
    int addMeasures = mCount - [system moveableMeasuresInSystem]; 
    if (addMeasures < 0) {
        [self sendMeasuresNoFormat:-addMeasures fromSystem:system];
    }
    else if (addMeasures > 0) {
        [self getMeasuresNoFormat:addMeasures toSystem:system];
    }
}	

/**************************/
- (void)alterMeasuresInSystem
{
#ifdef NA_VERSION_2
    int newMeasures = [[[controller mInSystemOutlet] cellAtIndex:0] intValue];
#else
    int newMeasures = [[controller mInSystemOutlet] intValue];
#endif
    id system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
 	
	[self alterMeasures:system toCount:newMeasures];
	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
	
	[self forceFormatSystemsFrom:system to:[SCORE lastSystemInScore]];
	
	[SCORE quickTextCheck];	
#ifdef SMART_SLUR
	[SCORE quickSmartSlurCheck];
#endif
    [self resetCursor];
    [SCORE checkPageSettings];
}

/**************************/
- (void)setPageMeasuresInSystem
{
    int i;
#ifdef NA_VERSION_2
    int newMeasures = [[[controller mInSystemOutlet] cellAtIndex:0] intValue];
#else
    int newMeasures = [[controller mInSystemOutlet] intValue];
#endif
    int pMeasures = [[SCORE page] lastMeasure]-[[SCORE page] firstMeasure] + 1;
    int nMeasures = newMeasures * [[[SCORE page] systemList] count];
    int sMeasures = [SCORE measuresPerSystem] * [SCORE systemsPerPage];
    NSMutableArray *sysList = [[SCORE page] systemList];
    NSEnumerator *enum1;
    id system;
	int lastMeasure = [[SCORE mInfoList] count] - 1;
    if (pMeasures > nMeasures) {
        for (i = 0; i < ((pMeasures - nMeasures) / sMeasures) + 1; i++) {
            [SCORE addANewPage];
        }
    }
    enum1 = [sysList objectEnumerator];
	while ((system = [enum1 nextObject])) {
		[self alterMeasures:system toCount:newMeasures];
	}

/*    while ((system = [enum1 nextObject])) {
        addMeasures = newMeasures - [system moveableMeasuresInSystem]; // changed here...
        if (addMeasures < 0)
            [self wrapOutOf:system:-addMeasures];
        else if (addMeasures > 0)
            [self wrapInto:system:addMeasures];
    }
*/	
	
    [SCORE resetAllPages];
	
	[SCORE deleteExtraPagesAfter:lastMeasure];	// clean up....	
	
    if ([SCORE measureNumberType] == SYSTEM_START)
        [SCORE rebuildMeasureNumbersFrom:[[SCORE page] firstMeasure]
                                      to:[[SCORE mInfoList] count] - 1];
    [SCORE rebuildKeySigFrom:[[SCORE page] firstMeasure]
                          to:[[SCORE mInfoList] count] - 1];
    [SCORE checkClefsFrom:[[[SCORE page] systemList] objectAtIndex:0]
                       to:[SCORE lastSystemInScore]];
	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
    for (i = [SCORE cPage]; i < [[SCORE pageList] count]; i++)
        [self forceFormatPageToEnd:[[SCORE pageList] objectAtIndex:i]];


    [SCORE quickTextCheck];
#ifdef SMART_SLUR
	[SCORE quickSmartSlurCheck];
#endif
    [self resetCursor];
    [SCORE checkPageSettings];
}
/**************************/
- (void)changeMeasuresFromSystem
{
    int i;
#ifdef NA_VERSION_2
    int newMeasures = [[[controller mInSystemOutlet] cellAtIndex:0] intValue];
#else
    int newMeasures = [[controller mInSystemOutlet] intValue];
#endif
    NSMutableArray *pList;
    NSMutableArray *mInfoList = [SCORE mInfoList];
    System *lSystem;
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
	int lastMeasure = [[SCORE mInfoList] count] - 1;
    [self calcNewPages:system :newMeasures];
    lSystem = [SCORE lastSystemInScore];
	while (system != lSystem) {
		[self alterMeasures:system toCount:newMeasures];
        system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
	}
/*
    while (system != lSystem) {
        addMeasures = newMeasures - [system moveableMeasuresInSystem];  // changed here...
        if (addMeasures < 0){
            [self wrapDown:system :-addMeasures];
        }
        else if (addMeasures > 0) {
            [self wrapFromNext:system :addMeasures];
        }
        system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
    }
*/
    [self adjustLastSystem:newMeasures :lSystem]; // should be lSystem not system
    [SCORE resetAllPages];	
	
	[SCORE deleteExtraPagesAfter:lastMeasure];	// clean up....	
	
    if ([SCORE measureNumberType] == SYSTEM_START)
        [SCORE rebuildMeasureNumbersFrom:[[SCORE page] firstMeasure]
                                      to:[mInfoList count] - 1];
    [SCORE rebuildKeySigFrom:[[SCORE page] firstMeasure]
                          to:[mInfoList count] - 1];
    [SCORE checkClefsFrom:[[[SCORE page] systemList] objectAtIndex:0]
                                     to:[SCORE lastSystemInScore]];
 	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
   pList = [SCORE pageList];
    for (i = [SCORE cPage]; i < [pList count]; i++)
        [self forceFormatPageToEnd:[pList objectAtIndex:i]];
    [SCORE quickTextCheck];
#ifdef SMART_SLUR
	[SCORE quickSmartSlurCheck];
#endif
    [SCORE checkPageSettings];
    [self resetCursor];
}
/**************************/
- (void)calcNewPages:(System *)system :(int)mOnSys
{
    register int i;
    int pMeasures = [[[SCORE pageList] lastObject] lastMeasure]
        - [system firstMeasure] + 1;
    int nMeasures = mOnSys * [self countSystemsFrom:system];
    int sMeasures = mOnSys * [SCORE systemsPerPage];
    if (pMeasures > nMeasures) {
        for (i = 0; i < ((pMeasures - nMeasures) / sMeasures) + 1; i++) {
            [SCORE addANewPage];
        }
    }
}
/**************************/
- (void)adjustLastSystem:(int)needed :(System *)system
{
    int addMeasures = needed - [system mInSystem];
    if (addMeasures > 0) {
        [SCORE addNewMeasures:addMeasures];
        [system createLastMeasures:addMeasures];
    }
    else if (addMeasures < 0) {
        [SCORE deleteMeasures:-addMeasures];
        [system deleteLastMeasures:-addMeasures];
    }
    [[[SCORE pageList] lastObject] resetPageMeasures];
}
/**************************/
- (int)countSystemsFrom:(System *)system
{
    int i;
    int counter = [[[SCORE page] systemList] count] - [SCORE systemNumOf:system];
    for (i = [SCORE cPage] + 1; i < [[SCORE pageList] count]; i++) {
        counter += [[[[SCORE pageList] objectAtIndex:i] systemList] count];
    }
    return counter;
}
/**************************************/
/********** SYSTEMS ON PAGE ***********/
/**************************************/
- (void)formatSystemsOnPage:(BOOL)centreStaves
{
	[controller setActivity:FORMATTING];
    switch (sysWrapType) {
        case THIS_PAGE:
            [self alterSystemsOnPage:centreStaves]; break;
        case REST_OF_PAGES:
            [self changeSystemsOnPage:centreStaves]; break;
    }
	[controller setActivity:NULL_ACTIVITY];
}
/**************************/
- (void)alterSystemsOnPage:(BOOL)centreStaves
{
    register int i;
	ScoreView *score = SCORE;
    Page *page = [score page];
	int lastMeasure = [[SCORE mInfoList] count] - 1;
#ifdef NA_VERSION_2
	int addNum = [[[controller sysOnPageOutlet] cellAtIndex:0] intValue] - [[page systemList] count];
#else
    int addNum = [[controller sysOnPageOutlet]intValue] - [[page systemList] count];
#endif	
    if (addNum > 0) {
        [self wrapUpFromEnd:addNum :page :centreStaves];
    }
    else if (addNum < 0) {
        for (i = 0; i < (-addNum / [SCORE measuresPerSystem]) + 1; i++) {
            [SCORE addANewPage];
        }
        [self wrapDownToEnd:-addNum :page :centreStaves];
    }
	
	[SCORE deleteExtraPagesAfter:lastMeasure];	// clean up....	
	
    if ([score measureNumberType] == SYSTEM_START)
        [score rebuildMeasureNumbersFrom:[page firstMeasure] to:[[[score pageList] lastObject] lastMeasure]];
    [score rebuildKeySigFrom:[page firstMeasure]
                                        to:[[[score pageList] lastObject] lastMeasure]];
    [score checkClefsFrom:[[page systemList] objectAtIndex:0]
                                     to:[SCORE lastSystemInScore]];
    [score quickTextCheck];
	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
#ifdef SMART_SLUR
	[score quickSmartSlurCheck];
#endif
    [score clearCache];
    [score flushCache];
    [score checkPageSettings];
    [self resetCursor];
}
/**************************/
- (void)wrapDownToEnd:(int)numSystems :(Page *)startPage :(BOOL)centreStaves
{
    register int i,j;
    Page *lastPage = [[SCORE pageList] lastObject];
    int pNum = [startPage pageNumber];
    for (i = pNum; i < [[SCORE pageList] count] - 1; i++) {
        for (j = 0; j < numSystems; j++) {
            [self sysWrapDown:[[SCORE pageList] objectAtIndex:i] :centreStaves];
        }
    }
    for (j = 0; j < numSystems; j++) {
        [SCORE deleteMeasures:[[[lastPage systemList] lastObject] mInSystem]];
        [lastPage deleteSystems:1 :centreStaves];
    }
    [lastPage resetPageMeasures];
}
/**************************/
- (void)wrapUpFromEnd:(int)numSystems :(Page *)startPage :(BOOL)centreStaves
{
    register int i,j;
    Page *lastPage = [[SCORE pageList] lastObject];
    for (i = 0; i < numSystems; i++) {
        [lastPage insertSystems:1 :centreStaves];

        [[[lastPage systemList] lastObject] resetMeasureRects];
    }
    if (startPage != lastPage) {
        for (i = [[SCORE pageList] count] - 1; i > [startPage pageNumber]; i--) {
            for (j = 0; j < numSystems; j++) {
                [self sysWrapUp:[[SCORE pageList] objectAtIndex:i] :centreStaves];
            }
        }
    }
}
/**************************/
- (void)changeSystemsOnPage:(BOOL)centreStaves
{
    register int i;
    Page *page = [SCORE page];
    int addNum;
	int lastMeasure = [[SCORE mInfoList] count] - 1;
#ifdef NA_VERSION_2
    int newNum = [[[controller sysOnPageOutlet] cellAtIndex:0] intValue];
#else
    int newNum = [[controller sysOnPageOutlet] intValue];
#endif	
    [self calcNewPagesFrom:page :newNum];
    for (i = [page pageNumber]; i < [[SCORE pageList] count]; i++) {
        addNum = newNum - [[[[SCORE pageList] objectAtIndex:i] systemList] count];
        if (addNum > 0) {
            [self wrapUpFromEnd:addNum :[[SCORE pageList] objectAtIndex:i]
                                                           :centreStaves];
        }
        else if (addNum < 0) {
            [self wrapDownToEnd:-addNum :[[SCORE pageList] objectAtIndex:i]
                                                    :centreStaves];
        }
    }
	[SCORE deleteExtraPagesAfter:lastMeasure];	// clean up....	

    if ([SCORE measureNumberType] == SYSTEM_START)
        [SCORE rebuildMeasureNumbersFrom:[page firstMeasure]
                                                           to:[[[SCORE pageList] lastObject] lastMeasure]];
    [SCORE rebuildKeySigFrom:[page firstMeasure]
                                        to:[[[SCORE pageList] lastObject] lastMeasure]];
    [SCORE checkClefsFrom:[[page systemList] objectAtIndex:0]
                                     to:[SCORE lastSystemInScore]];
    [SCORE quickTextCheck];
	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
#ifdef SMART_SLUR
	[SCORE quickSmartSlurCheck];
#endif
    [SCORE clearCache];
    [SCORE flushCache];
    [SCORE checkPageSettings];
    [self resetCursor];
}
/**************************/
- (void)forceSystemsOnPage:(Page *)page :(int)numberOfSystems
{
	int addNum = numberOfSystems - [[page systemList] count];
	if (addNum > 0) [self wrapUpFromEnd:addNum :page :NO];
	else if (addNum < 0) [self wrapDownToEnd:-addNum :page :NO];
	
}
/**************************/
- (void)recalcPagesToEndFrom:(Page *)page
{
    [SCORE rebuildKeySigFrom:[page firstMeasure] to:[[[SCORE pageList] lastObject] lastMeasure]];
    [SCORE checkClefsFrom:[[page systemList] objectAtIndex:0] to:[SCORE lastSystemInScore]];
    [SCORE quickTextCheck];
	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
#ifdef SMART_SLUR
	[SCORE quickSmartSlurCheck];
#endif
    [SCORE clearCache];
    [SCORE flushCache];
    [SCORE checkPageSettings];	
}
/**************************/
- (void)calcNewPagesFrom:(Page *)page :(int)sysOnPage
{
    register int i;
    int nPages = [[[SCORE pageList] lastObject] pageNumber]
        - [page pageNumber] + 1;
    int newSystems = sysOnPage * nPages;
    int oldSystems = 0;
    for (i = [page pageNumber]; i < [[SCORE pageList] count]; i++) {
        oldSystems += [[[[SCORE pageList] objectAtIndex:i] systemList] count];
    }
    if (oldSystems > newSystems) {
        for (i = 0; i < ((oldSystems - newSystems) / sysOnPage) + 1; i++){
            [SCORE addANewPage];
        }
    }
}
/**************************/
- (void)wrapSystemForward:(BOOL)centreStaves;
{
    int sMeasure = [[[[SCORE page] systemList] lastObject] firstMeasure];
    int eMeasure = [[[[SCORE page] systemList] lastObject] lastMeasure];
    if ([[[SCORE page] systemList] count] > 1) {
        if ([SCORE page] == [[SCORE pageList] lastObject]) {
            [SCORE addANewPage];
        }
        [self sysWrapDown:[SCORE page] :centreStaves];
        if ([SCORE measureNumberType] == SYSTEM_START)
            [SCORE rebuildMeasureNumbersFrom:sMeasure to:eMeasure];
        [SCORE rebuildKeySigFrom:sMeasure to:eMeasure];
        [SCORE quickTextCheck];
		[SCORE checkCautionaryTimeSigs];
		[SCORE checkCautionaryKeySigs];
#ifdef SMART_SLUR
		[SCORE quickSmartSlurCheck];
#endif
        [SCORE clearCache];
        [SCORE flushCache];
        [self resetCursor];
    }
}
/**************************/
- (void)wrapSystemBackward:(BOOL)centreStaves;
{
    int sMeasure = [[[[SCORE page] systemList] objectAtIndex:0] firstMeasure];
    int eMeasure = [[[[SCORE page] systemList] objectAtIndex:0] lastMeasure];
    if ([SCORE cPage] > 0 && [[[SCORE page] systemList] count] > 1) {
        [self sysWrapUp:[SCORE page] :centreStaves];
        if ([SCORE measureNumberType] == SYSTEM_START)
            [SCORE rebuildMeasureNumbersFrom:sMeasure to:eMeasure];
        [SCORE rebuildKeySigFrom:sMeasure to:eMeasure];
        [SCORE quickTextCheck];
		[SCORE checkCautionaryTimeSigs];
		[SCORE checkCautionaryKeySigs];
#ifdef SMART_SLUR
		[SCORE quickSmartSlurCheck];
#endif
        [SCORE clearCache];
        [SCORE flushCache];
        [self resetCursor];
    }
}
/**************************/
- (void)sysWrapUp:(Page *)page :(BOOL)centreStaves;
{
    Page *prevPage;
    System *firstSystem;
    prevPage = [SCORE findPageOfMeasure:[page firstMeasure] - 1];
    firstSystem = [page removeFirstSystem:centreStaves];
    [prevPage insertLastSystem:firstSystem :centreStaves];
    [page resetPageMeasures];
    [prevPage resetPageMeasures];
    [[[prevPage systemList] lastObject] recalcMeasureRects];
}
/**************************/
- (void)sysWrapDown:(Page *)page :(BOOL)centreStaves;
{
    Page *nextPage;
    System *lastSystem;
    nextPage = [SCORE findPageOfMeasure:[page lastMeasure] + 1];
    lastSystem = [page removeLastSystem:centreStaves];
    [nextPage insertFirstSystem:lastSystem :centreStaves];
    [page resetPageMeasures];
    [nextPage resetPageMeasures];
    [[[nextPage systemList] objectAtIndex:0] recalcMeasureRects];
}
/**************************/
- (void)setSysWrapType:(int)wType
{
    sysWrapType = wType;
}
/**************************/
- (void)resetCursor
{
    int fMeasure = [[SCORE page] firstMeasure];
    int lMeasure = [[SCORE page] lastMeasure];
    if ([SCORE cMeasure] < fMeasure) [SCORE setCMeasure:fMeasure];
    else if ([SCORE cMeasure] > lMeasure) [SCORE setCMeasure:lMeasure];
}
/******************************/
/*****STAVES IN MEASURE *******/
/******************************/
- (void)setThisStaff:(int)sType
{
    staffType = sType;
}
/******************************/
- (void)setThisClef:(int)cType
{
    clefType = cType;
}
/******************************/
- (void)getStaffLabels
{
    mainLabel = (staffLabel *)[[[[controller sISStaffLabels] cellAtRow:0 column:0] stringValue] UTF8String];
    secondLabel = (staffLabel *)[[[[controller sISStaffLabels] cellAtRow:1 column:0] stringValue] UTF8String];
	mainString = [[NSString stringWithString:[[[controller sISStaffLabels] cellAtRow:0 column:0] stringValue]] retain];
	secondString = [[NSString stringWithString:[[[controller sISStaffLabels] cellAtRow:1 column:0] stringValue]] retain];
}
/******************************/
- (void)removeAllStaffLabels:(int)staffWhere
{
    staffLabel blank;
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    System *lastSystem = [SCORE lastSystemInScore];
    int i, whichStaff;
    blank[0] = 0;
    int maxGNum = [[SCORE staffDataList] count];
    if (staffWhere == THIS_STAFF) {
        for (i = 0; i < maxGNum; i++) {
            whichStaff = [system findStaffWithGNum:i];
            if (whichStaff != NO_STAFF) {
                [[[system staffList] objectAtIndex:whichStaff] setMainLabelFromString:@""];
                [[[system staffList] objectAtIndex:whichStaff] setSecondLabelFromString:@""];
            }
        }
        [SCORE clearCache];
        [SCORE flushCache];
    }
    else if (staffWhere == ALL_STAVES) {
        while (system != lastSystem) {
            for (i = 0; i < maxGNum; i++) {
                whichStaff = [system findStaffWithGNum:i];
                if (whichStaff != NO_STAFF) {
                    [[[system staffList] objectAtIndex:whichStaff] setMainLabelFromString:@""];
                    [[[system staffList] objectAtIndex:whichStaff] setSecondLabelFromString:@""];
                }
            }
            system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
        }
        for (i = 0; i < maxGNum; i++) {
            whichStaff = [system findStaffWithGNum:i];
            if (whichStaff != NO_STAFF) {
                [[[system staffList] objectAtIndex:whichStaff] setMainLabelFromString:@""];
                [[[system staffList] objectAtIndex:whichStaff] setSecondLabelFromString:@""];
            }
        }
        [SCORE clearCache];
        [SCORE flushCache];
    }
}
/******************************/
- (void)clearStaffLabels:(int)gNum :(int)staffWhere
{
    staffLabel blank;
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    System *lastSystem = [SCORE lastSystemInScore];
    int whichStaff;
    blank[0] = 0;
    if (staffWhere == THIS_STAFF) {
        whichStaff = [system findStaffWithGNum:gNum];
        if (whichStaff != NO_STAFF) {
            [[[system staffList] objectAtIndex:whichStaff] setMainLabelFromString:@""];
            [[[system staffList] objectAtIndex:whichStaff] setSecondLabelFromString:@""];
            [SCORE clearCache];
            [SCORE flushCache];
        }
    }
    else if (staffWhere == ALL_STAVES) {
        while (system != lastSystem) {
            whichStaff = [system findStaffWithGNum:gNum];
            if (whichStaff != NO_STAFF) {
                [[[system staffList] objectAtIndex:whichStaff] setMainLabelFromString:@""];
                [[[system staffList] objectAtIndex:whichStaff] setSecondLabelFromString:@""];
            }
            system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
        }
        whichStaff = [system findStaffWithGNum:gNum];
        if (whichStaff != NO_STAFF) {
            [[[system staffList] objectAtIndex:whichStaff] setMainLabelFromString:@""];
            [[[system staffList] objectAtIndex:whichStaff] setSecondLabelFromString:@""];
        }
        [SCORE clearCache];
        [SCORE flushCache];
    }
}
/******************************/
#ifdef NA_VERSION_2
- (void)changeStaffLabels:(int)staffWhere
{
    int gNum;
    int whichStaff = [[[controller staffNumberOutlet] cellAtIndex:0] intValue] - 1;
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    System *lastSystem = [SCORE lastSystemInScore];
    [self getStaffLabels];
    gNum = [[[system staffList] objectAtIndex:whichStaff] gStaffNum];
    if (staffWhere == THIS_STAFF) {
        if ([[system staffList] count] > whichStaff)
            [self doLabels:whichStaff :system];
        [SCORE clearCache];
        [SCORE flushCache];
    }
    else if (staffWhere == ALL_STAVES) {
        while (system != lastSystem) {
            whichStaff = [system findStaffWithGNum:gNum];
            if (whichStaff != NO_STAFF) [self doLabels:whichStaff :system];
            system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
        }
        whichStaff = [system findStaffWithGNum:gNum];
        if (whichStaff != NO_STAFF) [self doLabels:whichStaff :system];
        [SCORE clearCache];
        [SCORE flushCache];
    }
}
#endif
/******************************/
/******************************/
#ifdef NA_VERSION_3
- (void)changeStaffLabels:(int)gNum :(int)staffWhere :(id)labels
{
    int whichStaff = [[controller staffNumberOutlet] intValue] - 1;
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    System *lastSystem = [SCORE lastSystemInScore];
    if (staffWhere == THIS_STAFF) {
        if ([[system staffList] count] > whichStaff) [self doLabels:gNum :system :labels];
        [SCORE clearCache];
        [SCORE flushCache];
    }
    else if (staffWhere == ALL_STAVES) {
        while (system != lastSystem) {
            whichStaff = [system findStaffWithGNum:gNum];
            if (whichStaff != NO_STAFF) [self doLabels:gNum :system :labels];
            system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
        }
        whichStaff = [system findStaffWithGNum:gNum];
        if (whichStaff != NO_STAFF) [self doLabels:gNum :system :labels];
        [SCORE clearCache];
        [SCORE flushCache];
    }
}
#endif
/******************************/
#ifdef NA_VERSION_2
- (void)doLabels:(int)sNum :(System *)system
{
//    float tSize = (float)[[[controller sISTextSizeOutlet] cellAtIndex:0] intValue];
//    NWStaff *theStaff = [[system staffList] objectAtIndex:sNum];
//    if (strlen((char *)mainLabel)) {
//        [theStaff setMainLabel:mainLabel];
//        [theStaff setMainTextSize:tSize];
//    }
//    if (strlen((char *)secondLabel)) {
//        [theStaff setSecondLabel:secondLabel];
//        [theStaff setSecondTextSize:tSize];
//    }
}
#endif
/******************************/
#ifdef NA_VERSION_3
- (void)doLabels:(int)gNum :(System *)system :(id)labels
{
    float tSize = [[controller staffFont] pointSize];
    NWStaff *theStaff = [system findStaffObjIfPresentWithGNum:gNum];
//    staffLabel *mLabel = (staffLabel *)[[[labels cellAtRow:0 column:0] stringValue] cString];
//    staffLabel *sLabel = (staffLabel *)[[[labels cellAtRow:1 column:0] stringValue] cString];
    if (theStaff) {
//        if (strlen((char *)mLabel)) {
//           [theStaff setMainLabel:mLabel];
			[theStaff setMainLabelFromString:[[labels cellAtRow:0 column:0] stringValue]];
            [theStaff setMainTextSize:tSize];
//        }
//        if (strlen((char *)sLabel)) {
//            [theStaff setSecondLabel:sLabel];
			[theStaff setSecondLabelFromString:[[labels cellAtRow:1 column:0] stringValue]];
            [theStaff setSecondTextSize:tSize];
 //       }
    }
}
#endif
/******************************/
#ifdef NA_VERSION_3
- (void)changeStaffSize:(int)gNum :(float)pSize :(int)staffWhere :(BOOL)allStaves
{
    int whichStaff, i;
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    System *lastSystem = [SCORE lastSystemInScore];
    if (staffWhere == THIS_STAFF) {
            whichStaff = [system findStaffWithGNum:gNum];
            if (whichStaff != NO_STAFF) [self alterStaffSize:whichStaff inSystem:system toSize:pSize :allStaves];
        if ([controller autoFormat]) [self formatTheSystem:system];
        else {
            [SCORE clearCache];
            [SCORE flushCache];
        }
    }
    else if (staffWhere == ALL_STAVES) {
        while (system != lastSystem) {
            whichStaff = [system findStaffWithGNum:gNum];
            if (whichStaff != NO_STAFF) {
                [self alterStaffSize:whichStaff inSystem:system toSize:pSize :allStaves];
            }
            system = [SCORE findSystemFromMeasure:[system lastMeasure]+1];
        }
        whichStaff = [system findStaffWithGNum:gNum];
        if (whichStaff != NO_STAFF) {
            [self alterStaffSize:whichStaff inSystem:system toSize:pSize :allStaves];
        }
        [SCORE clearCache];
        [SCORE flushCache];
        if ([controller autoFormat]) {
            for (i = [SCORE cPage]+ 1; i < [[SCORE pageList] count]; i++) {
                [self formatPage:[[SCORE pageList] objectAtIndex:i]];
            }
        }
    }
}
#endif
/******************************/
#ifdef NA_VERSION_3
- (void)alterStaffSize:(int)sNum inSystem:(id)system toSize:(float)pSize :(BOOL)allStaves
{
    float yPos;
    NSEnumerator *enum1;
    NWStaff *theStaff;
	float mult = 1.0;
    if (allStaves) {
        enum1 = [[system staffList] objectEnumerator];
        while ((theStaff = [enum1 nextObject])) {
            if (theStaff) {
				mult = pSize / [theStaff pointSize]; // this is not correct == only uses first staff..
                [theStaff setPointSize:pSize];
                yPos = [theStaff y1];
                [SCORE adjustToPointSize:&yPos :pSize];
                [theStaff sety1:yPos];
                [[[system clefList] objectAtIndex:[theStaff staffNum]] setPointSize:pSize];
            }
            [system recalcBrace];
            [system recalcClefs];
            [system recalcBarlines];
            [system recalcSpine];
            [system recalcSystemButtons];
            [system recalcImages];
        }
        enum1 = [[system staffList] objectEnumerator];
        while ((theStaff = [enum1 nextObject])) {
			if (theStaff) [system changeImagesOnStaff:theStaff by:mult];
        }
    }
    else {
        theStaff = [[system staffList] objectAtIndex:sNum];
        if (theStaff) {
			mult = pSize / [theStaff pointSize];
            [theStaff setPointSize:pSize];
            yPos = [theStaff y1];
            [SCORE adjustToPointSize:&yPos :pSize];
            [theStaff sety1:yPos];
            [[[system clefList] objectAtIndex:sNum] setPointSize:pSize];
            [system recalcBrace];
            [system recalcClefs];
            [system recalcBarlines];
            [system recalcSpine];
            [system recalcSystemButtons];
            [system recalcImages];
            [system changeImagesOnStaff:theStaff by:mult];
        }
    }
}
#endif
/******************************/
#ifdef NA_VERSION_2
- (void)changeStaff:(int)staffWhere
{
    register int i;
    int gNum;
	//    int type = staffTypes[[[controller staffTypeOutlet] selectedTag]];
    int type = staffTypes[[[controller staffView] staffType]];
    float pSize = (float)[[[controller sISImageSizeOutlet] cellAtIndex:0] intValue];
    int whichStaff = [[[controller staffNumberOutlet] cellAtIndex:0] intValue] - 1;
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    System *lastSystem = [SCORE lastSystemInScore];
    [self getStaffLabels];
    gNum = [[[system staffList] objectAtIndex:whichStaff] gStaffNum];
    if (staffWhere == THIS_STAFF) {
        if ([[system staffList] count] > whichStaff) {
            [system eraseSystem];
            [self alterStaff:whichStaff :type inSystem:system toSize:pSize];
        }
        if ([controller autoFormat]) [self formatTheSystem:system];
        else {
            [SCORE clearCache];
            [SCORE flushCache];
        }
    }
    else if (staffWhere == ALL_STAVES) {
        while (system != lastSystem) {
            whichStaff = [system findStaffWithGNum:gNum];
            if (whichStaff != NO_STAFF) {
                [self alterStaff:whichStaff :type inSystem:system toSize:pSize];
            }
            system = [SCORE findSystemFromMeasure:[system lastMeasure]+1];
        }
        whichStaff = [system findStaffWithGNum:gNum];
        if (whichStaff != NO_STAFF) {
            [self alterStaff:whichStaff :type inSystem:system toSize:pSize];
        }
        [SCORE clearCache];
        [SCORE flushCache];
        if ([controller autoFormat]) {
            for (i = [SCORE cPage]+ 1; i < [[SCORE pageList] count]; i++) {
                [self formatPage:[[SCORE pageList] objectAtIndex:i]];
            }
        }
    }
}
#endif
/******************************/
#ifdef NA_VERSION_3
- (void)changeStaff:(int)type :(int)staffWhere :(int)gNum :(id)labels :(int)dashType
{
    register int i;
    int whichStaff;
    float pSize = (float)[[controller staffSizeSizeOutlet] intValue];
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    System *lastSystem = [SCORE lastSystemInScore];
    if (staffWhere == THIS_STAFF) {
            whichStaff = [system findStaffWithGNum:gNum];
		if (whichStaff != NO_STAFF) [self alterStaff:gNum :type inSystem:system toSize:pSize :labels :dashType];
        if ([controller autoFormat]) [self formatTheSystem:system];
        else {
            [SCORE clearCache];
            [SCORE flushCache];
        }
    }
    else if (staffWhere == ALL_STAVES) {
        while (system != lastSystem) {
            whichStaff = [system findStaffWithGNum:gNum];
            if (whichStaff != NO_STAFF) {
                [self alterStaff:gNum :type inSystem:system toSize:pSize :labels :dashType];
            }
            system = [SCORE findSystemFromMeasure:[system lastMeasure]+1];
        }
        whichStaff = [system findStaffWithGNum:gNum];
        if (whichStaff != NO_STAFF) {
            [self alterStaff:whichStaff :type inSystem:system toSize:pSize :labels :dashType];
        }
        [SCORE clearCache];
        [SCORE flushCache];
        if ([controller autoFormat]) {
            for (i = [SCORE cPage]+ 1; i < [[SCORE pageList] count]; i++) {
                [self formatPage:[[SCORE pageList] objectAtIndex:i]];
            }
        }
    }
}
#endif
/******************************/
#ifdef NA_VERSION_2
- (void)alterStaff:(int)sNum :(int)rCode inSystem:(System *)system toSize:(float)pSize
{
    float yPos;
    float tSize = (float)[[[controller sISTextSizeOutlet] cellAtIndex:0] intValue];
    NWStaff *theStaff = [[system staffList] objectAtIndex:sNum];
	float mult = pSize / [theStaff pointSize];
    [theStaff setPointSize:pSize];
	if ([mainString length]) {
        [theStaff setMainLabelFromString:mainString];
        [theStaff setMainTextSize:tSize];
	}
	if ([secondString length]) {
        [theStaff setSecondLabelFromString:secondString];
        [theStaff setMainTextSize:tSize];
	}
	
/*
    if (strlen((char *)mainLabel)) {
        [theStaff setMainLabel:mainLabel];
        [theStaff setMainTextSize:tSize];
    }
    if (strlen((char *)secondLabel)) {
        [theStaff setSecondLabel:secondLabel];
        [theStaff setSecondTextSize:tSize];
    }
*/
    [theStaff setRoutineCode:rCode];
    yPos = [[[system staffList] objectAtIndex:sNum] y1];
    [SCORE adjustToPointSize:&yPos :pSize];
    [[[system staffList] objectAtIndex:sNum] sety1:yPos];
    [[[system clefList] objectAtIndex:sNum] setPointSize:pSize];
    [system recalcBrace];
    [system recalcClefs];
    [system recalcBarlines];
    [system recalcSpine];
    [system recalcSystemButtons];
    [system changeImagesOnStaff:[[system staffList] objectAtIndex:sNum] by: mult];
//    [system changeImagesOnStaff:[[system staffList] objectAtIndex:sNum] to:
//        pSize];
	[system recalcAfterInsertion];  // to reset the keySignature etc.
    [system recalcImages];
}
#endif
/******************************/
#ifdef NA_VERSION_3
- (void)alterStaff:(int)sNum :(int)rCode inSystem:(System *)system toSize:(float)pSize :(id)labels :(int)dashType
{
    float yPos;
    float tSize = (float)[[[controller sISTextSizeOutlet] cellAtIndex:0] intValue];
//    staffLabel *mLabel = (staffLabel *)[[[labels cellAtRow:0 column:0] stringValue] cString];
//    staffLabel *sLabel = (staffLabel *)[[[labels cellAtRow:1 column:0] stringValue] cString];
    NWStaff *theStaff = [[system staffList] objectAtIndex:sNum];
	float mult = tSize / [theStaff pointSize];
    if (theStaff) {
        [theStaff setPointSize:pSize];
		if ([mainString length]) {
			[theStaff setMainLabelFromString:[[labels cellAtRow:0 column:0] stringValue]];
			[theStaff setMainTextSize:tSize];
		}
		if ([secondString length]) {
			[theStaff setSecondLabelFromString:[[labels cellAtRow:1 column:0] stringValue]];
			[theStaff setMainTextSize:tSize];
		}
/*		
        if (strlen((char *)mLabel)) {
            [theStaff setMainLabel:mLabel];
            [theStaff setMainTextSize:tSize];
        }
        if (strlen((char *)sLabel)) {
            [theStaff setSecondLabel:sLabel];
            [theStaff setSecondTextSize:tSize];
        }
*/
        [theStaff setRoutineCode:(dashType ? rCode + STAFF_DASH_ADD : rCode)];
        yPos = [theStaff y1];
        [SCORE adjustToPointSize:&yPos :pSize];
        [theStaff sety1:yPos];
        [[[system clefList] objectAtIndex:sNum] setPointSize:pSize];
        [system recalcBrace];
        [system recalcClefs];
        [system recalcBarlines];
        [system recalcSpine];
        [system recalcSystemButtons];
        [system recalcImages];
//		[system changeImagesOnStaff:[[system staffList] objectAtIndex:sNum] to:pSize];
		[system changeImagesOnStaff:[[system staffList] objectAtIndex:sNum] by:mult];
		[system recalcAfterInsertion];  // to reset the keySignature etc.
		[system recalcImages];
    }
}
#endif
/******************************/
- (void)changeJust:(int)where :(int)newJust
{
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
//    System *lastSystem = [SCORE lastSystemInScore];
    if (where == THIS_STAFF) {
        [system setLabelJustification:newJust];
        [system updateSystem];
    }
    else if (where == ALL_STAVES) {
        while (system != nil) {
            [system setLabelJustification:newJust];
            system = [SCORE nextSystem:system];
        }
        [SCORE clearCache];
        [SCORE flushCache];
    }
    /***********/
//    [[controller undoer] clearUndo];
    /***********/
}
/******************************/
- (void)addNewStaff:(int)sType :(int)where :(int)cType :(float)sSize :(float)lSize
				   :(id)labels :(int)dashType
{
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    int sNum = [[system staffList] count] + 1;
    int type = staffTypes[sType];
#ifdef NA_VERSION_2
    [self newStaff:sNum :type :where :cType :sSize :lSize :labels :dashType];
#else
    [self appendStaff:sNum+1 :type :where :cType :sSize :lSize :labels :dashType];
#endif
	[SCORE enableTracks:([[SCORE voices] count] / [SCORE voicesPerStaff]) + 1];
}
/******************************/
- (void)insertNewStaff:(int)sNum :(int)sType :(int)where :(int)cType :(float)sSize
					  :(float)lSize :(id)labels :(int)dashType
{
#ifdef NA_VERSION_2
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    int type = staffTypes[sType];
    if (sNum > [[system staffList] count])
        sNum = [[system staffList] count] + 1;
    [self newStaff:sNum :type :where :cType :sSize :lSize :labels :dashType];
#else
    int type = staffTypes[sType];
    if (sNum > [SCORE globalStaffCounter]) {
        sNum = [SCORE globalStaffCounter]+1;
        [self appendStaff:sNum :type :where :cType :sSize :lSize :labels :dashType];
    }
    else [self newStaff:sNum :type :where :cType :sSize :lSize :labels :dashType];
#endif
	[SCORE enableTracks:([[SCORE voices] count] / [SCORE voicesPerStaff]) + 1];
}
/******************************/
#ifdef NA_VERSION_3
- (void)appendStaff:(int)sNum :(int)sType :(int)where :(int)cType :(float)sSize
				   :(float)lSize :(id)labels :(int)dashType
{
    register int i;
    NWStaff *theStaff;
    int gNum;
    NSString *mLabel = [[labels cellAtRow:0 column:0] stringValue];
    NSString *sLabel = [[labels cellAtRow:1 column:0] stringValue];
    id system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    id lastSystem = [SCORE lastSystemInScore];
    gNum = [SCORE nextGStaff];
    [SCORE addVoicesForNewStaff:gNum];
    [SCORE insertStaffData:gNum before:LAST_STAFF]; //adds to the end of the staffDataList
    if (where == THIS_STAFF) {
        theStaff = [system appendStaff:sSize :cType :sType
									  :braceItem :barlineItem :mLabel :sLabel :lSize :gNum :dashType];
        [[SCORE findPageOfSystem:system] repositionSystems];
        [SCORE clearCache];
        [SCORE flushCache];
        [SCORE setStaffDataTemplate:[theStaff copy]];
    }
    else if (where == ALL_STAVES) {
        while (system != lastSystem) {
            theStaff = [system appendStaff:sSize :cType :sType
										  :braceItem :barlineItem :mLabel :sLabel :lSize :gNum :dashType];
            system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
        }
        theStaff = [system appendStaff:sSize :cType :sType
            :braceItem :barlineItem :mLabel :sLabel :lSize :gNum :dashType];
        [[SCORE page] repositionSystems];
        [SCORE clearCache];
        [SCORE flushCache];
        [SCORE setStaffDataTemplate:[theStaff copy]];
        for (i = [SCORE cPage]+ 1; i < [[SCORE pageList] count]; i++) {
            [[[SCORE pageList] objectAtIndex:i] repositionSystems];
            [self formatPage:[[SCORE pageList] objectAtIndex:i]];
        }
    }
}
#endif
/******************************/
- (void)newStaff:(int)sNum :(int)sType :(int)where :(int)cType :(float)sSize
				:(float)lSize :(id)labels :(int)dashType
{
    // sNum is now a global position -- add new staff above that staff..
    register int i;
    NWStaff *theStaff;
#ifdef NA_VERSION_2
	int gNum, gStaff;
#else
    int gNum, staffPos;
#endif
    NSString *mLabel = [[labels cellAtRow:0 column:0] stringValue];
    NSString *sLabel = [[labels cellAtRow:1 column:0] stringValue];
    id system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    id lastSystem = [SCORE lastSystemInScore];
    gNum = [SCORE nextGStaff];
    [SCORE addVoicesForNewStaff:gNum];
#ifdef NA_VERSION_2
	gStaff = [system gNumberOf:sNum - 1];
    [SCORE insertStaffData:gNum before:gStaff];
#else
    [SCORE insertStaffData:gNum before:sNum]; //was gStaff - now sNum
#endif
    if (where == THIS_STAFF) {
#ifdef NA_VERSION_2
		theStaff = [system insertStaff:sNum atSize:sSize :cType :sType
									  :braceItem :barlineItem :mLabel :sLabel :lSize :gNum :dashType];
#else
        staffPos = [system staffAfterNum:gNum];
        theStaff = [system insertStaff:staffPos atSize:sSize :cType :sType
									  :braceItem :barlineItem :mLabel :sLabel :lSize :gNum :dashType];
#endif
        [[SCORE findPageOfSystem:system] repositionSystems];
        [SCORE clearCache];
        [SCORE flushCache];
        [SCORE setStaffDataTemplate:[theStaff copy]];
    }
    else if (where == ALL_STAVES) {
        while (system != lastSystem) {
#ifdef NA_VERSION_2
			[system insertStaff:sNum atSize:sSize :cType :sType :braceItem
				:barlineItem :mLabel :sLabel :lSize :gNum];
            system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
            sNum = [system staffAfterNum:gNum];			
#else
            staffPos = [system staffAfterNum:gNum];
            [system insertStaff:staffPos atSize:sSize :cType :sType :braceItem
							   :barlineItem :mLabel :sLabel :lSize :gNum :dashType];
            system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
#endif
        }
#ifdef NA_VERSION_2
		theStaff = [system insertStaff:sNum atSize:sSize :cType :sType
									  :braceItem :barlineItem :mLabel :sLabel :lSize :gNum :dashType];
#else
        staffPos = [system staffAfterNum:gNum];
        theStaff = [system insertStaff:staffPos atSize:sSize :cType :sType
									  :braceItem :barlineItem :mLabel :sLabel :lSize :gNum :dashType];
#endif
        [[SCORE page] repositionSystems];
        [SCORE clearCache];
        [SCORE flushCache];
        [SCORE setStaffDataTemplate:[theStaff copy]];
        for (i = [SCORE cPage]+ 1; i < [[SCORE pageList] count]; i++) {
            [[[SCORE pageList] objectAtIndex:i] repositionSystems];
            [self formatPage:[[SCORE pageList] objectAtIndex:i]];
        }
    }
}
/******************************/
- (void)deleteStaff
{
    register int i;
    int gNum;
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    System *lastSystem = [SCORE lastSystemInScore];
    int whichStaff = [[[controller sInSystemOutlet] cellAtIndex:0] intValue];
    if (whichStaff > [[system staffList] count])
        whichStaff = [[system staffList] count];
    gNum = [[[system staffList] objectAtIndex:whichStaff-1] gStaffNum];
    if (staffType == THIS_STAFF) {
        if ([[system staffList] count] > 1) {
            [system deleteStaffWithGNum:gNum];
        }

        [[SCORE findPageOfSystem:system] repositionSystems];
        [SCORE clearCache];
        [SCORE flushCache];
    }
    else if (staffType == ALL_STAVES) {
        while (system != lastSystem) {
            if ([[system staffList] count] > 1) {
                [system deleteStaffWithGNum:gNum];
            }
            system = [SCORE findSystemFromMeasure:[system lastMeasure]+1];
        }
        if ([[system staffList] count] > 1) {
            [system deleteStaffWithGNum:gNum];
        }
        [[SCORE page] repositionSystems];
        [SCORE clearCache];
        [SCORE flushCache];
        for (i = [SCORE cPage]+ 1; i < [[SCORE pageList] count]; i++) {
            [[[SCORE pageList] objectAtIndex:i] repositionSystems];
            [self formatPage:[[SCORE pageList] objectAtIndex:i]];
        }
    }
}
/******************************/
- (void)setTheBarline:(int)theValue
{
    barlineItem = theValue;
}
/******************************/
- (void)setBrace:(int)theValue
{
    braceItem = theValue;
}
/******************************/
- (void)hideThisStaff
{
    int gNum = [SCORE gStaffNumber];
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    if (system) {
        [system hideStaffWithGNum:gNum];
        [SCORE clearCache];
        [SCORE flushCache];
    }
}
/******************************/
#ifdef NA_VERSION_2
- (void)hideStaff:(BOOL)shouldCentre
{
    register int i;
    int gNum;
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    System *lastSystem = [SCORE lastSystemInScore];
    int whichStaff = [[[controller sInSystemOutlet] cellAtIndex:0] intValue];
    if (whichStaff > [[system staffList] count])
        whichStaff = [[system staffList] count];
    gNum = [[[system staffList] objectAtIndex:whichStaff-1] gStaffNum];
    if (staffType == THIS_STAFF) {
        if ([[system staffList] count] > 1) {
            [system hideStaffWithGNum:gNum];
        }
        if (shouldCentre) [[SCORE findPageOfSystem:system] repositionSystems];
        [SCORE clearCache];
        [SCORE flushCache];
    }
    else if (staffType == ALL_STAVES) {
        while (system != lastSystem) {
            if ([[system staffList] count] > 1) {
                [system hideStaffWithGNum:gNum];
            }
            system = [SCORE findSystemFromMeasure:[system lastMeasure]+1];
        }
        if ([[system staffList] count] > 1) {
            [system hideStaffWithGNum:gNum];
        }
        if (shouldCentre) [[SCORE page] repositionSystems];
        [SCORE clearCache];
        [SCORE flushCache];
        for (i = [SCORE cPage]+ 1; i < [[SCORE pageList] count]; i++) {
            if (shouldCentre) [[[SCORE pageList] objectAtIndex:i] repositionSystems];
            [self formatPage:[[SCORE pageList] objectAtIndex:i]];
        }
    }
}
#endif
/******************************/
#ifdef NA_VERSION_3
- (void)hideStaff:(BOOL)shouldCentre :(int)sType :(int)gNum
{
    register int i;
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    System *lastSystem = [SCORE lastSystemInScore];
    if (sType == THIS_STAFF) {
        if ([[system staffList] count] > 1) {
            [system hideStaffWithGNum:gNum];
        }
        if (shouldCentre) [[SCORE findPageOfSystem:system] repositionSystems];
        [SCORE clearCache];
        [SCORE flushCache];
    }
    else if (sType == ALL_STAVES) {
        while (system != lastSystem) {
            if ([[system staffList] count] > 1) {
                [system hideStaffWithGNum:gNum];
            }
            system = [SCORE findSystemFromMeasure:[system lastMeasure]+1];
        }
        if ([[system staffList] count] > 1) {
            [system hideStaffWithGNum:gNum];
        }
        if (shouldCentre) [[SCORE page] repositionSystems];
        [SCORE clearCache];
        [SCORE flushCache];
        for (i = [SCORE cPage]+ 1; i < [[SCORE pageList] count]; i++) {
            if (shouldCentre) [[[SCORE pageList] objectAtIndex:i] repositionSystems];
            [self formatPage:[[SCORE pageList] objectAtIndex:i]];
        }
    }
}
#endif
/******************************/
#ifdef NA_VERSION_2
- (void)showStaff
{
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    int whichStaff = [[[controller sInSystemOutlet] cellAtIndex:0] intValue];
    if (whichStaff > [[system staffList] count]) {
        whichStaff = [[system staffList] count];
        [self showBelow:[[[system staffList] lastObject] gStaffNum] :system];
    }
    else {
        [self showAbove:[system hiddenStaffBefore:whichStaff-1] :system];
    }
}
#endif
/******************************/
#ifdef NA_VERSION_2
- (void)showAbove:(int)gNum :system
{
    register int i;
    System *lastSystem = [SCORE lastSystemInScore];
    if (gNum != NO_STAFF) {
        if (staffType == THIS_STAFF) {
            [system showStaffWithGNum:gNum :braceItem :barlineItem];
            [[SCORE findPageOfSystem:system] repositionSystems];
            [SCORE clearCache];
            [SCORE flushCache];
        }
        else if (staffType == ALL_STAVES) {
            while (system != lastSystem) {
                [system showStaffWithGNum:gNum :braceItem :barlineItem];
                system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
            }
            [system showStaffWithGNum:gNum :braceItem :barlineItem];
            [[SCORE page] repositionSystems];
            [SCORE clearCache];
            [SCORE flushCache];
            for (i = [SCORE cPage]+ 1; i < [[SCORE pageList] count]; i++) {
                [[[SCORE pageList] objectAtIndex:i] repositionSystems];
                [self formatPage:[[SCORE pageList] objectAtIndex:i]];
            }
        }
    }
}
#endif
/******************************/
#ifdef NA_VERSION_2
- (void)showBelow:(int)gNum :system
{
    System *lastSystem = [SCORE lastSystemInScore];
    register int i;
    if (gNum != NO_STAFF) {
        if (staffType == THIS_STAFF) {
            [system showStaffBelowGNum:gNum :braceItem :barlineItem];
            [[SCORE findPageOfSystem:system] repositionSystems];
            [SCORE clearCache];
            [SCORE flushCache];
        }
        else if (staffType == ALL_STAVES) {
            while (system != lastSystem) {
                [system showStaffBelowGNum:gNum :braceItem :barlineItem];
                system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
            }
            [system showStaffBelowGNum:gNum :braceItem :barlineItem];
            [[SCORE page] repositionSystems];
            [SCORE clearCache];
            [SCORE flushCache];
            for (i = [SCORE cPage]+ 1; i < [[SCORE pageList] count]; i++) {
                [[[SCORE pageList] objectAtIndex:i] repositionSystems];
                [self formatPage:[[SCORE pageList] objectAtIndex:i]];
            }
        }
    }
}
#endif
/******************************/
#ifdef NA_VERSION_3
- (void)showStaff:(int)sType :(int)gNum :(int)brType :(int)blType
{
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    register int i;
    System *lastSystem = [SCORE lastSystemInScore];
    if (sType == THIS_STAFF) {
        [system showStaffWithGNum:gNum :brType :blType];
        [[SCORE findPageOfSystem:system] repositionSystems];
        [SCORE clearCache];
        [SCORE flushCache];
    }
    else if (sType == ALL_STAVES) {
        while (system != lastSystem) {
            [system showStaffWithGNum:gNum :brType :blType];
            system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
        }
        [system showStaffWithGNum:gNum :brType :blType];
        [[SCORE page] repositionSystems];
        [SCORE clearCache];
        [SCORE flushCache];
        for (i = [SCORE cPage]+ 1; i < [[SCORE pageList] count]; i++) {
            [[[SCORE pageList] objectAtIndex:i] repositionSystems];
            [self formatPage:[[SCORE pageList] objectAtIndex:i]];
        }
    }
}
#endif
/******************************/
/******************************/
/******************************/
/******************************/
- (void)changeTimeSignatureIrrational :(int)type :(int)num :(int)denom :(int)tsN :(int)tsD :(int)endM :(int)adjust :(BOOL)recalc
{
    int startM = [SCORE cMeasure];
	if (num == CUT_CODE) {
		num = NEW_CUT_CODE;
		tsN = NEW_CUT_CODE;
	}
	else if (num == COMMON_CODE) {
		num = NEW_COMMON_CODE;
		tsN = NEW_COMMON_CODE;
	}
    switch (type) {
        case THIS_MEASURE:
            [self changeOneMeasure:startM :num :denom :tsN :tsD :adjust :recalc]; break;
        case TO_END:
            [self changeAllMeasures:startM :num :denom :tsN :tsD :adjust :recalc]; break;
        case TO_MEASURE_N:
            [self changeSomeMeasures:startM :num :denom :tsN :tsD :endM :adjust :recalc]; break;
    }
}
/******************************/
/******************************/
/******************************/
- (void)changeTimeSignature :(int)type :(int)num :(int)denom :(int)tsN :(int)tsD :(int)endM :(int)adjust :(BOOL)recalc
{
    int startM = [SCORE cMeasure];
	if (num == CUT_CODE) {
		num = NEW_CUT_CODE;
		tsN = NEW_CUT_CODE;
	}
	else if (num == COMMON_CODE) {
		num = NEW_COMMON_CODE;
		tsN = NEW_COMMON_CODE;
	}
    switch (type) {
        case THIS_MEASURE:
            [self changeOneMeasure:startM :num :denom :tsN :tsD :adjust :recalc]; break;
        case TO_END:
            [self changeAllMeasures:startM :num :denom :tsN :tsD :adjust :recalc]; break;
        case TO_MEASURE_N:
            [self changeSomeMeasures:startM :num :denom :tsN :tsD :endM :adjust :recalc]; break;
    }
}
/******************************/
- (void)makePartialMeasure:(int)startM :(int)num :(int)denom :(BOOL)excludeNum inScore:(ScoreView *)score
{
    MeasureInfo *mInfo;
    System *startSystem = [score findSystemFromMeasure:startM];
    [startSystem changeMSpine:startM :num :denom];
    mInfo = [[score mInfoList] objectAtIndex:startM];
    [mInfo setTimeSig:num :denom];
    [mInfo setEncode:num :denom];
    [mInfo calcBeatArray];
    if (excludeNum && ![mInfo excluded]) {
        [mInfo setExcluded:YES];
        [[score mM] excludeMeasureFrom:startM];
        [score rebuildMeasureNumbersFrom:startM to:[[score lastSystemInScore] lastMeasure]];
    }
}
/******************************/
- (void)makePartialMeasure:(int)startM :(int)num :(int)denom :(BOOL)excludeNum
{
    MeasureInfo *mInfo;
    System *startSystem = [SCORE findSystemFromMeasure:startM];
    [startSystem changeMSpine:startM :num :denom];
    mInfo = [[SCORE mInfoList] objectAtIndex:startM];
    [mInfo setTimeSig:num :denom];
    [mInfo setEncode:num :denom];
    [mInfo calcBeatArray];
    [[controller editor] truncateImagesFrom:startM to:startM];
    if (excludeNum && ![mInfo excluded]) {
        [mInfo setExcluded:YES];
        [[SCORE mM] excludeMeasureFrom:startM];
        [SCORE rebuildMeasureNumbersFrom:startM to:[[SCORE lastSystemInScore] lastMeasure]];
        [self forceFormatSystemToEnd:startSystem];
    }
    else [self formatSystemNoRefresh:startSystem];
    [SCORE clearCache];
    [SCORE flushCache];
}
/******************************/
- (int)calcBeatTimeSig:(int)denom
{
	if (denom == 1 || denom == 2 || denom == 4 || denom == 8 || denom == 16 || denom == 32 || denom == CUT_CODE || denom == COMMON_CODE) return denom;
	if (denom == 3) return 2;
	if (denom < 8) return 4;
	if (denom < 16) return 8;
	if (denom < 32) return 16;
	return 4;
}
/******************************/
// to accommodate irrational time signatures -- we calculate the beatDenom which might be different from the visible denom.
// use 
- (void)changeOneMeasure:(int)startM :(int)num :(int)denom :(int)tsN :(int)tsD :(int)adjust :(BOOL)recalc
{
	int beatDenom = [self calcBeatTimeSig:denom];
    MeasureInfo *mInfo;
    NSMutableArray *mList = [SCORE mInfoList];
    System *startSystem = [SCORE findSystemFromMeasure:startM];
    [[controller editor] collectImagesFrom:startM];
    [[controller editor] setDeltaBeats:[controller editList]];
    [SCORE removeTimeSigOn:startM];
	
    if (startM < [mList count] - 1) [SCORE removeTimeSigOn:startM+1];
    [startSystem changeMSpine:startM :num :beatDenom];
    mInfo = [mList objectAtIndex:startM];
	
    [mInfo setTimeSig:num :denom]; 
    [mInfo setEncode:tsN :tsD];
    [mInfo calcBeatArray];
    if (adjust == ADJUST_TO_NEW) {
        [[controller editor] adjustImagesFrom:startM];
        if (recalc) {
            [[controller editor] recalcBeamsFrom:startM to:[mList count] - 1];
        }
    }
    else {
        [[controller editor] truncateImagesFrom:startM to:startM];
        if (recalc) {
            [[controller editor] recalcBeamsFrom:startM to:startM];
        }
    }
    [self buildTS:startM :startM+1];
	[SCORE calcScoreDurations]; // this requires a time signature re-format
	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
    [self formatSystemNoRefresh:startSystem];
    [SCORE clearCache];
    [SCORE flushCache];
}

- (void)totChangeTimeSig:(int)whichM :(int)num :(int)denom
{
    MeasureInfo *mInfo = [[SCORE mInfoList] objectAtIndex:whichM];
    [SCORE removeTimeSigOn:whichM];
    [mInfo setTimeSig:num :denom];
    [mInfo setEncode:num :denom];
    [mInfo calcBeatArray];
}
/******************************/
- (void)changeAllMeasures:(int)startM :(int)num :(int)denom :(int)tsN :(int)tsD :(int)adjust :(BOOL)recalc
{
    register int i;
    System *system;
    MeasureInfo *mInfo;
    int sysNum = [SCORE systemNumOf:[SCORE findSystemFromMeasure:startM]];
    int endM = [[SCORE mInfoList] count] - 1;
	int beatDenom = [self calcBeatTimeSig:denom];
    [[controller editor] collectImagesFrom:startM ];
    [[controller editor] setDeltaBeats:[controller editList]];
    for (i = startM; i <= endM; i++) {
        [SCORE removeTimeSigOn:i];
        system = [SCORE findSystemFromMeasure:i];
        [system changeMSpine:i :num :beatDenom];  // changed...
        [system adjustImagesInMeasure:i];
        mInfo = [[SCORE mInfoList] objectAtIndex:i];
        [mInfo setTimeSig:num :denom];
        [mInfo setEncode:tsN :tsD];
        [mInfo calcBeatArray];
    }
    if (adjust == ADJUST_TO_NEW) {
        [[controller editor] adjustImagesFrom:startM];
        if (recalc) {
            [[controller editor] recalcBeamsFrom:startM to:[[SCORE mInfoList] count] - 1];
        }
    }
    else {
        [[controller editor] truncateImagesFrom:startM to:endM];
        if (recalc) {
            [[controller editor] recalcBeamsFrom:startM to:endM];
        }
    }
    [self buildTS:startM :endM+1];
	[SCORE calcScoreDurations]; // this requires a time signature re-format
	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
    [self formatSystemsNoRefreshFrom:sysNum];
    [SCORE clearCache];
    [SCORE flushCache];
}
/******************************/
- (void)changeSomeMeasures:(int)startM :(int)num :(int)denom :(int)tsN :(int)tsD :(int)endM :(int)adjust :(BOOL)recalc
{
    register int i;
    System *system;
    MeasureInfo *mInfo;
    int sysNum = [SCORE systemNumOf:[SCORE findSystemFromMeasure:startM]];
    if (endM > [[SCORE mInfoList] count] - 1)
        endM = [[SCORE mInfoList] count] - 1;
 	int beatDenom = [self calcBeatTimeSig:denom];
   [[controller editor] collectImagesFrom:startM];
    [[controller editor] setDeltaBeats:[controller editList]];
    for (i = startM; i <= endM; i++) {
        [SCORE removeTimeSigOn:i];
        system = [SCORE findSystemFromMeasure:i];
        [system changeMSpine:i :num :beatDenom];
        [system adjustImagesInMeasure:i];
        mInfo = [[SCORE mInfoList] objectAtIndex:i];
        [mInfo setTimeSig:num :denom];
        [mInfo setEncode:tsN :tsD];
        [mInfo calcBeatArray];
      }
    if (adjust == ADJUST_TO_NEW) {
        [[controller editor] adjustImagesFrom:startM];
        if (recalc) {
            [[controller editor] recalcBeamsFrom:startM to:[[SCORE mInfoList] count] - 1];
        }
    }
    else {
        [[controller editor] truncateImagesFrom:startM to:endM];
        if (recalc) {
            [[controller editor] recalcBeamsFrom:startM to:endM];
        }
    }
    [self buildTS:startM :endM+1];
	[SCORE calcScoreDurations]; // this requires a time signature re-format
	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
    [self formatSystemsNoRefreshFrom:sysNum];
    [SCORE clearCache];
    [SCORE flushCache];
}
/******************************/

/* CALLED BY METER MAP TO BUILD A NEW SPINE */
/******************************/
- (void)changeTSig:(int)startM :(int)endM :(int)num :(int)denom
{
    register int i;
    System *system;
    if (endM > [[SCORE mInfoList] count] - 1)
        endM = [[SCORE mInfoList] count] - 1;
    [[controller editor] collectImagesFrom:startM];
    [[controller editor] setDeltaBeats:[controller editList]];
    for (i = startM; i <= endM; i++) {
        [SCORE removeTimeSigOn:i];
        system = [SCORE findSystemFromMeasure:i];
        [system changeMSpine:i :num :denom];
        [system adjustImagesInMeasure:i];
        [[[SCORE mInfoList] objectAtIndex:i] setTimeSig:num :denom];
    }
    [[controller editor] adjustImagesFrom:startM];
    [[controller editor] recalcBeamsFrom:startM to:[[SCORE mInfoList] count] - 1];
    [self buildTS:startM :endM+1];
}
/******************************/
- (void)buildTS :(int)firstM :(int)lastM
{
    MeasureInfo *mInfo1,*mInfo2,*mInfo3,*mInfo4; 
    NSMutableArray *mList = [SCORE mInfoList]; 
    ScoreView *theScore = SCORE;
    if (firstM == 0) [theScore buildTimeSigOn:firstM];
    else {
        mInfo1 = [mList objectAtIndex:firstM];
        mInfo2 = [mList objectAtIndex:firstM-1];
        if (([mInfo1 encodeNum] != [mInfo2 encodeNum]) ||
             ([mInfo1 encodeDenom] != [mInfo2 encodeDenom])) 
            [theScore buildTimeSigOn:firstM];
    }
    if (lastM > [[SCORE mInfoList] count] - 1) return;
    else {
        mInfo3 = [mList objectAtIndex:lastM];
        mInfo4 = [mList objectAtIndex:lastM-1];
        if (([mInfo3 encodeNum] != [mInfo4 encodeNum]) ||
             ([mInfo3 encodeDenom] != [mInfo4 encodeDenom])) [theScore buildTimeSigOn:lastM];
    }
}
/******************************/
- (void)newKeySig:(int)stType :(int)mType :(int)newKeySig
{
    switch(stType) {
        case THIS_STAFF:
            [self changeSingleKeySig:newKeySig :mType on:[SCORE staffNumber]];
            break;
        case ALL_STAVES:
            [self changeKeySig:newKeySig :mType on:[SCORE staffNumber]];
            break;
    }
    /***********/
//    [[controller undoer] clearUndo];
    /***********/
}
/******************************/
- (void)changeSingleKeySig:(int)keySig :(int)mType on:(int)sNum
{
    int mNum = [SCORE cMeasure];
    int pKeySig = (mNum > 0 ? [[[SCORE mInfoList] objectAtIndex:mNum-1]
                keySigOn:[SCORE gStaffNumber]] : [[[SCORE mInfoList] objectAtIndex:mNum]
                keySigOn:[SCORE gStaffNumber]]);
    switch (mType) {
        case KS_THIS_MEASURE:
            [self changeSingleKSOneMeasure :keySig :pKeySig :mNum :sNum];
            break;
        case KS_TO_NEXT:
            [self changeSingleKSToNext :keySig :pKeySig :mNum :sNum];
            break;
        case KS_TO_END:
            [self changeSingleKSToEnd :keySig :pKeySig :mNum :sNum];
            break;
    }
    /***********/
//    [[controller undoer] clearUndo];
    /***********/
}
/******************************/
- (void)changeSingleKSOneMeasure :(int)keySig :(int)pKeySig :(int)mNum :(int)sNum
{
    System *firstSystem, *secondSystem;
    int nextKeySig;
    int gSNum = [SCORE gStaffNumber];
    [SCORE alterKeySig:keySig inMeasure:mNum onStaff:gSNum];
    [SCORE recalcAccidentalsInMeasure:mNum];
    [[[[SCORE mInfoList] objectAtIndex:mNum] keySigObj] setMustDraw:YES];
    firstSystem = [SCORE findSystemFromMeasure:mNum];
    secondSystem = [SCORE findSystemFromMeasure:mNum+1];
    nextKeySig = [[[SCORE mInfoList] objectAtIndex:mNum+1] keySigOn:gSNum];
    if (keySig != nextKeySig) {
        [SCORE alterKeySig:nextKeySig inMeasure:mNum+1 onStaff:gSNum];
        [SCORE recalcAccidentalsInMeasure:mNum+1];
        [[[[SCORE mInfoList] objectAtIndex:mNum+1] keySigObj] setMustDraw:YES];
    }
    [self checkTimeSigInMeasure:mNum];
    [self checkTimeSigInMeasure:mNum+1];
    [self makeDoubleBarlineBefore:mNum];
    [self makeDoubleBarlineBefore:mNum+1];
 	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
    [self forceFormatSystem:firstSystem];
   if (secondSystem != firstSystem) [self forceFormatSystem:secondSystem];

}
/******************************/
- (void)changeSingleKSToNext :(int)keySig :(int)pKeySig :(int)mNum :(int)sNum
{
    int gSNum = [SCORE gStaffNumber];
    int startSystem = [SCORE systemNumOf:[SCORE findSystemFromMeasure:mNum]];
    int oKeySig = [[[SCORE mInfoList] objectAtIndex:mNum] keySigOn:gSNum];
    if (keySig != pKeySig) {
        [SCORE alterKeySig:keySig inMeasure:mNum onStaff:gSNum];
        [SCORE recalcAccidentalsInMeasure:mNum];
        [[[[SCORE mInfoList] objectAtIndex:mNum] keySigObj] setMustDraw:YES];
        [self checkTimeSigInMeasure:mNum];
        [self makeDoubleBarlineBefore:mNum];
    }
    mNum++;
    while (mNum < [[SCORE mInfoList] count] &&
           [[[SCORE mInfoList] objectAtIndex:mNum] keySigOn:gSNum] == oKeySig) {
        if ([[[SCORE mInfoList] objectAtIndex:mNum] displayKeySig]) {
            [SCORE alterKeySig:keySig inMeasure:mNum onStaff:gSNum];
        }
        else {
            [[[SCORE mInfoList] objectAtIndex:mNum]
                                changeSingleKeySigType:keySig :gSNum];
        }
        [SCORE recalcAccidentalsInMeasure:mNum];
        [self checkTimeSigInMeasure:mNum];
        mNum++;
    }
	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
    [self forceFormatSystemsFrom:startSystem];
    [SCORE clearCache];
    [SCORE flushCache];
}
/******************************/
- (void)changeSingleKSToEnd :(int)keySig :(int)pKeySig :(int)mNum :(int)sNum
{
    register int i;
    int gSNum = [SCORE gStaffNumber];
    NSMutableArray *mInfoList = [SCORE mInfoList];
    int startSystem = [SCORE systemNumOf:[SCORE findSystemFromMeasure:mNum]];
    if (keySig != pKeySig) {
        [SCORE alterKeySig:keySig inMeasure:mNum onStaff:gSNum];
        [SCORE recalcAccidentalsInMeasure:mNum];
        [self checkTimeSigInMeasure:mNum];
        [[[mInfoList objectAtIndex:mNum] keySigObj] setMustDraw:YES];
        [self makeDoubleBarlineBefore:mNum];
    }
    for (i = mNum + 1; i < [mInfoList count]; i++) {
        if ([[[SCORE mInfoList] objectAtIndex:i] displayKeySig]) {
            [SCORE alterKeySig:keySig inMeasure:i onStaff:gSNum];
        }
        else {
            [[mInfoList objectAtIndex:i]  changeSingleKeySigType:keySig :gSNum];
        }
        [SCORE recalcAccidentalsInMeasure:i];
        [self checkTimeSigInMeasure:i];
    }
	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
    [self forceFormatSystemsFrom:startSystem];
    [SCORE clearCache];
    [SCORE flushCache];
}
/******************************/
/******************************/
- (void)changeKeySig:(int)keySig :(int)mType on:(int)sNum
{
    int mNum = [SCORE cMeasure];
    int pKeySig = (mNum > 0 ? [[[SCORE mInfoList] objectAtIndex:mNum-1]
                keySigOn:[SCORE gStaffNumber]] : 0);
    switch (mType) {
        case KS_THIS_MEASURE:
            [self changeKSOneMeasure :keySig :pKeySig :mNum :sNum]; break;
        case KS_TO_NEXT:
            [self changeKSToNext :keySig :pKeySig :mNum :sNum]; break;
        case KS_TO_END:
            [self changeKSToEnd :keySig :pKeySig :mNum :sNum]; break;
    }
    /***********/
//    [[controller undoer] clearUndo];
    /***********/
}
/******************************/
/******************************/
- (void)changeKSOneMeasure	:(int)keySig :(int)pKeySig :(int)mNum :(int)sNum
{
    id firstSystem,secondSystem;
    int nextKeySig;
    int gSNum = [SCORE gStaffNumber];
    if ([[[SCORE mInfoList] objectAtIndex:mNum] displayKeySig]) {
        [SCORE removeKeySigOn:mNum];
        [self makeSingleBarlineBefore:mNum];
    }
    if (keySig != pKeySig) {
        [SCORE buildKeySig:keySig inMeasure:mNum];
        [SCORE recalcAccidentalsInMeasure:mNum];
        [[[[SCORE mInfoList] objectAtIndex:mNum] keySigObj] setMustDraw:YES];
    }
    else {
        [[[SCORE mInfoList] objectAtIndex:mNum] changeKeySigType:keySig];
        [SCORE recalcAccidentalsInMeasure:mNum];
    }
    firstSystem = [SCORE findSystemFromMeasure:mNum];
    secondSystem = [SCORE findSystemFromMeasure:mNum+1];
    nextKeySig = [[[SCORE mInfoList] objectAtIndex:mNum+1] keySigOn:gSNum];
    if (keySig != nextKeySig) {
        if ([[[SCORE mInfoList] objectAtIndex:mNum+1] displayKeySig]) {
            [SCORE removeKeySigOn:mNum+1];
        }
        [SCORE buildKeySig:nextKeySig inMeasure:mNum+1];
        [SCORE recalcAccidentalsInMeasure:mNum+1];
        [[[[SCORE mInfoList] objectAtIndex:mNum+1] keySigObj] setMustDraw:YES];
    }
    else if ([[[SCORE mInfoList] objectAtIndex:mNum+1] displayKeySig]) {
        [SCORE removeKeySigOn:mNum+1];
    }
    [self makeDoubleBarlineBefore:mNum];
    [self makeDoubleBarlineBefore:mNum+1];
    [self checkTimeSigInMeasure:mNum];
    [self checkTimeSigInMeasure:mNum+1];
	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
    [self forceFormatSystem:firstSystem];
    if (secondSystem != firstSystem) [self forceFormatSystem:secondSystem];
}
/******************************/
/******************************/
- (void)changeKSToEnd :(int)keySig :(int)pKeySig :(int)mNum :(int)sNum
{
    register int i;
    MeasureInfo *mInfo;
    NSMutableArray *mInfoList = [SCORE mInfoList];
    if ([[mInfoList objectAtIndex:mNum] displayKeySig]) {
        [SCORE removeKeySigOn:mNum];
        [self makeSingleBarlineBefore:mNum];
    }
    if (keySig != pKeySig) {
        [SCORE buildKeySig:keySig inMeasure:mNum];
        [SCORE recalcAccidentalsInMeasure:mNum];
        [[[mInfoList objectAtIndex:mNum] keySigObj] setMustDraw:YES];
        [self makeDoubleBarlineBefore:mNum];
        [self checkTimeSigInMeasure:mNum];
    }
    for (i = mNum + 1; i < [mInfoList count]; i++) {
        mInfo = [mInfoList objectAtIndex:i];
        if ([mInfo displayKeySig]) {
            if ([[SCORE findSystemFromMeasure:i] firstMeasure] == i) {
                [SCORE removeKeySigOn:i];
                [SCORE buildKeySig:keySig inMeasure:i];
            }
            else {
                [SCORE removeKeySigOn:i];
                [self makeSingleBarlineBefore:i];
                [mInfo changeKeySigType:keySig];
            }
        }
        else {
            [mInfo changeKeySigType:keySig];
        }
        [SCORE recalcAccidentalsInMeasure:i];
        [self checkTimeSigInMeasure:i];
    }
	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
    [SCORE clearCache];
    [SCORE flushCache];
}
/******************************/
/******************************/
- (void)changeKSToNext :(int)keySig :(int)pKeySig :(int)mNum :(int)sNum
{
    MeasureInfo *mInfo;
    NSMutableArray *mInfoList = [SCORE mInfoList];
    int gSNum = [SCORE gStaffNumber];
    int oKeySig = [[mInfoList objectAtIndex:mNum] keySigOn:gSNum];
    if ([[mInfoList objectAtIndex:mNum] displayKeySig]) {
        [SCORE removeKeySigOn:mNum];
        [self makeSingleBarlineBefore:mNum];
    }
    if (keySig != pKeySig) {
        [SCORE buildKeySig:keySig inMeasure:mNum];
        [SCORE recalcAccidentalsInMeasure:mNum];
        [[[mInfoList objectAtIndex:mNum] keySigObj] setMustDraw:YES];
        [self makeDoubleBarlineBefore:mNum];
        [self checkTimeSigInMeasure:mNum];
    }
    mNum++;
    while (mNum < [mInfoList count] &&
           [[mInfoList objectAtIndex:mNum] keySigOn:gSNum] == oKeySig) {
        mInfo = [mInfoList objectAtIndex:mNum];
        if ([mInfo displayKeySig]) {
            if ([[SCORE findSystemFromMeasure:mNum] firstMeasure] == mNum) {
                [SCORE removeKeySigOn:mNum];
                [SCORE buildKeySig:keySig inMeasure:mNum];
            }
            else {
                [SCORE removeKeySigOn:mNum];
                [self makeSingleBarlineBefore:mNum];
                [mInfo changeKeySigType:keySig];
            }
        }
        else {
            [mInfo changeKeySigType:keySig];
        }
        [SCORE recalcAccidentalsInMeasure:mNum];
        [self checkTimeSigInMeasure:mNum];
        mNum++;
    }
 	[SCORE checkCautionaryTimeSigs];
	[SCORE checkCautionaryKeySigs];
    [SCORE clearCache];
    [SCORE flushCache];
}
/******************************/
- (void)checkTimeSigInMeasure:(int)mNum
{
    MeasureInfo *mInfo = [[SCORE mInfoList] objectAtIndex:mNum];
    if ([mInfo displayTimeSig]) {
        [[mInfo timeSig] repositionTimeSig:[SCORE findSystemFromMeasure:mNum]
            :[SCORE spineFromMeasure:mNum] inMeasure:mNum];
    }
}
/******************************/
- (void)makeDoubleBarlineBefore:(int)mNum inScore:(ScoreView *)score
{
    NSEnumerator *enum1;
    id bLine;
    if (mNum > 0) {
        enum1 = [[[[score spineFromMeasure:mNum-1] barline] barlineList] objectEnumerator];
        while ((bLine = [enum1 nextObject])){
			if ([bLine routineCode] == BARLINE)
				[bLine setRoutineCode:THINDOUBLEBARLINE];
        }
    }
}
/******************************/
- (void)makeDoubleBarlineBefore:(int)mNum
{
    NSEnumerator *enum1;
    id bLine;
    if (mNum > 0) {
        enum1 = [[[[SCORE spineFromMeasure:mNum-1] barline] barlineList] objectEnumerator];
        while ((bLine = [enum1 nextObject])){
			if ([bLine routineCode] == BARLINE)
            	[bLine setRoutineCode:THINDOUBLEBARLINE];
        }
    }
}
/******************************/
- (void)makeSingleBarlineBefore:(int)mNum
{
    NSEnumerator *enum1;
    id bLine;
    if (mNum > 0) {
        enum1 = [[[[SCORE spineFromMeasure:mNum-1] barline] barlineList] objectEnumerator];
        while ((bLine = [enum1 nextObject])){
			if ([bLine routineCode] == THINDOUBLEBARLINE)
            	[bLine setRoutineCode:BARLINE];
        }
    }
}
/******************************/
- (void)hideCurrentKeySig
{
    int mNum = [SCORE cMeasure];
    if ([[[SCORE mInfoList] objectAtIndex:mNum] displayKeySig]) {
        [[[SCORE mInfoList] objectAtIndex:mNum] hideAllKS];
        [self makeSingleBarlineBefore:mNum];
        [self checkTimeSigInMeasure:mNum];
        [self forceFormatSystem:[SCORE findSystemFromMeasure:mNum]];
    }
}
/******************************/
- (void)hideKeySigThisStaff
{
    int mNum = [SCORE cMeasure];
    int sNum = [SCORE staffNumber];
    MeasureInfo *mInfo = [[SCORE mInfoList] objectAtIndex:mNum];
    if ([mInfo displayKeySig]) {
        [[[[mInfo keySigObj] keySigList] objectAtIndex:sNum] setVisible:NO];
    }
    [self checkTimeSigInMeasure:mNum];
    [self forceFormatSystem:[SCORE findSystemFromMeasure:mNum]];
}
/******************************/
- (void)showCurrentKeySig
{
    int mNum = [SCORE cMeasure];
    MeasureInfo *mInfo = [[SCORE mInfoList] objectAtIndex:mNum];
    if ([mInfo displayKeySig]) {
        [mInfo showAllKS];
    }
    else {
        [mInfo rebuildKeySig:[mInfo keySigTypeList]];
        [[SCORE spineFromMeasure:mNum] shiftSpineStartBy:[[mInfo keySigObj] width]];
    }
    [[mInfo keySigObj] setMustDraw:YES];
    [self makeDoubleBarlineBefore:mNum];
    [self checkTimeSigInMeasure:mNum];
    [self forceFormatSystem:[SCORE findSystemFromMeasure:mNum]];
}
/******************************/
- (void)barlineWithAbove:(int)where
{
    register int i;
    id spine;
    NSEnumerator *enum1;
    int mNum = [SCORE cMeasure];
    int sNum = [SCORE staffNumber];
    System *system = [SCORE findSystemFromMeasure:mNum];
    switch(where) {
        case BL_THIS_MEASURE:
            [[SCORE spineFromMeasure:mNum] joinBarlineAbove:sNum];
            [system updateSystem];
            break;
        case BL_THIS_SYSTEM:
            enum1 = [[system systemSpine] objectEnumerator];
            while ((spine = [enum1 nextObject])) {
                [spine joinBarlineAbove:sNum];
            }
                [system updateSystem];
            break;
        case BL_TO_END:
            for (i = mNum; i < [[SCORE mInfoList] count]; i++) {
                [[SCORE spineFromMeasure:i] joinBarlineAbove:sNum];
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
    }
}
/******************************/
- (void)breakWithAbove:(int)where
{
    register int i;
    int mNum = [SCORE cMeasure];
    int sNum = [SCORE staffNumber];
    id system = [SCORE findSystemFromMeasure:mNum];
    NSEnumerator *enum1;
    id spine;
    switch(where) {
        case BL_THIS_MEASURE:
            [[SCORE spineFromMeasure:mNum] breakBarlineAbove:sNum];
            [system updateSystem];
            break;
        case BL_THIS_SYSTEM:
            enum1 = [[system systemSpine] objectEnumerator];
            while ((spine = [enum1 nextObject])) {
                [spine breakBarlineAbove:sNum];
            }
                [system updateSystem];            break;
        case BL_TO_END:
            for (i = mNum; i < [[SCORE mInfoList] count]; i++) {
                [[SCORE spineFromMeasure:i] breakBarlineAbove:sNum];
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
    }
}
/******************************/
- (void)setSingleBarline:(int)type :(int)where;
{
    int mNum = [SCORE cMeasure];
    int sNum = [SCORE staffNumber];
    id system = [SCORE findSystemFromMeasure:mNum];
	int i;
    id spine;
    NSEnumerator *enum1;
    switch(where) {
        case BL_THIS_MEASURE:
 			[[SCORE spineFromMeasure:mNum] changeBarlineAt:sNum to:type];
    		[[SCORE findSystemFromMeasure:mNum] updateSystem];
			break;
       case BL_THIS_SYSTEM:
            enum1 = [[system systemSpine] objectEnumerator];
            while ((spine = [enum1 nextObject])) {
                [spine changeBarlineAt:sNum to:type];
            }
			[system updateSystem];
            break;
        case BL_TO_END:
            for (i = mNum; i < [[SCORE mInfoList] count]; i++) {
                [[SCORE spineFromMeasure:i] changeBarlineAt:sNum to:type];
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
	}
}
/******************************/
- (void)hideBarline
{
    int mNum = [SCORE cMeasure];
    int sNum = [SCORE staffNumber];
    [[SCORE spineFromMeasure:mNum] toggleBarlineAt:sNum];
    [[SCORE findSystemFromMeasure:mNum] updateSystem];
}
/***************************/
- (void)changeBarline:(int)type :(int)format :(int)where
{
    switch(format) {
        case RETAIN_FORMAT:
            [self changeBarline:type :where]; break;
        case THROUGH_SYSTEM:
            [self makeSystemBarline:type :where]; break;
        case EACH_STAFF:
            [self makeStaffBarlines:type :where]; break;
    }
}
/***************************/
- (void)changeBarline:(int)type :(int)where
{
    register int i;
    NSEnumerator *enum1;
    id spine;
    int mNum = [SCORE cMeasure];
    switch(where) {
        case BL_THIS_MEASURE:
            [[SCORE spineFromMeasure:mNum] newBarline:type];
            [[SCORE findSystemFromMeasure:mNum] updateSystem];
            break;
        case BL_THIS_SYSTEM:
            enum1 = [[[SCORE findSystemFromMeasure:mNum] systemSpine] objectEnumerator];
            while ((spine = [enum1 nextObject])) {
                [spine newBarline:type];
            }
            [[SCORE findSystemFromMeasure:mNum] updateSystem];
            break;
        case BL_TO_END:
            for (i = mNum; i < [[SCORE mInfoList] count]; i++) {
                [[SCORE spineFromMeasure:i] newBarline:type];
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
    }
}
/***************************/
- (void)makeSystemBarline:(int)type :(int)where
{
    register int i;
    int mNum = [SCORE cMeasure];
    NSEnumerator *enum1;
    id spine;
    switch(where) {
        case BL_THIS_MEASURE:
            [[SCORE spineFromMeasure:mNum] newSystemBarline:type];
            [[SCORE findSystemFromMeasure:mNum] updateSystem];
            break;
        case BL_THIS_SYSTEM:
            enum1 = [[[SCORE findSystemFromMeasure:mNum] systemSpine] objectEnumerator];
            while ((spine = [enum1 nextObject])) {
                [spine newSystemBarline:type];
            }
            [[SCORE findSystemFromMeasure:mNum] updateSystem];
            break;
        case BL_TO_END:
            for (i = mNum; i < [[SCORE mInfoList] count]; i++) {
                [[SCORE spineFromMeasure:i] newSystemBarline:type];
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
    }
}
/***************************/
- (void)makeStaffBarlines:(int)type :(int)where
{
    register int i;
    int mNum = [SCORE cMeasure];
    NSEnumerator *enum1;
    id spine;
    switch(where) {
        case BL_THIS_MEASURE:
            [[SCORE spineFromMeasure:mNum] newStaffBarline:type];
            [[SCORE findSystemFromMeasure:mNum] updateSystem];
            break;
        case BL_THIS_SYSTEM:
            enum1 = [[[SCORE findSystemFromMeasure:mNum] systemSpine] objectEnumerator];
            while ((spine = [enum1 nextObject])) {
                [spine newStaffBarline:type];
            }
                [[SCORE findSystemFromMeasure:mNum] updateSystem];
            break;
        case BL_TO_END:
            for (i = mNum; i < [[SCORE mInfoList] count]; i++) {
                [[SCORE spineFromMeasure:i] newStaffBarline:type];
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
    }
}
/***************************/
- (void)removeThisBrace:(int)where
{
    int mNum = [SCORE cMeasure];
    int sNum = [SCORE staffNumber];
    System *system = [SCORE findSystemFromMeasure:mNum];
    if (where == BR_THIS_SYSTEM) {
        [[system brace] removeBraceOnStaff:sNum];
        [[SCORE findSystemFromMeasure:mNum] updateSystem];
    }
    else {
        while (system) {
            [[system brace] removeBraceOnStaff:sNum];
            system = [SCORE nextSystem:system];
        }
        [SCORE clearCache];
        [SCORE flushCache];
    }
    /***********/
//    [[controller undoer] clearUndo];
    /***********/
}
/*******************************/
- (void)addNewBrace:(int)type :(int)where :(int)startNum :(int)endNum
{
    int mNum = [SCORE cMeasure];
    System *system = [SCORE findSystemFromMeasure:mNum];
    if (where == BR_THIS_SYSTEM) {
        [system newBrace:type :startNum :endNum];
        [system updateSystem];
    }
    else {
        while (system) {
            [system newBrace:type :startNum :endNum];
            system = [SCORE nextSystem:system];
        }
        [SCORE clearCache];
        [SCORE flushCache];
    }
    /***********/
//    [[controller undoer] clearUndo];
    /***********/
}
/*******************************/
- (void)changeThisBrace:(int)type :(int)where
{
    int mNum = [SCORE cMeasure];
    int sNum = [SCORE staffNumber];
    System *system = [SCORE findSystemFromMeasure:mNum];
    if (where == BR_THIS_SYSTEM) {
        [[system brace] changeBrace:type onStaff:sNum];
        [system updateSystem];
    }
    else {
        while (system) {
            [[system brace] changeBrace:type onStaff:sNum];
            system = [SCORE nextSystem:system];
        }
        [SCORE clearCache];
        [SCORE flushCache];
    }
    /***********/
//    [[controller undoer] clearUndo];
    /***********/
}
/*******************************/
- (void)doChangeStaff:(int)newType :(int)whichStaff :(int)staffWhere :(BOOL)fromCursor :(int)dashType
{
    System *system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
    System *lastSystem = [SCORE lastSystemInScore];
    int mNum;
    float bPos;
#ifdef NA_VERSION_2
    int sNum = whichStaff-1;
    int gNum = [system gNumberOf:sNum];
#else
    int sNum;
    int gNum = whichStaff - 1; // this was changed to Staff ID in version 1.999
#endif
    int newStaff = staffTypes[newType];
    if (!fromCursor) {
        if (gNum != LAST_STAFF) {
            switch (staffWhere) {
                case THIS_STAFF:
                    sNum = [system findStaffWithGNum:gNum];
                    if (sNum != NO_STAFF) {
                        [[[system staffList] objectAtIndex:sNum] setRoutineCode:(dashType ? newStaff+STAFF_DASH_ADD : newStaff)];
                        [system updateSystem];
                    }
                    break;
                case ALL_STAVES:
                    while (system != lastSystem) {
                        sNum = [system findStaffWithGNum:gNum];
                        if (sNum != NO_STAFF) [[[system staffList] objectAtIndex:sNum] setRoutineCode:(dashType ? newStaff+STAFF_DASH_ADD : newStaff)];
                        system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
                    }
                    sNum = [system findStaffWithGNum:gNum];
                    if (sNum != NO_STAFF) [[[system staffList] objectAtIndex:sNum] setRoutineCode:(dashType ? newStaff+STAFF_DASH_ADD : newStaff)];
                    [SCORE clearCache];
                    [SCORE flushCache];
                    break;
            }
        }
    }
    else {
        mNum = [SCORE cMeasure];
        bPos = [SCORE beatCounter];
        if (gNum != LAST_STAFF) {
            switch (staffWhere) {
                case THIS_STAFF:
                    sNum = [system findStaffWithGNum:gNum];
                    if (sNum != NO_STAFF) {
                        [[[system staffList] objectAtIndex:sNum] insertTypeChange:(dashType ? newStaff+STAFF_DASH_ADD : newStaff) :mNum :bPos];
                        [system updateSystem];
                    }
                    break;
                case ALL_STAVES:
                    sNum = [system findStaffWithGNum:gNum];
                    if (sNum != NO_STAFF) [[[system staffList] objectAtIndex:sNum] insertTypeChange:(dashType ? newStaff+STAFF_DASH_ADD : newStaff) :mNum :bPos];
                    system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
					if (system != lastSystem) {
						while (system != lastSystem) {
							sNum = [system findStaffWithGNum:gNum];
							if (sNum != NO_STAFF) [[[system staffList] objectAtIndex:sNum] setRoutineCode:(dashType ? newStaff+STAFF_DASH_ADD : newStaff)];
							system = [SCORE findSystemFromMeasure:[system lastMeasure] + 1];
						}
						sNum = [system findStaffWithGNum:gNum];
						if (sNum != NO_STAFF) [[[system staffList] objectAtIndex:sNum] setRoutineCode:(dashType ? newStaff+STAFF_DASH_ADD : newStaff)];
						[SCORE clearCache];
						[SCORE flushCache];
						break;
				}
			}
        }      
    }
}
/*******************************/
- (void)transferStaffTypes:(int)mNum :(System *)oldSystem :(System *)newSystem
{
    int gNum;
    NWStaff *oldStaff;
    NWStaff *foundStaff;
    NSMutableArray *switchList;
    NSEnumerator *enum1, *enum2;
    StaffSwitch *staffSwitch;
    enum1 = [[oldSystem staffList] objectEnumerator];
    while ((oldStaff = [enum1 nextObject])) {
        gNum = [oldStaff gStaffNum];
        foundStaff = [newSystem findStaffObjIfPresentOrHiddenWithGNum:gNum];
        if (foundStaff) {
            switchList = [oldStaff switchList];
			if (switchList) {
                enum2 = [switchList objectEnumerator];
				NSMutableArray *imagesToRemove = [NSMutableArray array];
                while ((staffSwitch = [enum2 nextObject])) {
                    if ([staffSwitch switchMNum] == mNum) {
                        [foundStaff insertTypeChange:[staffSwitch switchType] :[staffSwitch switchMNum] :[staffSwitch switchBPos]];
						[imagesToRemove addObject:staffSwitch];
                    }
                }
				[switchList removeObjectsInArray:imagesToRemove];
            }
			if ([newSystem firstMeasure] > [oldSystem firstMeasure]) {
				[self forceStaffTypeFrom:oldStaff to:foundStaff];
			}
			else {
				[self forceNextStaffTypeFrom:oldStaff to:foundStaff];
			}
        }
	}    
}
/* under what conditions ----  only if there is a staff change in the newstaff?? -- */
/*******************************/
- (void)forceStaffTypeFrom:(NWStaff *)oldStaff to:(NWStaff *)newStaff
{
	int lastType = [oldStaff lastStaffType];
	[newStaff setRoutineCode:lastType];	
}
/*******************************/
- (void)forceNextStaffTypeFrom:(NWStaff *)oldStaff to:(NWStaff *)newStaff
{
	int lastType = [newStaff lastStaffType];
	[oldStaff setRoutineCode:lastType];
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC Formatter\n");
#endif
    { [super dealloc]; return; };
}
/*******************************/

@end