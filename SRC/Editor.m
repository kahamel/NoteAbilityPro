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
CONTENTS OF FILE:	implementation of Editor (subClass of Object)
*************/
/*********************************************************************/
#import <strings.h>
#import <math.h>
#import "localStrings.h"
#import "NWAll.h"
#import "NDResourceFork.h"
#ifdef SMART_SLUR
#import "NWSmartSlur.h"
#endif
#import "NWNoteWriterMultiBeam.h"
#import "NWImportBPF.h"
#import "TupletData.h"
#import "SlurData.h"
#import "NWTremoloBeam.h"
#import "SpatialTimeView.h"
#import "PrintCanvas.h"
#import "NWCypher.h"
#import "NWAncient.h"

extern NSMutableString *gString;
/*---------------------------------------*/
/*---------------------------------------*/


@implementation Editor

@synthesize controller;
/*---------------------------------------*/
/*---------------------------------------*/

#define MIN_BEAT -0.124
#define MAX_MEASURES 64
#define BEAM_LIST	4
//#define SCORE [controller scoreView]
//#define UNDOER [controller undoer]
//#define CHOOSER [controller chooser]
//#define FORMATTER [controller formatter]
#define MINFO_AT(_x) [[SCORE mInfoList] objectAtIndex:_x]
#define SLUR_OFFSET ([[[imageList objectAtIndex:0] staffAssoc] staffLine] * .75)
#define MID_DIV 9.0
#define SLUR_MAX ([(NWImage *)[imageList objectAtIndex:0] pointSize] * .35)
#define SLUR_MIN ([(NWImage *)[imageList objectAtIndex:0] pointSize] * .125)
#define TAB_SLUR_MIN ([(NWImage *)[imageList objectAtIndex:0] pointSize] * .25)
#define MID_DEFAULT [[[imageList objectAtIndex:0] staffAssoc] staffLine] * 1.5
#define MIN_RATIO 1.5
#define S_VOICE -1
#define E_VOICE 1000
#define S_MEASURE -1
#define E_MEASURE 10000
#define S_BEAT 0.0
#define E_BEAT 1000.0
#define PASTEOVER_FIX .001
#define INSERTION_ROUND 4
#define INSERTION_FROUND 4.0
#define STEPS_ABOVE 16
#define STEPS_BELOW -8
#define ONE_PIXEL 1.0
#define SLUR_DUR 1.0

/*---------------------------------------*/
/*---------------------------------------*/

static int measureArray[MAX_MEASURES];
NSString *NoteAbilityPboardType = @"NoteAbilityType2.0";
/*---------------------------------------*/
/*---------------------------------------*/

+ (void)initialize
{
    //NoteAbilityPboardType = NXUniqueStringNoCopy(NoteAbilityPboardType);
    return;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (id)init
{
    self = [super init];
    if (self) {
        transposer = [[Transposer alloc] init];
//        mInfoCopy = [[NSMutableArray alloc] initWithCapacity:4];

    }
    return self;
}
/*---------------------------------------*/
/*---------------------------------------*/

/****** SLUR ROUTINES *****/
/*---------------------------------------*/
/*---------------------------------------*/

- (void)smartSlur
{
    register int i;
    NSRect editRect;
    NSMutableArray *origList = [[controller editList] mutableCopy];
    int numRects = [[SCORE pageView] numRects];
    [UNDOER setUndoType:ADD_IMAGE];
    if (numRects == 1 || [SCORE whatFlag] == SELECT_SCORE) [self doSingleSlur];
    else {
        for (i = 0; i < numRects; i++) {
            editRect = [[SCORE pageView] editRectAt:i];
            [SCORE findImageFromRect:editRect];
            [self doSingleSlur];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:origList];
    [origList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doSingleSlur
{
	NSMutableArray *imageList = [controller editList];
	ScoreView *score = SCORE;
    if (score && [[imageList objectAtIndex:0] routineCode] == CYPHER) {
        
        [self doSingleSlurWith:imageList];
        
    }
    else {
        NWSmartSlur *theImage = [[NWSmartSlur alloc] init];
        [theImage setNAScore:score];
        [theImage setImageID:[score nextID]];
        [theImage transferNotes:imageList];
        [theImage setData];
        [theImage buildNextSlurs];
        [theImage calcCoords];
        [theImage setOtherData];
        [score addSlurToScore:theImage];
        [[[[score voices] objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]]
                            addImage:theImage :[score getBeatPosFromX:[theImage x1] inMeasure:[theImage measureNum]]];
        [UNDOER addNextImage:theImage];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doSmartSlurWith:(NSMutableArray *)imageList andData:(SlurData *)slurData
{
	ScoreView *score = SCORE;
	int slurDirection = [slurData aboveOrBelow];
	NWSmartSlur *theImage = [[NWSmartSlur alloc] init];
	[theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
//	if ([imageList count]) NSLog(@"transferNotes %d at %f to %f", [imageList count], [[imageList objectAtIndex:0] pasteOffset], [[imageList lastObject] pasteOffset]);
	[theImage transferNotes:imageList];
	[theImage setData];
	[theImage buildNextSlurs];
	[theImage calcCoords];  // KAH CHECK HERE.....
	[theImage setOtherData];
	[score addSlurToScore:theImage];
	[[[[score voices] objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]]
	 addImage:theImage :[score getBeatPosFromX:[theImage x1] inMeasure:[theImage measureNum]]];
	[UNDOER addNextImage:theImage];	
	if (([theImage direction] == DOWN && slurDirection == SLUR_ABOVE) || ([theImage direction] == UP && slurDirection == SLUR_BELOW)) {
		[theImage flipSlurDirection];
	}
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doSmartSlurWith:(NSMutableArray *)imageList
{
	ScoreView *score = SCORE;
	NWSmartSlur *theImage = [[NWSmartSlur alloc] init];
	[theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
	[theImage transferNotes:imageList];
	[theImage setData];
	[theImage buildNextSlurs];
	[theImage calcCoords];  // KAH CHECK HERE.....
	[theImage setOtherData];
	[score addSlurToScore:theImage];
	[[[[score voices] objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]]
						addImage:theImage :[score getBeatPosFromX:[theImage x1] inMeasure:[theImage measureNum]]];
	[UNDOER addNextImage:theImage];	
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doSingleSlurWith:(NSMutableArray *)imageList
{
    float x1,x2,x3,y1,y2,y3,midOff;
	NSPoint midPoint, maxPoint, p1, p2;
    id image;
    System *system;
    NSEnumerator *enum1 = [imageList reverseObjectEnumerator];
    if ([imageList count] > 1) {
        system = [SCORE findSystemFromMeasure:[[imageList objectAtIndex:0] measureNum]];
		NSMutableArray *imagesToRemove = [NSMutableArray array];		
        while ((image = [enum1 nextObject])) {
             if (!isAnyNoteOrCypher([image routineCode])) {
				 [imagesToRemove addObject:image];
           }
            else if (system != [SCORE findSystemFromMeasure:[image measureNum]])
				[imagesToRemove addObject:image];
        }
		[imageList removeObjectsInArray:imagesToRemove];		
        if ([imageList count] > 1) {
            x1 = [[imageList objectAtIndex:0] x1];
            x3 = [[imageList lastObject] x1];
            midOff = (x3 - x1) / MID_DIV;
            if (midOff > SLUR_MAX) midOff = SLUR_MAX;
            if ([self allNotesUp:imageList]) {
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
				x2 = midPoint.x;
				y2 = midPoint.y;
				x3 = p2.x;
				y3 = p2.y;
            }
            else  {
                y1 = [[imageList objectAtIndex:0] slurTop] + SLUR_OFFSET;
                y3 = [[imageList lastObject] slurTop] + SLUR_OFFSET;
				maxPoint = [self findHighestPoint:imageList :y1 :y3];
				p1.x = x1;
				p1.y = y1;
				p2.x = x3;
				p2.y = y3;
                midPoint = [DRAWER calculateMidPointCheck:&p1 :&p2 :UP :maxPoint];
				x1 = p1.x;
				y1 = p1.y;
				x2 = midPoint.x;
				y2 = midPoint.y;
				x3 = p2.x;
				y3 = p2.y;
            }
            [[controller chooser] createAutoSlur:x1 :y1 :x2 :y2 :x3 :y3
                                                :[imageList objectAtIndex:0]];
            [self setRelDurs:imageList];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NSPoint)findHighestPoint:(NSMutableArray *)imageList :(float)y1 :(float)y2
{
	NSPoint returnPoint = NSZeroPoint;
	int i;
	id image;
	float highest, midY;
	highest = (y1 > y2 ? y1 : y2);
	if ([imageList count] < 3) return NSZeroPoint;
	for (i = 1; i < [imageList count] - 1; i++) {
		image = [imageList objectAtIndex:i];
		midY = [image slurTop] + SLUR_OFFSET;
		if (midY > highest) {
			returnPoint = NSMakePoint([image x1], midY); 
			highest = midY;
		}
	}
	return returnPoint;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NSPoint)findLowestPoint:(NSMutableArray *)imageList :(float)y1 :(float)y2
{
	NSPoint returnPoint = NSZeroPoint;
	int i;
	id image;
	float lowest, midY;
	lowest = (y1 < y2 ? y1 : y2);
	if ([imageList count] < 3) return NSZeroPoint;
	for (i = 1; i < [imageList count] - 1; i++) {
		image = [imageList objectAtIndex:i];
		midY = [image slurBottom] - SLUR_OFFSET;
		if (midY < lowest) {
			returnPoint = NSMakePoint([image x1], midY); 
			lowest = midY;
		}
	}
	return returnPoint;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)setRelDurs:(NSMutableArray *)imageList
{
    id image;
    NSEnumerator *enum1 = [imageList reverseObjectEnumerator];
    if ([imageList count] > 1) {
        image = [enum1 nextObject];
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode])) {
                [image setRelDuration:SLUR_DUR];
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (BOOL)isScalar:(NSMutableArray *)imageList
{
    float y1, nextY;
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    if ([imageList count] <= 2) return NO;
    else {
        image = [enum1 nextObject];
        y1 = [image y1];
        image = [enum1 nextObject];
        nextY = [image y1];
        if (nextY > y1) {
            while ((image = [enum1 nextObject])) {
                y1 = nextY;
                nextY = [image y1];
                if (nextY < y1) return NO;
            }
        }
        else if (nextY < y1) {
            while ((image = [enum1 nextObject])) {
                y1 = nextY;
                nextY = [image y1];
                if (nextY > y1) return NO;
            }
        }
        else if (y1 == [[imageList lastObject] y1]) return NO;
    }
    return YES;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)checkDeltaRatio:(float)x1 :(float)x2 :(float)x3 :(float *)y1 :(float)y2
                              :(float *)y3
{
    float ratio;
    if (y2 > *y1) {
        ratio = (y2-*y1)/(x2-x1);
        if (ratio > MIN_RATIO) *y1 = y2 - ((x2-x1) * MIN_RATIO);
    }
    else {
        ratio = (*y1-y2)/(x2-x1);
        if (ratio > MIN_RATIO) *y1 = y2 + ((x2-x1) * MIN_RATIO);
    }
    if (y2 > *y3) {
        ratio = (y2-*y3)/(x3-x2);
        if (ratio > MIN_RATIO) *y3 = y2 - ((x3-x2) * MIN_RATIO);
    }
    else {
        ratio = (*y3-y2)/(x3-x2);
        if (ratio > MIN_RATIO) *y3 = y2 + ((x3-x2) * MIN_RATIO);
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (BOOL)allNotesUp:(NSMutableArray *)imageList
{
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if ([image direction] == DOWN) return NO;
    }
    return YES;
}
/*---------------------------------------*/
/*---------------------------------------*/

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
/*---------------------------------------*/
/*---------------------------------------*/
 // only called if at least 2 images
- (float)findMidYAbove:(NSMutableArray *)imageList :(float *)midX
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image = [enum1 nextObject];
    float highest = [image slurTop];
    *midX = [image x1];
    while ((image = [enum1 nextObject])) {
        if ([image slurTop] > highest) {
            highest = [image slurTop];
            *midX = [image x1];
        }
    }
    return highest + SLUR_OFFSET;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (float)findMidYBelow:(NSMutableArray *)imageList :(float *)midX
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image = [enum1 nextObject];
    float lowest = [image slurBottom];
    *midX = [image x1];
    while ((image = [enum1 nextObject])) {
        if ([image slurBottom] < lowest) {
            lowest = [image slurBottom];
            *midX = [image x1];
        }
    }
    return lowest - SLUR_OFFSET;
}
/*---------------------------------------*/
/*---------------------------------------*/

/** END OF SLUR ROUTINES **/
/*---------------------------------------*/
/*---------------------------------------*/

- (void)changeImageSize:(float)newSize
{
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    if ([imageList count]) {
        [self setEraseRect:imageList inScore:SCORE]; 
        [UNDOER setUndoType:CHANGE_SIZE];
        [UNDOER emptyCopyList];
        [[SCORE pageView] removeEditRect];
        while ((image = [enum1 nextObject])) {
            [UNDOER saveCopy:image];
            [image setPointSize:newSize];
        }
        [self setRedrawMeasures:imageList];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)cleanEditList
{
    id thisImage;
    NSMutableArray *nList;
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NSMutableArray *oldList = [controller editList];
    NSEnumerator *enum1 = [oldList objectEnumerator];
    if ([oldList count]) {
        thisImage = [enum1 nextObject];
        [newList addObject:thisImage];
        while ((thisImage = [enum1 nextObject])) {
            if (isAnyNote([thisImage routineCode]) && [thisImage gotSecondCP]) {
                if ([thisImage chord]) {
                    nList = [[thisImage chord] noteList];
                    if ([self newChord :thisImage :nList :newList]) {
                        if ([thisImage beam]) {
                            nList = [[thisImage beam] noteList];
                            if ([self isUnique :thisImage :nList :newList]) {
                                [newList addObject:thisImage];
                            }
                            else if ([thisImage selectedCP] != SELECT_SECOND) {
                                [thisImage subSelectedCP:SELECT_SECOND];
                                [newList addObject:thisImage];
                            }
                        }
                        else [newList addObject:thisImage];
                    }
                    else if ([thisImage selectedCP] != SELECT_SECOND) {
                        [thisImage subSelectedCP:SELECT_SECOND];
                        [newList addObject:thisImage];
                    }
                }
                else if ([thisImage beam]) {
                    nList = [[thisImage beam] noteList];
                    if ([self isUnique :thisImage :nList :newList]) {
                        [newList addObject:thisImage];
                    }
                    else if ([thisImage selectedCP] != SELECT_SECOND) {
                        [thisImage subSelectedCP:SELECT_SECOND];
                        [newList addObject:thisImage];
                    }
                }
                else [newList addObject:thisImage];
            }
            else [newList addObject:thisImage];
        }
        [oldList removeAllObjects];
        [oldList setArray:newList];
    }
    [newList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (BOOL)isUnique :(id)image :(NSMutableArray *)nList :(NSMutableArray *)buildList
{
    NSEnumerator *enum1, *enum2, *enum3;
    id beamedNote, checkNote, otherNote;
    if ([image chord]) image = [image chord];
    enum1 = [nList objectEnumerator];
    while ((beamedNote = [enum1 nextObject])) {
        enum2 = [buildList objectEnumerator];
        while ((checkNote = [enum2 nextObject])) {
             if (beamedNote != image) {
                if (isAChord([beamedNote routineCode])) {
                    enum3 = [[beamedNote noteList] objectEnumerator];
                    while ((otherNote = [enum3 nextObject])) {
                         if (otherNote == checkNote) return NO;
                    }
                }
                else if (beamedNote == checkNote) return NO;
            }
        }
    }
    return YES;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (BOOL)newChord :image :(NSMutableArray *)nList :(NSMutableArray *)buildList
{
    NSEnumerator *enum1, *enum2;
    id checkNote, otherNote;
    enum1 = [nList objectEnumerator];
    while ((checkNote = [enum1 nextObject])) {
        enum2 = [buildList objectEnumerator];
        while ((otherNote = [enum2 nextObject])) {
            if (checkNote != image) {
                if (checkNote == otherNote) return NO;
            }
        }
    }
    return YES;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)adjustMovedImage:(id)image
{
	[image calcOffsets];
	[image afterMove];
	[[[SCORE mInfoList] objectAtIndex:[image measureNum]] adjustMeasureRect:image];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)adjustMovedImages:(NSMutableArray *)imageList
{
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        [image calcOffsets];
        [image afterMove];
        [[[SCORE mInfoList] objectAtIndex:[image measureNum]] adjustMeasureRect:image];
    }
    [self setRedrawMeasures:imageList];
}
/*******************************/
- (void)flipSelectedStems
{
    id image;
    NSMutableArray *imageList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NSEnumerator *enum1;
    [self setEraseRect:[controller editList] inScore:SCORE]; 
    [UNDOER setUndoType:FLIP_STEMS];
    [self recreateChords:[controller editList] :imageList];
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            [UNDOER addNextImage:image];
            [self doStemFlip:image inScore:SCORE];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
    [imageList removeAllObjects];
}
/*******************************/
- (void)doStemFlip:image inScore:(id)theScore
{
    [image calcFlipStem];
    [[[theScore mInfoList] objectAtIndex:[image measureNum]]
                adjustMeasureRect:image];
}
/*******************************/
- (void)flipSelectedTies
{
    NSMutableArray *imageList = [controller editList];
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:FLIP_TIES];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER addNextImage:image];
            [image flipTie];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)adjustNotesToNewClef:(int)newClef  /* redraw handled elsewhere */
{
    NSMutableArray *imageList = [controller editList];
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [image adjustToPitch];
             [[[SCORE mInfoList] objectAtIndex:[image measureNum]] adjustMeasureRect:image];
        }
    }
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            if ([image chord]) {
               [[image chord] adjustFromNote];
                [image adjustToSpine];
            }
         }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editDoTranspose
{
    NSMutableArray *imageList = [controller editList];
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    int dir = [transposer transDirection];
    int interval = [transposer transInterval];
    [self setEraseRect:imageList inScore:SCORE]; 
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:TRANSPOSE_NOTES];
    [[UNDOER undoObject] setTransInterval:dir * interval];
    while ((image = [enum1 nextObject])) {
        [UNDOER addNextImage:image];
    }
    [self performTranspose:imageList :dir * interval];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/

- (void)arrowMoveOctave:(int)whichArrow
{
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    int interval = CLEM_OCTAVE;
    int dir = 0;
    if (whichArrow == KEYARROW_UP) dir = 1;
    else if (whichArrow == KEYARROW_DOWN) dir = -1;
    else return;
    [self setEraseRect:imageList inScore:SCORE];
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:TRANSPOSE_NOTES];
    [[UNDOER undoObject] setTransInterval:dir * interval];
    while ((image = [enum1 nextObject])) {
        [UNDOER addNextImage:image];
    }
    [self performTranspose:imageList :dir * interval];
    [self setRedrawMeasures:imageList];
}

/*---------------------------------------*/

- (void)performTranspose:(NSMutableArray *)imageList :(int)interval
{
    id image;
    int dir = (interval > 0 ? 1 : -1);
    NSEnumerator *enum1 = [imageList objectEnumerator];
    interval = khAbs(interval);
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [transposer transpose:image byInterval:dir * interval];
        }
        else if (shouldTranspose([image routineCode])) {
            [transposer transposeOtherImage:image byInterval:interval :dir];
        }
    }
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
         if (isAnyNote([image routineCode])) {
            if ([image chord]) {
                image = [image chord];
                [image recalcChord];
            }
            if ([image isBeamed] && [image isFirstNote]) {
                [[image beam] adjustAllStems];
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

/*** CONVERTED ENUMERATOR UP TO THIS POINT ******* KH ********/
- (void)editEnharmonic:(int)dir
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:ENHARMONIC_SHIFT];
    [[UNDOER undoObject] setEnharmonicDir:dir];
    [[SCORE pageView] removeEditRect];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER addNextImage:image];
            [transposer transpose:image byInterval:ENHARMONIC*dir];
        }
    }
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editUnbeamNotes
{
    NWBeam *theBeam;
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:REMOVE_BEAM];
    [UNDOER emptyCopyList];
    
    [UNDOER saveList:imageList];  //KAH added this

    
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            if ([image isBeamed]) {
                theBeam = [image beam];
                
 //               [UNDOER addNextBeam:theBeam];
// KAH removed this - not sure why it was added to the list
                
                [theBeam removeBeam];
                [theBeam softRemoveSubBeams];
            }
            if ([image chord]) {
                [[image chord] recalcStem];
                [[image chord] recalcChord];
            }
            else [image recalcStem];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editBeamGroups
{
    register int i;
    NSRect editRect;
    NSMutableArray *origList = [[controller editList] mutableCopy];
    int numRects = [[SCORE pageView] numRects];
    [self setEraseRect:origList inScore:SCORE]; 
    [UNDOER setUndoType:ADD_BEAM];
    [UNDOER emptyCopyList];
    if (numRects == 1) [self doSingleBeam];
    else {
        for (i = 0; i < numRects; i++) {
            editRect = [[SCORE pageView] editRectAt:i];
            [SCORE findImageFromRect:editRect];
            [self doSingleBeam];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:origList];
    [origList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

// CHECK TO MAKE SURE THE BEAMS ARE NOT GOING TO CROSS SYSTEMS...//
/*---------------------------------------*/
/*---------------------------------------*/

- (BOOL)checkValidBeam:(NSMutableArray *)bList
{
	System *sys;
	int mNum;
	id image;
	NSEnumerator *enum1 = [bList objectEnumerator];
    NWImage *firstNote = [self firstNote:bList];
    if (firstNote && isAnyNoteOrRest([firstNote routineCode])) {
		mNum = [firstNote measureNum];
		sys = [SCORE findSystemFromMeasure:mNum];
		while ((image = [enum1 nextObject])) {
            if (isAnyNoteOrRest([image routineCode])) {
				if (mNum != [image measureNum]) {
					if ([SCORE findSystemFromMeasure:[image measureNum]] != sys) return NO;
				}
			}
		}
	}
	else {
		return NO;
	}
	return YES;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doSingleBeam
{
    [self doSingleBeamWith:[controller editList]];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doSingleBeamWith:(NSMutableArray *)origList
{
    int vNum,mNum;
    System *system;
    NWBeam *theBeam;
    id image;
    NSEnumerator *enum1 = [origList objectEnumerator];
    NSMutableArray *imageList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NWImage *firstNote = [self firstNote:origList];
    if (firstNote) {
        vNum = [firstNote voiceNum];
        mNum = [firstNote measureNum];
        system = [SCORE findSystemFromMeasure:[firstNote measureNum]];
        while ((image = [enum1 nextObject])) {
            if (isAnyNoteOrRest([image routineCode])
                && ([SCORE findSystemFromMeasure:[image measureNum]] == system)) {
                [imageList addObject:image];
            }
        }
        if ([imageList count] > 1) {
            [UNDOER saveList:imageList];
            enum1 = [imageList objectEnumerator];
            while ((image = [enum1 nextObject])) {
                if ([image isBeamed]) {
                    theBeam = [image beam];
                    [UNDOER addExtraImages:[theBeam noteList]];
                    [theBeam removeBeam];
                    [theBeam softRemoveSubBeams];
                }
            }
            [self transferImages:imageList :newList toVoice:vNum];
            [self sortNotes:newList];
            [[controller chooser] makeBeamNoDraw:newList];
        }
    }
    [imageList removeAllObjects];
    [newList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doVariableSingleBeamWith:(NSMutableArray *)origList
{
    int vNum,mNum;
    System *system;
    id image;
    NSEnumerator *enum1 = [origList objectEnumerator];
    NSMutableArray *imageList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NWImage *firstNote = [self firstNote:origList];
    if (firstNote) {
        vNum = [firstNote voiceNum];
        mNum = [firstNote measureNum];
        system = [SCORE findSystemFromMeasure:[firstNote measureNum]];
        while ((image = [enum1 nextObject])) {
            if (isAnyNoteOrRest([image routineCode])
                && ([SCORE findSystemFromMeasure:[image measureNum]] == system)) {
                [imageList addObject:image];
            }
        }
        if ([imageList count] > 1) {
            [self transferImages:imageList :newList toVoice:vNum];
            [self sortNotes:newList];
            [[controller chooser] makeBeamNoDraw:newList];
        }
    }
    [imageList removeAllObjects];
    [newList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doFixedSingleBeamWith:(NSMutableArray *)origList
{
    int vNum,mNum;
    System *system;
//    NWBeam *theBeam;
    id image;
    NSEnumerator *enum1 = [origList objectEnumerator];
    NSMutableArray *imageList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NWImage *firstNote = [self firstNote:origList];
    if (firstNote) {
        vNum = [firstNote voiceNum];
        mNum = [firstNote measureNum];
        system = [SCORE findSystemFromMeasure:[firstNote measureNum]];
        while ((image = [enum1 nextObject])) {
            if (isAnyNoteOrRest([image routineCode])
                && ([SCORE findSystemFromMeasure:[image measureNum]] == system)) {
                [imageList addObject:image];
            }
        }
        if ([imageList count] > 1) {
            [self transferImages:imageList :newList toVoice:vNum];
            [self sortNotes:newList];
            [[controller chooser] makeBeamNoAdjust:newList];
        }
    }
    [imageList removeAllObjects];
    [newList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editBeamOnBeat
{
    NSMutableArray *eList = [controller editList];
    [self setEraseRect:eList inScore:SCORE]; 
    [UNDOER setUndoType:ADD_BEAM];
    [UNDOER emptyCopyList];
    [self beamOnBeatUsing:eList inScore:SCORE];
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:eList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)beamOnBeatUsing:(NSMutableArray *)eList inScore:(ScoreView *)score
{
    id image;
    int vNum, mNum;
    float startDur, durPos;
    id mInfo;
    NSMutableArray *imageList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NWImage *firstNote = [self firstNote:eList];
    NSEnumerator *enum1 = [eList objectEnumerator];
    BOOL justBeamed = NO;
	BOOL shouldBeamRests = [[controller getPreferences] includeRestsInBeams];
    if (firstNote) {
        mNum = [firstNote measureNum];
        vNum = [firstNote voiceNum];
        mInfo = [[score mInfoList] objectAtIndex:mNum];
        while ((image = [enum1 nextObject])) {
            if (isAnyNoteOrRest([image routineCode])) {
                if (justBeamed) {
                    mNum = [image measureNum];
                    vNum = [image voiceNum];
                    mInfo = [[SCORE mInfoList] objectAtIndex:mNum];
                    justBeamed = NO;
                }
                if (([image measureNum] != mNum) || ([image voiceNum] != vNum) ||
                    ([image routineCode] <= QUARTERNOTE) || (!shouldBeamRests && isARest([image routineCode]))){
                    [self buildBeamWith:imageList];
                    mNum = [image measureNum];
                    vNum = [image voiceNum];
                    mInfo = [[SCORE mInfoList] objectAtIndex:mNum];
                    [imageList removeAllObjects];
                    if (([image routineCode] > QUARTERNOTE && [image  routineCode] <= ONETWENTYNOTE) ||
						(isARest([image routineCode]) && shouldBeamRests)) {
						[imageList addObject:image];
					}
                }
                else {
                    [imageList addObject:image];
                    durPos = durRound([mInfo realBeat:[image beatPos]] + [image noteDuration]);
                    if ([mInfo shouldBeamNow:durPos :&startDur]) {
                        [self buildBeamWith:imageList];
                        [imageList removeAllObjects];
                        justBeamed = YES;
                    }
                }
            }
        }
		
        [self buildBeamWith:imageList];
    }
    [imageList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)buildBeamWith:(NSMutableArray *)bList
{
    id image;
    NWBeam *theBeam;
    NSMutableArray *noteList = [[NSMutableArray alloc] initWithCapacity:[bList count]];
    NSEnumerator *enum1 = [bList objectEnumerator];
    if ([bList count] > 1) {
        [UNDOER saveList:bList];
        while ((image = [enum1 nextObject])) {
            if ([image isBeamed]) {
                theBeam = [image beam];
                [theBeam removeBeam];
                [theBeam softRemoveSubBeams];
            }
        }
        [self recreateChords:bList :noteList];
		if ([noteList count] > 1) {
 	       [self sortNotes:noteList];
	        [[controller chooser] makeBeamNoDraw:noteList];
		}
    }
    [noteList removeAllObjects];
}
/*******************************/
/*
	beams selected Notes first by removing and freeing any existing beams,
	next by gathering notes within the system into a List. The list is passed
	to the VoiceMeasure which checks for notes from other voices and moves
	them to its structure, creating chords and altering the imageList if
	necessary.  The notes are then sorted by beatPos and the beam is created.
 */
/*******************************/
- (void)beamNotes
{
    int vNum,mNum;
    System *system;
    id image;
    NWBeam *theBeam;
    NSMutableArray *imageList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NWImage *firstNote = [self firstNote:[controller editList]];
    NSEnumerator *enum1 = [[controller editList] objectEnumerator];
    [self setEraseRect:[controller editList] inScore:SCORE]; 
    [UNDOER setUndoType:ADD_BEAM];
    [UNDOER emptyCopyList];
    if (firstNote) {
        vNum = [firstNote voiceNum];
        mNum = [firstNote measureNum];
        system = [SCORE findSystemFromMeasure:[firstNote measureNum]];
        while ((image = [enum1 nextObject])) {
            if (isAnyNoteOrRest([image routineCode])
                && ([SCORE findSystemFromMeasure:[image measureNum]] == system)) {
                [imageList addObject:image];
            }
        }
        if ([imageList count] > 1) {
            [UNDOER saveList:imageList];
            enum1 = [imageList objectEnumerator];
            while ((image = [enum1 nextObject])) {
                if ([image isBeamed]) {
                    theBeam = [image beam];
//                    [image setWasInBeam:theBeam];  // KAH added this.
                    
                    [UNDOER addExtraImages:[theBeam noteList]];
// KAH removed this to test whether it is really needed
// should also be added to the copy list as well as the image list
                
                    [theBeam removeBeam];
                    [theBeam softRemoveSubBeams];
                }
            }
            [self transferImages:imageList :newList toVoice:vNum];
            [self sortNotes:newList];
            [[controller chooser] makeBeamNoDraw:newList];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:newList];
    [imageList removeAllObjects];
    [newList removeAllObjects];
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)editInsertRests
{
    register int i,j;
    int startM, endM, startStaff,endStaff, gNum;
    NSMutableArray  *staffList;
    [self setEraseRect:[controller editList] inScore:SCORE];
    if ([SCORE editMode] == SECOND_CLICK) {	// second click does not remain active....
        startStaff = [[SCORE pageView] startStaffNum];
        endStaff = [[SCORE pageView] endStaffNum];
        startM = [[SCORE pageView] startMNum];
        endM = [[SCORE pageView] endMNum];
        [UNDOER setUndoType:ADD_PASTE];
        for (i = startM; i <= endM; i++) {
            staffList = [[SCORE findSystemFromMeasure:i] staffList];
            for (j = 0; j < [staffList count]; j++) {
                gNum = [[staffList objectAtIndex:j] gStaffNum];
                if ([SCORE isValidStaff :gNum :startStaff :endStaff])
                    [SCORE fillRestInMeasure:i onStaff:gNum];
            }
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:[controller editList]];
    [SCORE setEditMode:NULL_MODE];
    [[SCORE cPageView] setNeedsDisplay:YES];
    [SCORE setEditMode:NULL_MODE];
}
/*******************************/
- (void)transferImages:(NSMutableArray *)oldList :(NSMutableArray *)newList toVoice:(int)vNum
{
	int i;
    id image, measure, prevNote, newChord, cNote;
    NSEnumerator *enum1, *enum2;
    NSMutableArray *noteList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    [self recreateChords:oldList :noteList];
    enum1 = [noteList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        measure = [[[SCORE voices] objectAtIndex:vNum] objectAtIndex:[image measureNum]];
        if (isAnyNoteOrRest([image routineCode])) {
            if ([image voiceNum] != vNum) {
                [[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] removeImageInTransfer:image];
                [image setVoiceNum:vNum];
                prevNote = [measure checkForSameBeatPos:[image beatPos]];
                if (prevNote == nil) {
                    [(Measure *)measure addNote:image];
                    [newList addObject:image]; /* not added to beam */
                }
                else if (isARest([image routineCode]) && !isARest([prevNote routineCode]))
                    [measure addRest:image];
                else if (isARest([prevNote routineCode])) {
                    if (isARest([image routineCode])) [measure addRest:image];
                    else [(Measure *)measure addNote:image];
                    [newList removeObject:prevNote];
                    [newList addObject:image];
                }
                else if (isAChord([prevNote routineCode])) {
					if (isAChord([image routineCode])) {
						enum2 = [[image noteList] objectEnumerator];
						while ((cNote = [enum2 nextObject])) {
							[measure addToChord:cNote :prevNote];
							if (![newList containsObject:prevNote]) [newList addObject:prevNote];
						}
					}
					else {
						[measure addToChord:image :prevNote];
						if (![newList containsObject:prevNote]) [newList addObject:prevNote];
					}
                }
                else {
					if (isAChord([image routineCode])) {
						cNote = [[image noteList] objectAtIndex:0];
						newChord = [measure buildChord:cNote :prevNote];
						[newList addObject:newChord];
						[newList removeObject:prevNote];
						if ([[image noteList] count] > 1) {
							for (i = 1; i < [[image noteList] count]; i++) {
								cNote = [[image noteList] objectAtIndex:i];
								[measure addToChord:cNote :newChord];
							}
						}
					}
					else {
						newChord = [measure buildChord:image :prevNote];
						[newList addObject:newChord];
						[newList removeObject:prevNote];
					}
                }
            }
            else [newList addObject:image];
        }
    }
    [noteList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editAddAccidental:(int)whichAcc
{
    id image;
    ScoreView *score = SCORE;
    NSMutableArray  *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    [self setEraseRect:imageList inScore:score]; 
    [[score undoer] setUndoType:CHANGE_ACCIDENTAL];
    [[score undoer] setNAScore:score];
    [[score undoer] emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [[score undoer] saveCopy:image];
            [image changeAccidentalTo:whichAcc];
            if ([image chord]) {
                [[image chord] calcAccidentalPos];
            }
        }
    }
    [[score pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*******************************/
- (void)recreateChords:(NSMutableArray *)oldList :(NSMutableArray *)noteList
{
    id image;
    NSEnumerator *enum1 = [oldList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            if ([image chord]) {
                if (![noteList containsObject:[image chord]]) [noteList addObject:[image chord]];
            }
            else [noteList addObject:image];
        }
        if (isAnyRest([image routineCode])) {
            [noteList addObject:image];
        }
        if ([image routineCode] == MOVETUPLET) {
            [noteList addObject:image];
        }
    }
}
/*******************************/
- (void)recreateChordsGuido:(NSMutableArray *)oldList :(NSMutableArray *)noteList
{
    id image;
    NSEnumerator *enum1 = [oldList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            if ([image chord]) {
                if (![noteList containsObject:[image chord]]) [noteList addObject:[image chord]];
            }
            else [noteList addObject:image];
        }
        else {
            [noteList addObject:image];
        }
    }
}
/*******************************/
- (void)sortNotes:(NSMutableArray *)noteList
{
    int i,j,counter;
    float minPos,pos;
    NWImage *saveNote;
    if ([noteList count]) {
        for (i = 0; i < [noteList count]-1; i++) {
            minPos = [[noteList objectAtIndex:i] measureNum] * MEASURE_MULT +
            [[noteList objectAtIndex:i] beatPos];
            counter = i;
            for (j = i; j < [noteList count]; j++) {
                pos = [[noteList objectAtIndex:j] measureNum] * MEASURE_MULT +
                [[noteList objectAtIndex:j] beatPos];
                if (pos < minPos) {
                    minPos = pos;
                    counter = j;
                }
            }
            if (counter != i) {
                saveNote = [noteList objectAtIndex:i];
                [noteList replaceObjectAtIndex:i withObject:[noteList objectAtIndex:counter]];
                [noteList replaceObjectAtIndex:counter withObject:saveNote];
            }
        }
    }
}
/*******************************/
- (id)firstNote:(NSMutableArray *)imageList
{
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) return image;
    }
    return nil;
}
/*******************************/
- (id)firstNoteOrLute:(NSMutableArray *)imageList
{
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrLuteChar([image routineCode])) return image;
    }
    return nil;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)setRedrawMeasures:(NSMutableArray *)imageList inScore:(id)score
{
    NSRect allRects;
    int sMeasure, eMeasure;
    NSEnumerator *enumerator = [imageList objectEnumerator];
    NSMutableArray *pList = [score pageViewList];
    PageView *pView;
    id image;
    [SCORE setOMDirty:YES];
    if ([imageList count] == 1 && [[imageList objectAtIndex:0] routineCode] == HTEXT) {
        [score clearCache];
        [score flushCache];
        return;
    }
    if ([imageList count]) {
        if ([score multiPageDisplay]) {
            while ((image = [enumerator nextObject])) {
                pView = [pList objectAtIndex:[[score findPageOfMeasure:[image measureNum]] pageNumber]];
                [pView setNeedsDisplayInRect:[image getExtendedEraseRect]];
            }
        }
        else {
            sMeasure = [[score page] firstMeasure];
            eMeasure = [[score page] lastMeasure];
            image = [enumerator nextObject];
            allRects = [image getExtendedEraseRect];
            while ((image = [enumerator nextObject])) {
                if ([image measureNum] >= sMeasure && [image measureNum] <= eMeasure) {
                    allRects = NSUnionRect(allRects, [image getExtendedEraseRect]);
                }
            }
            [[score documentView] setNeedsDisplayInRect:allRects];
        }
    }
}
/****************************************/
- (void)setEraseRect:(NSMutableArray *)imageList inScore:(ScoreView *)score
{
    NSEnumerator *enumerator = [imageList objectEnumerator];
    id image;
    NSRect allRects;
    int sMeasure, eMeasure;
    NSMutableArray *pList = [score pageViewList];
    PageView *pView;
    if ([imageList count]){
        if ([score multiPageDisplay]) {
            while ((image = [enumerator nextObject])) {
                pView = [pList objectAtIndex:[[score findPageOfMeasure:[image measureNum]] pageNumber]];
                [pView setNeedsDisplayInRect:[image imageBounds]];
            }
        }
        else {
            sMeasure = [[score page] firstMeasure];
            eMeasure = [[score page] lastMeasure];		
            image = [enumerator nextObject];
            allRects = [image imageBounds];
            while ((image = [enumerator nextObject])) {
                if ([image measureNum] >= sMeasure && [image measureNum] <= eMeasure)
                    allRects = NSUnionRect(allRects, [image imageBounds]);
            }
            [[score documentView] setNeedsDisplayInRect:allRects];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)setRedrawMeasures:(NSMutableArray *)imageList
{
    [self setRedrawMeasures:imageList inScore:SCORE];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)redrawBeam:(NWBeam *)beam
{
    System *system;
    if (beam) {
        system = [SCORE findSystemFromMeasure:[[beam startNote] measureNum]];
        if (system) [system updateSystem];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editFormTuplet
{
    int newSize = 0;
    int vNum = 0;
    id image;
    NSEnumerator *enum1;
    NSMutableArray *imageList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    [self setEraseRect:[controller editList] inScore:SCORE]; 
    [UNDOER setUndoType:FORM_TUPLET];
    [UNDOER emptyCopyList];
    [self recreateChords:[controller editList] :imageList];
    [[SCORE pageView] removeEditRect];
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isANoteOrRest([image routineCode])) {
            if ([image tuplet] != 1) {
                if (newSize == 0) {	// was (i == 0)
                    newSize = [image tuplet];
                    vNum = [image voiceNum];
                }
                else if ([image tuplet] != newSize){
                    [[controller chooser] makeTupletNoDraw:newList];
                    [newList removeAllObjects];
                    newSize = [image tuplet];
                    vNum = [image voiceNum];
                }
                if (vNum == [image voiceNum])
                    [newList addObject:image];
            }
        }
    }
    [self sortNotes:newList];
    [[controller chooser] makeTupletNoDraw:newList];
    [self setRedrawMeasures:imageList];
    [imageList removeAllObjects];
    [newList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editFormNestedTuplet
{
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editTieGroups
{
    register int i;
    NSRect editRect;
    NSMutableArray *origList = [[controller editList] mutableCopy];
    int numRects = [[SCORE pageView] numRects];
    [self setEraseRect:[controller editList] inScore:SCORE]; 
    [UNDOER setUndoType:TIE_NOTES];
    [UNDOER emptyCopyList];
    if (numRects == 1) {
        [UNDOER saveList:[controller editList]];
        [self doTies:[controller editList]];
    }
    else {
        for (i = 0; i < numRects; i++) {
            editRect = [[SCORE pageView] editRectAt:i];
            [SCORE findImageFromRect:editRect];
            [UNDOER saveList:[controller editList]];
            [self doTies:[controller editList]];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:origList];
    [origList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (BOOL)singleNoteSlur:(NSMutableArray *)array
{
    NWNote *lastImage;
    int pitch = 0;
    if(![array count]) return NO;
    if ([array count] == 1 && isAnyNote([[array objectAtIndex:0] routineCode])) return YES;
    NSEnumerator *enum1 = [array objectEnumerator];
    lastImage = [enum1 nextObject];
    if (isAnyNote([lastImage routineCode])) pitch = [lastImage keyNote];
    else return NO;
    while ((lastImage = [enum1 nextObject])) {
        if (isAnyNote([lastImage routineCode])) {
            if (pitch != [lastImage keyNote]) return NO;
            
        }
        else return NO;
    }
    return YES;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editSlurLastNote
{
    NWNote *aNote;
    NWNote *checkImage = nil;
    NWSmartSlur *lastSlur = nil;
    NSMutableArray *tempList = [NSMutableArray arrayWithArray:[controller editList]];
    [self setEraseRect:tempList inScore:SCORE];
    if ([tempList count]) {
        if ([self singleNoteSlur:tempList]) {  //check to see if this is an addition to the slur...
            [self addPreviousNote:tempList];
            if ([tempList count] > 1) {
                checkImage = [tempList objectAtIndex:0];
                if (isAnyNote([checkImage routineCode]) && [checkImage hasSlur]) {
                    lastSlur = [checkImage slurObject];
                    if (lastSlur) {
                        NSEnumerator *enum1 = [tempList objectEnumerator];
                        while ((aNote = [enum1 nextObject])) {
                            [lastSlur insertNoteInListIfAbsent:aNote];
                        }
                        [lastSlur calcCoords];  // UNDO is not performed - the slur should be reset...
                        [self setRedrawMeasures:[lastSlur noteList]];
                    }
                }
                else {
                    [UNDOER setUndoType:ADD_IMAGE];
                    [self doSmartSlurWith:tempList];
                    [self setRedrawMeasures:tempList];
                }
            }
        }
        else {
            [UNDOER setUndoType:ADD_IMAGE];
            [self doSmartSlurWith:tempList];
            [self setRedrawMeasures:tempList];
        }
        [[SCORE pageView] removeEditRect];
    }
    [tempList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editTieNotes
{
    NSMutableArray *imageList = [controller editList];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:TIE_NOTES];
    [UNDOER emptyCopyList];
    if ([imageList count] == 1) {
        [self addPreviousNote:imageList];
    }
    if ([imageList count] > 1) {
        [UNDOER saveList:imageList];
        [self doTies:imageList];
        [self setRedrawMeasures:imageList];
    }
    [[SCORE pageView] removeEditRect];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)addPreviousNote:(NSMutableArray *)imageList
{
    NSEnumerator *enum1;
    id cImage;
    NSMutableArray *voices = [SCORE voices];
    id note = [imageList objectAtIndex:0];
    int vNum = [note voiceNum];
    int mNum = [note measureNum];
    id prevNote = [[[voices objectAtIndex:vNum] objectAtIndex:mNum]
                noteBefore:[note beatPos]];
    if (prevNote == nil && mNum > 0) {
        prevNote = [[[voices objectAtIndex:vNum] objectAtIndex:mNum - 1]
            lastNoteInMeasure];
    }
    if (prevNote) {
        if (isAChord([prevNote routineCode])) {
            enum1 = [[prevNote noteList] objectEnumerator];
            while ((cImage = [enum1 nextObject])){
                [imageList insertObject:cImage atIndex:0];
            }
        }
        else [imageList insertObject:prevNote atIndex:0];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doForceTies:(NSMutableArray *)imageList
{
    register int i, j;
    id image1, image2;
    if ([imageList count] > 1) {
        for (i = 0; i < [imageList count]-1; i++) {
            image1 = [imageList objectAtIndex:i];
            if (isAnyNote ([image1 routineCode])) {
                for (j = i+1; j < [imageList count]; j++) {
                    image2 = [imageList objectAtIndex:j];
                    if (isAnyNote ([image2 routineCode])) {
                        if ([image1 keyNote] == [image2 keyNote] && ([image2 pasteOffset] - [image1 pasteOffset] < 20.0)) {
								[image1 setTiedTo:image2];
								[image2 setTiedFrom:image1];
								[image1 setStartsTie:YES];
								[image2 setEndsTie:YES];
								[image2 calcAccSimple];  //KAH REMOVED THIS BECAUSE OF CRASHES
								[image1 setDottedTie:[CONTROLLER getTieType]];
								break;
							}
                    }
                }
            }
        }
    }
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)doTies:(NSMutableArray *)imageList
{
    register int i, j;
    id image1, image2;
    if ([imageList count] > 1) {
        for (i = 0; i < [imageList count]-1; i++) {
            image1 = [imageList objectAtIndex:i];
            if (isAnyNote ([image1 routineCode])) {
                for (j = i+1; j < [imageList count]; j++) {
                    image2 = [imageList objectAtIndex:j];
                    if (isAnyNote ([image2 routineCode])) {
                        if ([controller forceTie] ||
                            ([image1 keyNote] == [image2 keyNote] &&
                            [image1 voiceNum] == [image2 voiceNum] &&
                            khAbs([image1 measureNum] - [image2 measureNum]) < 5)) {
                            [image1 setTiedTo:image2];
                            [image2 setTiedFrom:image1];
                            [image1 setStartsTie:YES];
                            [image2 setEndsTie:YES];
                            [image2 calcAcc];
							[image1 setDottedTie:[CONTROLLER getTieType]];
                            break;
                        }
                    }
                }
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editUntieNotes
{
    id image1, image2;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    [UNDOER setUndoType:REMOVE_TIES];
    [UNDOER emptyCopyList];
    [UNDOER saveList:imageList];
    [self setEraseRect:imageList inScore:SCORE]; 
    while ((image1 = [enum1 nextObject])) {
        if (isAnyNote ([image1 routineCode])) {
            if ([image1 startsTie] && [image1 tiedTo]) {
                image2 = [image1 tiedTo];
                [image1 setTiedTo:nil];
                [image2 setTiedFrom:nil];
                [image1 setStartsTie:NO];
                [image2 setEndsTie:NO];
            }
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editMergeNotes
{
    NSMutableArray *imageList = [controller editList];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:MERGE_NOTES];
    [UNDOER emptyCopyList];
    [self doMerge:imageList];
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)doMerge:(NSMutableArray *)imageList
{
    int mNum, keyNum;
    NWNote *theImage;
    NSMutableArray *mList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    if ([imageList count] > 1) {
        if (isANoteOrNathan([[imageList objectAtIndex:0] routineCode])) {
            mNum = [[imageList objectAtIndex:0] measureNum];
            keyNum = [[imageList objectAtIndex:0] keyNote];
            while ((theImage = [enum1 nextObject])) {
                if (isANoteOrRest([theImage routineCode])) {
                        if (isARest([theImage routineCode])) {
                                [mList addObject:theImage];
			}
			else if (mNum == [theImage measureNum] && keyNum == [theImage keyNote]) {
                            [mList addObject:theImage];
                    }
                    else {
                        [self mergeTheseNotes:mList];
                        [mList removeAllObjects];
                        [mList addObject:theImage];
                        keyNum = [theImage keyNote];
                        mNum = [theImage measureNum];
                    }
                }
            }
            [self mergeTheseNotes:mList];
        }
        else if (isARest([[imageList objectAtIndex:0] routineCode])) {
            mNum = [[imageList objectAtIndex:0] measureNum];
            while ((theImage = [enum1 nextObject])) {
                if (isARest([theImage routineCode])) {
                    if (mNum == [theImage measureNum]){
                        [mList addObject:theImage];
                    }
                    else {
                        [self mergeTheseRests:mList];
                        [mList removeAllObjects];
                        [mList addObject:theImage];
                        mNum = [theImage measureNum];
                    }
                }
            }
            [self mergeTheseRests:mList];
        }
    }
    [mList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)mergeTheseNotes:(NSMutableArray *)mergeList
{
    NWNote *theImage, *alterNote;
	NWNote *lastTied = nil;
    float accumDur;
    NSEnumerator *enum1 = [mergeList objectEnumerator];
    if ([mergeList count] > 1) {
        [UNDOER addExtraImages:mergeList];
        theImage = [enum1 nextObject];
        accumDur = [theImage noteDuration];
        while ((theImage = [enum1 nextObject])) {
            accumDur += [theImage noteDuration];
			if ([theImage startsTie] && [theImage tiedTo]) lastTied = [theImage tiedTo];
			else lastTied = nil;
            [[[[SCORE voices] objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]] removeImage:theImage];
        }
		alterNote = [mergeList objectAtIndex:0];
        [[controller chooser] alterNote:alterNote to:accumDur];
		if (lastTied) {
			[alterNote setTiedTo:lastTied];
			[alterNote setStartsTie:YES];
		}
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)mergeTheseRests:(NSMutableArray *)mergeList
{
    NWNote *theImage;
    float accumDur;
    NSEnumerator *enum1 = [mergeList objectEnumerator];
    if ([mergeList count] > 1) {
        [UNDOER addExtraImages:mergeList];
        theImage = [enum1 nextObject];
        accumDur = [theImage noteDuration];
        while ((theImage = [enum1 nextObject])) {
            accumDur += [theImage noteDuration];
            [[[[SCORE voices] objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]] removeImage:theImage];
        }
        [[controller chooser] alterRest:[mergeList objectAtIndex:0] to:accumDur];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

/*
when a note is replaced by another, it must be replaced in
	the beam, tuplet and chord structures it is part of.
	Also the note that is removed must also be removed from any of these
	structures - this can be done in Measure (removeImage)
 */
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editSwallowTies
{
    NSMutableArray *rdList;
    NSMutableArray *imageList = [[controller editList] mutableCopy];
    [[SCORE pageView] removeEditRect];
    [self setEraseRect:[controller editList] inScore:SCORE]; 
    [UNDOER setUndoType:SWALLOW_TIES];
    [UNDOER emptyCopyList];
    [UNDOER addExtraImages:imageList];
    rdList = [self swallowTies:imageList];
    [self setRedrawMeasures:[controller editList]];
    [SCORE setEditMode:NULL_MODE];
    [imageList removeAllObjects];
    [rdList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NSMutableArray *)swallowTies:(NSMutableArray *)imageList
{
    NWNote *theImage;
    NSMutableArray *rdList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    if ([imageList count]) {
        do {
            theImage = [imageList objectAtIndex:0];
            if (isANoteOrNathan([theImage routineCode])) {
                if ([theImage startsTie] && [theImage tiedTo]) {
                     [[controller chooser] alterNote:theImage to:[theImage connectedDuration]];
                    [rdList addObject:theImage];
                    [imageList removeObject:theImage];
                    [self removeNextTie:[theImage tiedTo] :imageList :rdList];
                    [theImage setTiedTo:nil];
                    [theImage setStartsTie:NO];
               }
                else {
                    [rdList addObject:theImage];
                    [imageList removeObject:theImage];
                }
            }
            else {
                [rdList addObject:theImage];
                [imageList removeObject:theImage];
            }
        }
        while ([imageList count] > 0);
    }
    return rdList;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)removeNextTie:(NWNote *)theImage :(NSMutableArray *)iList  :(NSMutableArray *)rList
{
    if ([theImage startsTie] && [theImage tiedTo])
        [self removeNextTie:[theImage tiedTo] :iList :rList];
    [iList removeObject:theImage];
    [[[[[theImage score] voices] objectAtIndex:[theImage voiceNum]] objectAtIndex:[theImage measureNum]] reversibleRemoveImage:theImage];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)splitNote:(id)theImage by:(float)extraDur
{
    NSEnumerator *enum1;
    id cImage;
    float secondDur = extraDur;
    float firstDur = [theImage noteDuration] - extraDur;
    if (isAChord([theImage routineCode])) {
        enum1 = [[theImage noteList] objectEnumerator];
        while ((cImage = [enum1 nextObject])) {
            [self doSplit:cImage :firstDur :secondDur];
        }
    }
    else if (isANoteOrNathan([theImage routineCode])) {
        [self doSplit:theImage :firstDur :secondDur];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

/*  RIGHT NOW THIS EXPECTS THAT THE NOTE GOES AT THE BEGINNING OF THE
NEXT MEASURE
*/
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doSplit:(id)theImage :(float)firstDur :(float)secondDur
{
    noteData aNoteData;
    NWNote *secondNote, *lastNote;
    id saveTie = nil;
    if ([theImage startsTie] && [theImage tiedTo]) {
        saveTie = [theImage tiedTo];
    }
    [[controller chooser] alterNote:theImage to:firstDur];
    aNoteData.duration = secondDur;
    aNoteData.tuplet = [theImage tuplet];
    aNoteData.inTimeOf = [theImage inTimeOf];
    aNoteData.gStaffNum = [[theImage staffAssoc] gStaffNum];
    aNoteData.keyNum = [theImage keyNote];
    aNoteData.beatPos = 0.0;
    aNoteData.measure = [theImage measureNum] + 1;
    aNoteData.voiceOnStaff = [theImage voiceNum] % [SCORE voicesPerStaff];
    aNoteData.artic = nil;
    secondNote = [[controller chooser] createNoteFromData:&aNoteData];
    [theImage setTiedTo:secondNote];
    [secondNote setTiedFrom:theImage];
    [theImage setStartsTie:YES];
    [secondNote setEndsTie:YES];
	[theImage setDottedTie:[CONTROLLER getTieType]];
    [SCORE insertNewNote:secondNote];
    lastNote = [[controller chooser] createTiedNotes:secondNote inScore:SCORE];
    if (saveTie) {
        if (lastNote) {
            [lastNote setTiedTo:saveTie];
            [saveTie setTiedFrom:lastNote];
            [saveTie setEndsTie:YES];
            [lastNote setStartsTie:YES];
			[lastNote setDottedTie:[CONTROLLER getTieType]];
       }
        else {
            [secondNote setTiedTo:saveTie];
            [saveTie setTiedFrom:secondNote];
            [saveTie setEndsTie:YES];
            [secondNote setStartsTie:YES];
			[secondNote setDottedTie:[CONTROLLER getTieType]];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editShowRatio
{
    id image;
    NSEnumerator *enum1;
    NSMutableArray *imageList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    [self setEraseRect:[controller editList] inScore:SCORE]; 
    [self recreateChords:[controller editList] :imageList];
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:TOGGLE_RATIO];
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
         [UNDOER addNextImage:image];
        if (isANoteOrRest([image routineCode])) {
            if ([image drawsTuplet]) [[image tupletImage] toggleShowRatio];
			if ([image drawsTuplet2]) [[image tupletImage2] toggleShowRatio];
       }
        else if ([image routineCode] == MOVETUPLET) [image toggleShowRatio];
    }
    [self setRedrawMeasures:imageList];
    [imageList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editShowNoteRatio
{
    id image;
    NSEnumerator *enum1;
    NSMutableArray *imageList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    [self setEraseRect:[controller editList] inScore:SCORE]; 
    [self recreateChords:[controller editList] :imageList];
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:TOGGLE_NOTE_RATIO];
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
		[UNDOER addNextImage:image];
        if (isANoteOrRest([image routineCode])) {
            if ([image drawsTuplet]) [[image tupletImage] toggleShowNoteRatio];
		}
        else if ([image routineCode] == MOVETUPLET) [image toggleShowNoteRatio];
    }
    [self setRedrawMeasures:imageList];
    [imageList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editFlipTuplet
{
    id image;
    NSEnumerator *enum1;
    NSMutableArray *imageList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    [self setEraseRect:[controller editList] inScore:SCORE]; 
    [self recreateChords:[controller editList] :imageList];
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:FLIP_TUPLET];
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        [UNDOER addNextImage:image];
        if (isANoteOrRest([image routineCode])) {
            if ([image drawsTuplet]) [[image tupletImage] flipTuplet];
			if ([image drawsTuplet2]) [[image tupletImage2] flipTuplet];
       }
        else if ([image routineCode] == MOVETUPLET) [image flipTuplet];
    }
    [self setRedrawMeasures:imageList];
    [imageList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editHideTuplets
{
    id image;
    NSEnumerator *enum1;
    NSMutableArray *imageList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    [self setEraseRect:[controller editList] inScore:SCORE]; 
    [self recreateChords:[controller editList] :imageList];
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:HIDE_TUPLET];
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            [UNDOER addNextImage:image];
            if ([image drawsTuplet]) [[image tupletImage] toggleIsHidden];
            if ([image drawsTuplet2]) [[image tupletImage2] toggleIsHidden];
        }
        else if ([image routineCode] == MOVETUPLET) {
            [UNDOER addNextImage:image];
            [image toggleIsHidden];
        }
    }
    [self setRedrawMeasures:imageList];
    [imageList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editHideBracket
{
    id image;
    NSEnumerator *enum1;
    NSMutableArray *imageList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    [self setEraseRect:[controller editList] inScore:SCORE]; 
    [self recreateChords:[controller editList] :imageList];
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:HIDE_BRACKET];
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isANoteOrRest([image routineCode])) {
            [UNDOER addNextImage:image];
            if ([image drawsTuplet]) [[image tupletImage] toggleHasBracket];
			if ([image drawsTuplet2]) [[image tupletImage2] toggleHasBracket];
       }
        else if ([image routineCode] == MOVETUPLET) {
            [UNDOER addNextImage:image];
            [image toggleHasBracket];
        }
    }
    [self setRedrawMeasures:imageList];
    [imageList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editToggleGraphics
{
    NSMutableArray  *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [self setEraseRect:imageList inScore:SCORE]; 
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:TOGGLE_GRAPHICS];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == IMPORT_GRAPHIC) {
            [UNDOER addNextImage:image];
            [image toggleIsHidden];
        }
    }
    [self setRedrawMeasures:imageList];
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)editShowLedgers
{
    NSMutableArray  *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [self setEraseRect:imageList inScore:SCORE]; 
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:HIDE_LEDGERS];
    while ((image = [enum1 nextObject])) {
        [UNDOER addNextImage:image];
        if (isAnyNote([image routineCode])) [image toggleLedgers];
    }
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editShowStems
{
    NSMutableArray  *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [self setEraseRect:imageList inScore:SCORE]; 
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:HIDE_STEMS];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            [UNDOER addNextImage:image];
            [image toggleStems];
        }
    }
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editShowAccBrackets
{
    NSMutableArray  *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [self setEraseRect:imageList inScore:SCORE]; 
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:HIDE_ACC_BRACKETS];
    while ((image = [enum1 nextObject])) {
        [UNDOER addNextImage:image];
        if (isAnyNote([image routineCode])) [image toggleAccBracket];
    }
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)setController:(Controller *)theController
{
    controller = theController;
    [transposer setController:controller];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (Transposer *)transposer
{
    return transposer;
}
/*---------------------------------------*/
/*---------------------------------------*/

/*
IMPORTANT NOTE: PLACE THE MEASURES IN ORDER - THIS WILL SIMPLIFY
	SHIFTING THE IMAGES ONE BY ONE.  COLLECT IMAGES TO END OF SCORE
 */
/*---------------------------------------*/
/*---------------------------------------*/

- (void)collectImagesFrom:(int)startM
{
    register int i,j;
    NSMutableArray *nList;
    NSEnumerator *enum1;
    NWImage *cImage;
    NSMutableArray *imageList = [controller editList];
    int lastM = (int)[[SCORE mInfoList] count] - 1;
    [SCORE clearEditListAndUpdate];
    for (i = startM; i <= lastM; i++) {
        for (j = 0; j < [[SCORE voices] count]; j++) {
            nList = [[[[SCORE voices] objectAtIndex:j] objectAtIndex:i] noteList];
            if ([nList count]) {
                enum1 = [nList objectEnumerator];
                while ((cImage = [enum1 nextObject])) {
                    if ([cImage routineCode] != TIMESIG)
                        [imageList addObject:cImage];
                }
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)removeImagesFromScore:(int)startM
{
    NSMutableArray *imageList = [self swallowTies:[controller editList]];
    [[controller editList] removeAllObjects]; //  shoudl already be empty;
    [self removeTimeSig:imageList];    /* remove clefs and TS */
    [self setDeltaBeats:imageList];
    [self savePasteOffset:imageList starting:startM inScore:SCORE];
    for (NWImage *image in imageList) {
        if ([image routineCode] == SMARTSLUR) [(NWSmartSlur *)image doSaveNotes];
    }
    [self removeImagesFromMeasures:imageList];
    [[controller editList] addObjectsFromArray:imageList];
    [imageList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)newAdjustImagesFrom:(int)startM
{
    NSEnumerator *enum1;
    NSMutableArray *imageList = [controller editList];
    float durDistance,pinPos,calcPos;
    int pinMeasure,pinStaffNum, calcMeasure, newStaffNum;
    NWImage *image;
    int startStaff = 0;
    float newBPos = 0.0;;
    if ([imageList count]) {
        pinMeasure = startM;
        pinPos = 0.0;
        pinStaffNum = 0;
        [SCORE clearRecentNotes];
        enum1 = [imageList objectEnumerator];
        while ((image = [enum1 nextObject])) {
            calcMeasure = startM;
            durDistance = [image pasteOffset];
            if (isANoteWriterImage([image routineCode])) {
                calcPos = durDistance;
            }
            else if (isAGraceNote([image routineCode]) && [image pointSize] < DEFAULT_PTSIZE) {
                calcPos = [self calcNewPosGrace:&calcMeasure with:newBPos + durDistance];
            }
            else {
                calcPos = [self calcNewPos:&calcMeasure with:newBPos + durDistance];
            }
            newStaffNum = (startStaff + ([image saveStaffNum] - pinStaffNum));
            if (calcMeasure >= 0) {
                [self directInsertImageShift:(NWImage *)image at:calcMeasure :calcPos
                                     on:newStaffNum inScore:SCORE];
            }
        }
        [self checkLyrics:imageList];
        NSEnumerator *enum1 = [imageList objectEnumerator];
        NWSmartSlur *image;
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == SMARTSLUR) {
                [[image noteList] removeAllObjects];
                [image rebuildNoteListIncludingChordsFrom:imageList];
             }
        }
        [self checkClefPositions:imageList];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)savePasteOffset:(NSMutableArray *)imageList starting:(int)startM inScore:(ScoreView *)originalScore
{
    NWImage *image;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    float dur;
    float startBeat = 0.0;;
    if ([imageList count]) {
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode])) {
                [(NWNote *)image saveIDDuringCopy];
            }
            dur = [self countDurFrom:startM :startBeat to:image inScore:originalScore];
            [image setPasteOffset:dur];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)collectAllImagesBeginning:(int)mNum :(float)bPos
{
    NSInteger i,j;
    id image, cImage;
    NSEnumerator *enum1, *enum2;
    NSMutableArray *voices = [SCORE voices];
    NSMutableArray *imageList = [controller editList];
    NSInteger lastM = [[SCORE mInfoList] count] - 1;
    [SCORE clearEditListAndUpdate];
     for (i = 0; i < [voices count]; i++) {
        enum1 = [[[[voices objectAtIndex:i] objectAtIndex:mNum] noteList] objectEnumerator];
        while ((image = [enum1 nextObject])) {
            if ([image beatPos] >= bPos) {
                 if (isAChord([image routineCode])) {
                    enum2 = [[image noteList] objectEnumerator];
                    while ((cImage = [enum2 nextObject]))  {
                        [imageList addObject:cImage];
                    }
                }
                else [imageList addObject:image];
            }
        }
    }
    for (i = mNum + 1; i <= lastM; i++) {
        for (j = 0; j < [voices count]; j++) {
            enum1 = [[[[voices objectAtIndex:j] objectAtIndex:i] noteList] objectEnumerator];
            while ((image = [enum1 nextObject])) {
                 if (isAChord([image routineCode])) {
                    enum2 = [[image noteList] objectEnumerator];
                     while ((cImage = [enum2 nextObject]))  {
                        [imageList addObject:cImage];
                    }
                }
                else [imageList addObject:image];
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)truncateImagesFrom:(int)startM to:(int)endM
{
    NSInteger i,j;
    NSEnumerator *enum1;
    id image;
    NSMutableArray *voices = [SCORE voices];
    float mult, maxDur;
    for (i = startM; i <= endM; i++) {
        maxDur = [[[SCORE mInfoList] objectAtIndex:i] fullMeasureDur];
        mult = [[[SCORE mInfoList] objectAtIndex:i] beatMultiplier];
        for (j = 0; j < [[SCORE voices] count]; j++) {
            enum1 = [[[[voices objectAtIndex:j] objectAtIndex:i] noteList] reverseObjectEnumerator];
            while ((image = [enum1 nextObject])) {
                if ([image beatPos] * mult >= maxDur) {
                    [[[voices objectAtIndex:j] objectAtIndex:i]
                                                removeImageAndFree:image];
                }
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)checkClefPositions:(NSMutableArray *)imageList
{
    id image;
    float lastBeatPos;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isAMoveableClef([image routineCode])) {
            lastBeatPos = (float)[[[SCORE mInfoList] objectAtIndex:[image measureNum]]
                numBeats];
            if ([image beatPos] > lastBeatPos) {
                [[[SCORE mInfoList] objectAtIndex:[image measureNum]]
                      adjustClefPointOn:[[image staffAssoc] gStaffNum] at:[image beatPos] to:lastBeatPos];
                [image setBeatPos:lastBeatPos];
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)adjustImagesFrom:(int)startM  // this is the routine that reinserts notes after a TS Change
{
    /*
    float calcPos, newBeatCount, oldBeatCount, rBeat,difference;
    NSEnumerator *enum1;
    NWImage *image;
    int sMeas;
    NSMutableArray *imageList = [self swallowTies:[controller editList]];
    int whichM = startM;
    newBeatCount = oldBeatCount = difference = 0.0;
    [self checkClefPositions:imageList];
    [self removeTimeSig:imageList];
    [self setDeltaBeats:imageList];
    [self savePasteOffset:imageList inScore:SCORE];
    [self removeImagesFromMeasures:imageList];
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        while ([image measureNum] != whichM) {
            oldBeatCount += [[mInfoCopy objectAtIndex:(whichM - startM)]
                fullMeasureDur];
            newBeatCount += [[[SCORE mInfoList] objectAtIndex:whichM]
                fullMeasureDur];
            difference = oldBeatCount - newBeatCount;
            whichM++;
        }
        sMeas = whichM;
        rBeat = [[mInfoCopy objectAtIndex:(sMeas - startM)] realBeat:[image beatPos]];
		if (isAGraceNote([image routineCode]) && [image pointSize] < DEFAULT_PTSIZE) {
			calcPos = [self calcNewPosGrace:&sMeas with:rBeat + difference];
		}
		else calcPos = [self calcNewPos:&sMeas with:rBeat + difference];
        if (sMeas >= 0) [self insertImage:image at:sMeas :calcPos on:[[image staffAssoc] staffNum]];
    }
    [imageList removeAllObjects];	// this should be ok since the original list remains
    [mInfoCopy removeAllObjects];
*/
}
/*---------------------------------------*/
/*---------------------------------------*/

/*  set the pasteOffset instanceVariable of all Images */
/*---------------------------------------*/
/*---------------------------------------*/

- (void)savePasteOffset:(NSMutableArray *)imageList inScore:(ScoreView *)originalScore
{
    NWImage *firstImage, *image;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    int startM;
    float dur;
    float startBeat;
    if ([imageList count]) {
        firstImage = [self findFirstNote:imageList];
        [firstImage setPasteOffset:0.0];
        startM = [firstImage measureNum];
        startBeat = [firstImage beatPos];
        while ((image = [enum1 nextObject])) {
#ifdef SMART_SLUR
			if (isAnyNote([image routineCode])) {
				[(NWNote *)image saveIDDuringCopy];
			}
#endif
            if (image != firstImage) {
                dur = [self countDurFrom:startM :startBeat to:image inScore:originalScore];
                [image setPasteOffset:dur];
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)setDeltaBeats:(NSMutableArray *)imageList
{
    id image;
    float bDif;
    float startBeat = 0.0;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isAGraphic([image routineCode])) {
            startBeat = [image beatPos];
            bDif = [self calcDurFrom:[image measureNum] :startBeat to:[image measureNum2] :[image beatPos2] inScore:[image score]];
            [image setDeltaBeat2:bDif];
        }
        if (isASlur([image routineCode])) {
            startBeat = [image beatPos];
 			bDif = [self calcDurFrom:[image measureNum] :startBeat  to:[image measureNum3] :[image beatPos3] inScore:[image score]];
			[image setDeltaBeat3:bDif];
			if ([image routineCode] == DOUBLESLUR) {
 				bDif = [self calcDurFrom:[image measureNum] :startBeat  to:[image measureNumE1] :[image beatPosE1] inScore:[image score]];
				[image setDeltaBeatE1:bDif];
				bDif = [self calcDurFrom:[image measureNum] :startBeat  to:[image measureNumE2] :[image beatPosE2] inScore:[image score]];
				[image setDeltaBeatE2:bDif];
			}
            else {
 				bDif = [self calcDurFrom:[image measureNum] :startBeat  to:[image measureNum4] :[image beatPos4] inScore:[image score]];
				[image setDeltaBeat4:bDif];
				bDif = [self calcDurFrom:[image measureNum] :startBeat  to:[image measureNum5] :[image beatPos5] inScore:[image score]];
				[image setDeltaBeat5:bDif];                
            }
        }
        if ([image routineCode] == FREEGRAPHIC || [image routineCode] == EXTENDED_PEDAL) {
            int numCP = [image numCP];
            int i;
            PointData *data;
            for (i = 3; i <= numCP; ++i) {
                data = [[image pointList] objectAtIndex:i - 3];
                float bPos = data.beatPos;
                int mNum = data.measureNum;
                bDif = [self calcDurFrom:[image measureNum] :startBeat  to:mNum :bPos inScore:[image score]];
                data.deltaBeat = bDif;
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (float)calcDeltaBeat:(id)image
{
    return [self calcDurFrom:[image measureNum] :[[[[image score] mInfoList] objectAtIndex:[image measureNum]] realBeat:[image beatPos]]
             to: [image measureNum2] :[image beatPos2] inScore:[image score]];
}
/*---------------------------------------*/
/*---------------------------------------*/

/* REDONE ENUMERATOR TO HERE - KAH KH
id image;
NSEnumerator *enum1 = [imageList objectEnumerator];
*/
/*---------------------------------------*/
/*---------------------------------------*/

- (void)recalcGraphic:(NWGraphics *)image inScore:(id)score
{
    int sMeas = [image measureNum];
    int newMeasure;
    float difference = [image getDeltaBeat2] + [[[score mInfoList] objectAtIndex:sMeas] realBeat:[image beatPos]];
    newMeasure = [self findInsertMeasure:sMeas :&difference inScore:score];
    if (([image routineCode] == RECTANGLE || [image routineCode] == OVAL) &&
        [image forceSize]) [image forceX2];
    else {
        [image setMeasureNum2:newMeasure];
        [image setBeatPos2:[[[score mInfoList] objectAtIndex:newMeasure]
                        beatsFromDuration:difference]];
		if ([image routineCode] == CRESC) [image checkSecondSystem];  // THIS SHOULD CHECK FOR SPLIT CRESC...
		else if ([image routineCode] == TRILL) [image checkSecondSystemTrillLine];
		else if ([image routineCode] == OCTAVA) [image checkSecondSystemTrillLine];
 		else if ([image routineCode] == OCTAVAB) [image checkSecondSystemTrillLine];
 		else if ([image routineCode] == LINEHOR) [image checkSecondSystemTrillLine];
 		else if ([image routineCode] == EXTENDED_PEDAL) [image checkSecondSystemTrillLine];
		[image setX2FromBeatPos];
    }
	if ([image routineCode] == NW_MULTBEAM) [(NWNoteWriterMultiBeam *)image recalcSubBeams];
    if ([image routineCode] == FREEGRAPHIC || [image routineCode] == EXTENDED_PEDAL) {
        int numCP = [image numCP];
        PointData *data;
        int i;
        float originBeatPos = [[[score mInfoList] objectAtIndex:sMeas] realBeat:[image beatPos]];
        for (i = 3; i <= numCP; ++i) {
            data = [[(NWFreeGraphic *)image pointList] objectAtIndex:i-3];
            difference = data.deltaBeat + originBeatPos;
            newMeasure = [self findInsertMeasure:sMeas :&difference inScore:score];
            data.measureNum = newMeasure;
            data.beatPos = [[[score mInfoList] objectAtIndex:newMeasure] beatsFromDuration:difference];
            MSpine *spine = [score spineFromMeasure:newMeasure];
            data.xPos = [spine getBeatPos:data.beatPos] + [[image staffAssoc] x1];
            
        }
    }
}

// BOTH THE RECALCGRAPHIC AND RECALCSLUR -- NeeD to check for split cresc and smart slur...
/*---------------------------------------*/
/*---------------------------------------*/

- (void)recalcSlur:(NWSlur *)image inScore:(id)score
{
    int sMeas = [image measureNum];
    float difference = [image getDeltaBeat3] + [[[score mInfoList] objectAtIndex:sMeas] realBeat:[image beatPos]];
    int newMeasure = [self findInsertMeasure:sMeas :&difference inScore:score];
    [image setMeasureNum3:newMeasure];
    [image setBeatPos3:[[[score mInfoList] objectAtIndex:newMeasure]
                        beatsFromDuration:difference]];
    [image setX3FromBeatPos];
    if ([image routineCode] == SLUR || [image routineCode] == CURVE) {
        difference = [image deltaBeat4] + [[[score mInfoList] objectAtIndex:sMeas] realBeat:[image beatPos]];
        newMeasure = [self findInsertMeasure:sMeas :&difference inScore:score];
        [image setMeasureNum4:newMeasure];
        [image setBeatPos4:[[[score mInfoList] objectAtIndex:newMeasure]
                        beatsFromDuration:difference]];
        [image setX4FromBeatPos];
        difference = [image deltaBeat5] + [[[score mInfoList] objectAtIndex:sMeas] realBeat:[image beatPos]];
        newMeasure = [self findInsertMeasure:sMeas :&difference inScore:score];
        [image setMeasureNum5:newMeasure];
        [image setBeatPos5:[[[score mInfoList] objectAtIndex:newMeasure]
                            beatsFromDuration:difference]];
        [image setX5FromBeatPos];
    }
	
	else if ([image routineCode] == DOUBLESLUR) {
     	[(NWSlur5 *)image setX2FromBeatPos];
        difference = [(NWSlur5 *)image getDeltaBeatE1] + [[[score mInfoList] objectAtIndex:sMeas] realBeat:[image beatPos]];
    	newMeasure = [self findInsertMeasure:sMeas :&difference inScore:score];
    	[(NWSlur5 *)image setMeasureNumE1:newMeasure];
    	[(NWSlur5 *)image setBeatPosE1:[[[score mInfoList] objectAtIndex:newMeasure]
                                        beatsFromDuration:difference]];
    	[(NWSlur5 *)image setEX1FromBeatPos];
    	difference = [(NWSlur5 *)image getDeltaBeatE2] + [[[score mInfoList] objectAtIndex:sMeas] realBeat:[image beatPos]];
    	newMeasure = [self findInsertMeasure:sMeas :&difference inScore:score];
    	[(NWSlur5 *)image setMeasureNumE2:newMeasure];
    	[(NWSlur5 *)image setBeatPosE2:[[[score mInfoList] objectAtIndex:newMeasure]
                                        beatsFromDuration:difference]];
    	[(NWSlur5 *)image setEX2FromBeatPos];
	}
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)calcFromDeltaBeats:(NSMutableArray *)imageList
{
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isASlur([image routineCode])) [self recalcSlur:image inScore:[image score]];
        if (isAGraphic([image routineCode])) [self recalcGraphic:image inScore:[image score]];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (int)findInsertMeasure:(int)mNum :(float *)difference inScore:(id)score
{
    float addCounter = 0.0;
    float mDur;
    if (*difference > MIN_BEAT) {
        mDur = [[[score mInfoList] objectAtIndex:mNum] fullMeasureDur];
        addCounter += mDur;
        while (*difference > addCounter) {
            mNum++;
            if (mNum >= [[score mInfoList] count]) [score addANewPage];
            mDur = [[[score mInfoList] objectAtIndex:mNum] fullMeasureDur];
            addCounter += mDur;
        }
        if (addCounter - *difference == 0.0) {
            *difference = 0.0;
            return mNum + 1;
        }
        else *difference = mDur - (addCounter - *difference);
        return mNum;
    }
    else {
        while (*difference < addCounter) {
            if (mNum) mNum--;
            mDur = [[[score mInfoList] objectAtIndex:mNum] fullMeasureDur];
            addCounter -= mDur;
        }
        *difference = *difference - addCounter;
        return mNum;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)adjustImagesInMeasure:(int)mNum
{
    id voice;
    NSEnumerator *enum1 = [[SCORE voices] objectEnumerator];
    while ((voice = [enum1 nextObject])) {
        [[voice objectAtIndex:mNum] resetImages];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)checkTiesInMeasure:(int)mNum
{
    NSMutableArray *nList;
    id voice, image;
    NSEnumerator *enum2;
    NSEnumerator *enum1 = [[SCORE voices] objectEnumerator];
    MeasureInfo *mInfo = [[SCORE mInfoList] objectAtIndex:mNum];
    float measureMax = [mInfo fullMeasureDur];
    while ((voice = [enum1 nextObject])) {
        nList = [[voice objectAtIndex:mNum] noteList];
        if ([nList count]) {
            enum2 = [nList objectEnumerator];
            while ((image = [enum2 nextObject])) {
                if (isANoteOrNathan([image routineCode])) {
                    if ([image noteDuration] +
                        [mInfo realBeat:[image beatPos]] > measureMax) {
                        [self splitNote:image by:
                            (([image noteDuration] + [mInfo realBeat:[image beatPos]]) - measureMax)];
                    }
                }
            }
        }
    }
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)recalcBeamsFrom:(int)startM to:(int)endM
{
    int i;
    NWBeam *theBeam;
    NSMutableArray *nList;
    NSEnumerator *enum2;
    NSEnumerator *enum1;
    id voice;
    NWNote *image;
    for (i = startM; i <= endM; i++) {
        enum1 = [[SCORE voices] objectEnumerator];
        while ((voice = [enum1 nextObject])) {
            nList = [[voice objectAtIndex:i] noteList];
            if ([nList count]) {
                enum2 = [nList objectEnumerator];
                while ((image = [enum2 nextObject])) {
                    if (isANoteOrNathan([image routineCode])) {
                        if ([image isBeamed]) {
                            theBeam = [image beam];
                            [theBeam removeBeam];
                            [theBeam softRemoveSubBeams];
                        }
                    }
                }
                enum2 = [nList objectEnumerator];
                while ((image = [enum2 nextObject])) {
                    if (isANoteOrRest([image routineCode])) {
                        [SCORE addToBeamArray:image];
                    }
                }
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)freeImageList:(NSMutableArray *)imageList
{
    [imageList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doDelete
{
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1;
    NWImage *image;
    [[SCORE pageView] removeEditRect];
    [self setEraseRect:imageList inScore:SCORE]; 
    [self removeTimeSig:imageList];
    enum1 = [imageList objectEnumerator];
    [UNDOER setUndoType:DELETE_IMAGE];
    while ((image = [enum1 nextObject])) {
        if (!isATuplet([image routineCode])) {
            [UNDOER addNextImage:image];
            [[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] reversibleRemoveImage:image];
        }
    }
    [[SCORE pageView] removeEditRect];
    [SCORE clearEditListAndUpdate];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doCut
{
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1;
    NWImage *image;
    [[SCORE pageView] removeEditRect];
    [self setEraseRect:imageList inScore:SCORE]; 
    [self removeTimeSig:imageList];
    [self nACopy];
    enum1 = [imageList objectEnumerator];
    [UNDOER setUndoType:CUT_IMAGE];
     while ((image = [enum1 nextObject])){
        if (!isATuplet([image routineCode])) {
            [UNDOER addNextImage:image];
            [[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] reversibleRemoveImage:image];
        }
    }
    [[SCORE pageView] removeEditRect];
    [SCORE clearEditListAndUpdate];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doCopy
{
    [self nACopy];
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:[controller editList]];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doCopyAll
{
    [self allCopy];
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:[controller editList]];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NSMutableArray *)buildCopyOf:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NWImage *image;
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    while ((image = [enum1 nextObject])) {
        [newList addObject:[image copy]];
    }
    return newList;
}
/*---------------------------------------*/
/*---------------------------------------*/

NSMutableString *copyString = nil;
- (void)allCopy
{
    NSMutableArray *types = [[NSMutableArray alloc] initWithCapacity:9];
    id 	pb = [NSPasteboard generalPasteboard];
    id		score;
    NSRect	eRect = [[SCORE pageView] editRect];
    NSData 	*data;
    NSMutableData 	*mData;
    NSMutableString *stream;
    int i = 0;
    if ([controller copyTypeAt:COPY_NOTEABILITY])
        [types addObject: NoteAbilityPboardType];
    if ([controller copyTypeAt:COPY_EPS] && ![controller runAsDemo])
        [types addObject: NSPasteboardTypePDF];
    if ([controller copyTypeAt:COPY_TIFF] && ![controller runAsDemo])
        [types addObject: NSPasteboardTypeTIFF];
    if ([controller copyTypeAt:COPY_MAX])
        [types addObject: NSPasteboardTypeString];
    if ([controller copyTypeAt:COPY_MIDI])
        [types addObject: NSPasteboardTypeString];
    if ([controller copyTypeAt:COPY_SCORE])
        [types addObject: NSPasteboardTypeString];
    if ([controller copyTypeAt:COPY_CSOUND])
        [types addObject: NSPasteboardTypeString];
    if ([controller copyTypeAt:COPY_GUIDO])
        [types addObject: NSPasteboardTypeString];
    if ([controller copyTypeAt:COPY_PS] && ![controller runAsDemo])
        [types addObject: @"com.adobe.encapsulated-postscript"];
    [pb declareTypes:types owner:NULL];
    [self setDeltaBeats:[controller editList]];
    [self savePasteOffset:[controller editList] inScore:SCORE];
    i = 0;
    if ([controller copyTypeAt:COPY_NOTEABILITY]) {
        data = [NSArchiver archivedDataWithRootObject:[controller editList]];
        [pb setData:data forType:[types objectAtIndex:i++]];
    }
    if ([controller copyTypeAt:COPY_EPS]) {
        if (SCORE) {
            [controller setupPrintCanvasWith:SCORE];
            if ([controller printCanvas]) {
                data = [self newCopyPDFInside:eRect with:[controller printCanvas]];
                [pb setData:data forType:[types objectAtIndex:i++]];
            }
        }
    }
    if ([controller copyTypeAt:COPY_TIFF]) {
        data = [self newCopyTIFFInside:eRect];
        [pb setData:data forType:[types objectAtIndex:i++]];
    }
    if ([controller copyTypeAt:COPY_MAX]) {
        stream = [NSMutableString stringWithCapacity:4096] ;
        [[controller converter] pasteQList:[controller editList] to:stream];
        [pb setString:stream forType:[types objectAtIndex:i++]];
    }
    if ([controller copyTypeAt:COPY_MIDI]) {
        score = [self buildScoreWith:[controller editList]];
        if (score) {
            mData = [[NSMutableData alloc] initWithCapacity:1024] ;
            [score writeMidifileStream:mData];
            stream = [[NSMutableString alloc] initWithData:mData encoding:NSNEXTSTEPStringEncoding];
            [pb setString:stream forType:[types objectAtIndex:i++]];
        }
    }
    if ([controller copyTypeAt:COPY_SCORE]) {
        score = [self buildScoreWith:[controller editList]];
        if (score) {
        }
    }
    if ([controller copyTypeAt:COPY_GUIDO]) {
        stream = [NSMutableString stringWithCapacity:4096] ;
        [[controller converter] pasteGuido:[controller editList] to:stream];
        [pb setString:stream forType:[types objectAtIndex:i++]];
    }
    if ([controller copyTypeAt:COPY_PS]) {
        if (SCORE) {
            [controller setupPrintCanvasWith:SCORE];
            if ([controller printCanvas]) {
                data = [self newCopyEPSInside:eRect with:[controller printCanvas]];
                [pb setData:data forType:[types objectAtIndex:i++]];
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
/*---------------------------------------*/
/*---------------------------------------*/

- (id)buildScoreWith:(NSMutableArray *)imageList
{
	ScoreView *score = [controller scoreView];
    int i, pinMeasure, vNum, trans;
    float pinPos, durOff, theDur;
    id image, cImage;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NSEnumerator *enum2;
    id firstImage = [self findFirstNote:imageList];
    Player *thePlayer = [controller player];
    float tempo = [[controller tempoOutlet] floatValue];
    pinMeasure = [firstImage measureNum];
    pinPos = [firstImage beatPos];
    if (firstImage) {
        [thePlayer initializeScore:tempo :[[score scoreName] lastPathComponent]];
        for (i = 0; i < [[score voices] count]; i++) {
            [thePlayer setupVoice:i :score];
        }
        while ((image = [enum1 nextObject])) {
            if (isAnyNoteOrLuteCharOrPChange([image routineCode])) {
                if (image == firstImage) durOff = 0.0;
                else durOff = [self countDurFrom:pinMeasure :pinPos to:image inScore:[image score]];
                if (durOff >= 0.0) {  // THIS IS THE PROBLEM !!!!
                    vNum = [image voiceNum];
                    trans = [score playbackTransAt:(vNum / [SCORE voicesPerStaff])];
                    if (isAChord([image routineCode])) {
                        enum2 = [[image noteList] objectEnumerator];
                        while ((cImage = [enum2 nextObject])) {
                            theDur = [cImage midiDuration];
                            if (theDur > 0.0 && ![cImage isMuted]) {
                                [thePlayer addANote:cImage :[cImage keyNote] + trans :theDur
                                                   :[(NWNote *)cImage velocity] at:durOff inVoice:vNum inScore:score];
                            }
                        }
                    }
                    else if (isAnyNote([image routineCode])) {
                        theDur = [image midiDuration];
                        if (theDur > 0.0 && ![image isMuted]) {
                            [thePlayer addANote:image :[image keyNote] + trans :theDur
                                               :[(NWNote *)image velocity] at:durOff inVoice:vNum inScore:score];
                        }
                    }
                    else if (([image routineCode] == LUTECHAR &&
                             [image luteType] == LUTE_NOTE) ||
                             [image routineCode] == TABCHAR) {
                        theDur = [image midiDuration];
                        if (theDur > 0.0) {
                            [thePlayer addANote:image :[image lutePitch] + trans :theDur
                                               :DEF_VEL at:durOff inVoice:vNum inScore:score];
                        }
                    }
                    else if ([image routineCode] == PATCHCHANGE) {
                        [thePlayer sendPatchChange:[image patchNumber] inVoice:vNum
                                                at:durOff];
                    }
                    else if ([image routineCode] == BANKCHANGE) {
                        [thePlayer sendBankChange:[image patchNumber] inVoice:vNum
                                                at:durOff];
                    }
                }
            }
        }
        [thePlayer sortScore];
        return [thePlayer getScore];
    }
    return nil;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NSData *)newCopyPDFInsideWithGraphic:(NSRect)eRect with:(PrintCanvas *)pc fileType:(int)whichFile
{
    NSMutableData *pdfData = [[NSMutableData alloc] init];
    NSPrintOperation *printOp;
	NSPrintInfo *pInfo = [NSPrintInfo sharedPrintInfo];
//	[[SCORE window] disableFlushWindow];
	[SCORE saveJustPageScale];
    int savePage = [SCORE cPage];
    [SCORE jumpPage:0];
	[pc setPrintingPage:[SCORE cPage]];
	[pc setScaleDown:1.0];
    [pc setShowIcon:whichFile];
    printOp = [NSPrintOperation PDFOperationWithView:pc insideRect:eRect toData:pdfData printInfo:pInfo];
    [printOp setShowsPrintPanel:NO];
    if ([printOp runOperation]) { }
	else {
        pdfData = nil;
    }
    [pc setShowIcon:0];
    [SCORE jumpPage:savePage];
	[SCORE resetPageScale];
//	[[SCORE window] enableFlushWindow];
    return pdfData;
}

/*---------------------------------------*/
/*---------------------------------------*/

- (NSData *)newCopyPDFInside:(NSRect)eRect with:(PrintCanvas *)pc
{
    NSMutableData *pdfData = [[NSMutableData alloc] init];
    NSPrintOperation *printOp;
	NSPrintInfo *pInfo = [NSPrintInfo sharedPrintInfo];
//	[[SCORE window] disableFlushWindow];
	[SCORE savePageScale];
	[pc setPrintingPage:[SCORE cPage]];
	[pc setScaleDown:1.0];
    printOp = [NSPrintOperation PDFOperationWithView:pc insideRect:eRect toData:pdfData printInfo:pInfo];
    [printOp setShowsPrintPanel:NO];
    if ([printOp runOperation]) { } 
	else {
        pdfData = nil;
    }
	[SCORE restorePageScale];
//	[[SCORE window] enableFlushWindow];
    return pdfData;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NSData *)copyPDFInside:(NSRect)eRect
{
    NSMutableData *pdfData = [[NSMutableData alloc] init];
    NSPrintOperation *printOp;
    ScoreView *score = SCORE;
	NSPrintInfo *pInfo = [NSPrintInfo sharedPrintInfo];
    [controller setupPrintCanvasWith:score];
    PrintCanvas *pc = [controller printCanvas];
    if (pc) {
//        [[score window] disableFlushWindow];
        [score savePageScale];
        [[score pageView] setPrintingPage];
        [[score pageView] setScaleDown:1.0];
        printOp = [NSPrintOperation PDFOperationWithView:pc insideRect:eRect toData:pdfData printInfo:pInfo];
        [printOp setShowsPrintPanel:NO];
        if ([printOp runOperation]) {
        } else {
            pdfData = nil;
        }
        [score restorePageScale];
//        [[score window] enableFlushWindow];
        [controller clearPrintCanvas];
    }
    return pdfData;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NSData *)newCopyEPSInside:(NSRect)eRect with:(PrintCanvas *)pc
{
    NSMutableData *epsData = [[NSMutableData alloc] init];
    NSPrintOperation *printOp;
	NSPrintInfo *pInfo = [NSPrintInfo sharedPrintInfo];
//	[[SCORE window] disableFlushWindow];
	[SCORE savePageScale];
	[pc setPrintingPage:[SCORE cPage]];
	[pc setScaleDown:1.0];
    printOp = [NSPrintOperation EPSOperationWithView:pc insideRect:eRect toData:epsData printInfo:pInfo];
    [printOp setShowsPrintPanel:NO];
    if ([printOp runOperation]) { } 
	else {
        epsData = nil;
    }
	[SCORE restorePageScale];
//	[[SCORE window] enableFlushWindow];
    return epsData;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NSData *)copyEPSInside:(NSRect)eRect
{
    NSMutableData *epsData = [[NSMutableData alloc] init];
    NSPrintOperation *printOp;
//	[[SCORE window] disableFlushWindow];
	NSPrintInfo *pInfo = [NSPrintInfo sharedPrintInfo];
	[SCORE savePageScale];
	[[SCORE pageView] setPrintingPage];
	[[SCORE pageView] setScaleDown:1.0];
    printOp = [NSPrintOperation EPSOperationWithView:[SCORE pageView] insideRect:eRect toData:epsData printInfo:pInfo];
    [printOp setShowsPrintPanel:NO];
    if ([printOp runOperation]) {
    } else {
        epsData = nil;
    }
	[SCORE restorePageScale];
//	[[SCORE window] enableFlushWindow];
    return epsData;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NSData *)copyTIFFInside:(NSRect)eRect
{
	NSData *dataStream = nil;
	return dataStream;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NSData *)newCopyTIFFInside:(NSRect)eRect  // this is really the OLD one
{
    NSData *data = nil;
    NSBitmapImageRep *bm;
	BOOL alignState;
	BOOL buttonState;
	ScoreView *score = SCORE;
	if (score) {
		alignState = [(NSButton *)[score alignmentOutlet] state];
		[[score alignmentOutlet] setState:NO];
		buttonState = [SCORE shouldDrawButtons];
		[score setShowButtons:NO];
		[[score pageView] removeEditRectAndReset];
		[[score pageView] ungrayNotes];
		[[score pageView] display];
//		[[score pageView] lockFocus]; //ADDED
        
		bm = [[NSBitmapImageRep alloc] initWithFocusedViewRect:eRect];
        
        
//		[[score pageView] unlockFocus]; //ADDED
		data = [bm TIFFRepresentationUsingCompression:NSTIFFCompressionLZW factor:NSTIFFCompressionJPEG];
		[[score alignmentOutlet] setState:alignState];
		[score setShowButtons:buttonState];
		[score flushCache];	
	}
    return data;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NSData *)copyPICTInside:(NSRect)eRect
{
	int act = [CONTROLLER activity];
	NSString *pdfPath = @"/tmp/clip.pdf";
	NSData *dataStream = nil;
	NSData *pictData, *pdfData;
	NSURL *path = [NSURL fileURLWithPath:[[NSBundle mainBundle] pathForResource:@"pdf2tiff" ofType:@"scpt"]];
	NSAppleEventDescriptor *ed;
	NSDictionary *errorDict = [[NSDictionary alloc] init];
	NSAppleScript *myScript = [[NSAppleScript alloc] initWithContentsOfURL:path error:&errorDict];
	[CONTROLLER setActivity:SAVING_AS_GRAPHICS];
	pdfData = [self copyPDFInside:eRect];
	if (pdfData) {
		[pdfData writeToFile:pdfPath atomically:NO];
	}
	ed = [myScript executeAndReturnError:&errorDict];
	pictData = [[NSData alloc] initWithContentsOfFile:@"/tmp/clip.tiff"];	
	dataStream = [controller pictDataForImage:pictData];
	[CONTROLLER setActivity:act];
	return dataStream;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NSData *)newCopyPICTInside:(NSRect)eRect // This is really the OLD version
{
	NSBitmapImageRep *bm;
	NSData *tiffData = nil;
	NSData *pictData = nil;
	BOOL alignState;
	BOOL buttonState;
	ScoreView *score = SCORE;
	if (score) {
		alignState = [(NSButton *)[score alignmentOutlet] state];
		[[score alignmentOutlet] setState:NO];
		buttonState = [score shouldDrawButtons];
		[score setShowButtons:NO];
		[[score pageView] removeEditRectAndReset];
		[[score pageView] ungrayNotes];
		[[score pageView] display];
        
//		bm = [[NSBitmapImageRep alloc] initWithFocusedViewRect:eRect];
        bm = [score bitmapImageRepForCachingDisplayInRect:eRect];
		tiffData = [bm TIFFRepresentationUsingCompression:NSTIFFCompressionLZW factor:NSTIFFCompressionJPEG];
		if (NSAppKitVersionNumber >= OSX_10_3) {
			pictData = [CONTROLLER pictDataForImage:tiffData];
		}
		else pictData = tiffData;
		[[score alignmentOutlet] setState:alignState];
		[score setShowButtons:buttonState];
		[score flushCache];				
		return pictData;
	}
	return nil;
}
/********************************/
/*---------------------------------------*/
/*---------------------------------------*/

- (void)nACopy
{
    id 	pb = [NSPasteboard generalPasteboard];
    NSData	*data;   /// PROBLEM MAY BE HERE WITH DATA NOT RETAINED....
    [pb declareTypes:[NSArray arrayWithObject:NoteAbilityPboardType] owner:self];
    [self setDeltaBeats:[controller editList]];
    [self savePasteOffset:[controller editList] inScore:SCORE];
    data = [NSArchiver archivedDataWithRootObject:[controller editList]];
    [pb setData:data forType:NoteAbilityPboardType];
}
//*---------------------------------------*/
/*---------------------------------------*/

- (void)doInsertion
{
    NSMutableArray *pasteList, *newList;
    int sVoice, eVoice;
    NSInteger typeCount, index;
    float deltaDur;
    NSPasteboard *pb = [NSPasteboard generalPasteboard];
    NSData	*data;
    NSArray *types = [pb types];
    typeCount = [types count];
    index = 0;
    while (index < typeCount) {
        NSString *currType = [types objectAtIndex:index];
        data = [pb dataForType:currType];
        if ([currType isEqual:NoteAbilityPboardType]) {
            pasteList = [NSUnarchiver unarchiveObjectWithData:data];
            [self recreateTies:pasteList];
            [self recreateGliss:pasteList];
			[self recreateTremoloBeam:pasteList];
            newList = [self swallowTies:pasteList];
            deltaDur = [self calcPasteOverDimension:newList :&sVoice :&eVoice];
            if (deltaDur != 0.0) {
                [self collectAllImagesBeginning:[SCORE cMeasure]
                                               :[SCORE beatCounter]];
                [self shiftAllImages:[controller editList] by:deltaDur];
            }
            [UNDOER setUndoType:ADD_PASTE];
            [self pasteImages:newList];
            [SCORE clearCache];
            [SCORE flushCache];
            [newList removeAllObjects];
            break;
        }
        index++;
    }
    [[SCORE pageView] removeEditRect];
    [UNDOER clearUndo];
}
/*---------------------------------------*/
/*---------------------------------------*/

/*		in order to paste over, calculate the beats between the first
selected image and the last selected image, and the minimum voice and
maximum voice.  Delete this section of the score (from VABar) and
then paste in new images
*/
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doPasteOver
{
    id	pb = [NSPasteboard generalPasteboard];
    NSData	*data;
    NSArray *types = [pb types];
    NSMutableArray	*pasteList, *newList;
    int	sVoice, eVoice;
    float deltaDur;
    NSInteger typeCount = [types count];
    int index = 0;
    while (index < typeCount) {
        NSString *currType = [types objectAtIndex:index];
        if ([currType isEqual:NoteAbilityPboardType]) {
            data = [pb dataForType:currType];
            pasteList = [NSUnarchiver unarchiveObjectWithData:data];
            [self recreateTies:pasteList];
            [self recreateGliss:pasteList];
			[self recreateTremoloBeam:pasteList];
            newList = [self swallowTies:pasteList];
            deltaDur = [self calcPasteOverDimension:newList :&sVoice :&eVoice];
            [self deleteImagesFrom:sVoice :eVoice for:deltaDur - PASTEOVER_FIX];
            
            [self pasteImages:newList];
            
            [self setRedrawMeasures:newList];
            [newList removeAllObjects];
            break;
        }
        index++;
    }
    [[SCORE pageView] removeEditRect];
    /***********/
    [UNDOER clearUndo];
    /***********/
}
/*---------------------------------------*/
/*---------------------------------------*/

/*		since the dimensions of the paste include the duration of the last
note, we do not want to delete images which are equal to the
full deltaBeats (which would be images beginning at the next beat).
the PASTEOVER_FIX modifies deltaBeats
*/
/*---------------------------------------*/
/*---------------------------------------*/

- (void)deleteImagesFrom:(int)sVoice :(int)eVoice for:(float)deltaDur
{
    float sBeat, eBeat;
    int sNum, eNum, sMeas, eMeas;
    int vPerStaff = [SCORE voicesPerStaff];
    sNum = [SCORE gStaffNumber] * [SCORE voicesPerStaff];
    eMeas = sMeas = [SCORE cMeasure];
    sBeat = [[[SCORE mInfoList] objectAtIndex:sMeas] realBeat:[SCORE beatCounter]];
    eBeat = [self calcNewPos:&eMeas with:sBeat + deltaDur];
    if (eMeas < 0 ) {
        eMeas = 0; eBeat = 0.0;
    }
    sBeat = [[[SCORE mInfoList] objectAtIndex:sMeas] beatsFromDuration:sBeat];
    eBeat = [[[SCORE mInfoList] objectAtIndex:eMeas] beatsFromDuration:eBeat];
    sVoice = (sVoice / vPerStaff) * vPerStaff;
    eVoice = ((eVoice / vPerStaff) * vPerStaff) + (vPerStaff - 1);
    eNum = sNum + (eVoice - sVoice);
    [self deleteFrom:sNum :sMeas :sBeat to:eNum :eMeas :eBeat];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)deleteFrom: (int)sVoice :(int)sMeas :(float)sBeat to:(int)eVoice :(int)eMeas :(float)eBeat
{
    int iTemp;
    float fTemp;
    NSMutableArray *imageList;
    NSEnumerator *enum1;
    NWImage *image;
    if (sMeas > eMeas || (eMeas == sMeas && sBeat > eBeat)) {
        fTemp = eBeat; eBeat = sBeat; sBeat = fTemp;
        iTemp = eMeas; eMeas = sMeas; sMeas = iTemp;
    }
    [SCORE collectImagesBeginning:sMeas :sBeat :sVoice
                           ending:eMeas :eBeat :eVoice];
    imageList = [controller editList];
    
    [self removeTimeSig:imageList];   // KAH THIS WAS REMOVED FOR THE SPATIAL MAPPING
    
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        [UNDOER addNextImage:image];
        [[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] reversibleRemoveImage:image];
    }
    [SCORE clearEditListAndUpdate];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)deleteFrom:(int)sMeas :(float)sBeat to:(int)eMeas :(float)eBeat
                   except:(NSMutableArray *)cList
{
    int iTemp;
    float fTemp;
    NSMutableArray *imageList;
    NSEnumerator *enum1;
    NWImage *image;
    if (sMeas > eMeas || (eMeas == sMeas && sBeat > eBeat)) {
        fTemp = eBeat; eBeat = sBeat; sBeat = fTemp;
        iTemp = eMeas; eMeas = sMeas; sMeas = iTemp;
    }
    [SCORE collectImagesBeginning:sMeas :sBeat :0
         ending:eMeas :eBeat :(int)[[SCORE voices] count] - 1];
    imageList = [controller editList];
    [self removeTimeSig:imageList];
    enum1 = [cList objectEnumerator];
	
    while ((image = [enum1 nextObject])) [imageList removeObject:image];
	
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
         [UNDOER addNextImage:image];
         [[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] removeImage:image];
    }
    [SCORE clearEditListAndUpdate];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (float)calcPasteOverDimension:(NSMutableArray *)imageList :(int *)sVoice :(int *)eVoice
{
    NWImage *image;
    NWImage *endImage;
    int lMeasure;
    int fMeasure;
    float lBeatPos;
    float fBeatPos;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    if ([imageList count]) {
        endImage = [imageList objectAtIndex:0];
        *sVoice = E_VOICE;
        *eVoice = S_VOICE;
        lBeatPos = S_BEAT;
        fBeatPos = E_BEAT;
        lMeasure = S_MEASURE;
        fMeasure = E_MEASURE;
        while ((image = [enum1 nextObject])) {
            if (isANoteOrRest([image routineCode])) {
                if ([image voiceNum] < *sVoice) *sVoice = [image voiceNum];
                if ([image voiceNum] > *eVoice) *eVoice = [image voiceNum];
                if ([image measureNum] < fMeasure) {
                    fMeasure = [image measureNum];
                    fBeatPos = [image beatPos];
                }
                else if ([image measureNum] == fMeasure) {
                    if ([image beatPos] < fBeatPos) fBeatPos = [image beatPos];
                }
                if ([image measureNum] > lMeasure) {
                    lMeasure = [image measureNum];
                    lBeatPos = [image endBeatPos];
                    endImage = image;
                }
                else if ([image measureNum] == lMeasure) {
                    if ([image endBeatPos] > lBeatPos) {
                        lBeatPos = [image endBeatPos];
                        endImage = image;
                    }
                }
            }
        }
        return [self calcDurFrom:fMeasure :fBeatPos to:lMeasure :lBeatPos inScore:[endImage score]];
    }
    else return 0.0;
}
/*---------------------------------------*/
/*---------------------------------------*/

/* HOW TO UNDO THE SHIFT....
1) and removed images are stored as a cut 
2) and moved images are stored as a paste
3) the undo can perform each of these commands separately...
 HOW TO UNDO THE SHIFT....  
*/
- (void)shiftAllImages:(NSMutableArray *)imageList by:(float)deltaDur
{
    NSEnumerator *enum1;
    NWImage *image;
    [[SCORE pageView] removeEditRect];
	if ([imageList count]) {
		[self setEraseRect:imageList inScore:SCORE];
		[self removeTimeSig:imageList];
		NWImage *firstImage = [self findFirstNote:imageList];
        if (firstImage) {
            int mNum = [firstImage measureNum];
            int sNum = [[firstImage staffAssoc] gStaffNum];
            float rBeat = [[[[firstImage score] mInfoList] objectAtIndex:mNum] realBeat:[firstImage beatPos]];
            float bPos = [self calcNewPos:&mNum with:rBeat + deltaDur];
            if (mNum < 0) {
                mNum = 0;
                bPos = 0.0;
            }
            [controller setActivity:COPYING];
            id 	pb = [NSPasteboard generalPasteboard];
            NSData	*data;
            [pb declareTypes:[NSArray arrayWithObject:NoteAbilityPboardType] owner:self];
            [self setDeltaBeats:imageList];
            [self savePasteOffset:imageList inScore:SCORE];
            data = [NSArchiver archivedDataWithRootObject:imageList];
            [pb setData:data forType:NoteAbilityPboardType];
            enum1 = [imageList objectEnumerator];
            [UNDOER setUndoType:CUT_IMAGE];
            while ((image = [enum1 nextObject])){
                if (!isATuplet([image routineCode])) {
                    [UNDOER addNextImage:image];
                    [[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] reversibleRemoveImage:image];
                }
            }
            NSArray *types = [pb types];
            NSData *newData;
            NSString *currType;
            NSMutableArray *pasteList, *newList;
            [controller setActivity:PASTING];
            if ([types count]) {
                currType = [types objectAtIndex:0];
                if ([currType isEqual:NoteAbilityPboardType]) {
                    [UNDOER setUndoType:ADD_PASTE];
                    newData = [pb dataForType:currType];
                    pasteList = [NSUnarchiver unarchiveObjectWithData:newData];
                    [self recreateTies:pasteList];
                    [self recreateGliss:pasteList];
                    [self recreateTremoloBeam:pasteList];
                    
                    newList = [self swallowTies:pasteList];
                    [self pasteImages:newList startingAt:mNum :bPos :sNum];
                    [self setRedrawMeasures:newList];
                    [newList removeAllObjects];
                    [[SCORE pageView] removeEditRect];
                    return;
                }
            }
        }
    }
   	[controller setActivity:NULL_ACTIVITY];
    [[SCORE pageView] removeEditRect];
    [SCORE clearEditListAndUpdate];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)removeImagesFromMeasures:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NWImage *image;
    while ((image = [enum1 nextObject])) {
        [[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]]
                        reversibleRemoveImage:image]; // altered from removeImage
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)reverseRemoveImagesFromMeasures:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NWImage *image;
    while ((image = [enum1 nextObject])) {
//        [UNDOER saveCopy:image];
        [[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]]
                        reversibleRemoveImage:image]; // altered from removeImage
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doNAPasteAt:(int)mNum :(float)bPos :(int)sNum
{
    NSPasteboard *pb = [NSPasteboard generalPasteboard];
    NSData	*data;
    NSArray *types = [pb types];
    NSString *currType;
	NSMutableArray *pasteList, *newList;
	if ([types count]) {
		currType = [types objectAtIndex:0];
		if ([currType isEqual:NoteAbilityPboardType]) {
			[UNDOER setUndoType:ADD_PASTE];
			data = [pb dataForType:currType];
			pasteList = [NSUnarchiver unarchiveObjectWithData:data];
			[self recreateTies:pasteList];
			[self recreateGliss:pasteList];
			[self recreateTremoloBeam:pasteList];
            
			newList = [self swallowTies:pasteList];
			[self pasteImages:newList startingAt:mNum :bPos :sNum];
			[self setRedrawMeasures:newList];
			[newList removeAllObjects];
			[[SCORE pageView] removeEditRect];
			return;
		}
	}
    [[SCORE pageView] removeEditRect];
}
/*---------------------------------------*/
/*---------------------------------------*/


- (void)doPaste
{
    NSInteger typeCount, index;
    id importImage;
    NSPasteboard *pb = [NSPasteboard generalPasteboard];
    NSData	*data;
    NSArray *types = [pb types];
    NSString *currType;
	NSMutableArray *pasteList, *newList;
	BOOL done = NO;
	if ([types count]) {
		currType = [types objectAtIndex:0];
		if ([currType isEqual:NoteAbilityPboardType]) {
			[UNDOER setUndoType:ADD_PASTE];
			data = [pb dataForType:currType];
			pasteList = [NSUnarchiver unarchiveObjectWithData:data];
			[self recreateTies:pasteList];
			[self recreateGliss:pasteList];
			[self recreateTremoloBeam:pasteList];

			newList = [self swallowTies:pasteList];
			[self pasteImages:newList];
			[self setRedrawMeasures:newList];
			[newList removeAllObjects];
			[[SCORE pageView] removeEditRect];
			return;
		}
		typeCount = [types count];
		index = 0;
		while(index < typeCount) {
			currType = [types objectAtIndex:index];
            if ([currType isEqual:NSPasteboardTypePDF]) {
				importImage = [[NWImportGraphic alloc] initWithPasteboard:pb];
				if (importImage) {
					[[controller chooser] locateImportGraphic:importImage];
					done = YES;
					break;
				}
			}
			index++;
		}
		index = 0;
		while (index < typeCount && !done) {
			currType = [types objectAtIndex:index];
			if ([currType isEqual:NoteAbilityPboardType]) {
				[UNDOER setUndoType:ADD_PASTE];
				data = [pb dataForType:currType];
				pasteList = [NSUnarchiver unarchiveObjectWithData:data];
				[self recreateTies:pasteList];
				[self recreateGliss:pasteList];
				[self recreateTremoloBeam:pasteList];

				newList = [self swallowTies:pasteList];
				[self pasteImages:newList];
				[self setRedrawMeasures:newList];
				[newList removeAllObjects];
				break;
			}
            else if ([currType isEqual:@"com.adobe.encapsulated-postscript"]) {
				importImage = [[NWImportGraphic alloc] initWithPasteboard:pb];
				if (importImage) {
					[[controller chooser] locateImportGraphic:importImage];
					break;
				}
			}
            else if ([currType isEqual:NSPasteboardTypeTIFF]) {
				importImage = [[NWImportGraphic alloc] initWithPasteboard:pb];
				if (importImage) {
					[[controller chooser] locateImportGraphic:importImage];
				}
				break;
			}
            else if ([currType isEqual:NSPasteboardTypeRTF] ||[currType isEqual:NSPasteboardTypeRTFD]) {
				importImage = [[NWDimText alloc] initWithPasteboard:pb];
				if (importImage) {
					[[controller chooser] locateImportText:importImage];
				}
				break;
			}
            else if ([currType isEqual:NSPasteboardTypeString]) {
				[[controller guidoConverter] initGuidoFromPasteboard:pb];
				[SCORE flushCache];
				break;
			}
			index++;
		}
	}
    [[SCORE pageView] removeEditRect];
}
/*---------------------------------------*/
/*---------------------------------------*/

/*
	a variant of the pasteImages routine. For fill across and fill down
*/
- (void)pasteImages:(NSMutableArray *)imageList startingAt:(int)sMeasure :(float)newBPos :(int)startStaff
{
    NSEnumerator *enum1;
    float durDistance,pinPos,calcPos;
    int pinMeasure, pinStaffNum, calcMeasure, newStaffNum;
    NWImage *image;
    NWImage *firstImage = [self findFirstNote:imageList];
    if (firstImage) {
        NSMutableArray *mInfoList = [[firstImage score] mInfoList];
        pinMeasure = [firstImage measureNum];
        pinPos = [[mInfoList objectAtIndex:pinMeasure] realBeat:[firstImage beatPos]];
        pinStaffNum = [firstImage saveStaffNum];
        [SCORE clearRecentNotes];
        [self removeTimeSig:imageList];
        enum1 = [imageList objectEnumerator];
        while ((image = [enum1 nextObject])) {
            calcMeasure = sMeasure;
            durDistance = [image pasteOffset];
            if (isAGraceNote([image routineCode]) && [image pointSize] < DEFAULT_PTSIZE) {
                calcPos = [self calcNewPosGrace:&calcMeasure with:newBPos + durDistance];
            }
            else calcPos = [self calcNewPos:&calcMeasure with:newBPos + durDistance];
            newStaffNum = (startStaff + ([image saveStaffNum] - pinStaffNum));
            if (calcMeasure >= 0) [self insertImage:image at:calcMeasure :calcPos on:newStaffNum];
        }
        [self checkLyrics:imageList];
        [self reconnectSlursIn:imageList with:[SCORE recentNotes]];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

/*
	This is the clever pasteImages routine.  First find the first measure and
	durPosition of the first note and rest.  All images will be offset
	from this position (ahead or behind (for non-notes).  The duration after
                     (or before) the start durPosition is calcuated (in duration) and is used to
                     position the new images.
                     */
/*---------------------------------------*/
/*---------------------------------------*/

- (void)pasteImages:(NSMutableArray *)imageList
{
    NSEnumerator *enum1;
    float durDistance,pinPos,calcPos;
    int pinMeasure,pinStaffNum, calcMeasure, newStaffNum;
    NWImage *image;
    int startStaff = [SCORE staffNumber];
    float newBPos = [[[SCORE mInfoList] objectAtIndex:[SCORE cMeasure]]
                realBeat:[SCORE beatCounter]];
    if ([imageList count]) {
        NWImage *firstImage = [self findFirstNote:imageList];
        if (firstImage) {
            NSMutableArray *mInfoList = [[firstImage score] mInfoList]; // should be in the original score
            pinMeasure = [firstImage measureNum];
            pinPos = [[mInfoList objectAtIndex:pinMeasure] realBeat:[firstImage beatPos]];
            pinStaffNum = [firstImage saveStaffNum];
            [SCORE clearRecentNotes];
            [self removeTimeSig:imageList];
            enum1 = [imageList objectEnumerator];
            while ((image = [enum1 nextObject])) {
                calcMeasure = [SCORE cMeasure];
                durDistance = [image pasteOffset];
                if (isANoteWriterImage([image routineCode])) {
                    calcPos = durDistance; // FIX THIS...
                }
                else if (isAGraceNote([image routineCode]) && [image pointSize] < DEFAULT_PTSIZE) {
                    calcPos = [self calcNewPosGrace:&calcMeasure with:newBPos + durDistance];
                }
                else {
                    calcPos = [self calcNewPos:&calcMeasure with:newBPos + durDistance];
                }
                newStaffNum = (startStaff + ([image saveStaffNum] - pinStaffNum));
                if (calcMeasure >= 0) [self insertImage:image at:calcMeasure :calcPos on:newStaffNum];
            }
            [self checkLyrics:imageList];
            [self reconnectSlursIn:imageList with:[SCORE recentNotes]];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)insertImage:(id)image at:(int)calcMeasure :(float)calcPos on:(int)newStaffNum
{
    NSEnumerator *enum1;
    id firstImage, lastImage, cImage;
    id theScore = SCORE;
    id staff;
	Page *page;
	float pastePos, beatPos;
	NSMutableArray *staffList;
	if ([image saveStaffNum] >= 100) {
		page = [[theScore pageList] objectAtIndex:calcMeasure];
		pastePos = [page cursorPos];
		staff = [page currentNWStaff];
		newStaffNum = [staff staffNum];
		beatPos = [theScore getBeatPosFromX:pastePos inMeasure:calcMeasure onPage:page];
		[image setMeasureNum:calcMeasure];
		[image setBeatPos:beatPos + calcPos];
		[image setNAScore:theScore];
		[image setImageID:[theScore nextID]];
		[image setStaffAssoc:staff];
		[image setVoiceNum:([image voiceNum] % [theScore voicesPerStaff]) +
			([[image staffAssoc] gStaffNum] * [theScore voicesPerStaff])];
		if (isASlur([image routineCode])) [self recalcSlur:image inScore:theScore];
		if (isAGraphic([image routineCode])) [self recalcGraphic:image inScore:theScore];
		if (isAnyNote([image routineCode]) || isANoteWriterNote([image routineCode])) {
			[self recalcNoteSafe:image on:staff inScore:theScore];
		}
		else {
			[image adjustToStaff];
			[image adjustToSpine];
		}
		[UNDOER addNextImage:image];
		[[[[theScore voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] addImage:image];		
	}
	else {
		staffList = [[theScore findSystemFromMeasure:calcMeasure] staffList];
		if (newStaffNum >= 100) newStaffNum = 0; // this deals with NoteWriter images
		if (newStaffNum >= 0 && newStaffNum < [staffList count]) {
			staff = [staffList objectAtIndex:newStaffNum];
			[image setMeasureNum:calcMeasure];
			[image setBeatPos:[[[theScore mInfoList] objectAtIndex:calcMeasure]
							beatsFromDuration:calcPos]];
			[image setNAScore:theScore];
			[image setImageID:[theScore nextID]];
			[image setStaffAssoc:staff];
			[image setVoiceNum:([image voiceNum] % [theScore voicesPerStaff]) +
				([[image staffAssoc] gStaffNum] * [theScore voicesPerStaff])];
			if (isASlur([image routineCode])) [self recalcSlur:image inScore:theScore];
			if (isAGraphic([image routineCode])) [self recalcGraphic:image inScore:theScore];
			if (isAnyNote([image routineCode]) || isANoteWriterNote([image routineCode])) {
				[self recalcNoteSafe:image on:staff inScore:theScore];
			}
			else {
				[image adjustToStaff];
				[image adjustToSpine];
			}
			if (isATextImage([image routineCode])) [image adjustNewText];
			if ([image routineCode] == IMPORT_BPF) {
				[image setbpfID:[theScore nextID]];
				[image adjustNewBPF];
			}
			if (isAChord([image routineCode])) {
				enum1 = [[image noteList] objectEnumerator];
				while ((cImage = [enum1 nextObject])) {
					firstImage = [[controller chooser] pasteNote:cImage];
					[UNDOER addNextImage:firstImage];
					if (isAnyGraceNote([cImage routineCode]))
						[theScore insertNewGraceNote:firstImage];
					else {
						[theScore insertNewNote:firstImage];
						lastImage = [[controller chooser] createTiedNotes:firstImage inScore:theScore];
						if ([theScore multiPageDisplay]) [theScore imageToCache:firstImage]; /// includes last changes to image position and size
					}
				}
			}
			else if (isANoteOrNathan([image routineCode])) {
				firstImage = [[controller chooser] pasteNote:image];
				[UNDOER addNextImage:firstImage];
				[theScore insertNewNote:firstImage];
				lastImage = [[controller chooser] createTiedNotes:firstImage inScore:theScore];
				if ([theScore multiPageDisplay]) [theScore imageToCache:firstImage]; /// includes last changes to image position and size
			}
			else if (isAnyGraceNote([image routineCode])) {
				firstImage = [[controller chooser] pasteNote:image];
				[UNDOER addNextImage:firstImage];
				[theScore insertNewGraceNote:firstImage];
				if ([theScore multiPageDisplay]) [theScore imageToCache:firstImage]; /// includes last changes to image position and size
			}
			else if (isARest([image routineCode])) {
				firstImage = [[controller chooser] pasteRest:image];
				[UNDOER addNextImage:firstImage];
				[theScore insertNewRest:firstImage];
				lastImage = [[controller chooser] createOtherRests:firstImage inScore:theScore];
			}
			else {
				[UNDOER addNextImage:image];
				[[[[theScore voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] addImage:image];
			}
		}
	}
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)recalcNoteSafe:(id)note on:(NWStaff *)staff inScore:(id)score
{
    int cClef;
    NSEnumerator *enum1;
    id cNote = nil;
    MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:[note measureNum]];
    int wClef = [mInfo clefOn:[staff gStaffNum] at:[note beatPos]];
    if (isAChord([note routineCode])) {
        enum1 = [[note noteList] objectEnumerator];
        while ((cNote = [enum1 nextObject])) {
            cClef = [mInfo clefOn:[[cNote staffAssoc] gStaffNum] at:[note beatPos]];
            [cNote setSteps:[self calcSteps:[cNote clef] :[cNote steps] :cClef]];
            [cNote setY1FromSteps:[cNote steps]];
            [cNote setClef:cClef];
            [cNote accidentalFromKeyNum];
			[cNote setAccAdjusted:NO];  // remove this in a regular paste...

        }
		[note setAccAdjusted:NO]; // remove this in a regular paste...
        [note recalcChord];
        [note adjustToStaff];
        [note adjustToSpine];
    }
    else {
		[note setAccAdjusted:NO]; // remove this in a regular paste...
        [note setSteps:[self calcSteps:[note clef] :[note steps] :wClef]];
        [note setY1FromSteps:[note steps]];
        [note setClef:wClef];
        [note chooseStemDirection];
        [note setDefaultStem];
        [note accidentalFromKeyNum];
//        [note calcAccidental:kSig];
        [note adjustToStaff];
        [note adjustToSpine];
    }
    if ([note beam]) {
        [[note beam] setNAScore:score];
        if (note == [[[note beam] noteList] lastObject]) {
            if ([[note beam] checkBadBeam]) {
                [[note beam] setDefaultStems];
             }
            else [[note beam] adjustAllStems];
        }
    }
    if ([note tupletImage]) {
        [[note tupletImage] setNAScore:score];
        if (note == [[[note tupletImage] noteList] lastObject]) {
            if ([[note tupletImage] checkBadTuplet]) {
                [[note tupletImage] removeTuplet];
            }
        }
    }
	if ([note tupletImage2]) {
		[[note tupletImage2] setNAScore:score];
		[[note tupletImage2] setIsNested:YES];
	}
	if ([note hasArticulation] && [note articulation]) {
        [[note articulation] setNAScore:score];
        [[note articulation] setNoteAssocNoEffect:note];
    }
    if ([note hasFermata] && [note fermata]) {
        [[note fermata] setNAScore:score];
        [[note fermata] setNoteAssoc:note];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doPasteAndSelect
{	
	NSMutableArray *uList, *eList;
	[self doPaste];
	uList = [[UNDOER undoObject] imageList];
    eList = [controller editList];
	[[SCORE pageView] ungrayNotes];
	[eList removeAllObjects];
	[eList addObjectsFromArray:uList];
	[self removeSmartSlursFromList:eList];
	[[SCORE pageView] graySelectedNotes];
	[[SCORE pageView] display];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)removeSmartSlursFromList:(NSMutableArray *)inList
{
	id image;
	NSMutableArray *removeList = [NSMutableArray arrayWithCapacity:4];
	NSEnumerator *enum1 = [inList objectEnumerator];
	while ((image = [enum1 nextObject])) {
		if ([image routineCode] == SMARTSLUR) {
			[removeList addObject:image];
		}
	}
	if ([removeList count]) {
		[inList removeObjectsInArray:removeList];
	}
	[removeList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doPasteExact
{
    NSInteger typeCount, index;
    NSPasteboard *pb = [NSPasteboard generalPasteboard];
    NSData	*data;
    NSArray *types = [pb types];
    NSMutableArray 	*pasteList;
   	NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
	typeCount = [types count];
	index = 0;
	while (index < typeCount) {
		NSString *currType = [types objectAtIndex:index];
		if ([currType isEqual:NoteAbilityPboardType]) {
			[UNDOER setUndoType:ADD_PASTE];
			data = [pb dataForType:currType];
			pasteList = [NSUnarchiver unarchiveObjectWithData:data];
			[self removeTimeSig:pasteList];
			[self recreateTies:pasteList];
			[self recreateGliss:pasteList];
			[self recreateTremoloBeam:pasteList];			
			[self buildChords:pasteList :newList];
			[self recreateBeams:newList];
			[self recreateTuplets:newList];
			[self exactPasteImages:newList];
			[self setRedrawMeasures:newList];
			break;
		}
		index++;
	}
	[[SCORE pageView] removeEditRect];
	[newList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)extractPartMultFrom:(NSMutableArray *)scoreList to:partScore :(int)oldGNum :(int)nStaves
                                  :oldMInfo at:(float)newSize
{
    NSData *data;
    NSInteger i, j;
    int	mNum;
    int startM = 0;
    int startCount = 0;
    NSMutableArray *imageList;
    NSEnumerator *enum1;
    id image;
    id oldScore = nil;
    NSMutableArray *eList = [controller editList];
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    [SCORE clearEditListAndUpdate];
    for (i = 0; i < [scoreList count]; i++) {
        oldScore = [scoreList objectAtIndex:i];
        [oldScore appendImagesOnMultipleStaves:oldGNum :nStaves :0 :-1.0
        :(int)[[oldScore mInfoList] count] - 1 :[[[oldScore mInfoList] lastObject] numBeats]];
        [self addGlobalTextInScore:oldScore except:oldGNum :nStaves];
        measureArray[i] = startM;
        for (j = startCount; j < [eList count]; j++) {
            image = [eList objectAtIndex:j];
			[image setNAScore:partScore];  
            [image setMeasureNum:[image measureNum] + startM];
            if (isAGraphic([image routineCode]))
                [image setMeasureNum2:[image measureNum2] + startM];
            if (isASlur([image routineCode]))
                [image setMeasureNum3:[image measureNum3] + startM];
            startCount = (int)(j + 1);
        }
        startM += [[oldScore mInfoList] count];
    }
    [controller setActivity:EXTRACTING];
    [UNDOER setUndoType:BUILD_MRESTS];
    [UNDOER emptyRemovedList];
    [UNDOER emptyStructureList];

    [self setDeltaBeats:[controller editList]];
	
//  THIS NEEDS TO BE A DIFFERENT ROUTINE --- SINCE THERE ARE MULITPLE SCORES  

    [self savePasteOffset:[controller editList] inScore:partScore]; // FIX THIS  KEITH !!!!

//	[self scalePointSizesInExtraction:[controller editList] inScore:partScore];
    
    data = [NSArchiver archivedDataWithRootObject:[controller editList]];
    [controller setActivity:EXACT_PASTING];
    imageList = [NSUnarchiver unarchiveObjectWithData:data];
    [self removeTimeSigOnly:imageList];
    [self recreateTies:imageList];			
    [self recreateGliss:imageList];
 	[self recreateTremoloBeam:imageList];
    [self buildChords:imageList :newList];
    /**********  THE ORIGINAL MEASURE NUMS MUST BE RESET HERE *******/
    enum1 = [eList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        mNum = [image measureNum];
        for (j = [scoreList count] - 1; j >= 0; j--) {
            startM = measureArray[j];
            if (mNum >= startM) {               
                [image setMeasureNum:[image measureNum] - startM];
                if (isAGraphic([image routineCode]))
                    [image setMeasureNum2:[image measureNum2] - startM];
                if (isASlur([image routineCode]))
                    [image setMeasureNum3:[image measureNum3] - startM];
                break;
            }
        }
    }
    /**********  THE ORIGINAL SCORES MUST BE RESET HERE *******/
    enum1 = [newList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        mNum = [image measureNum];
        for (j = [scoreList count] - 1; j >= 0; j--) {
            if (mNum >= measureArray[j]) {
                [image setNAScore:[scoreList objectAtIndex:j]];
                break;
            }
        }
    }
    [self recreateBeamsSameScore:newList];
    [self recreateTupletsSameScore:newList];
//    [self changeImageSize:newList by:(newSize / DEFAULT_IMAGESIZE)]; // this assumes a 24 point original...
    [self extractPasteImages:newList inScore:partScore onGNum:0];  // altered from newGNum

// KAH REMOVED THIS vvvvvvvv  TEST THOROUGHTLY vvvvvv
	
//    [self resetBeams:newList];

// KAH REMOVED THIS ^^^^^^^ TEST THOROUGHTLY ^^^^^^
	
    [self resetStaffTypesMultIn:partScore with:scoreList :oldGNum :nStaves];
    [newList removeAllObjects];
    [controller setActivity:NULL_ACTIVITY];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)resetBeams:(NSMutableArray *)imageList
{
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            if ([image isBeamed] && [image isFirstNote]) [[image beam] resetStems];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)extractPartFrom:(id)oldScore to:(id)partScore :(int)oldGNum :(int)nStaves :oldMInfo
                                at:(float)newSize
{
    NSData *data;
    NSMutableArray *imageList;
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    [oldScore collectImagesOnMultipleStaves:oldGNum :nStaves :0 :-1.0
         :(int)[oldMInfo count] - 1 :[[oldMInfo lastObject] numBeats]];
    [self addGlobalTextInScore:oldScore except:oldGNum :nStaves];
    [controller setActivity:EXTRACTING];
    [self setDeltaBeats:[controller editList]];
    [self savePasteOffset:[controller editList] inScore:oldScore];
	
//	[self scalePointSizesInExtraction:[controller editList] inScore:oldScore];
	
    data = [NSArchiver archivedDataWithRootObject:[controller editList]];
    [controller setActivity:EXACT_PASTING];
    [UNDOER setUndoType:BUILD_MRESTS];
    [UNDOER emptyRemovedList];
    [UNDOER emptyStructureList];
    imageList = [NSUnarchiver unarchiveObjectWithData:data];
    [self removeTimeSigOnly:imageList];
    [self recreateTies:imageList];
    [self recreateGliss:imageList];
	[self recreateTremoloBeam:imageList];
    [self buildChords:imageList :newList];
    [self recreateBeams:newList];
    [self recreateTuplets:newList];
//    [self changeImageSize:newList by:(newSize / DEFAULT_IMAGESIZE)];
    [self extractPasteImages:newList inScore:partScore onGNum:0];
	
	// KAH REMOVED THIS vvvvvvvv  TEST THOROUGHTLY vvvvvv
	
	//    [self resetBeams:newList];
	
	// KAH REMOVED THIS ^^^^^^^ TEST THOROUGHTLY ^^^^^^
	
    [self resetStaffTypesIn:partScore with:oldScore :oldGNum :nStaves];
    [newList removeAllObjects];
    [controller setActivity:NULL_ACTIVITY];
}
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void)resetStaffTypesIn:(id)partScore with:(id)oldScore :(int)oldGNum :(int)nStaves
{
    int mNum, type, oldStaff;
    float bPos;
    StaffSwitch *sSwitch;
    NWStaff *staff;
    NSMutableArray *sList;
    NSEnumerator *sEnum;
    register int i;
    id newStaff;
    id system = [oldScore firstSystem];
    while (system != nil) {
        oldStaff = oldGNum;
        for (i = 0; i < nStaves; i++) {
            staff =  [system findStaffObjIfPresentWithGNum:oldStaff];
            if (staff) {
                sList = [staff switchList];
                if (sList) {
                    sEnum = [sList objectEnumerator];
                    while ((sSwitch = [sEnum nextObject])){
                        mNum = [sSwitch switchMNum];
                        bPos = [sSwitch switchBPos];
                        type = [sSwitch switchType];
                        newStaff = [partScore findStaffOfMeasure:mNum :i];  // change to nStaves count
                        if (newStaff) {
                            [newStaff insertTypeChange:type :mNum :bPos];
                            [[newStaff system] checkStaffBreaks];
                        }
                    }
                }
            }
            oldStaff = [oldScore nextGNumArray:oldStaff];
        }
        system = [oldScore nextSystem:system];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void)resetStaffTypesMultIn:(id)partScore with:(id)scoreList :(int)oldGNum :(int)nStaves
{
    int mNum, type, startMNum, oldStaff;
    float bPos;
    ScoreView *oldScore;
    StaffSwitch *sSwitch;
    NWStaff *staff;
    NSMutableArray *sList;
    NSEnumerator *sEnum;
    register int i,j;
    id newStaff;
    id system;
    for (j = 0; j < [scoreList count]; j++) {
        oldScore = [scoreList objectAtIndex:j];
        startMNum = measureArray[j];
        system = [oldScore firstSystem];
        while (system != nil) {
            oldStaff = oldGNum;
            for (i = 0; i < nStaves; i++) {
                staff =  [system findStaffObjIfPresentWithGNum:oldStaff];
                if (staff) {
                    sList = [staff switchList];
                    if (sList) {
                        sEnum = [sList objectEnumerator];
                        while ((sSwitch = [sEnum nextObject])){
                            mNum = [sSwitch switchMNum];
                            bPos = [sSwitch switchBPos];
                            type = [sSwitch switchType];
                            newStaff = [partScore findStaffOfMeasure:mNum+startMNum :i];  
                            if (newStaff) [newStaff insertTypeChange:type :mNum+startMNum :bPos];
                        }
                    }
                }
                oldStaff = [oldScore nextGNumArray:oldStaff];
            }
            system = [oldScore nextSystem:system];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)addGlobalTextInScore:(id)oldScore except:(int)gNum :(int)nStaves
{
    int staffNum;
    id image;
    Measure *aMeasure;
    NSMutableArray *aVoice;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1, *enum2, *enum3;
    enum1 = [[oldScore voices] objectEnumerator];
    while ((aVoice = [enum1 nextObject])) {
        enum2 = [aVoice objectEnumerator];
        while ((aMeasure = [enum2 nextObject])) {
            enum3 = [[aMeasure noteList] objectEnumerator];
            while ((image = [enum3 nextObject])) {
                if ((isATextImage([image routineCode]) && [image isGlobal]) ||
                    ([image routineCode] == IMPORT_GRAPHIC && [image isGlobal])) {
                    staffNum = [[image staffAssoc] gStaffNum];
                    if (staffNum < gNum || staffNum >= gNum + nStaves)
                        [imageList addObject:image];
                }
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)scalePointSizesInExtraction:(NSMutableArray *)imageList inScore:(ScoreView *)partScore;
{
	// NOT SURE HOW TO DO THIS OTHER THAN MAKING A new variable in the NWIMAGE

}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)changeImageSize:(NSMutableArray *)imageList by:(float)mult
{
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator];
	while ((image = [enum1 nextObject])) {
        if ([image isKindOfClass:[NWImage class]]) {
            [image setPointSize:[(NWImage *)image pointSize] * mult];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)buildChords:(NSMutableArray *)oldList :(NSMutableArray *)newList
{
    NWImage *image;
    NSEnumerator *enum1 = [oldList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (!isAnyNote([image routineCode]))[newList addObject:image];
        else {
            if (![self checkForExistingChord:image :newList])
                [newList addObject:image];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (BOOL)checkForExistingChord:(id)image :(NSMutableArray *)newList
{
    register int i;
    id checkImage, newChord;
    int mNum = [image measureNum];
    float bPos = [image beatPos];
    int vNum = [image voiceNum];
    if (isAnyNote([image routineCode])) {
        for (i = 0; i < [newList count]; i++) {
            checkImage = [newList objectAtIndex:i];
            if (isAnyNote([checkImage routineCode])) {
                if (mNum == [checkImage measureNum] &&
                    bPos == [checkImage beatPos] && vNum == [checkImage voiceNum]) {
                    if (isAChord([checkImage routineCode])) {
                        [self addToExistingChord:image :checkImage];
					}
                    else {
                        newChord = [self buildChordFrom:checkImage :image];
                        [newList replaceObjectAtIndex:i withObject:newChord];
                    }
                    return YES;
                }
            }
        }
    }
    return NO;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)addToExistingChord:newImage :oldImage
{
    [newImage setDataFromChord:oldImage];
    [oldImage addNoteToChord:newImage];
	
	
//    [oldImage calcMainNote];  // THESE TWO WERE REMOVED>...
//    [oldImage calcShifts];

	[oldImage setMainNoteSimple]; // THIS WORKS BETTER WITH EXACT PASTE....
	[oldImage checkDirection];  // THIS WORKS BETTER WITH EXACT PASTE....
	
    [newImage setChord:oldImage];

    if ([newImage articulation]) {
        [oldImage addArticulationSoft:[newImage articulation]];
        [newImage removeArticulation];
    }
    if ([newImage fermata]) {
        [oldImage addFermataSoft:[newImage fermata]];
        [newImage removeFermata];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (id)buildChordFrom:oldImage :addImage
{
    id newImage = nil;
    if  (isAGraceNote([oldImage routineCode]) &&
         isAGraceNote([addImage routineCode])) {
        newImage = [[NWGraceChord alloc] init]; // check retain
        [newImage setRoutineCode:GRACECHORD];
    }
    else {
        newImage = [[NWChord alloc] init];	// check retain
        [newImage setRoutineCode:CHORD];
    }
    [newImage copyDataFromImage:oldImage];
    [addImage setDataFromChord:newImage];
    [newImage addNoteToChord:addImage];
    [newImage setImageID:[oldImage imageID]];
	
//    [newImage calcMainNote];
 //   [newImage calcShifts];
	[newImage setMainNoteSimple]; // THIS WORKS BETTER WITH EXACT PASTE....
	[newImage checkDirection];  // THIS WORKS BETTER WITH EXACT PASTE....

    [addImage setChord:newImage];
    [oldImage setChord:newImage];
    if ([addImage articulation]) {
        [newImage addArticulationSoft:[addImage articulation]];
        [addImage removeArticulation];
    }
    if ([addImage fermata]) {
        [newImage addFermataSoft:[addImage fermata]];
        [addImage removeFermata];
    }
    return newImage;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)exactPasteImages:(NSMutableArray *)imageList
{
    NSEnumerator *enum1;
    float durDistance,pinPos,calcPos;
    int pinMeasure,pinStaffNum, calcMeasure, newStaffNum;
    NWImage *image;
    int startStaff = [SCORE staffNumber];
    float newBPos = [[[SCORE mInfoList] objectAtIndex:[SCORE cMeasure]]
                realBeat:[SCORE beatCounter]];
    id firstImage = [self findFirstNote:imageList];
    if (firstImage) {
        NSMutableArray *mInfoList = [[firstImage score] mInfoList];
        pinMeasure = [firstImage measureNum];
        pinPos = [[mInfoList objectAtIndex:pinMeasure] realBeat:[firstImage beatPos]];
        pinStaffNum = [firstImage saveStaffNum];
        enum1 = [imageList objectEnumerator];
        while ((image = [enum1 nextObject])) {
            calcMeasure = [SCORE cMeasure];
            durDistance = [image pasteOffset];
            if (isAGraceNote([image routineCode]) && [image pointSize] < DEFAULT_PTSIZE) {
                calcPos = [self calcNewPosGrace:&calcMeasure with:newBPos + durDistance];
            }
            else calcPos = [self calcNewPos:&calcMeasure with:newBPos + durDistance];
            newStaffNum = (startStaff + ([image saveStaffNum] - pinStaffNum));
           if (calcMeasure >= 0) [self directInsertImage:image at:calcMeasure :calcPos on:newStaffNum inScore:SCORE];
        }
        [self checkLyrics:imageList];
        [self reconnectSlurs:imageList];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void)exactPasteImages:(NSMutableArray *)imageList inScore:(id)whichScore onGNum:(int)gNum
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NWImage *image;
    float durPos;
    while ((image = [enum1 nextObject])) {
        durPos = [[[whichScore mInfoList] objectAtIndex:[image measureNum]] realBeat:[image beatPos]];
        [self directInsertImage:image at:[image measureNum] :durPos on:gNum inScore:whichScore];
    }
    [self checkLyrics:imageList];
#ifdef SMART_SLUR
	[self reconnectSlurs:imageList];
#endif
}
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void)extractPasteImages:(NSMutableArray *)imageList inScore:(id)whichScore onGNum:(int)gNum
{
    id image;
    float durPos;
    int newStaffNum, pinStaffNum;
    id firstImage = [self findFirstNote:imageList];
    if (firstImage) {
        NSEnumerator *enum1 = [imageList objectEnumerator];
        pinStaffNum = [firstImage saveStaffNum];
        while ((image = [enum1 nextObject])) {
            durPos = [[[whichScore mInfoList] objectAtIndex:[image measureNum]]
                            realBeat:[image beatPos]];
            if (isATextImage([image routineCode]) && [image isGlobal]) [image setSaveStaffNum:pinStaffNum];
            if ([image routineCode] == IMPORT_GRAPHIC && [image isGlobal]) [image setSaveStaffNum:pinStaffNum];
            newStaffNum = [whichScore calcNewStaff:[image saveStaffNum] from:pinStaffNum];
            if (newStaffNum != NO_STAFF)
                [self extractInsertImage:image at:[image measureNum] :durPos on:newStaffNum inScore:whichScore];
        }
        [self checkLyrics:imageList];
        [self reconnectSlurs:imageList];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void)extractInsertImage:(id)image at:(int)calcMeasure :(float)calcPos
                               on:(int)newStaffNum inScore:(id)pasteScore
{
    int saveStaff, chordStaff;
    id cImage;
    NWStaff *wStaff;
    NSEnumerator *enum1;
    NSMutableArray *staffList = [[pasteScore findSystemFromMeasure:calcMeasure] staffList];
    if (newStaffNum >= 0 && newStaffNum < [staffList count]) {
        wStaff = [staffList objectAtIndex:newStaffNum];
        [image setMeasureNum:calcMeasure];
        [image setBeatPos:[[[pasteScore mInfoList] objectAtIndex:calcMeasure]
                        beatsFromDuration:calcPos]];
        [image setNAScore:pasteScore];
        if (isAChord([image routineCode])) {
            enum1 = [[image noteList] objectEnumerator];
            while ((cImage = [enum1 nextObject])) {
                [cImage setImageID:[pasteScore nextID]];
            }
        }
        [image setImageID:[pasteScore nextID]];
        saveStaff = [image saveStaffNum];
        if (isAChord([image routineCode])) {
            [image setStaffAssoc:wStaff];
            enum1 = [[image noteList] objectEnumerator];
            while ((cImage = [enum1 nextObject])) {
                chordStaff = [cImage saveStaffNum];
                if (chordStaff != saveStaff) {
                    chordStaff = (chordStaff - saveStaff) + newStaffNum;
                    if (chordStaff >= 0 && chordStaff < [staffList count]) {
                        [cImage setStaffAssoc:[staffList objectAtIndex:chordStaff]];
                    }
                }
            }
        }
        else [image setStaffAssoc:wStaff];
        [image setVoiceNum:([image voiceNum] % [pasteScore voicesPerStaff]) +
            ([[image staffAssoc] gStaffNum] * [pasteScore voicesPerStaff])];
        if (isAnyNote([image routineCode]))
            [self extractNote:image on:wStaff inScore:pasteScore];
        if (isAnyRest([image routineCode]))
            [self extractRest:image  inScore:pasteScore];
        if (isAGraphic([image routineCode])) [self recalcGraphic:image inScore:pasteScore];
        if (isASlur([image routineCode])) [self recalcSlur:image inScore:pasteScore];
        [image adjustToStaff];
        [image adjustToSpine];
        if (isATextImage([image routineCode])) {
			[image attachToScore:pasteScore];
            if ([image steps] > STEPS_ABOVE) [image setSteps:STEPS_ABOVE];
            else if ([image steps] < STEPS_BELOW) [image setSteps:STEPS_BELOW];
            [image adjustNewText];			
        }
		if ([image routineCode] == IMPORT_BPF) {
			[image attachToScore:pasteScore];			
			[image adjustNewBPF];			
		}
		[[[[pasteScore voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] addAnyImage:image];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)extractNote:(id)note on:(NWStaff *)staff inScore:(id)score
{
    if (isAChord([note routineCode])) {
        [note adjustToStaff];
        [note adjustToSpine];
		[note recalcChordInExtract]; 

    }
    else {
        [note adjustToStaff];
        [note adjustToSpine];
    }
    if ([note beam]) {
        [[note beam] setNAScore:score];
        if (note == [[[note beam] noteList] lastObject]) {
            if ([[note beam] checkBadBeam]) {
                [[note beam] setDefaultStems];
             }
			else [[note beam] clipAllStems];     // added 22/06/03
        }
    }
    if ([note tupletImage]) {
        [[note tupletImage] setNAScore:score];
        if (note == [[[note tupletImage] noteList] lastObject]) {
            if ([[note tupletImage] checkBadTuplet]) {
                [[note tupletImage] removeTuplet];
            }
        }
    }
    if ([note hasArticulation] && [note articulation]) {
        [[note articulation] setNAScore:score];
        [[note articulation] setNoteAssocNoEffect:note];
    }
    if ([note hasFermata] && [note fermata]) {
        [[note fermata] setNAScore:score];
        [[note fermata] setNoteAssoc:note];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)extractRest:(NWRest *)rest inScore:(id)score
{
    [rest adjustToStaff];
    [rest adjustToSpine];
    if ([rest beam]) {
        [[rest beam] setNAScore:score];
        if (rest == [[[rest beam] noteList] lastObject]) {
            if ([[rest beam] checkBadBeam]) {
                [[rest beam] setDefaultStems];
            }
            //else [[rest beam] adjustAllStems];
        }
    }
    if ([rest tupletImage]) {
        [[rest tupletImage] setNAScore:score];
        if (rest == [[[rest tupletImage] noteList] lastObject]) {
            if ([[rest tupletImage] checkBadTuplet]) {
                [[rest tupletImage] removeTuplet];
            }
        }
    }
    if ([rest hasFermata] && [rest fermata]) {
        [[rest fermata] setNAScore:score];
        [[rest fermata] setNoteAssoc:rest];
    }

}
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void)directInsertImage:(id)image at:(int)calcMeasure :(float)calcPos
                              on:(int)newStaffNum inScore:(id)pasteScore
{
    int saveStaff, chordStaff;
    NWStaff *wStaff;
    id cImage;
    NSEnumerator *enum1;
    NSMutableArray *staffList = [[pasteScore findSystemFromMeasure:calcMeasure] staffList];
    if (newStaffNum >= 0 && newStaffNum < [staffList count]) {
        wStaff = [staffList objectAtIndex:newStaffNum];
        [image setMeasureNum:calcMeasure];
        [image setBeatPos:[[[pasteScore mInfoList] objectAtIndex:calcMeasure]
                        beatsFromDuration:calcPos]];
        [image setNAScore:pasteScore];
        if (isAChord([image routineCode])) {
            enum1 = [[image noteList] objectEnumerator];
            while ((cImage = [enum1 nextObject])) {
                [cImage setImageID:[pasteScore nextID]];
            }
        }
        [image setImageID:[pasteScore nextID]];
        saveStaff = [image saveStaffNum];
        if (isAChord([image routineCode])) {
            [image setStaffAssoc:wStaff];
            enum1 = [[image noteList] objectEnumerator];
            while ((cImage = [enum1 nextObject])) {
                chordStaff = [cImage saveStaffNum];
                if (chordStaff != saveStaff) {
                    chordStaff = (chordStaff - saveStaff) + newStaffNum;
                    if (chordStaff >= 0 && chordStaff < [staffList count]) {
                        [cImage setStaffAssoc:[staffList objectAtIndex:chordStaff]];
                    }
                }
            }
        }
        else [image setStaffAssoc:wStaff];
        [image setVoiceNum:([image voiceNum] % [pasteScore voicesPerStaff]) +
            ([[image staffAssoc] gStaffNum] * [pasteScore voicesPerStaff])];
        if (isAnyNote([image routineCode]) || isANoteWriterNote([image routineCode]))
            [self recalcNote:image on:wStaff inScore:pasteScore];
        if (isAnyRest([image routineCode])) [self recalcRest:image inScore:pasteScore];
        if (isAGraphic([image routineCode])) [self recalcGraphic:image inScore:pasteScore];
        if (isASlur([image routineCode])) [self recalcSlur:image inScore:pasteScore];
        [image adjustToStaff];
        [image adjustToSpine];
        if (isATextImage([image routineCode])) {
//            if ([image steps] > STEPS_ABOVE) [image setSteps:STEPS_ABOVE];
//            else if ([image steps] < STEPS_BELOW) [image setSteps:STEPS_BELOW];
            [image adjustNewText];
        }
		if ([image routineCode] == IMPORT_BPF) {
			[image setbpfID:[pasteScore nextID]];
			[image adjustNewBPF];
		}
        [[[[pasteScore voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] addAnyImage:image];
        [[pasteScore undoer] addNextImage:image];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)directInsert:(id)image at:(int)calcMeasure :(float)calcPos
                         on:(int)newStaffNum inScore:(id)pasteScore
{
    int saveStaff, chordStaff;
    id cImage;
    NWStaff *wStaff;
    NSEnumerator *enum1;
    NSMutableArray *staffList = [[pasteScore findSystemFromMeasure:calcMeasure] staffList];
    if (newStaffNum >= 0 && newStaffNum < [staffList count]) {
        wStaff = [staffList objectAtIndex:newStaffNum];
        [image setMeasureNum:calcMeasure];
        [image setBeatPos:[[[pasteScore mInfoList] objectAtIndex:calcMeasure]
                        beatsFromDuration:calcPos]];
        [image setNAScore:pasteScore];
        if (isAChord([image routineCode])) {
            enum1 = [[image noteList] objectEnumerator];
            while ((cImage = [enum1 nextObject])) {
                [cImage setImageID:[pasteScore nextID]];
            }
        }
        [image setImageID:[pasteScore nextID]];
        saveStaff = [image saveStaffNum];
        if (isAChord([image routineCode])) {
            [image setStaffAssoc:wStaff];
            enum1 = [[image noteList] objectEnumerator];
            while ((cImage = [enum1 nextObject])) {
                chordStaff = [cImage saveStaffNum];
                if (chordStaff != saveStaff) {
                    chordStaff = (chordStaff - saveStaff) + newStaffNum;
                    if (chordStaff >= 0 && chordStaff < [staffList count]) {
                        [cImage setStaffAssoc:[staffList objectAtIndex:chordStaff]];
                    }
                }
            }
        }
        else [image setStaffAssoc:wStaff];
        [image setVoiceNum:([image voiceNum] % [pasteScore voicesPerStaff]) +
            ([[image staffAssoc] gStaffNum] * [pasteScore voicesPerStaff])];
        if (isAnyNote([image routineCode]) || isANoteWriterNote([image routineCode]))
            [self recalcNote:image on:wStaff inScore:pasteScore];
        if (isAnyRest([image routineCode])) [self recalcRest:image inScore:pasteScore];
        if (isASlur([image routineCode])) [self recalcSlur:image inScore:pasteScore];
        if (isAGraphic([image routineCode])) [self recalcGraphic:image  inScore:pasteScore];
        [image adjustToStaff];
        [image adjustToSpine];
        if (isATextImage([image routineCode])) [image adjustNewText];
		if ([image routineCode] == IMPORT_BPF) {
			[image setbpfID:[pasteScore nextID]];
			[image adjustNewBPF];
		}
        [[[[pasteScore voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] addAnyImage:image];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (int)calcSteps:(int)oldClef :(int)oldSteps :(int)newClef
{
    int totalSteps;
    if (oldClef == 0) oldClef = TREBLECLEF;
    if (newClef == 0) newClef = TREBLECLEF;
    totalSteps = getBaseValue(oldClef) + oldSteps;
    return (totalSteps - getBaseValue(newClef));
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)recalcNote:(id)note on:(NWStaff *)staff inScore:(id)score
{
    int cClef, cKSig;
    NSEnumerator *enum1;
    id cNote = nil;
    MeasureInfo *mInfo = [[score mInfoList] objectAtIndex:[note measureNum]];
    int wClef = [mInfo clefOn:[staff gStaffNum] at:[note beatPos]];
    int kSig = [mInfo keySigOn:[staff gStaffNum]];
    if (isAChord([note routineCode])) {
        enum1 = [[note noteList] objectEnumerator];
       while ((cNote = [enum1 nextObject])) {
            cClef = [mInfo clefOn:[[cNote staffAssoc] gStaffNum] at:[note beatPos]];
            cKSig = [mInfo keySigOn:[[cNote staffAssoc] gStaffNum]];
            [cNote setSteps:[self calcSteps:[cNote clef] :[cNote steps] :cClef]];
            [cNote setY1FromSteps:[cNote steps]];
            [cNote setClef:cClef];
			[cNote accidentalFromKeyNum];
			[cNote calcAccidental:cKSig];
        }
//		[note recalcChord];	// I AM NOT SURE THIS IS EVER NEEDED IN AN EXACT PASTE...
		[note recalcChordInPaste];  // THIS SHOULD NOT FLIP BEAM
        [note adjustToStaff];
        [note adjustToSpine];
    }
    else {
        [note setSteps:[self calcSteps:[note clef] :[note steps] :wClef]];
        [note setY1FromSteps:[note steps]];  // also sets y2....
        [note setClef:wClef];
        [note accidentalFromKeyNum];
        [note calcAccidental:kSig];
        [note adjustToStaff];
        [note adjustToSpine];
    }
    if ([note beam]) {
        [[note beam] setNAScore:score];
        if (note == [[[note beam] noteList] lastObject]) {
            if ([[note beam] checkBadBeam]) {
                [[note beam] setDefaultStems];
             }
			else [[note beam] clipAllStems];     // added 22/06/03
			
        }
    }
    if ([note tupletImage]) {
        [[note tupletImage] setNAScore:score];
        if (note == [[[note tupletImage] noteList] lastObject]) {
            if ([[note tupletImage] checkBadTuplet]) {
                [[note tupletImage] removeTuplet];
             }
        }
    }
	if ([note tupletImage2]) {
		[[note tupletImage2] setNAScore:score];
		[[note tupletImage2] setIsNested:YES];
	}
    if ([note hasArticulation] && [note articulation]) {
        [[note articulation] setNAScore:score];
        [[note articulation] setNoteAssocNoEffect:note];
    }
    if ([note hasFermata] && [note fermata]) {
        [[note fermata] setNAScore:score];
        [[note fermata] setNoteAssoc:note];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)adjustNestedTuplets:(NSMutableArray *)pasteList
 {
	id image;
	NSEnumerator *enum1 = [pasteList objectEnumerator];
	while ((image = [enum1 nextObject])) {
		if ([image routineCode] == TUPLET) {
			[image adjustForNestedTuplets];
		}
	}
 }
/*---------------------------------------*/
/*---------------------------------------*/

- (void)checkFullMeasureRest:(NWRest *)rest inScore:(ScoreView *)score
{
	MeasureInfo *mInfo;
	if ([rest beatPos] == 0.0 && [rest noteDuration] > 1.0) {
		if([rest measureNum] < [[score mInfoList] count]) {
			mInfo = [[score mInfoList] objectAtIndex:[rest measureNum]];
			if ([rest noteDuration] == [mInfo fullMeasureDur]) {
				[rest setRoutineCode:WHOLEREST];
				[rest setDotted:0];
			}
		}
	}
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)recalcRest:(NWRest *)rest inScore:(id)score
{
    [rest adjustToStaff];
    [rest adjustToSpine];
    [rest chooseStemDirection];
    [rest setDefaultStem];
	[self checkFullMeasureRest:rest inScore:score];
    if ([rest beam]) {
        [[rest beam] setNAScore:score];
        if (rest == [[[rest beam] noteList] lastObject]) {
            if ([[rest beam] checkBadBeam]) {
                [[rest beam] setDefaultStems];
            }
            else [[rest beam] adjustAllStems];
        }
    }
    if ([rest tupletImage]) {
        [[rest tupletImage] setNAScore:score];
        if (rest == [[[rest tupletImage] noteList] lastObject]) {
            if ([[rest tupletImage] checkBadTuplet]) {
                [[rest tupletImage] removeTuplet];
            }
        }
    }
	if ([rest tupletImage2]) {
		[[rest tupletImage2] setNAScore:score];
		[[rest tupletImage2] setIsNested:YES];
		// SHOULD ALSO CHECK FOR BAD ONE
	}
    if ([rest hasFermata] && [rest fermata]) {
        [[rest fermata] setNAScore:score];
        [[rest fermata] setNoteAssoc:rest];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)removeTimeSig:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NSMutableArray *array = [NSMutableArray arrayWithCapacity:2];
    id image;   
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == TIMESIG) {
            [array addObject:image];
        }
        else if (isAMoveableClef([image routineCode])) {
            [array addObject:image];
        }
    }
    if ([array count]) [imageList removeObjectsInArray:array];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)removeTimeSigOnly:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NSMutableArray *array = [NSMutableArray arrayWithCapacity:2];
    id image;    
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == TIMESIG) {
            [array addObject:image];
        }
    }
    if ([array count]) [imageList removeObjectsInArray:array];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (float)countDurFrom:(int)sMeas :(float)startBeat to:endImage inScore:(ScoreView *)theScore
{
    return [self calcDurFrom:sMeas :startBeat to:[endImage measureNum]
                                          :[endImage beatPos] inScore:theScore];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (float)calcDurFrom:(int)sMeas :(float)sBeat to:(int)eMeas :(float)eBeat inScore:(ScoreView *)theScore
{
    register int i;
    float addDur = 0.0;
    NSMutableArray *mInfo = [theScore mInfoList];
	if( sMeas >= [mInfo count] || eMeas >= [mInfo count]) return 0.0;
    if (eMeas >= 0) {
        if (sMeas == eMeas) {
            return [[mInfo objectAtIndex:sMeas] realBeat:eBeat - sBeat];
        }
        else if (eMeas > sMeas) {
            addDur = [[mInfo objectAtIndex:sMeas] fullMeasureDur] -
            [[mInfo objectAtIndex:sMeas] realBeat:sBeat];
            for (i = sMeas + 1; i < eMeas; i++) {
                addDur += [[mInfo objectAtIndex:i] fullMeasureDur];
            }
            addDur += [[mInfo objectAtIndex:eMeas] realBeat:eBeat];
            return addDur;
        }
        else {
            addDur = -[[mInfo objectAtIndex:sMeas] realBeat:sBeat];  // THIS WAS NEEDED...
            for (i = sMeas - 1; i > eMeas; i--) {
                addDur -= [[mInfo objectAtIndex:i] fullMeasureDur];
            }
            addDur -= [[mInfo objectAtIndex:eMeas] fullMeasureDur];
			addDur += [[mInfo objectAtIndex:eMeas] realBeat:eBeat];
            return addDur;
        }
    }
    else return 0.0;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (float)calcXPositionStartingAt:(int *)mNum :(float)bPos with:(float)beatDistance inScore:(ScoreView *)theScore
{
	MSpine *spine;
    NSMutableArray *mInfo = [theScore mInfoList];
	int maxMeasure = (int)[mInfo count] - 1;
	float remainingDur = beatDistance;
	float fullDur = [[mInfo objectAtIndex:*mNum] fullMeasureDur];
	float startDur  = [[mInfo objectAtIndex:*mNum] realBeat:bPos];	
	if ((startDur + beatDistance) <= fullDur) {
 		spine = [theScore spineFromMeasure:*mNum];
		return [spine getBeatPos:[[mInfo objectAtIndex:*mNum] beatsFromDuration:(startDur + beatDistance)]];
	}
	else {
		remainingDur -= (fullDur - startDur);
		if (*mNum < maxMeasure) *mNum = *mNum + 1;
		fullDur = [[mInfo objectAtIndex:*mNum] fullMeasureDur];
		while (remainingDur > fullDur) {
			remainingDur -= fullDur;
			if (*mNum < maxMeasure) *mNum = *mNum + 1;
			fullDur = [[mInfo objectAtIndex:*mNum] fullMeasureDur];
		}
	}
	spine = [theScore spineFromMeasure:*mNum];
	return [spine getBeatPos:[[mInfo objectAtIndex:*mNum] beatsFromDuration:remainingDur]];
}
/*---------------------------------------*/
/*---------------------------------------*/

/* same as abovebut able to extend beyond the last measure */
- (float)calcExDurFrom:(int)sMeas :(float)sBeat to:(int)eMeas :(float)eBeat inScore:(ScoreView *)theScore
{
    register int i;
    float addDur;
    NSMutableArray *mInfo = [theScore mInfoList];
    int lastM = (int)[mInfo count] - 1;
    if (eMeas >= 0) {
        if (sMeas == eMeas) {
            if (sMeas > lastM) return [[mInfo objectAtIndex:lastM] realBeat:eBeat - sBeat];
            else return [[mInfo objectAtIndex:sMeas] realBeat:eBeat - sBeat];
        }
        else if (eMeas > sMeas) {
            if (sMeas > lastM)
                addDur = [[mInfo objectAtIndex:lastM] fullMeasureDur] - [[mInfo objectAtIndex:lastM] realBeat:sBeat];
            else addDur = [[mInfo objectAtIndex:sMeas] fullMeasureDur] - [[mInfo objectAtIndex:sMeas] realBeat:sBeat];
            for (i = sMeas + 1; i < eMeas; i++) {
                if (i > lastM) addDur += [[mInfo objectAtIndex:lastM] fullMeasureDur];
                else addDur += [[mInfo objectAtIndex:i] fullMeasureDur];
            }
            if (eMeas > lastM) addDur += [[mInfo objectAtIndex:lastM] realBeat:eBeat];
            else addDur += [[mInfo objectAtIndex:eMeas] realBeat:eBeat];
            return addDur;
        }
        else {
            addDur = -sBeat;
            for (i = sMeas - 1; i > eMeas; i--) {
                if (i > lastM) addDur -= [[mInfo objectAtIndex:lastM] fullMeasureDur];
                else addDur -= [[mInfo objectAtIndex:i] fullMeasureDur];
            }
            if (eMeas > lastM) addDur -= [[mInfo objectAtIndex:lastM] fullMeasureDur] - [[mInfo objectAtIndex:lastM] realBeat:eBeat];
            else addDur -= [[mInfo objectAtIndex:eMeas] fullMeasureDur] - [[mInfo objectAtIndex:eMeas] realBeat:eBeat];
            return addDur;
        }
    }
    else return 0.0;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (float)calcNewPos:(int *)stMeasure with:(float)addDist
{
    id page;
    float maxDur = [[[SCORE mInfoList] objectAtIndex:*stMeasure] fullMeasureDur];
    if (addDist < MIN_BEAT) {
        while (addDist < MIN_BEAT && *stMeasure >= 0) {
            *stMeasure = *stMeasure - 1;
            if (*stMeasure < 0) {
				*stMeasure = 0;
				return 0.0;
			}
            maxDur = [[[SCORE mInfoList] objectAtIndex:*stMeasure] fullMeasureDur];
            addDist += maxDur;
        }
        return addDist;
    }
    else {
        while (addDist >= maxDur) {
            *stMeasure = *stMeasure + 1;
            addDist -= maxDur;
            page = [SCORE findPageOfMeasure:*stMeasure];
            maxDur = [[[SCORE mInfoList] objectAtIndex:*stMeasure] fullMeasureDur];
        }
        return addDist;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (float)calcNewPosApprox:(int *)stMeasure with:(float)addDist
{
    id page;
    float maxDur = [[[SCORE mInfoList] objectAtIndex:*stMeasure] fullMeasureDur];
	addDist = (float)iRound(addDist);
    if (addDist < MIN_BEAT) {
        while (addDist < MIN_BEAT && *stMeasure >= 0) {
            *stMeasure = *stMeasure - 1;
            if (*stMeasure < 0) {
				*stMeasure = 0;
				return 0.0;
			}
            maxDur = [[[SCORE mInfoList] objectAtIndex:*stMeasure] fullMeasureDur];
            addDist += maxDur;
        }
		return addDist;
    }
    else {
        while (addDist >= maxDur) {
            *stMeasure = *stMeasure + 1;
            addDist -= maxDur;
            page = [SCORE findPageOfMeasure:*stMeasure];
            maxDur = [[[SCORE mInfoList] objectAtIndex:*stMeasure] fullMeasureDur];
        }
        return addDist;
    }
}

/*---------------------------------------*/
/*---------------------------------------*/

- (float)calcNewPosGrace:(int *)stMeasure with:(float)addDist
{
	float minNeg = -0.95;
    id page;
    float maxDur = [[[SCORE mInfoList] objectAtIndex:*stMeasure] fullMeasureDur];
    if (addDist < minNeg) {
        while (addDist < minNeg && *stMeasure >= 0) {
            *stMeasure = *stMeasure - 1;
            if (*stMeasure < 0) {
				*stMeasure = 0;
				return 0.0;
			}
            maxDur = [[[SCORE mInfoList] objectAtIndex:*stMeasure] fullMeasureDur];
            addDist += maxDur;
        }
        return addDist;
    }
    else {
        while (addDist >= maxDur + minNeg) {
            *stMeasure = *stMeasure + 1;
            addDist -= maxDur;
            page = [SCORE findPageOfMeasure:*stMeasure];
            maxDur = [[[SCORE mInfoList] objectAtIndex:*stMeasure] fullMeasureDur];
        }
        return addDist;
    }
}

/*---------------------------------------*/
/*---------------------------------------*/

- (id)findFirstNote:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NWImage *image;
    NWImage *saveImage = nil;
	if ([imageList count]) {
		while ((image = [enum1 nextObject])) {
			if (isANoteOrRest([image routineCode])) {
				if (!saveImage) {
					saveImage = image;
				}
				else {
					if ([self checkNotePositions:saveImage :image]) {
						saveImage = image;
					}
				}
			}
		}
		if (saveImage) return saveImage;
		else return [imageList objectAtIndex:0];
	}
	else return nil;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (BOOL)checkNotePositions:(id)savedNote :(id)checkNote
{
	if ([savedNote staffAssoc] != [checkNote staffAssoc]) return NO;
	if ([savedNote saveStaffNum] != -1 && ([savedNote saveStaffNum] != [checkNote saveStaffNum])) return NO;
    if ([checkNote measureNum] > [savedNote measureNum]) return NO;
    if (([checkNote measureNum] == [savedNote measureNum]) && ([checkNote beatPos] < [savedNote beatPos])) 
        return YES;
    if ([checkNote measureNum] < [savedNote measureNum]) return YES;
    return NO;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)recreateTies:(NSMutableArray *)imageList
{
    register int i,j;
    id image1, image2;
    if ([imageList count] > 1) {
        for (i = 0; i < [imageList count]-1; i++) {
            image1 = [imageList objectAtIndex:i];
            if (isAnyNote([image1 routineCode])) {
                if([image1 tiedToID] != NO_IMAGE) {
                    for (j = i + 1; j < [imageList count]; j++) {
                        image2 = [imageList objectAtIndex:j];
                        if ([image2 imageID] == [image1 tiedToID]) {
                            [image1 setTiedTo:image2];
                            [image2 setTiedFrom:image1];
                            [image1 setStartsTie:YES];
                            [image2 setEndsTie:YES];
                            break;
                        }
                    }
                }
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)recreateBeams:(NSMutableArray *)imageList
{
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    if ([imageList count] > 1) {
        while ((image = [enum1 nextObject])) {	//altered - was up to count - 1 
             if (isAnyNoteOrRest([image routineCode])) {
                if ([image isFirstNote] && [image beam]) {
                    if (![[image beam] rebuildNoteListFrom:imageList]) {
						[image setBeam:nil];
						[image setIsBeamed:NO];
						[image setIsFirstNote:NO];					}
                }
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)recreateTuplets:(NSMutableArray *)imageList
{
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    if ([imageList count] > 1) {
        while ((image = [enum1 nextObject])) {	//altered - was up to count - 1 
            if (isAnyNoteOrRest([image routineCode])) {
                if ([image drawsTuplet] && [image tupletImage]) {
                    if (![[image tupletImage] rebuildNoteListFrom:imageList]) {
						NSLog(@"bad tuplet in measure %d on voice %d\n", [image measureNum] + 1,[image voiceNum] + 1 );
					}
                }
				if ([image drawsTuplet2] && [image tupletImage2]) {
                    if (![[image tupletImage2] rebuildNoteListFrom:imageList]) {
						NSLog(@"bad tuplet in measure %d on voice %d\n", [image measureNum] + 1,[image voiceNum] + 1 );
					}
                }
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

// The incoming data should be used to create a nested tuplet....
// The existing tuplet should be adjusted 

- (void)forceNestedTupletData:(TupletData *)tupletData on:(NSMutableArray *)noteList
{
	NWTuplet *theImage;
	NSEnumerator *enum1;
	ScoreView *score = SCORE;
	int tupletValue = [tupletData tupletValue];
	int inTimeOf = [tupletData inTimeOf];
	int pos = [tupletData aboveOrBelow];
	int hasBracket = [tupletData hasBracket];
	int hasRatio = [tupletData hasRatio];
	//	float dy1 = [tupletData dy1];
	//	float dy2 = [tupletData dy2];
	id note;
	if ([noteList count] > 1 && tupletValue != 1) {
		theImage = [[NWTuplet alloc] init];
		[theImage setRoutineCode:TUPLET];
		[theImage setPointSize :[(NWNote *)[noteList objectAtIndex:0] pointSize]];
		[theImage setStartNote:[noteList objectAtIndex:0]];
		[theImage setEndNote:[noteList lastObject]];
		[theImage setNAScore:score];
		[theImage setImageID:[score nextID]];
		enum1 = [noteList objectEnumerator];
		while ((note = [enum1 nextObject])) {
			[note setTupletImage2:theImage];
			[note setTuplet2:tupletValue];
			[note setInTimeOf2:inTimeOf];
			[theImage insertNoteInList:note];
		}
		[theImage setTupletValues:tupletValue :inTimeOf];
		if (hasBracket == SHOW_YES) [theImage setHasBracket:YES];
		else if (hasBracket == SHOW_NO) [theImage setHasBracket:NO];
		if (hasRatio == SHOW_YES) [theImage setShowRatio:YES];
		else if (hasRatio == SHOW_NO) [theImage setShowRatio:NO];
		if (pos == BRACKET_IS_ABOVE) [theImage setTupletDirection:UP];
		else if (pos == BRACKET_IS_BELOW) [theImage setTupletDirection:DOWN];
		note = [noteList objectAtIndex:0];
		[theImage setVoiceNum:[note voiceNum]];
		[theImage setMeasureNum:[note measureNum]];
		[theImage setBeatPos:[note beatPos]];
		[theImage setStaffAssoc:[note staffAssoc]];
		[theImage setIsNested:YES];
		[note setDrawsTuplet2:YES];
		if ([note tupletImage]) [[note tupletImage] adjustForNestedTuplets];
	}
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)forceTupletData:(TupletData *)tupletData on:(NSMutableArray *)noteList
{
	NWTuplet *theImage, *prevTuplet;
	NSEnumerator *enum1;
	ScoreView *score = SCORE;
	int tupletValue = [tupletData tupletValue];
	int inTimeOf = [tupletData inTimeOf];
	int pos = [tupletData aboveOrBelow];
	int hasBracket = [tupletData hasBracket];
	int hasRatio = [tupletData hasRatio];
//	float dy1 = [tupletData dy1];
//	float dy2 = [tupletData dy2];
	id note;
	
//	if ([noteList count] > 1 && tupletValue != 1) {
        if ([noteList count] > 1) {
		theImage = [[NWTuplet alloc] init];
		[theImage setRoutineCode:TUPLET];
		[theImage setPointSize :[(NWNote *)[noteList objectAtIndex:0] pointSize]];
		if ([[noteList objectAtIndex:0] chord]) [theImage setStartNote:[[noteList objectAtIndex:0] chord]];
		else [theImage setStartNote:[noteList objectAtIndex:0]];
		if ([[noteList lastObject] chord]) [theImage setEndNote:[[noteList lastObject] chord]];
		else [theImage setEndNote:[noteList lastObject]];
		[theImage setNAScore:score];
		[theImage setImageID:[score nextID]];
		enum1 = [noteList objectEnumerator];
		while ((note = [enum1 nextObject])) {
			if ([note tupletImage] && [note drawsTuplet]) {
				prevTuplet = [note tupletImage];
				[prevTuplet removeTuplet];
			}
			if ([note chord]) {
				[[note chord] setTupletImage:theImage];
				[theImage insertNoteInList:[note chord]];
			}
			else {
				[note setTupletImage:theImage];
				[theImage insertNoteInList:note];
			}
		}
		[theImage calcTupletValue];  // just for defaults...
		[theImage setTupletValues:tupletValue :inTimeOf];
		if (hasBracket == SHOW_YES) [theImage setHasBracket:YES];
		else if (hasBracket == SHOW_NO) [theImage setHasBracket:NO];
		if (hasRatio == SHOW_YES) [theImage setShowRatio:YES];
		else if (hasRatio == SHOW_NO) [theImage setShowRatio:NO];
        if (pos == BRACKET_IS_ABOVE) {
            [theImage setTupletDirection:UP];
            [theImage setForceDirection:UP];
        }
		else if (pos == BRACKET_IS_BELOW)
        {
            [theImage setTupletDirection:DOWN];
            [theImage setForceDirection:DOWN];
        }
		note = [noteList objectAtIndex:0];
		if ([note chord]) note = [note chord];
		[theImage setVoiceNum:[note voiceNum]];
		[theImage setMeasureNum:[note measureNum]];
		[theImage setBeatPos:[note beatPos]];
		[theImage setStaffAssoc:[note staffAssoc]];
		[note setDrawsTuplet:YES];
	}
}
/*---------------------------------------*/
/*---------------------------------------*/

/* needed for part extraction check only the original score */
/*---------------------------------------*/
/*---------------------------------------*/

- (void)recreateBeamsSameScore:(NSMutableArray *)imageList
{
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    if ([imageList count] > 1) {
        while ((image = [enum1 nextObject])) {	//altered - was up to count - 1 
            if (isAnyNoteOrRest([image routineCode])) {
                if ([image isFirstNote] && [image beam]) {
                    if (![[image beam] rebuildNoteListFrom:imageList inScore:[image score]]) {
						[image setBeam:nil];
						[image setIsBeamed:NO];
						[image setIsFirstNote:NO];
					}
                }
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

/* needed for part extraction check only the original score */
/*---------------------------------------*/
/*---------------------------------------*/

- (void)recreateTupletsSameScore:(NSMutableArray *)imageList
{
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    if ([imageList count] > 1) {
        while ((image = [enum1 nextObject])) {	//altered - was up to count - 1 
            if (isAnyNoteOrRest([image routineCode])) {
                if ([image drawsTuplet] && [image tupletImage]) {
                    [[image tupletImage] rebuildNoteListFrom:imageList inScore:[image score]];
                }
            }
        }
    }
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)addArticulations:(int)which :(int)pos :(int)distance
{
    id artic, image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_ADDARTIC];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
         if (isAnyNote([image routineCode])) {
             if ([image chord]) [UNDOER saveCopyNoStaffAssoc:[image chord]];
//            if ([image chord]) [UNDOER saveCopy:[image chord]];
//             if ([image chord]) [UNDOER saveChord:[image chord]];
            else [UNDOER saveCopy:image];
            artic = [[controller chooser] whichImage:which + ART_ACCENT :NO :[(NWNote *)image pointSize]];
            [artic setRelativePos:pos];
            [artic setStepsFrom:distance];
            [artic setNoteAssoc:image];
            [image addArticulationImage:artic];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)removeArticulations
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_REMOVEARTIC];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            if ([image chord]) {
                [UNDOER saveCopy:[image chord]];
                [[image chord] freeArticulation];
                [[image chord] setRelDuration:NEW_DEF_RELDUR];
                [(NWNote *)[image chord] setNoteVelocity:DEF_VEL];
            }
            else {
                [UNDOER saveCopy:image];
                [image freeArticulation];
                [image setRelDuration:DEF_RELDUR];
                [(NWNote *)image setNoteVelocity:DEF_VEL];
            }
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)changeArticulations:(int)pos :(int)distance
{
    id articImage, image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_CHANGEARTIC];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            if ([image chord]) articImage = [image chord];
            else articImage = image;
            if ([articImage articulation]) {
                [UNDOER saveCopy:[articImage articulation]];
                [[articImage articulation] setRelativePos:pos];
                [[articImage articulation] setStepsFrom:distance];
            }
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)shiftArticulations:(int)direction
{
    id articImage, image;
    int distance;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_CHANGEARTIC];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            if ([image chord]) articImage = [image chord];
            else articImage = image;
            if ([articImage articulation]) {
                distance = [[articImage articulation] stepsFrom];
                [UNDOER saveCopy:[articImage articulation]];
                distance += direction;
                if (distance < 0) distance = 0;
                [[articImage articulation] setStepsFrom:distance];
            }
        }
        else if (isAnArticulation([image routineCode])) {
            distance = [image stepsFrom];
            [UNDOER saveCopy:image];
            distance += direction;
            if (distance < 0) distance = 0;
            [image setStepsFrom:distance];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/********************************/
- (void)alterGraphics:(int)method :(NSColor *)lineGray :(NSColor *)fillGray
                            :(NSColor *)textGray
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_CHANGEGRAPHICS];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        [UNDOER saveCopy:image];
        [self setGraphics:image :method :lineGray :fillGray :textGray];
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)setGraphics:(id)image :(int)method :(NSColor *)lGray :(NSColor *)fGray :(NSColor *)tGray
{
    if (isADrawGraphic([image routineCode])) {
        [image setFillMethod:method];
        [image setLineColor:lGray];
        [image setFillColor:fGray];
    }
    else if ([image routineCode] == CURVE) [image setLineColor:lGray];
    else if (isATextImage([image routineCode]))
        [image setTextFillColor:tGray];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)alterLines:(int)lType :(int)dashedType
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_CHANGELINES];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
         [UNDOER saveCopy:image];
        if ([image routineCode] == LINE || [image routineCode] == LINEHOR) {
            [image setTheLineType:lType];
            [image setIsDottedLine:dashedType];
        }
        else if ([image routineCode] == CURVE || [image routineCode] == FREEGRAPHIC || [image routineCode] == EXTENDED_PEDAL) {
            [image setIsDottedLine:dashedType];
        }
        else if ([image routineCode] == RECTANGLE || [image routineCode] == OVAL) {
            [image setIsDottedLine:dashedType];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)alterLineWidth:(float)lWidth
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_LINEWIDTH];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isADrawGraphic([image routineCode])) {
            [UNDOER saveCopy:image];
            [(NWGraphics *)image setLineWidth:lWidth];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)changeLyrics:newFont
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_LYRICFONT];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == LYRICS) {
            [UNDOER saveFont:image];
            [image setLyricFont:newFont];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)linkLyrics
{
    register int i;
    NSMutableArray *origList = [[controller editList] mutableCopy];
    NSRect editRect;
    int numRects = [[SCORE pageView] numRects];
    [self setEraseRect:origList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_LINKLYRICS];
    [UNDOER emptyCopyList];
    if (numRects == 1) [self doSingleLink];
    else {
        for (i = 0; i < numRects; i++) {
            editRect = [[SCORE pageView] editRectAt:i];
            [SCORE findImageFromRect:editRect];
            [self doSingleLink];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:origList];
    [origList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doSingleLink
{
    register int i,j;
    id firstImage;
    NSMutableArray *imageList = [controller editList];
    if ([imageList count] > 1) {
        for (i = 0; i < [imageList count] - 1; i++) {
            firstImage = [imageList objectAtIndex:i];
            if (isALyric([firstImage routineCode])) {
                [UNDOER saveCopy:firstImage];
                for (j = i + 1; j < [imageList count]; j++) {
                    if ([[imageList objectAtIndex:j] routineCode] == LYRICS) {
                        [UNDOER saveCopy:[imageList objectAtIndex:j]];
                        [firstImage setHasDash:YES];
                        [firstImage setDashTo:[imageList objectAtIndex:j]];
                        break;
                    }
                }
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)unlinkLyrics
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_UNLINKLYRICS];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == LYRICS) {
            [UNDOER saveCopy:image];
            [image setHasDash:NO];
            [image setDashTo:nil];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)extendUnderscore
{
    register int i, j;
    id image, nImage;
    NSMutableArray *imageList = [controller editList];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_EXTENDLYRICS];
    [UNDOER emptyCopyList];
    if ([imageList count] > 1) {
        for (i = 0; i < [imageList count] - 1; i++) {
            image = [imageList objectAtIndex:i];
            if ([image routineCode] == LYRICS) {
                [UNDOER saveCopy:image];
                for (j = i + 1; j < [imageList count]; j++) {
                    nImage = [imageList objectAtIndex:j];
                    if (isAnyNote([nImage routineCode])) {
                        [UNDOER saveCopy:nImage];
                        [image setUnderscoreTo:nImage];
                        [image setHasUnderscore:YES];
                        break;
                    }
                }
            }
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)removeUnderscoreFromLyrics
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_UNEXTENDLYRICS];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == LYRICS) {
            [UNDOER saveCopy:image];
            [image setHasUnderscore:NO];
            [image setUnderscoreTo:nil];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editForceSharpFlat
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_FORCEACC];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            if ([image accidental] != NATURAL &&
                [image accidental] != NOACC) {
                [UNDOER addNextImage:image];
                [image setAccForce:YES];
                [image setAccOn:YES];
            }
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doForceAccidental
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_FORCEACC];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER addNextImage:image];
            [image setAccForce:YES];
            [image calcAccidental:[[[SCORE mInfoList] objectAtIndex:[image measureNum]]
                                keySigOn:[[image staffAssoc] gStaffNum]]];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doUnforceAccidental
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_UNFORCEACC];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER addNextImage:image];
            [image setAccForce:NO];
            [image calcAccidental:[[[SCORE mInfoList] objectAtIndex:[image measureNum]]
                                keySigOn:[[image staffAssoc] gStaffNum]]];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doShowAccidental
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:SHOW_ACCIDENTAL];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER saveCopy:image];
            if ([image accidental] == NOACC)
                [image setAccidental:[image getKeySigAccidental]];
            [image setAccForce:YES];
            [image setAccOn:YES];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doHideAccidental
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:SHOW_ACCIDENTAL];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER saveCopy:image];
            [image setAccForce:NO];
            [image setAccOn:NO];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doShift:(float)distance :(int)clear :(int)which
{
    if (distance != 0.0) {
        if (which == ALL_NOTES) {
            if (clear && distance < 0.0) {
                [UNDOER setUndoType:NO_UNDO];
                [self clearShiftWithAll:distance];
            }
            [self collectAllImagesBeginning:[SCORE cMeasure]  :[SCORE beatCounter]];
            [self shiftAllImages:[controller editList] by:distance];
        }
        else {
            if (clear) {
                [self clearShiftWithSelected:distance];
            }
            else {
                [self shiftAllImages:[controller editList] by:distance];
            }
        }
        [SCORE clearCache];
        [SCORE flushCache];
    }
    [[SCORE pageView] removeEditRect];
    /***********/
//    [UNDOER clearUndo];
    /***********/
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)clearShiftWithSelected:(float)distance
{
    int sVoice, eVoice, eMeas, sMeas;
    float sBeat, eBeat;
    NSMutableArray *newList = [[controller editList] mutableCopy];
    float deltaDur = [self calcPasteOverDimension:newList :&sVoice :&eVoice];
    id firstImage = [self findFirstNote:newList];
    if (firstImage) {
        eMeas = sMeas = [firstImage measureNum];
        sBeat = [[[SCORE mInfoList] objectAtIndex:sMeas]
                    realBeat:[firstImage beatPos]];
        sBeat = [self calcNewPos:&sMeas with:sBeat + distance];
        if (sMeas < 0 ) {
            sMeas = 0; sBeat = 0.0;
        }
        eMeas = sMeas;
        eBeat = [self calcNewPos:&eMeas with:sBeat + deltaDur];
        if (eMeas < 0 ) {
            eMeas = 0; eBeat = 0.0;
        }
        sBeat = [[[SCORE mInfoList] objectAtIndex:sMeas]
                    beatsFromDuration:sBeat];
        eBeat = [[[SCORE mInfoList] objectAtIndex:eMeas]
                    beatsFromDuration:eBeat] - PASTEOVER_FIX;
        [UNDOER setUndoType:NO_UNDO];
        [self deleteFrom:sMeas :sBeat to:eMeas :eBeat except:newList];
        [self shiftAllImages:newList by:distance];
    }
    [newList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)clearShiftWithAll:(float)distance
{
    int eMeas, sMeas;
    float sBeat, eBeat;
    int maxVoice = (int)[[SCORE voices] count] - 1;
    eMeas = sMeas = [SCORE cMeasure];
    sBeat = [[[SCORE mInfoList] objectAtIndex:sMeas]
                realBeat:[SCORE beatCounter]];
    eBeat = [self calcNewPos:&eMeas with:sBeat + distance];
    if (eMeas < 0 ) {
        eMeas = 0; eBeat = 0.0;
    }
    sBeat = [[[SCORE mInfoList] objectAtIndex:sMeas]
                beatsFromDuration:sBeat] - PASTEOVER_FIX;
    eBeat = [[[SCORE mInfoList] objectAtIndex:eMeas]
                beatsFromDuration:eBeat];
    [UNDOER setUndoType:NO_UNDO];
    [self deleteFrom:0 :sMeas :sBeat to:maxVoice :eMeas :eBeat];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)switchVoice:(int)stemDir
{
    int vNum;
    int vPerStaff = [SCORE voicesPerStaff];
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:SWITCH_VOICE];
    [UNDOER emptyCopyList];
    [UNDOER saveList:imageList];
    while ((image = [enum1 nextObject])) {
        vNum = (([image voiceNum] / vPerStaff) * vPerStaff) + stemDir;
        if (!isTextOrLyric([image routineCode])) {
            [self doSwitchTo:vNum :stemDir with:image inScore:SCORE];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doSwitchTo:(int)vNum :(int)stemDir with:(id )image inScore:(id)score
{
    if (isAnyNote([image routineCode])) {
        if ([image chord]) image = [image chord];
    }
    [[[[score voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] softRemoveImage:image];
    [image setVoiceNum:vNum];
    [[[[score voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] addAnyImageIfAbsent:image];
    if (isAnyNoteOrRest([image routineCode])) {
        [image setForceDirection:[self calcForce:stemDir]];
        [image chooseStemDirection];
        if (isAChord([image routineCode])) [image repositionChord];
        else [image adjustStem];
    }
}
/*******************************/
- (int)calcForce:(int)stemDir
{
    switch (stemDir) {
        case 1: return UP;
        case 2: return DOWN;
        default: return BOTH;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doChangeStaff
{
    id image;
    System *oldSystem;
    System *newSystem = [SCORE currentSystem];
    NWStaff *staff = [SCORE currentStaff];
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:CHANGE_STAFF];
    [UNDOER emptyCopyList];
    [UNDOER saveList:imageList];
    while ((image = [enum1 nextObject])) {
        oldSystem = [SCORE findSystemFromMeasure:[image measureNum]];
        if (oldSystem == newSystem) {
            [self change:image toStaff:staff];
        }
    }
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)change:(id)image toStaff:(NWStaff *)newStaff
{
    [image setStaffAssoc:newStaff];
    [image countSteps];
    if (isAGraphic([image routineCode])) [image countSteps2];
    if (isASlur([image routineCode])) [image countSteps3];
    [image adjustToStaff];
    if (isAnyNote([image routineCode])) {
        [image newKeyNote];
        [image adjustStem];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doChangeVoice
{
    int vNum = [SCORE cVoice];
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:SWITCH_VOICE];
    [UNDOER emptyCopyList];
    [UNDOER saveList:imageList];
    while ((image = [enum1 nextObject])) {
        if (!isTextOrLyric([image routineCode])) {
            [self doSwitchTo:vNum :vNum % [SCORE voicesPerStaff]
                                             with:image inScore:SCORE];
        }
    }
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doBuildGraceChord
{
    int vNum = 0;
    int mNum = 0;
    float bPos = 0.0;
    Measure *measure = nil;
    id firstImage = nil;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    id image;
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:BUILD_CHORD];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAGraceNote([image routineCode])) {
            [UNDOER saveCopy:image];
            [[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] reversibleRemoveImage:image];
            if (!measure) {
                measure = [[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]];
                bPos = [image beatPos];
                vNum = [image voiceNum];
                mNum = [image measureNum];
                firstImage = [measure addGraceNoteOrChord:image :nil];
            }
            else {
                [image setBeatPos:bPos];
                [image setVoiceNum:vNum];
                [image setMeasureNum:mNum];
                [measure addGraceNoteOrChord:image :firstImage];
            }
        }
    }
    if (firstImage) [UNDOER saveChord:firstImage];
    [self setRedrawMeasures:imageList];
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)doBuildChord
{
    int vNum = 0;
    int mNum = 0;
    float bPos = 0.0;
    Measure *measure = nil;
    id firstImage = nil;
    System *system = nil;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    id image;
    [[SCORE pageView] removeEditRect];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:BUILD_CHORD];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isANote([image routineCode])) {
            [UNDOER saveCopy:image];
            [[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] reversibleRemoveImage:image];
            if (!measure) {
                measure = [[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]];
                system = [SCORE findSystemFromMeasure:[image measureNum]];
                bPos = [image beatPos];
                vNum = [image voiceNum];
                mNum = [image measureNum];
                firstImage = [measure buildNewChord:image :nil];
            }
            else if ([SCORE findSystemFromMeasure:[image measureNum]] == system) {
                [image setBeatPos:bPos];
                [image setVoiceNum:vNum];
                [image setMeasureNum:mNum];
                [measure buildNewChord:image :firstImage];
            }
        }
    }
    if (firstImage) [UNDOER saveChord:firstImage];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editAddDot
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:ADD_DOT];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            [UNDOER addNextImage:image];
            [image addDot];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editRemoveDot
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:REMOVE_DOT];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            [UNDOER addNextImage:image];
            [image removeDot];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)changeRhythmTo:(int)newRhythm
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:CHANGE_RHYTHM];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            [UNDOER saveCopy:image];
            [image setRhythm:newRhythm];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doHalfRhythm
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_HALF_RHYTHM];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            [UNDOER saveCopy:image];
			[self quickUnbeam:image];
            [image halveDuration];
		}
    }
	[self beamOnBeatUsing:imageList inScore:SCORE];
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doDoubleRhythm
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_DOUBLE_RHYTHM];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            [UNDOER saveCopy:image];
			[self quickUnbeam:image];
            [image doubleDuration];
        }
    }
	[self beamOnBeatUsing:imageList inScore:SCORE];
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)quickUnbeam:(id)image
{
	NWBeam *theBeam;
	if ([image isBeamed]) {
		theBeam = [image beam];
		[theBeam removeBeam];
		[theBeam softRemoveSubBeams];
	}
	if ([image chord]) {
		[[image chord] recalcStem];
		[[image chord] recalcChord];
	}
	else [image recalcStem];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)changeNoteheadTo:(int)newHead
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:CHANGE_NOTEHEAD];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER saveCopy:image];
            [image setHeadType:newHead];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editRemoveTuplet
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:REMOVE_TUPLET];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isANoteOrNathan([image routineCode])) {
            [UNDOER saveCopy:image];
            [image removeTuplet];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doShiftAccidental:(int)leftOrRight
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:SHIFT_ACCIDENTAL];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER saveCopy:image];
            [image shiftAcc:leftOrRight];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doShiftDot:(int)whichDir
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:SHIFT_DOT];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
         if (isAnyNote([image routineCode])) {
            if ([image dotted]) {
                [UNDOER saveCopy:image];
                [image shiftDotPos:whichDir];
            }
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doChangeSpacing:(int)whichStaves :(int)whichSystems :(float)distance
{
    float sLine = [[SCORE findStaffOfMeasure:[SCORE cMeasure] :[SCORE staffNumber]] staffLine];
    distance *= sLine;
    switch (whichStaves) {
        case CS_THIS_STAFF: [self changeThisStaff:whichSystems :distance]; break;
        case CS_STAVES_BELOW: [self changeBelowThisStaff:whichSystems :distance];
            break;
        case CS_ALL_STAVES: [self changeAllStaves:whichSystems :distance]; break;
        case CS_BELOW_SYSTEM: [self changeBelowSystem:whichSystems :distance];
            break;
        case CS_ALL_STAVES_AND_SYSTEM: [self changeStavesAndSystem:whichSystems
                                                                                       :distance]; break;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)changeThisStaff:(int)whichSystems :(float)distance
{
    NSEnumerator *enum1, *enum2;
    Page *page;
    System *system;
    int gNum = [SCORE gStaffNumber];
    switch (whichSystems) {
        case CS_THIS_SYSTEM:
            system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
            [system setSpaceAfter:gNum to:distance];
            [system recalcImages];
            [system updateSystem];
            [system recalcMeasureRects];
            break;
        case CS_THIS_PAGE:
            page = [SCORE findPageOfMeasure:[SCORE cMeasure]];
            enum1 = [[page systemList] objectEnumerator];
            while ((system = [enum1 nextObject])) {
                [system setSpaceAfter:gNum to:distance];
                [system recalcImages];
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
        case CS_THIS_DOCUMENT:
            enum1 = [[SCORE pageList] objectEnumerator];
            while ((page = [enum1 nextObject])) {
                enum2 = [[page systemList] objectEnumerator];
                while ((system = [enum2 nextObject]))  {
                    [system setSpaceAfter:gNum to:distance];
                    [system recalcImages];
                }
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)changeBelowThisStaff:(int)whichSystems :(float)distance
{
    NSEnumerator *enum1, *enum2;
    Page *page;
    System *system;
    int gNum = [SCORE gStaffNumber];
    switch (whichSystems) {
        case CS_THIS_SYSTEM:
            system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
            [system setSpaceBelow:gNum to:distance];
            [system recalcImages];
            [system updateSystem];
            [system recalcMeasureRects];
            break;
        case CS_THIS_PAGE:
            page = [SCORE findPageOfMeasure:[SCORE cMeasure]];
            enum1 = [[page systemList] objectEnumerator];
            while ((system = [enum1 nextObject])) {
                [system setSpaceBelow:gNum to:distance];
                [system recalcImages];
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
        case CS_THIS_DOCUMENT:
            enum1 = [[SCORE pageList] objectEnumerator];
            while ((page = [enum1 nextObject])) {
                enum2 = [[page systemList] objectEnumerator];
                while ((system = [enum2 nextObject])) {
                    [system setSpaceBelow:gNum to:distance];
                    [system recalcImages];
                }
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
    }
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)changeAllStaves:(int)whichSystems :(float)distance
{
    register int i, gNum;
    Page *page;
    System *system;
    NSEnumerator *enum1, *enum2;
    NSMutableArray *stList;
    switch (whichSystems) {
        case CS_THIS_SYSTEM:
            system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
            stList = [system staffList];
            for (i = 0; i < [stList count] - 1; i++) {
                gNum = [[stList objectAtIndex:i] gStaffNum];
                [system setSpaceAfter:gNum to:distance];
            }
                [system recalcImages];
            [system updateSystem];
            [system recalcMeasureRects];
            break;
        case CS_THIS_PAGE:
            page = [SCORE findPageOfMeasure:[SCORE cMeasure]];
            enum1 = [[page systemList] objectEnumerator];
            while ((system = [enum1 nextObject])) {
                stList = [system staffList];
                for (i = 0; i < [stList count] - 1; i++) {
                    gNum = [[stList objectAtIndex:i] gStaffNum];
                    [system setSpaceAfter:gNum to:distance];
                }
                [system recalcImages];
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
        case CS_THIS_DOCUMENT:
            enum1 = [[SCORE pageList] objectEnumerator];
            while ((page = [enum1 nextObject])) {
                enum2 = [[page systemList] objectEnumerator];
                while ((system = [enum2 nextObject])) {
                    stList = [system staffList];
                     for (i = 0; i < [stList count] - 1; i++) {
                        gNum = [[stList objectAtIndex:i] gStaffNum];
                        [system setSpaceAfter:gNum to:distance];
                    }
                    [system recalcImages];
                }
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)changeBelowSystem:(int)whichSystems :(float)distance
{
    NSInteger i, j;
    NSMutableArray *pList, *sList;
    System *system;
    Page *page;
    NSEnumerator *enum1;
    NSInteger sysNum;
    switch (whichSystems) {
        case CS_THIS_SYSTEM:
            system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
            page = [SCORE findPageOfSystem:system];
            sysNum = [[page systemList] indexOfObject:system];
            if (sysNum != NSNotFound) {
                [page setSpaceAfterSystem:(int)sysNum :distance];
            }
                break;
        case CS_THIS_PAGE:
            page = [SCORE findPageOfMeasure:[SCORE cMeasure]];
            sList = [page systemList];
            for (i = 0; i < [sList count] - 1; i++) {
                [page setSpaceNoDraw:(int)i :distance];
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
        case CS_THIS_DOCUMENT:
            pList = [SCORE pageList];
            enum1 = [pList objectEnumerator];
            while ((page = [enum1 nextObject])) {
                sList = [page systemList];
                for (j = 0; j < [sList count] - 1; j++) {
                    [page setSpaceNoDraw:(int)j :distance];
                }
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)changeStavesAndSystem:(int)whichSystems :(float)distance
{
    int i, gNum;
    System *system;
    Page *page;
    NSMutableArray *sList;
    NSInteger sysNum;
    NSEnumerator *enum1, *enum2;
    switch (whichSystems) {
        case CS_THIS_SYSTEM:
            system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
            page = [SCORE findPageOfSystem:system];
            sysNum = [[page systemList] indexOfObject:system];
            sList = [system staffList];
            for (i = 0; i < [sList count] - 1; i++) {
                gNum = [[sList objectAtIndex:i] gStaffNum];
                [system setSpaceAfter:gNum to:distance];
            }
            [system recalcImages];
            [system updateSystem];
            [page setSpaceAfterSystem:(int)sysNum :distance];
            break;
        case CS_THIS_PAGE:
            system = [SCORE findSystemFromMeasure:[SCORE cMeasure]];
            page = [SCORE findPageOfMeasure:[SCORE cMeasure]];
            enum1 = [[page systemList] objectEnumerator];
            while ((system = [enum1 nextObject])) {
                sList = [system staffList];
                for (i = 0; i < [[system staffList] count] - 1; i++) {
                    gNum = [[[system staffList] objectAtIndex:i] gStaffNum];
                    [system setSpaceAfter:gNum to:distance];
                }
                [system recalcImages];
                [page setSpaceNoDrawWith:system :distance];
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
        case CS_THIS_DOCUMENT:
            enum1 = [[SCORE pageList] objectEnumerator];
            while ((page = [enum1 nextObject])) {
                enum2 = [[page systemList] objectEnumerator];
                while ((system = [enum2 nextObject])) {
                    sList = [system staffList];
                    for (i = 0; i < [sList count] - 1; i++) {
                        gNum = [[sList objectAtIndex:i] gStaffNum];
                        [system setSpaceAfter:gNum to:distance];
                    }
                    [system recalcImages];
                    [page setSpaceNoDrawWith:system :distance];	
                }
            }
            [SCORE clearCache];
            [SCORE flushCache];
            break;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doAddSlash
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:ADD_SLASH];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER addNextImage:image];
            [image setHasSlash:YES];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doRemoveSlash;
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:REMOVE_SLASH];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER addNextImage:image];
            [image setHasSlash:NO];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*******************************/
- (void)addTrem:(int)tremType
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:ADD_TREMOLO];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER saveCopy:image];
            [image calcTremoloFrom:tremType+1];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*******************************/
- (void)adjustTrem:(int)whichDir
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:ADJUST_TREMOLO];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            if ([image tremolo]) {
                [UNDOER saveCopy:image];
                [image adjustTremoloOffset:whichDir];
            }
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*******************************/
- (void)forceTrem:(int)tremType
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:FORCE_TREMOLO];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER saveCopy:image];
            [image setTremolo:tremType+1];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)removeTrem
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:FORCE_TREMOLO];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER saveCopy:image];
            [image setTremolo:NO_TREM];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editBuildMRests
{
    int startM, endM, startStaff,endStaff, gNum;
    id staff;
	System *sys;
    NSMutableArray *staffList;
    NSEnumerator *enum1;
    if ([SCORE editMode] == SECOND_CLICK) {	// this has been altered now - is this safe???
        [UNDOER setUndoType:BUILD_MRESTS];
        [UNDOER emptyRemovedList];
        [UNDOER emptyStructureList];
        startStaff = [[SCORE pageView] startStaffNum];
        endStaff = [[SCORE pageView] endStaffNum];
        startM = [[SCORE pageView] startMNum];
        endM = [[SCORE pageView] endMNum];
		sys = [SCORE findSystemFromMeasure:startM];
        staffList = [sys staffList];
        enum1 = [staffList objectEnumerator];
        while ((staff = [enum1 nextObject])) {
            gNum = [staff gStaffNum];
            if ([SCORE isValidStaff :gNum :startStaff :endStaff])
                [self compressMRest:startM :endM in:SCORE :gNum];

        }
		[FORMATTER singleFormatSystem:sys]; 
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:[controller editList]];
    [SCORE setEditMode:NULL_MODE];
    [[SCORE cPageView] setNeedsDisplay:YES];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)compressMRest:(int)fMeasure :(int)lMeasure in:(id)whichScore :(int)gNum
{
    register int i, j;
    int sNum, eNum, sKeySig, eKeySig;
    System *sSystem, *lSystem;
    NSMutableArray *mInfoList;
    if (lMeasure - fMeasure > 0) {
        mInfoList = [whichScore mInfoList];
        eNum = fMeasure;
        sNum = fMeasure;
        sKeySig = [[mInfoList objectAtIndex:fMeasure] keySigOn:gNum];
        eKeySig = sKeySig;
        sSystem = [whichScore findSystemFromMeasure:fMeasure];
        for (i = fMeasure; i <= lMeasure; i++) {
            for (j = gNum; j < gNum + [whichScore voicesPerStaff]; j++) {
                [[[[whichScore voices] objectAtIndex:j] objectAtIndex:i] removeAllRests];
            }
            eKeySig = [[mInfoList objectAtIndex:i] keySigOn:gNum];
            lSystem = [whichScore findSystemFromMeasure:i];
            BOOL displayNextKey = NO;
            if (i == fMeasure) displayNextKey = NO;
            else displayNextKey = [[mInfoList objectAtIndex:i] displayTimeSig];
            if (sSystem != lSystem || sKeySig != eKeySig || displayNextKey) {                 
                if (eNum == sNum) [self buildWholeRest:sNum :whichScore :gNum];
                else if (eNum - sNum > 0) {
                    [self buildMRest:sNum :eNum :whichScore :sSystem :gNum];
                }
                sNum = i;
                sKeySig = eKeySig;
                sSystem = lSystem;
            }
            eNum = i;
        }
        if (eNum == sNum) [self buildWholeRest:sNum :whichScore :gNum];
        else if (eNum - sNum > 0) [self buildMRest:sNum :eNum :whichScore :sSystem :gNum];
    }
}
#define MIN_DISTANCE 4.0
/*---------------------------------------*/
/*---------------------------------------*/

- (void)buildMRest:(int)sNum :(int)eNum :(id)whichScore :(System *)system :(int)gNum
{
    float x1, x2, y1, bPos2;
    register int i;
    id mRestObj;
    NWStaff *staff = nil;
	MSpine *spine1;
    MSpine *spine2 = nil;
    staff = [system findStaffObjIfPresentWithGNum:gNum];
    spine2 = [whichScore spineFromMeasure:eNum];
	int totaMeasures = eNum - sNum + 1;
	for (i = sNum; i <= eNum; ++i) {
		spine1 = [whichScore spineFromMeasure:i];
		[spine1 stretchBeatsFrom:MIN_DISTANCE];
		[spine1 setCompressionFactor:totaMeasures];
		[spine1 removeSpineButtonsOnly]; 	
	}
    bPos2 = ((float)[spine2 numBeats] - 0.75);
    if (staff) {
        y1 = [staff midLine];
        x1 = [whichScore getXPosFromBeatPos:1.0 inMeasure:sNum];
        x2 = [whichScore getXPosFromBeatPos:bPos2 inMeasure:eNum];
        for (i = sNum; i < eNum; i++) {
            [self makeNoBarlineAt:i :whichScore];
        }
        mRestObj = [[controller chooser] buildMRestInScore:whichScore :x1 :y1 :x2 :y1
			:(eNum - sNum + 1) :[staff pointSize] :1.0 :bPos2 :sNum :eNum];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editExpandMeasureRests:(NSMutableArray *)eList
{
    NSEnumerator *enum1 = [eList objectEnumerator]; 
	[self setEraseRect:eList inScore:SCORE]; 
    [SCORE undrawCursor];
	id image;
	if ([eList count] == 0) [self expandMRestStarting:[SCORE cMeasure]];
	else {
		while ((image = [enum1 nextObject])) {
			if ([image routineCode] == MREST) {
				[self expandMRestUsing:image];
				[[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] removeImage:image];			
			}
		}
	}
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:eList];
    [SCORE drawCursor];	
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)expandMRestStarting:(int)mNum
{
	MSpine *spine1 = [SCORE spineFromMeasure:mNum];
	System *sys1 = [SCORE existingSystemFromMeasure:mNum];
	System *sys2 = sys1;
	int cFactor = [spine1 compressionFactor];
	int remFactor = cFactor;
	[self removeMRestsInMeasureNum:mNum];
	if (remFactor > 0 ) {
		while (remFactor == [spine1 compressionFactor] && sys1 == sys2) {
			[spine1 setCompressionFactor:0];
			[spine1 stretchBeatsFrom:[spine1 defaultIndentDistance]]; 
			[spine1 reinstateSpineButtonsOnly];
			[self reInstateBarlineAt:mNum :SCORE];
			mNum++;
			sys2 = [SCORE existingSystemFromMeasure:mNum];
			spine1 = [SCORE spineFromMeasure:mNum];
		}
		[FORMATTER singleFormatSystem:sys1];
    }

}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)removeMRestsInMeasureNum:(int)mNum
{
    NSMutableArray *aVoice;
    NSEnumerator *enum1, *enum2;
	id image;
    enum1 = [[SCORE voices] objectEnumerator];
    while ((aVoice = [enum1 nextObject])) {
		enum2 = [[[aVoice objectAtIndex:mNum] noteList] objectEnumerator];
		while ((image = [enum2 nextObject])) {
			if ([image routineCode] == MREST) 
				[[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] removeImage:image];			
		}
	}
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)expandMRestUsing:(NWGraphics *)mRest
{
   int sMeas = [mRest measureNum];
   int eMeas = [mRest measureNum2];
   int i;
 	MSpine *spine1;
	for (i = sMeas; i <= eMeas; ++i) {
		spine1 = [[mRest score] spineFromMeasure:i];
		if ([spine1 compressionFactor] > 0) {
			[spine1 setCompressionFactor:0];
			[spine1 stretchBeatsFrom:[spine1 defaultIndentDistance]];  // FIX THIS --- KAH.....
			[spine1 reinstateSpineButtonsOnly]; 
			[self reInstateBarlineAt:i :SCORE];
		}
	}
	[FORMATTER singleFormatSystem:[[mRest score] findSystemFromMeasure:sMeas]];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)stretchMeasureRests:(int)mNum1 :(int)mNum2
{
    NSMutableArray *aVoice;
    NSEnumerator *enum1, *enum2;
	id image;
    enum1 = [[SCORE voices] objectEnumerator];
    while ((aVoice = [enum1 nextObject])) {
		enum2 = [[[aVoice objectAtIndex:mNum1] noteList] objectEnumerator];
		while ((image = [enum2 nextObject])) {
			if ([image routineCode] == MREST) {
				[image setMeasureNum2: mNum2];
				[image setBeatPos2:[[[SCORE mInfoList] objectAtIndex:mNum2] numBeats] - 1.0];
				[image setX2FromBeatPos];
            }
        }
    }
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)buildWholeRest:(int)mNum :(id)whichScore :(int)gNum
{
    [[controller chooser] insertWholeRest:mNum :gNum :gNum *
                    [whichScore voicesPerStaff] :[[[whichScore mInfoList] objectAtIndex:mNum]
                        fullMeasureDur] :0.0 inScore:whichScore];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)makeNoBarlineAt:(int)mNum :(id)whichScore
{
    NSMutableArray *barlineList;
    id bLine;
	MSpine *spine;
    NSEnumerator *enum1;
    if (mNum >= 0) {
		spine = [whichScore spineFromMeasure:mNum];
        barlineList = [[spine barline] barlineList];
        enum1 = [barlineList objectEnumerator];
        while ((bLine = [enum1 nextObject])) {
            if ([bLine routineCode] != NOBARLINE) {
                [UNDOER addStructure:bLine];
                [bLine savePrevBarline];
                [bLine setRoutineCode:NOBARLINE];
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)reInstateBarlineAt:(int)mNum :(id)whichScore
{
    NSMutableArray *barlineList;
    id bLine;
	MSpine *spine;
    NSEnumerator *enum1;
    if (mNum >= 0) {
		spine = [whichScore spineFromMeasure:mNum];
        barlineList = [[spine barline] barlineList];
        enum1 = [barlineList objectEnumerator];
        while ((bLine = [enum1 nextObject])) {
            if ([bLine routineCode] == NOBARLINE) {
                [bLine setFromPrevType];
             }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)arrowMove:(int)whichArrow
{
    id image;
    NSMutableArray *eList = [controller editList];
    NSEnumerator *enum1; 
    [SCORE undrawCursor];
    if ([eList count] && whichArrow != KEYARROW_NONE) {
        [self cleanEditList];
        [self setEraseRect:eList inScore:SCORE];
        enum1 = [eList objectEnumerator];
        while ((image = [enum1 nextObject])) {
			if ([image routineCode] == SMARTSLUR || [image routineCode] == EXTENDEDSLUR) [image setSelectedCP:0];
            else if (isAnyNote([image routineCode]))
                [image setSelectedCP:SELECT_FIRST];
            else [image selectAllCP];
        }
        [UNDOER setUndoType:MOVE_IMAGE];
        [UNDOER copyEditList:eList];
        enum1 = [eList objectEnumerator];
        while ((image = [enum1 nextObject])) {
           [self adjustImage:image byArrow:whichArrow];
        }
        [self adjustMovedImages:eList];
    }
    if ([eList count] && isAnyNote([[eList objectAtIndex:0] routineCode])) 
        [[controller chooser] setQKSteps:[[eList objectAtIndex:0] steps]];
    [[SCORE pageView] removeEditRect];
    [SCORE drawCursor];
}
/*---------------------------------------*/

/*---------------------------------------*/

- (void)adjustImage:(id )theImage byArrow:(int)whichArrow
{
    NSPoint newPos;
    NSPoint offPos = {0.0, 0.0};
    float increment =  ([controller gridOn] ? [[theImage staffAssoc] staffSpace]
                                            : ONE_PIXEL);
    switch (whichArrow) {
        case KEYARROW_UP: offPos.y = increment; break;
        case KEYARROW_DOWN: offPos.y = -increment; break;
        case KEYARROW_LEFT: offPos.x = -increment; break;
        case KEYARROW_RIGHT: offPos.x = increment; break;
    }
    if ([theImage gotFirstCP]) {
        newPos.x = [theImage x1] + offPos.x;
        newPos.y = [theImage y1] + offPos.y;
        [theImage howardAdjustToNewPoint:newPos];
    }
    if ([theImage gotSecondCP]) {
        newPos.x = [theImage x2] + offPos.x;
        newPos.y = [theImage y2] + offPos.y;
        [theImage adjustToNewPoint2:newPos];
    }
    if ([theImage gotThirdCP]) {
        newPos.x = [theImage x3] + offPos.x;
        newPos.y = [theImage y3] + offPos.y;
        [theImage adjustToNewPoint3:newPos];
    }
    if ([theImage gotFourthCP]) {
        if ([theImage routineCode] == DOUBLESLUR) {
            newPos.x = [theImage eX1] + offPos.x;
            newPos.y = [theImage eY1] + offPos.y;
            [theImage adjustToNewPointE1:newPos];           
        }
        else {
            newPos.x = [theImage x4] + offPos.x;
            newPos.y = [theImage y4] + offPos.y;
            [theImage adjustToNewPoint4:newPos];
        }
    }
    if ([theImage gotFifthCP]) {
        if ([theImage routineCode] == DOUBLESLUR) {
            newPos.x = [theImage eX2] + offPos.x;
            newPos.y = [theImage eY2] + offPos.y;
            [theImage adjustToNewPointE2:newPos];            
        }
        else {
            newPos.x = [theImage x5] + offPos.x;
            newPos.y = [theImage y5] + offPos.y;
            [theImage adjustToNewPoint5:newPos];
        }
    }
    if ([theImage gotOtherCP]) {
         if ([theImage routineCode] == FREEGRAPHIC || [theImage routineCode] == EXTENDED_PEDAL) {
              for (int i = 6; i <= [theImage numCP]; ++i) {
                 if ([theImage selectedCP] & ((UInt64)(1) << (i - 1) )) {
                     [(NWFreeGraphic *)theImage adjustToNewPointExtra:i by:offPos];
                 }
             }
         }
     }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editAlignVertical
{
    NSPoint newPos;
    id image;
    NSMutableArray *eList = [controller editList];
    NSEnumerator *enum1 = [eList objectEnumerator]; 
    [self setEraseRect:eList inScore:SCORE]; 
    [SCORE undrawCursor];
    if ([eList count]) {
        [UNDOER setUndoType:MOVE_IMAGE];
            [UNDOER copyEditList:eList];
        image = [enum1 nextObject];
        newPos.x = [image x1];
        while ((image = [enum1 nextObject])) {
            newPos.y = [image y1];
            if (isASlur([image routineCode])) [image shiftToNewPoint:newPos];
            else {
				[image adjustToNewPoint:newPos];
			}
            [image calcValuesInMove];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:eList];
    [SCORE drawCursor];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editAlignHorizontal
{
    NSPoint newPos;
    id image;
    NSMutableArray *eList = [controller editList];
    NSEnumerator *enum1 = [eList objectEnumerator]; 
    [self setEraseRect:eList inScore:SCORE]; 
    [SCORE undrawCursor];
    if ([eList count]) {
        [UNDOER setUndoType:MOVE_IMAGE];
		[UNDOER copyEditList:eList];
        image = [enum1 nextObject];
        newPos.y = [image y1];
        while ((image = [enum1 nextObject])) {
             newPos.x = [image x1];
            if (isASlur([image routineCode])) [image shiftToNewPoint:newPos];
            else [image adjustToNewPoint:newPos];
            [image calcValuesInMove];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:eList];
    [SCORE drawCursor];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)crescendoFrom:(int)startVel to:(int)endVel
{
    id image;
    float increment, totalDur, pDur, sBeat;
    int sMeas;
    NSMutableArray *eList = [controller editList];
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NSEnumerator *enum1 = [eList objectEnumerator]; 
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:UNDO_VELOCITY];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode]))
            [newList addObject:image];
    }
    if ([newList count]) {
        [self sortNotes:newList];
        [UNDOER saveList:newList];
        sMeas = [[newList objectAtIndex:0] measureNum];
        sBeat = [[newList objectAtIndex:0] beatPos];
        totalDur = [self countDurFrom:sMeas :sBeat to:[newList lastObject] inScore:SCORE];
        increment = (endVel - startVel) / totalDur;
        enum1 = [newList objectEnumerator];
        image = [enum1 nextObject];
        [(NWNote *)image setNoteVelocity:startVel];
        while ((image = [enum1 nextObject])) {
            pDur = [self countDurFrom: sMeas :sBeat to:image inScore:SCORE];
            [(NWNote *)image setNoteVelocity:(int)(pDur * increment + startVel)];
        }
    }
    [newList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editShowNoteBrackets
{
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    id image;
    [self setEraseRect:imageList inScore:SCORE]; 
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:HIDE_NOTE_BRACKETS];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER addNextImage:image];
            [image toggleNoteBracket];
        }
    }
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editRemoveClef
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:REMOVE_GRAPHIC_CLEF];
    while ((image = [enum1 nextObject])) {
        if (([image routineCode] >= MOVETREBLECLEF &&
            [image routineCode] <= MOVEPERCCLEF) ||
            ([image routineCode] >= MOVETREBLEDOUBLECLEF &&
                        [image routineCode] <= MOVEBASSOCTUPCLEF)){
            [UNDOER addNextImage:image];
            [[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] reversibleRemoveImage:image];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editToggleFicta
{
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    id image;
    [[SCORE pageView] removeEditRect];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:TOGGLE_FICTA];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER addNextImage:image];
            [image toggleFicta];
        }
    }
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)checkLyrics:(NSMutableArray *)imageList
{
    id image;
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    while ((image = [enum1 nextObject])) {
        if (isALyric([image routineCode])) {
            if ([image hasDash] && [image dashSave] != 0.0) {
                [[image score] linkDashFrom:image toDur:[image dashSave]];
            }
            if ([image hasUnderscore] && [image underscoreSave] != 0.0) {
                [[image score] linkUnderscoreFrom:image
                                            toDur:[image underscoreSave]];
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doCrescThickness:(int)thickness
{
    int steps;
	float y2;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    id image;
    [[SCORE pageView] removeEditRect];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:MOVE_IMAGE];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == CRESC) {
            [UNDOER addNextImage:image];
			y2 = [image y1] + (thickness * 0.5 + 1.0)  * [[image staffAssoc] staffSpace];
            steps = [image steps] - (thickness * 0.5 + 1.0);
            [image setSteps2:steps];
            [image sety2:y2];
        }
    }
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (BOOL)isCompleteTuplet:(id)image :(int)whichBeat :(float)bSize
{
    if ((int)([image beatPos] / bSize) == whichBeat) return NO;
    if ([image beatPos] == (int)([image beatPos])) return YES;
    else return NO;
}
/*---------------------------------------*/
/*---------------------------------------*/

// IF WE HAVE CHORDS WE NEED TO BUILD USING THE CHORDS....
/*---------------------------------------*/
/*---------------------------------------*/

- (void)formNestedTupletUsing:(int)baseTuplet :(int)baseInTimeOf :(int)nestedTuplet :(int)nestedInTimeOf
{
	NSMutableArray *imageList = [controller editList];
	NSMutableArray *tupletList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    id note;
	int mNum, vNum;
	ScoreView *score;
    NWNote *firstNote = [self firstNote:imageList];
    if (firstNote) {
        mNum = [firstNote measureNum];
        vNum = [firstNote voiceNum];
        enum1 = [imageList objectEnumerator];
		score = [firstNote score];
		[[score pageView] removeEditRect];
		[self setEraseRect:imageList inScore:score]; 
		while ((note = [enum1 nextObject])) {
			if (isANoteOrRest([note routineCode])) {
				if ([note chord]) note = [note chord];
				if ([note tuplet] != 1) {
					if ([note tuplet] == baseTuplet || [note tuplet] == nestedTuplet || [note tuplet] == (baseTuplet * nestedTuplet)) {
						if ([tupletList indexOfObject:note] == NSNotFound) [tupletList addObject:note];
					}
				}
			}
		}
		[self makeBaseTuplet:tupletList inScore:score :baseTuplet :baseInTimeOf];
		[tupletList removeAllObjects];
		enum1 = [imageList objectEnumerator];
		while ((note = [enum1 nextObject])) {
			if (isANoteOrRest([note routineCode])) {
				if ([note chord]) note = [note chord];
				if ([note tuplet] != 1) {
					if ([note tuplet] == (baseTuplet * nestedTuplet)) {
						if ([tupletList indexOfObject:note] == NSNotFound) [tupletList addObject:note];
					}
					else {
						if ([tupletList count] >= 2) [self makeNestedTuplet:tupletList inScore:score :nestedTuplet :nestedInTimeOf];
						[tupletList removeAllObjects];
					}
				}
			}
		}
		[self makeNestedTuplet:tupletList inScore:score :nestedTuplet :nestedInTimeOf];		
	}
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)makeNestedTuplet:(NSMutableArray *)tupletList inScore:(ScoreView *)score :(int)tuplet :(int)inTime
{
	NWTuplet *theImage;
	NSEnumerator *enum1 = [tupletList objectEnumerator];
	id note;
	if ([tupletList count] < 2) return;
	theImage = [[NWTuplet alloc] init];
	[theImage setRoutineCode:TUPLET];
	[theImage setPointSize :[(NWNote *)[tupletList objectAtIndex:0] pointSize]];
	[theImage setStartNote:[tupletList objectAtIndex:0]];
	[theImage setEndNote:[tupletList lastObject]];
	[theImage setNAScore:score];
	[theImage setImageID:[score nextID]];
	[[score undoer] saveList:tupletList];
	while ((note = [enum1 nextObject])) {
		[note setTupletImage2:theImage];
		[theImage insertNoteInList:note];
	}	
	[theImage setTupletValues:tuplet :inTime];  // the inTime value is not right
	[theImage setIsNested:YES];
	note = [tupletList objectAtIndex:0];
	[theImage setVoiceNum:[note voiceNum]];
	[theImage setMeasureNum:[note measureNum]];
	[theImage setBeatPos:[note beatPos]];
	[theImage setStaffAssoc:[note staffAssoc]];
	[note setDrawsTuplet2:YES];
	[theImage setInnerTupletLocation];		
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)makeBaseTuplet:(NSMutableArray *)tupletList inScore:(ScoreView *)score :(int)tuplet :(int)inTime
{
	NWTuplet *theImage, *prevTuplet;
	NSEnumerator *enum1 = [tupletList objectEnumerator];
	id note;
	if ([tupletList count] < 2) return;
	theImage = [[NWTuplet alloc] init];
	[theImage setRoutineCode:TUPLET];
	[theImage setPointSize :[(NWNote *)[tupletList objectAtIndex:0] pointSize]];
	[theImage setStartNote:[tupletList objectAtIndex:0]];
	[theImage setEndNote:[tupletList lastObject]];
	[theImage setNAScore:score];
	[theImage setImageID:[score nextID]];
	[[score undoer] saveList:tupletList];
	while ((note = [enum1 nextObject])) {
		if ([note tupletImage] && [note drawsTuplet]) {
			prevTuplet = [note tupletImage];
			[prevTuplet removeTuplet];
		}
		[note setTupletImage:theImage];
		[theImage insertNoteInList:note];
	}
	[theImage setTupletValues:tuplet :inTime];
	note = [tupletList objectAtIndex:0];
	[theImage setVoiceNum:[note voiceNum]];
	[theImage setMeasureNum:[note measureNum]];
	[theImage setBeatPos:[note beatPos]];
	[theImage setStaffAssoc:[note staffAssoc]];
	[note setDrawsTuplet:YES];
	[theImage setOuterTupletLocation];		
//	if ([note tupletImage]) {
//		[[note tupletImage] adjustForNestedTuplets];
//	}
	
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)formTupletsOnBeatUsing:(NSMutableArray *)eList
{
    int vNum, mNum, whichBeat;
    int newSize = 1;
    float bSize;
    id note;
    NSEnumerator *enum1;
    NSMutableArray *imageList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NWNote *firstNote = [self firstNote:eList];
    if (firstNote) {
        mNum = [firstNote measureNum];
        vNum = [firstNote voiceNum];
        bSize = [MINFO_AT(mNum) getBeatSize];
        whichBeat = (int)([firstNote beatPos] / bSize);
        enum1 = [eList objectEnumerator];
        while ((note = [enum1 nextObject])) {
            if (isANoteOrRest([note routineCode])) {
                if (([note measureNum] != mNum) ||
                    ([note voiceNum] != vNum) ||
                    [self isCompleteTuplet:note :whichBeat :bSize]) {
                    [CHOOSER makeTupletNoDraw:imageList];
                    [imageList removeAllObjects];
                    mNum = [note measureNum];
                    vNum =  [note voiceNum];
                    bSize = [MINFO_AT(mNum) getBeatSize];
                    whichBeat = (int)([note beatPos] / bSize);
                }
                if ([note tuplet] != 1) {
                    if ([imageList count] == 0) {
                        newSize = [note tuplet];
                        vNum = [note voiceNum];
                    }
                    else if ([note tuplet] != newSize){
                        [CHOOSER makeTupletNoDraw:imageList];
                        [imageList removeAllObjects];
                        newSize = [note tuplet];
                        vNum = [note voiceNum];
                    }
                    if (vNum ==  [note voiceNum])
                        [imageList addObject:note];
                }
            }
        }
        [CHOOSER makeTupletNoDraw:imageList];
    }
    [imageList removeAllObjects];
}
/*******************************/
- (void)doAdjustStems:(int)whichDir
{
    id image;
    int height;
    NWChord *lastChord = nil;    
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1;
    enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE];
    [UNDOER setUndoType:MOVE_IMAGE];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER saveCopy:image];
            if ([image chord] && [image chord] != lastChord) {
                height = [[image chord] stemHeightInSteps];
                if (height > 0) [[image chord] alterY2:whichDir];
                else [[image chord] alterY2:whichDir * -1];
                lastChord = [image chord];
            
            }
            else {
                height = [image stemHeightInSteps];
                if (height > 0) [image alterY2:whichDir];
                else [image alterY2:whichDir * -1];
            }
            if ([image chord] && [image isBeamed] && [image beam]) 
                [[image beam] resetBeam];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editAssociateToStaff
{
    NSEnumerator *enum1 = [[controller editList] objectEnumerator];
    id image;
    NWStaff *cStaff;
    [self setEraseRect:[controller editList] inScore:SCORE];
    [UNDOER setUndoType:MOVE_IMAGE];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == CRESC) {
            cStaff = [SCORE closestStaffAboveOnAnyPage:[image measureNum] :[image y1]];
            if (cStaff != [image staffAssoc]) {
                [UNDOER saveCopy:image];
                [image setStaffAssoc:cStaff];
            }
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:[controller editList]];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editTransposePlayback
{
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    int dir = [transposer transDirection];
    int interval = [transposer semitone];
    [UNDOER setUndoType:UNDO_TRANSPOSE_PLAYBACK];
    [[UNDOER undoObject] setTransInterval:dir * interval];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER addNextImage:image];
            [image addTransInterval:dir * interval];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editCancelTranspose
{
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [UNDOER setUndoType:UNDO_CANCEL_TRANSPOSE];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER saveCopy:image];
            [image setTransInterval:0];
        }
	}
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)rotateAccidental:(int)dir
{
    id image;
    NSMutableArray  *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:CHANGE_ACCIDENTAL];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [UNDOER saveCopy:image];
            [image rotateAccidental:dir];
            if ([image chord]) {
                [[image chord] calcAccidentalPos];
            }
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editorFillAcross:(int)numTimes
{
    NSPasteboard *pb = [NSPasteboard generalPasteboard];
    NSString *currType = [[pb types] objectAtIndex:0];
    NSData *data;
    NSMutableArray *pasteList, *newList;
    float deltaDur = 0.0;
    register int i;
    int sVoice = [SCORE cVoice];
    int eVoice = [SCORE cVoice];
    int sMeasure = [SCORE cMeasure];
    int sStaff = [SCORE staffNumber];	// probably should all be done with gStaffNum
    float sBeat = [[[SCORE mInfoList] objectAtIndex:[SCORE cMeasure]]
	realBeat:[SCORE beatCounter]];
    if ([currType isEqual:NoteAbilityPboardType]) {
        data = [pb dataForType:currType];
        [UNDOER setUndoType:ADD_PASTE];
        for (i = 0; i < numTimes; i++) {
            pasteList = [NSUnarchiver unarchiveObjectWithData:data];
            [self recreateTies:pasteList];
            [self recreateGliss:pasteList];
			[self recreateTremoloBeam:pasteList];
            newList = [self swallowTies:pasteList];
            if (deltaDur == 0.0) deltaDur = [self calcPasteOverDimension:newList :&sVoice :&eVoice];
            if (deltaDur != 0.0) {
                [self pasteImages:newList startingAt:sMeasure :sBeat :sStaff];
                sBeat = [self calcNewPos:&sMeasure with:sBeat + deltaDur];
            }
            [newList removeAllObjects];
        }
        [SCORE clearCache];
        [SCORE flushCache];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editorFillDown:(int)numTimes
{
    NSPasteboard *pb = [NSPasteboard generalPasteboard];
    NSString *currType = [[pb types] objectAtIndex:0];
    NSData *data;
    NSMutableArray *pasteList, *newList;
    float deltaDur = 0.0;
    register int i;
    int sVoice = [SCORE cVoice];
    int eVoice = [SCORE cVoice];
    int sMeasure = [SCORE cMeasure];
    int sStaff = [SCORE staffNumber];	// probably should all be done with gStaffNum
    int depth = 1;
    System *system = [SCORE findSystemFromMeasure:sMeasure];
    NSMutableArray *sList = [system staffList];
    float sBeat = [[[SCORE mInfoList] objectAtIndex:[SCORE cMeasure]]
	realBeat:[SCORE beatCounter]];
    if ([currType isEqual:NoteAbilityPboardType]) {
        data = [pb dataForType:currType];
        [UNDOER setUndoType:ADD_PASTE];
        for (i = 0; i < numTimes; i++) {
            if (sStaff < [sList count]) {
                pasteList = [NSUnarchiver unarchiveObjectWithData:data];
                [self recreateTies:pasteList];
                [self recreateGliss:pasteList];
                [self recreateTremoloBeam:pasteList];
               newList = [self swallowTies:pasteList];
                if (deltaDur == 0.0) deltaDur = [self calcPasteOverDimension:newList :&sVoice :&eVoice];
                [self pasteImages:newList startingAt:sMeasure :sBeat :sStaff];
                depth = ((eVoice / 3) - (sVoice / 3)) + 1;
                sStaff += depth;
                [newList removeAllObjects];
            }
        }
        [SCORE clearCache];
        [SCORE flushCache];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC Editor\n");
#endif	
//    [mInfoCopy removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void)editorGlissNotes:(int)type :(int)lType
{
    NSMutableArray  *imageList = [controller editList];
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_GLISSNOTES];
    [UNDOER emptyCopyList];
    if ([imageList count] > 1) {
        [UNDOER saveList:imageList];
        [self doGliss:imageList :type :lType];
        [self setRedrawMeasures:imageList];
    }
    [[SCORE pageView] removeEditRect];
}
/*****************************/
- (void)doGliss:(NSMutableArray *)imageList :(int)type :(int)lType
{
    register int i, j;
    id image1, image2;
    if ([imageList count] > 1) {
		
        for (i = 0; i < [imageList count]-1; i++) {
            image1 = [imageList objectAtIndex:i];
            if (isAnyNote ([image1 routineCode])) {
                for (j = i + 1; j < [imageList count]; j++) {
                    image2 = [imageList objectAtIndex:j];
                    if (isAnyNote ([image2 routineCode])) {
                        if (khAbs([image1 measureNum] - [image2 measureNum]) < 20) {
                            if ([image1 beatPos] != [image2 beatPos] || 
                                    [image1 measureNum] != [image2 measureNum]) {
                                [image1 setGlissTo:image2];
                                [image1 setGlissType:type];
								[image1 setGlissLineType:lType];
                                [image2 setGlissFrom:image1];
                                [image1 setStartsGliss:YES];
                                [image2 setEndsGliss:YES];
								[imageList removeObject:image2];  // added to support chord glisses
                                break;
                            }
                        }
                    }
                }
            }
        }
    }
}
/*********************************/
- (void) editorRemoveGliss
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_REMOVEGLISS];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
         if (isAnyNote([image routineCode])){
           [UNDOER saveCopy:image];
           [image setStartsGliss:NO];
           [image setGlissType:NO_GLISS_TYPE];
           [[image glissTo] setEndsGliss:NO];
           [[image glissTo] setGlissFrom:nil];
           [image setGlissTo:nil];
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*********************************/
- (void) editorChangeGliss:(int)type
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_CHANGEGLISS];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
         if (isAnyNote([image routineCode])){
            if ([image startsGliss] && [image glissTo]) {
                [UNDOER saveCopy:image];
                [image setGlissType:type];
            }
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*********************************/
- (void)createGlissFrom:(NSMutableArray *)imageList
{
    id image1, image2;
    if ([imageList count] > 1) {
		image1 = [imageList objectAtIndex:0];
		image2 = [imageList lastObject];
		if (isAnyNote([image1 routineCode]) && isAnyNote([image2 routineCode])) {
			[image1 setGlissType:MEDIUM_GLISS];
			[image1 setGlissTo:image2];
			[image2 setGlissFrom:image1];
			[image1 setStartsGliss:YES];
			[image2 setEndsGliss:YES];
		}
	}
}


/*********************************/
- (void)createTremoloBeams:(NSMutableArray *)eList :(int)numBeams
{
	NWTremoloBeam *theImage;
	id image1, image2;
	[self setEraseRect:eList inScore:SCORE]; 
//	[UNDOER setUndoType:ADD_PASTE];
//	[UNDOER emptyCopyList];
	if ([eList count] > 1) {
		image1 = [eList objectAtIndex:0];
		image2 = [eList lastObject];
		if (isAnyNote([image1 routineCode]) && isAnyNote([image2 routineCode])) {
			theImage = [[NWTremoloBeam alloc] init];
			[theImage setNumBeams:numBeams];
			if ([image1 chord]) image1 = [image1 chord];
			if ([image2 chord]) image2 = [image2 chord];
			[theImage setStartNote:image1];
			[theImage setEndNote:image2];
			[image1 setTremoloBeam:theImage];
			[image1 setStartsTremoloBeam:YES];
			[image1 setTremoloBeamTo:image2];
			[image2 setEndsTremoloBeam:YES];
			[image2 setTremoloBeamFrom:image1];
		}
	}
	[[SCORE pageView] removeEditRect];
	[self setRedrawMeasures:eList];

}
/*********************************/
- (void)clearTremoloBeamsFrom:(NSMutableArray *)eList
{
	NSEnumerator *enum1 = [eList objectEnumerator];
	id aNote;
	[self setEraseRect:eList inScore:SCORE]; 
//	[UNDOER setUndoType:ADD_PASTE];
//	[UNDOER emptyCopyList];
	while ((aNote = [enum1 nextObject])) {
		if (isAnyNote([aNote routineCode])) {
			if ([aNote chord]) aNote = [aNote chord];
			if ([aNote tremoloBeam] && [aNote startsTremoloBeam]) {
				[[aNote tremoloBeamTo] setTremoloBeamFrom:nil];
				[[aNote tremoloBeamTo] setEndsTremoloBeam:NO];
				[aNote setStartsTremoloBeam:NO];
				[aNote setTremoloBeamTo:nil];
				[aNote setTremoloBeam:nil];  //or just leave it so we can still undo it...		
			}
		}
	}
	[[SCORE pageView] removeEditRect];
	[self setRedrawMeasures:eList];
}
/*********************************/
- (void)adjustNotes:(id)image1 :(id)image2 with:(float)bDif
{
	NSEnumerator *enum1;
	NWNote *note;
	int expectedCode = [CHOOSER typeFromDur:durRound(bDif * 2.0 * [image1 tuplet] / [image1 inTimeOf])];
	if (isAChord([image1 routineCode])) {
		enum1 = [[image1 noteList] objectEnumerator];
		while ((note = [enum1 nextObject])) {
			[note setRoutineCode:expectedCode];
		}
	}
	else [image1 setRoutineCode:expectedCode];
	if (isAChord([image2 routineCode])) {
		enum1 = [[image2 noteList] objectEnumerator];
		while ((note = [enum1 nextObject])) {
			[note setRoutineCode:expectedCode];
		}
	}
	else [image2 setRoutineCode:expectedCode];	
}
/*********************************/
- (void)createFingeredTremFrom:(NSMutableArray *)imageList
{
    id image1, image2;
	float bDif;
	NWTremoloBeam *theImage;
	ScoreView *score = SCORE;
    if ([imageList count] > 1) {
		image1 = [imageList objectAtIndex:0];
		image2 = [imageList lastObject];
		if (isAnyNote([image1 routineCode]) && isAnyNote([image2 routineCode])) {
			if ([image1 measureNum] == [image2 measureNum]) bDif = [image2 beatPos] - [image1 beatPos];
			else bDif = [self countDurFrom:[image1 measureNum] :[image1 beatPos] to:image2 inScore:score];
			theImage = [[NWTremoloBeam alloc] init];
			[theImage setNumBeams:3];
			if (isAChord([image1 routineCode])) image1 = [image1 chord];
			if (isAChord([image2 routineCode])) image2 = [image2 chord];
			[self adjustNotes:image1 :image2 with:bDif];
			[theImage setStartNote:image1];
			[theImage setEndNote:image2];
			[image1 setTremoloBeam:theImage];
			[image1 setStartsTremoloBeam:YES];
			[image1 setTremoloBeamTo:image2];
			[image2 setEndsTremoloBeam:YES];
			[image2 setTremoloBeamFrom:image1];
			[theImage calcDirection];
		}
	}
}
/*********************************/
- (void)createFingeredTremFrom:(NSMutableArray *)imageList withNum:(int)tremNum
{
    id image1, image2;
	float bDif;
	NWTremoloBeam *theImage;
	ScoreView *score = SCORE;
    if ([imageList count] > 1) {
		image1 = [imageList objectAtIndex:0];
		image2 = [imageList lastObject];
		if (isAnyNote([image1 routineCode]) && isAnyNote([image2 routineCode])) {
			if ([image1 measureNum] == [image2 measureNum]) bDif = [image2 beatPos] - [image1 beatPos];
			else bDif = [self countDurFrom:[image1 measureNum] :[image1 beatPos] to:image2 inScore:score];
			theImage = [[NWTremoloBeam alloc] init];
			[theImage setNumBeams:tremNum];
			if (isAChord([image1 routineCode])) image1 = [image1 chord];
			if (isAChord([image2 routineCode])) image2 = [image2 chord];
			[self adjustNotes:image1 :image2 with:bDif];
			[theImage setStartNote:image1];
			[theImage setEndNote:image2];
			[image1 setTremoloBeam:theImage];
			[image1 setStartsTremoloBeam:YES];
			[image1 setTremoloBeamTo:image2];
			[image2 setEndsTremoloBeam:YES];
			[image2 setTremoloBeamFrom:image1];
			[theImage calcDirection];
		}
	}
}
/*********************************/
- (void)recreateGliss:(NSMutableArray *)imageList
{
    register int i,j;
    id image1, image2;
    if ([imageList count] > 1) {
        for (i = 0; i < [imageList count]-1; i++) {
            image1 = [imageList objectAtIndex:i];
            if (isAnyNote([image1 routineCode])) {
                if([image1 glissToID] != NO_IMAGE) {
                    for (j = i + 1; j < [imageList count]; j++) {
                        image2 = [imageList objectAtIndex:j];
                        if ([image2 imageID] == [image1 glissToID]) {
                            [image1 setGlissTo:image2];
                            [image2 setGlissFrom:image1];
                            [image1 setStartsGliss:YES];
                            [image2 setEndsGliss:YES];
                            break;
                        }
                    }
                }
            }
        }
    }
}
/*********************************/
- (void)recreateTremoloBeam:(NSMutableArray *)imageList
{
    register int i,j;
    id image1, image2;
    if ([imageList count] > 1) {
        for (i = 0; i < [imageList count]-1; i++) {
            image1 = [imageList objectAtIndex:i];
            if (isAnyNote([image1 routineCode])) {
                if([image1 tremoloBeamToID] != NO_IMAGE) {
                    for (j = i + 1; j < [imageList count]; j++) {
                        image2 = [imageList objectAtIndex:j];
                        if ([image2 imageID] == [image1 tremoloBeamToID]) {
                            [image1 setTremoloBeamTo:image2];
                            [image2 setTremoloBeamFrom:image1];
                            [image1 setStartsTremoloBeam:YES];
                            [image2 setEndsTremoloBeam:YES];
							if ([image1 tremoloBeam]) {
								[[image1 tremoloBeam] setStartNote:image1];
								[[image1 tremoloBeam] setEndNote:image2];
							}
                            break;
                        }
                    }
                }
            }
        }
    }
}

/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void) editConvertNotes
{
    id image, newImage;
    ScoreView *score = SCORE;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:score]; 
    [UNDOER setUndoType:ADD_PASTE];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
			if ([image chord]) image = [image chord];
            newImage = [self createRestFromNote:image];
            if (newImage) {
				[UNDOER addNextImage:newImage];
                [[[[score voices] objectAtIndex:[image voiceNum]] 
                objectAtIndex:[image measureNum]] softRemoveImage:image];
                [[[[score voices] objectAtIndex:[newImage voiceNum]] 
                objectAtIndex:[newImage measureNum]] addAnyImageIfAbsent:newImage];
            }                
        }
    }
    [[score pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

#define UNDEFINED_REST 0
#define UNDEFINED_NOTE 0
/*---------------------------------------*/
/*---------------------------------------*/

static int calcNoteType(int restType)
{
	switch (restType) {
		case DOUBLEWHOLEREST: return DOUBLEWHOLENOTE;
		case WHOLEREST: return WHOLENOTE;
		case HALFREST: return HALFNOTE;
		case QUARTERREST: return QUARTERNOTE;
		case EIGHTHREST: return EIGHTHNOTE;
		case SIXTEENREST: return SIXTEENNOTE;
		case THIRTYREST: return THIRTYNOTE;
		case SIXTYREST: return SIXTYNOTE;
		case ONETWENTYREST: return ONETWENTYNOTE;
		case GRACEWHOLEREST: return GRACEWHOLENOTE;
		case GRACEHALFREST: return GRACEHALFNOTE;
		case GRACEQUARTERREST: return GRACEQUARTERNOTE;
		case GRACEEIGHTHREST: return GRACEEIGHTHNOTE;
		case GRACESIXTEENREST: return GRACESIXTEENNOTE;
		case GRACETHIRTYREST: return GRACETHIRTYNOTE;
		case GRACESIXTYREST: return GRACESIXTYNOTE;
		case GRACEONETWENTYREST: return GRACEONETWENTYNOTE;
		default: return UNDEFINED_NOTE;
	}
	return UNDEFINED_REST;
}
/*---------------------------------------*/
/*---------------------------------------*/

static int calcRestType(int noteType)
{
	switch (noteType) {
		case DOUBLEWHOLENOTE: return DOUBLEWHOLEREST;
		case WHOLENOTE: return WHOLEREST;
		case HALFNOTE: return HALFREST;
		case QUARTERNOTE: return QUARTERREST;
		case EIGHTHNOTE: return EIGHTHREST;
		case SIXTEENNOTE: return SIXTEENREST;
		case THIRTYNOTE: return THIRTYREST;
		case SIXTYNOTE: return SIXTYREST;
		case ONETWENTYNOTE: return ONETWENTYREST;
		case GRACEWHOLENOTE: return GRACEWHOLEREST;
		case GRACEHALFNOTE: return GRACEHALFREST;
		case GRACEQUARTERNOTE: return GRACEQUARTERREST;
		case GRACEEIGHTHNOTE: return GRACEEIGHTHREST;
		case GRACESIXTEENNOTE: return GRACESIXTEENREST;
		case GRACETHIRTYNOTE: return GRACETHIRTYREST;
		case GRACESIXTYNOTE: return GRACESIXTYREST;
		case GRACEONETWENTYNOTE: return GRACEONETWENTYREST;
		default: return UNDEFINED_REST;
	}
	return UNDEFINED_REST;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (id)createRestFromNote:(NWNote *)image
{
	ScoreView *theScore = [image score];
	int restType;
	id theImage = nil;
    if (isAGraceNote([image routineCode])) {
		if ([image routineCode] == GRACECHORD)  restType = calcRestType([(NWChord *)image nANoteType]);
		else restType = calcRestType([image routineCode]);
		theImage = [[NWGraceRest alloc] init];
		[theImage setRoutineCode:restType];
		[theImage setStaffAssoc:[image staffAssoc]];
		[theImage setMeasureNum:[image measureNum]];
		[theImage setVoiceNum:[image voiceNum]];
		[theImage setNAScore:[image score]];
		[theImage setImageID:[theScore nextID]];
		[theImage setx1:[image x1]];
		[theImage sety1:[[image staffAssoc] midLine]];
		[theImage setPointSize:[image pointSize]];
		[theImage setDefaultStem];
		[theImage countSteps];
		[theImage setNADuration:[image noteDuration]];
		[theImage setDotted:[image dotted]];
		if ([image isBeamed] && [image beam]) {
			[[image beam] replaceNote:image with:theImage];
			[theImage setBeam:[image beam]];
			[theImage setIsBeamed:YES];
			[theImage setIsFirstNote:[image isFirstNote]];
			[image setBeam:nil]; // (not undoable)
		}
		return theImage;
	}
    else {
		if ([image routineCode] == CHORD)  restType = calcRestType([(NWChord *)image nANoteType]);
		else restType = calcRestType([image routineCode]);
		if (restType) {
			theImage = [[NWRest alloc] init];
			[theImage setRoutineCode:restType];
			[theImage setStaffAssoc:[image staffAssoc]];
			[theImage setMeasureNum:[image measureNum]];
			[theImage setVoiceNum:[image voiceNum]];
			[theImage setNAScore:[image score]];
			[theImage setImageID:[theScore nextID]];
			[theImage setx1:[image x1]];
			[theImage setTupletValue:[image tuplet]];
			[theImage setInTimeOf:[image inTimeOf]];
			[theImage setBeatPos:[image beatPos]];
			[theImage sety1:[[image staffAssoc] midLine]];
			[theImage setPointSize:[image pointSize]];
			[theImage setDefaultStem]; /* needed later for beaming */
			[theImage countSteps];
			[theImage setNADuration:[image noteDuration]];
			[theImage setDotted:[image dotted]];
			if ([image isBeamed] && [image beam]) {
				[[image beam] replaceNote:image with:theImage];
				[theImage setBeam:[image beam]];
				[theImage setIsBeamed:YES];
				[theImage setIsFirstNote:[image isFirstNote]];
				[image setBeam:nil]; // (not undoable)
			}
			if ([image tupletImage]) {
				[[image tupletImage] replaceNote:image with:theImage];
				[theImage setTupletImage:[image tupletImage]];
				[theImage setDrawsTuplet:[image drawsTuplet]];
				[image setTupletImage:nil]; // (not undoable)
			}
		}
		return theImage;
    }
    return nil;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editConvertRests
{
    id image, newImage;
    ScoreView *score = SCORE;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:score]; 
    [UNDOER setUndoType:ADD_PASTE];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyRest([image routineCode])){
            newImage = [self createNoteFromRest:image];
            if (newImage) {
				[UNDOER addNextImage:image];
                [[[[score voices] objectAtIndex:[image voiceNum]] 
                objectAtIndex:[image measureNum]] softRemoveImage:image];
                [[[[score voices] objectAtIndex:[newImage voiceNum]] 
                objectAtIndex:[newImage measureNum]] addAnyImageIfAbsent:newImage];
            }                
        }
    }
    [[score pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

static int calcStemForceFrom(int vNum)
{
    switch (vNum % 3) {
        case 1: return UP;
        case 2: return DOWN;
        default: return BOTH;
    }
}
/*******************************/
- (id)createNoteFromRest:(id)image
{
	ScoreView *score = [image score];
	NWNote *theImage = nil;
	int wClef, noteType, kSig, gNum;
	if (isAGraceRest([image routineCode])) {
		noteType = calcNoteType([image routineCode]);
		if (noteType) {
			gNum = [image voiceNum] / [score voicesPerStaff];
			wClef = [[[score mInfoList] objectAtIndex:[image measureNum]]
                        clefOn:gNum at:[image beatPos]];
			kSig = [[[score mInfoList] objectAtIndex:[image measureNum]] keySigOn:gNum];
 			theImage = [[NWGraceNote alloc] init];
			[theImage setRoutineCode:noteType];
			[theImage setPointSize:[(NWRest *)image pointSize]];
			[theImage setStaffAssoc:[image staffAssoc]];
			[theImage setMeasureNum:[image measureNum]];
			[theImage setVoiceNum:[image voiceNum]];
			[theImage setNAScore:[image score]];
			[theImage setImageID:[score nextID]];
			[theImage setx1:[image x1]];
			[theImage setTupletValue:[image tuplet]];
			[theImage setInTimeOf:[image inTimeOf]];
			[theImage setBeatPos:[image beatPos]];
			[theImage sety1:[[image staffAssoc] midLine]];
			[theImage countSteps];
			[theImage setLastSteps];
			[theImage setClef:wClef];
			[theImage setAccidental:NOACC];
			[theImage setNADuration:[image noteDuration]];
			[theImage setForceDirection:calcStemForceFrom([image voiceNum])];
			[theImage chooseStemDirection];
			[theImage setDefaultStem];
			[theImage calcAccidental:kSig];
			[theImage calcKeyNote:kSig];
			[theImage setNoteVelocity:[controller currentVel]];
			if ([controller shouldUseFicta]) [theImage setFicta:YES];
			[theImage setDotted:[image dotted]];
			if ([image isBeamed] && [image beam]) {
				[[image beam] replaceNote:image with:theImage];
				[theImage setBeam:[image beam]];
				[theImage setIsBeamed:YES];
				[theImage setIsFirstNote:[image isFirstNote]];
				[image setBeam:nil]; // (not undoable)
			}
			if ([image tupletImage]) {
				[[image tupletImage] replaceNote:image with:theImage];
				[theImage setTupletImage:[image tupletImage]];
				[theImage setDrawsTuplet:[image drawsTuplet]];
				[image setTupletImage:nil]; // (not undoable)
			}
		}
		return theImage;
    }
    else {		
		noteType = calcNoteType([image routineCode]);
		if (noteType) {
			gNum = [image voiceNum] / [score voicesPerStaff];
			wClef = [[[score mInfoList] objectAtIndex:[image measureNum]]
                        clefOn:gNum at:[image beatPos]];
			kSig = [[[score mInfoList] objectAtIndex:[image measureNum]] keySigOn:gNum];
				theImage = [[NWNote alloc] init];
			[theImage setRoutineCode:noteType];
			[theImage setPointSize:[(NWRest *)image pointSize]];
			[theImage setStaffAssoc:[image staffAssoc]];
			[theImage setMeasureNum:[image measureNum]];
			[theImage setVoiceNum:[image voiceNum]];
			[theImage setNAScore:[image score]];
			[theImage setImageID:[score nextID]];
			[theImage setx1:[image x1]];
			[theImage setTupletValue:[image tuplet]];
			[theImage setInTimeOf:[image inTimeOf]];
			[theImage setBeatPos:[image beatPos]];
			[theImage sety1:[[image staffAssoc] midLine]];
			[theImage countSteps];
			[theImage setLastSteps];
			[theImage setClef:wClef];
			[theImage setAccidental:NOACC];
			[theImage setNADuration:[image noteDuration]];
			[theImage setForceDirection:calcStemForceFrom([image voiceNum])];
			[theImage chooseStemDirection];
			[theImage setDefaultStem];
			[theImage calcAccidental:kSig];
			[theImage calcKeyNote:kSig];
			[theImage setNoteVelocity:[controller currentVel]];
			if ([controller shouldUseFicta]) [theImage setFicta:YES];
			[theImage setDotted:[image dotted]];
			if ([image isBeamed] && [image beam]) {
				[[image beam] replaceNote:image with:theImage];
				[theImage setBeam:[image beam]];
				[theImage setIsBeamed:YES];
				[theImage setIsFirstNote:[image isFirstNote]];
				[image setBeam:nil]; // (not undoable)
			}
			if ([image tupletImage]) {
				[[image tupletImage] replaceNote:image with:theImage];
				[theImage setTupletImage:[image tupletImage]];
				[theImage setDrawsTuplet:[image drawsTuplet]];
				[image setTupletImage:nil]; // (not undoable)
			}
		}
		return theImage;
    }
    return nil;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editFilterImages:(id)typeMatrix :(int)pc1 :(int)pc2 :(int)pco1 :(int)pco2
{
    id image;
    NSInteger where;
    ScoreView *score = SCORE;
    NSMutableArray *imageList = [controller editList];
    NSMutableArray *tempList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NSEnumerator *enum1; 
    [self setEraseRect:imageList inScore:score]; 
    if ([(NSButton *)[typeMatrix cellAtRow:FILTER_NR column:0] state]) {
        enum1 = [imageList objectEnumerator];
        while ((image = [enum1 nextObject])) {
            if (isAnyNoteOrRest([image routineCode])) {
                where = [tempList indexOfObject:image];
                if (where == NSNotFound) [tempList addObject:image];
            }
        }
    }
    if ([(NSButton *)[typeMatrix cellAtRow:FILTER_NOTNR column:0] state]) {
        enum1 = [imageList objectEnumerator];
        while ((image = [enum1 nextObject])) {
            if (!isAnyNoteOrRest([image routineCode])) {
                where = [tempList indexOfObject:image];
                if (where == NSNotFound) [tempList addObject:image];
            }
        }
    }
    if ([(NSButton *)[typeMatrix cellAtRow:FILTER_DYN column:0] state]) {
        enum1 = [imageList objectEnumerator];
        while ((image = [enum1 nextObject])) {
            if (isADynamic([image routineCode]) || [image routineCode] == CRESC) {
                where = [tempList indexOfObject:image];
                if (where == NSNotFound) [tempList addObject:image];
            }
        }
    }
    if ([(NSButton *)[typeMatrix cellAtRow:FILTER_GRA column:0] state]) {
        enum1 = [imageList objectEnumerator];
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == IMPORT_GRAPHIC) {
                where = [tempList indexOfObject:image];
                if (where == NSNotFound) [tempList addObject:image];
            }
        }
    }
    if ([(NSButton *)[typeMatrix cellAtRow:FILTER_PC1 column:0] state]) {
        enum1 = [imageList objectEnumerator];
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode]) &&
                ([image keyNote] % 12 == pc1)) {
                where = [tempList indexOfObject:image];
                if (where == NSNotFound) [tempList addObject:image];
            }
        }
    }
    if ([(NSButton *)[typeMatrix cellAtRow:FILTER_PC2 column:0] state]) {
        enum1 = [imageList objectEnumerator];
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode]) &&
                ([image keyNote] % 12 == pc2)) {
                where = [tempList indexOfObject:image];
                if (where == NSNotFound) [tempList addObject:image];
            }
        }
    }
    if ([(NSButton *)[typeMatrix cellAtRow:FILTER_PCO1 column:0] state]) {
        enum1 = [imageList objectEnumerator];
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode]) &&
                ([image keyNote] == pco1)) {
                where = [tempList indexOfObject:image];
                if (where == NSNotFound) [tempList addObject:image];
            }
        }
    }
    if ([(NSButton *)[typeMatrix cellAtRow:FILTER_PCO2 column:0] state]) {
        enum1 = [imageList objectEnumerator];
        while ((image = [enum1 nextObject])) {
            if (isAnyNote([image routineCode]) &&
                ([image keyNote] == pco2)) {
                where = [tempList indexOfObject:image];
                if (where == NSNotFound) [tempList addObject:image];
            }
        }
    }
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        [image setIsSelected:NO];
    }
    [imageList removeAllObjects];
    if ([tempList count] > 0) [imageList addObjectsFromArray:tempList];
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        [image setIsSelected:YES];
    }    
    [tempList removeAllObjects];
    [score flushCache];
}
/****************************************/
#define MIN_FERM_TEXT 72.0
- (void)editAddFermata:(int)type :(int)pos :(int)dist :(int)horOff :(NSTextView *)text :(int)acc
{
    id ferm, image;
	id lastChord = nil;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_ADDFERMATA];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
         if (isAnyNoteOrRest([image routineCode])) {
		 	if ([image chord])  image = [image chord];
			if (image != lastChord) {
				if (isAChord([image routineCode])) lastChord = image;
				ferm = [[controller chooser] whichImage:type + FERMSLASH :NO :[(NWNote *)image pointSize]];
				[ferm setRelativePos:pos];
				[ferm setStepsFrom:dist];
				[ferm setHorOffset:horOff];
				[ferm setNoteAssoc:image];
				if (type == 2 || type == 4 || type == 6 || type == 7 || type == 19) {
                    
            
					NSFont *font = [text font];
					NSRect frame = [text frame];
					NSSize size;
					if (font) {
						size = [CONTROLLER sizeOfString:font :[text string]];
						if (size.width > MIN_FERM_TEXT) {
							size.width += [font pointSize];
							frame.size = size;
							[text setFrame:frame];
						}
					}
					[ferm setFermText:text];
					
                    
                }
                else [ferm setFermText:nil];
				[ferm setAccidental:acc];
				[image addFermata:ferm];
				[UNDOER saveCopy:image];
			}
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editRemoveFermata
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_REMOVEFERMATA];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            if ([image chord]) {
                [UNDOER saveCopy:[image chord]];
                [[image chord] freeFermata];
            }
            else {
                [UNDOER saveCopy:image];
                [image freeFermata];
            }
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void)editChangeFermata:(int)pos :(int)dist :(int)horOff
{
    id fermImage, image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_CHANGEFERMATA];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if (isAnyNoteOrRest([image routineCode])) {
            if ([image chord]) fermImage = [image chord];
            else fermImage = image;
            if ([fermImage fermata]) {
                [UNDOER saveCopy:[fermImage fermata]];
                [[fermImage fermata] setRelativePos:pos];
                [[fermImage fermata] setStepsFrom:dist];
                [[fermImage fermata] setHorOffset:horOff];
           }
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)makeSelected:(NSMutableArray *)imageList :(BOOL)yesOrNo
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    while ((image = [enum1 nextObject])) {
	[image setIsSelected:yesOrNo];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editFormTabSlur:(int)stemOption
{
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    id image;
    [self setEraseRect:imageList inScore:SCORE]; 
//    [UNDOER setUndoType:UNDO_TABSLUR];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == TABCHAR) {
            [newList addObject:image];
        }
    }
    [self doTabSlurWith:newList :stemOption];
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
    [newList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editFormTabTie:(int)stemOption
{
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    id image;
    [self setEraseRect:imageList inScore:SCORE]; 
//    [UNDOER setUndoType:UNDO_TABTIE];
    [UNDOER emptyCopyList];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == TABCHAR) {
            [newList addObject:image];
        }
    }
    [self doTabTieWith:newList :stemOption]; /// THIS NEEDS TO BE ALTERED TO TIES (SAME PITCHES...)
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
    [newList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doTabSlurWith:(NSMutableArray *)imageList :(int)stemOption
{
    float x1,x2,x3,y1,y2,y3,midOff;
    id image;
    System *system;
    NSEnumerator *enum1 = [imageList reverseObjectEnumerator];
    if ([imageList count] > 1) {
		NSMutableArray *imagesToRemove = [NSMutableArray array];
        system = [SCORE findSystemFromMeasure:[[imageList objectAtIndex:0]
            measureNum]];
        while ((image = [enum1 nextObject])) {
             if ([image routineCode] != TABCHAR) {
			 	[imagesToRemove addObject:image];
            }
            else if (system != [SCORE findSystemFromMeasure:[image measureNum]]) [imagesToRemove addObject:image];
        }
		[imageList removeObjectsInArray:imagesToRemove];
        if ([imageList count] > 1) {
            x1 = [[imageList objectAtIndex:0] tieLeft];
            x3 = [[imageList lastObject] tieRight];
            midOff = (x3 - x1) / MID_DIV;
            if (midOff > SLUR_MAX) midOff = SLUR_MAX;
            if (stemOption == TAB_STEM_UP) {
                y1 = [[imageList objectAtIndex:0] tieBottom];
                y3 = [[imageList lastObject] tieBottom];
                y2 = y1 - TAB_SLUR_MIN;
                x2  = (x3 + x1) / 2;
            }
            else  {
                y1 = [[imageList objectAtIndex:0] tieTop];
                y3 = [[imageList lastObject] tieTop];
                y2 = y1 + TAB_SLUR_MIN;
                x2  = (x3 + x1) / 2;
            }
            [[controller chooser] createAutoSlur:x1 :y1 :x2 :y2 :x3 :y3
                                                :[imageList objectAtIndex:0]];
            [self setTabRelDurs:imageList];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doTabTieWith:(NSMutableArray *)imageList :(int)stemOption
{
    float x1,x2,x3,y1,y2,y3,midOff;
    register int i;
    id image, image1;
    System *system;
    float addDur = 0.0;
    NSEnumerator *enum1 = [imageList reverseObjectEnumerator];
    int pitch = -1;
    if ([imageList count] > 1) {
 		NSMutableArray *imagesToRemove = [NSMutableArray array];
       system = [SCORE findSystemFromMeasure:[[imageList objectAtIndex:0]
            measureNum]];
        while ((image = [enum1 nextObject])) {
             if ([image routineCode] != TABCHAR) {
				 [imagesToRemove addObject:image];
            }
            else if (system != [SCORE findSystemFromMeasure:[image measureNum]])
				[imagesToRemove addObject:image];
            else {
                if (pitch == -1) pitch = [image keyNote];
                if (pitch != [image keyNote]) [imagesToRemove addObject:image];
            }
        }
		[imageList removeObjectsInArray:imagesToRemove];
        if ([imageList count] > 1) {
            for (i = 1; i < [imageList count]; i++) {
                x1 = [[imageList objectAtIndex:i-1] tieLeft];
                x3 = [[imageList objectAtIndex:i] tieRight];
                midOff = (x3 - x1) / MID_DIV;
                if (midOff > SLUR_MAX) midOff = SLUR_MAX;
                if (stemOption == TAB_STEM_UP) {
                    y1 = [[imageList objectAtIndex:i-1] tieBottom];
                    y3 = [[imageList objectAtIndex:i] tieBottom];
                    y2 = y1 - TAB_SLUR_MIN;
                    x2  = (x3 + x1) / 2;
                }
                else  {
                    y1 = [[imageList  objectAtIndex:i-1] tieTop];
                    y3 = [[imageList  objectAtIndex:i] tieTop];
                    y2 = y1 + TAB_SLUR_MIN;
                    x2  = (x3 + x1) / 2;
                }
                [[controller chooser] createAutoSlur:x1 :y1 :x2 :y2 :x3 :y3
                                                    :[imageList objectAtIndex:i-1]];
            }
            enum1 = [imageList objectEnumerator];
            image1 = [enum1 nextObject];
            while ((image = [enum1 nextObject])) {
                addDur += [image noteDuration];
                [image setNADuration:0.0];
            }
            [image1 addDuration:addDur];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)setTabRelDurs:(NSMutableArray *)imageList
{
    id image;
    NSEnumerator *enum1 = [imageList reverseObjectEnumerator];
    if ([imageList count] > 1) {
        image = [enum1 nextObject];
        while ((image = [enum1 nextObject])) {
            if ([image routineCode] == TABCHAR) {
                [image setRelDuration:SLUR_DUR];
            }
        }
    }
}

/**********************************/
- (void)editMakeTiesDashed
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_DOTTEDTIES];
    while ((image = [enum1 nextObject])) {
         if (isAnyNote([image routineCode])){
            [UNDOER addNextImage:image];
            [image setDottedTie:YES];        
        }
		else if ([image routineCode] == SLUR || [image routineCode] == SMARTSLUR) {
            [UNDOER addNextImage:image];
#ifdef NA_VERSION_2
            [image setIsDottedLine:YES];
#else
			[image setIsDottedLine:DASH1];        
#endif
		}
		else if ([image routineCode] == CURVE) {
            [UNDOER addNextImage:image];
#ifdef NA_VERSION_2
            [image setIsDottedLine:YES];
#else
			[image setIsDottedLine:DASH1];        
#endif
		}
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/**********************************/
- (void)editMakeTiesSolid
{
    id image;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator]; 
    [self setEraseRect:imageList inScore:SCORE]; 
    [UNDOER setUndoType:UNDO_SOLIDTIES];
    while ((image = [enum1 nextObject])) {
         if (isAnyNote([image routineCode])){
            [UNDOER addNextImage:image];
            [image setDottedTie:NO];        
        }
		else if ([image routineCode] == SLUR || [image routineCode] == SMARTSLUR) {
            [UNDOER addNextImage:image];
#ifdef NA_VERSION_2
            [image setIsDottedLine:NO];
#else
			[image setIsDottedLine:SOLID];        
#endif
		}
		else if ([image routineCode] == CURVE) {
            [UNDOER addNextImage:image];
#ifdef NA_VERSION_2
            [image setIsDottedLine:NO];
#else
			[image setIsDottedLine:SOLID];        
#endif
		}
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)resetStemsFromData:(NSMutableArray *)noteList
{
    NSEnumerator *enum1 = [noteList objectEnumerator]; 
	id image;
	float y2Pos;
	while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
			if ([image lastSteps] != -1) {
				y2Pos = [[image staffAssoc] y1] + ([image lastSteps] * [[image staffAssoc] staffSpace]);
				if ([image chord]) [[image chord] sety2:y2Pos];
				else [image sety2:y2Pos];			
			}
			else {
				if ([image chord]) {
					if (image == [[image chord] mainNote]) {
						[[image chord] chooseStemDirection];
						[[image chord] setDefaultStem];
					}
				}
				else {
					[image chooseStemDirection];
					[image setDefaultStem];
				}
			}
		}
    }
}	

/*---------------------------------------*/
/*---------------------------------------*/

- (void)resetStems:(NSMutableArray *)noteList
{
    NSEnumerator *enum1 = [noteList objectEnumerator]; 
   id image;
   while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
			if ([image chord]) {
				[[image chord] chooseStemDirection];
				[[image chord] setDefaultStem];
			}
			else {
				[image chooseStemDirection];
				[image setDefaultStem];
			}
        }
    }
}	
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editRemoveAllRests
{
	NSMutableArray *imageList = [controller editList];
	NSEnumerator *enum1 = [imageList objectEnumerator];
	id image;
	[[SCORE pageView] removeEditRect];
	[self setEraseRect:imageList inScore:SCORE]; 
	[UNDOER setUndoType:CUT_IMAGE];
	while ((image = [enum1 nextObject])) {
		if (isAnyRest([image routineCode]) || [image routineCode] == MREST) {
			[UNDOER addNextImage:image];
			[[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] reversibleRemoveImage:image];
		}
	}
	[[SCORE pageView] removeEditRect];
	[SCORE clearEditListAndUpdate];
	[self setRedrawMeasures:imageList];
	
}
// deal with chords...???
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void)editConvertToGraphic
{
	NSMutableArray *imageList = [controller editList];
	NSEnumerator *enum1 = [imageList objectEnumerator];
	id image, newImage;
	ScoreView *theScore = SCORE;
	[[theScore pageView] removeEditRect];
	[self setEraseRect:imageList inScore:theScore]; 
	[UNDOER setUndoType:CHANGE_TO_GRAPHIC];
	[UNDOER emptyCopyList];
	while ((image = [enum1 nextObject])) {
		if (isANote([image routineCode])) {
 			newImage = [image convertToGraphicNote];
			[UNDOER saveImage:newImage andPrevious:image];
			[self swapImages:image :newImage inScore:theScore];
		}
		else if (isARest([image routineCode])) {
			newImage = [image convertToGraphicRest];
			[UNDOER saveImage:newImage andPrevious:image];
			[self swapImages:image :newImage inScore:theScore];
		}
	}
	[[theScore pageView] removeEditRect];
	[theScore clearEditListAndUpdate];
	[self setRedrawMeasures:imageList];	
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)swapImages:(id)oldImage :(id)newImage inScore:theScore
{
	[[[[theScore voices] objectAtIndex:[oldImage voiceNum]] objectAtIndex:[oldImage measureNum]] reversibleRemoveImage:oldImage];
	[[[[theScore voices] objectAtIndex:[newImage voiceNum]] objectAtIndex:[newImage measureNum]] addAnyImage:newImage];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editConvertFromGraphic
{
	NSMutableArray *imageList = [controller editList];
	NSEnumerator *enum1 = [imageList objectEnumerator];
	id image, newImage;
	ScoreView *theScore = SCORE;
	[[theScore pageView] removeEditRect];
	[self setEraseRect:imageList inScore:SCORE]; 
	[UNDOER setUndoType:CHANGE_TO_REGULAR];
	[UNDOER emptyCopyList];
	while ((image = [enum1 nextObject])) {
		if (isAGraceNote([image routineCode])) {
 			newImage = [image convertToRegularNote];
			[UNDOER saveImage:newImage andPrevious:image];
			[self swapImages:image :newImage inScore:theScore];
		}
		else if (isAGraceRest([image routineCode])) {
			newImage = [image convertToRegularRest];
			[UNDOER saveImage:newImage andPrevious:image];
			[self swapImages:image :newImage inScore:theScore];
		}
	}
	[[theScore pageView] removeEditRect];
	[theScore clearEditListAndUpdate];
	[self setRedrawMeasures:imageList];		
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editStraightenTuplets
{
    id image;
    NSEnumerator *enum1;
	NSMutableArray *imageList = [controller editList];
    [self setEraseRect:imageList inScore:SCORE]; 
	[UNDOER setUndoType:MOVE_IMAGE];
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isANoteOrRest([image routineCode])) {
            if ([image tupletImage] && [image tuplet] != 1) {
				[UNDOER addNextImage:image];
				[[image tupletImage] straightenTuplet];
			}
            if ([image tupletImage2]) {
				[UNDOER addNextImage:image];
				[[image tupletImage2] straightenTuplet];
			}
		}
		else if ([image routineCode] == MOVETUPLET) {
            [UNDOER addNextImage:image];
			[image sety2:[image y1]];
		}
	}
	[[SCORE pageView] removeEditRect];
	[SCORE clearEditListAndUpdate];
	[self setRedrawMeasures:imageList];	
}
/*---------------------------------------*/
/*---------------------------------------*/

// what we should really do is here is to add all the notes in chords that have any elements 
#ifdef SMART_SLUR
- (void)reconnectSlursIn:(NSMutableArray *)imageList with:(NSMutableArray *)noteList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
	id image;
	while ((image = [enum1 nextObject])) {
		if ([image routineCode] == SMARTSLUR) {
			[image rebuildNoteListFrom:noteList];
		}
	}	
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)reconnectSlurs:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
	id image;
	while ((image = [enum1 nextObject])) {
		if ([image routineCode] == SMARTSLUR) {
			[image rebuildNoteListFrom:imageList];
		}
	}	
}
#endif
#define DEF_CRESC_STEPS -5
#define DEF_CRESC_STEPS2 -3

/*---------------------------------------*/
/*---------------------------------------*/

- (void)editBuildCresc
{
	int startMNum, endMNum,startStaffNum, endStaffNum,i;
	float startX, endX;
	NWGraphics *image;
	ScoreView *score = SCORE;
	PageView *pageView = [score cPageView];
	BOOL stillLooping = YES;
    [UNDOER setUndoType:ADD_IMAGE];
    if ([score whatFlag] == SELECT_SCORE) {
		startMNum = [pageView startMNum];
		endMNum = [pageView endMNum];
		startStaffNum = [pageView startStaffNum];
		endStaffNum = [pageView endStaffNum];
		startX = [pageView startX];
		endX = [pageView endX];	
		i = startStaffNum;
		while (stillLooping) {
			image = [self createCresc:startX :startMNum :endX :endMNum :i inScore:score];
			[UNDOER addNextImage:image];
			if (i == endStaffNum) stillLooping = NO;
			else {
				i = [score nextGlobalStaff:i];
				if (i == NO_STAFF) stillLooping = NO;
			}
		}		
    }
    [[SCORE pageView] removeEditRect];
    [self deselectEditList];
    [self setRedrawMeasures:[controller editList]];
    [[SCORE cPageView] setNeedsDisplay:YES];
}
/*************************************/
- (void)editBuildOctavaBasso
{
	int startMNum, endMNum,startStaffNum, endStaffNum, i;
	float startX, endX;
	NWGraphics *image;
	ScoreView *score = SCORE;
	BOOL stillLooping = YES;
	PageView *pageView = [score cPageView];
    [UNDOER setUndoType:ADD_IMAGE];
    if ([score whatFlag] == SELECT_SCORE) {
		startMNum = [pageView startMNum];
		endMNum = [pageView endMNum];
		startStaffNum = [pageView startStaffNum];
		endStaffNum = [pageView endStaffNum];
		startX = [pageView startX];
		endX = [pageView endX];	
		i = startStaffNum;
		while (stillLooping) {
			image = [self createOctavaBasso:startX :startMNum :endX :endMNum :i inScore:score];
			[UNDOER addNextImage:image];			
			if (i == endStaffNum) stillLooping = NO;
			else {
				i = [score nextGlobalStaff:i];
				if (i == NO_STAFF) stillLooping = NO;
			}
		}
    }
    [[SCORE pageView] removeEditRect];
    [self deselectEditList];
    [self setRedrawMeasures:[controller editList]];
    [[SCORE cPageView] setNeedsDisplay:YES];
}
/*************************************/
- (void)editBuildOctava
{
	int startMNum, endMNum,startStaffNum, endStaffNum, i;
	float startX, endX;
	NWGraphics *image;
	ScoreView *score = SCORE;
	BOOL stillLooping = YES;
	PageView *pageView = [score cPageView];
    [UNDOER setUndoType:ADD_IMAGE];
    if ([score whatFlag] == SELECT_SCORE) {
		startMNum = [pageView startMNum];
		endMNum = [pageView endMNum];
		startStaffNum = [pageView startStaffNum];
		endStaffNum = [pageView endStaffNum];
		startX = [pageView startX];
		endX = [pageView endX];	
		i = startStaffNum;
		while (stillLooping) {
			image = [self createOctava:startX :startMNum :endX :endMNum :i inScore:score];
			[UNDOER addNextImage:image];			
			if (i == endStaffNum) stillLooping = NO;
			else {
				i = [score nextGlobalStaff:i];
				if (i == NO_STAFF) stillLooping = NO;
			}
		}
    }
    [[SCORE pageView] removeEditRect];
    [self deselectEditList];
    [self setRedrawMeasures:[controller editList]];
    [[SCORE cPageView] setNeedsDisplay:YES];
}
/*************************************/
- (void)editBuildPedal
{
	int startMNum, endMNum,startStaffNum, endStaffNum, i;
	float startX, endX;
	NWGraphics *image;
	ScoreView *score = SCORE;
	BOOL stillLooping = YES;
	PageView *pageView = [score cPageView];
    [UNDOER setUndoType:ADD_IMAGE];
    if ([score whatFlag] == SELECT_SCORE) {
		startMNum = [pageView startMNum];
		endMNum = [pageView endMNum];
		startStaffNum = [pageView startStaffNum];
		endStaffNum = [pageView endStaffNum];
		startX = [pageView startX];
		endX = [pageView endX];	
		i = startStaffNum;
		while (stillLooping) {
			image = [self createPedal:startX :startMNum :endX :endMNum  :i inScore:score withType:PED_START];
			[UNDOER addNextImage:image];
			
			if (i == endStaffNum) stillLooping = NO;
			else {
				i = [score nextGlobalStaff:i];
				if (i == NO_STAFF) stillLooping = NO;
			}
		}
    }
    [[SCORE pageView] removeEditRect];
    [self deselectEditList];
    [self setRedrawMeasures:[controller editList]];
    [[SCORE cPageView] setNeedsDisplay:YES];
}
/*************************************/
- (void)editBuildPedalStart
{
	int startMNum, endMNum,startStaffNum, endStaffNum, i;
	float startX, endX;
	NWGraphics *image;
	ScoreView *score = SCORE;
	BOOL stillLooping = YES;
	PageView *pageView = [score cPageView];
    [UNDOER setUndoType:ADD_IMAGE];
    if ([score whatFlag] == SELECT_SCORE) {
		startMNum = [pageView startMNum];
		endMNum = [pageView endMNum];
		startStaffNum = [pageView startStaffNum];
		endStaffNum = [pageView endStaffNum];
		startX = [pageView startX];
		endX = [pageView endX];	
		i = startStaffNum;
		while (stillLooping) {
			image = [self createPedal:startX :startMNum :endX :endMNum  :i inScore:score withType:BRACKET_SINGLE_LEFT];
			[UNDOER addNextImage:image];			
			if (i == endStaffNum) stillLooping = NO;
			else {
				i = [score nextGlobalStaff:i];
				if (i == NO_STAFF) stillLooping = NO;
			}
		}
    }
    [[SCORE pageView] removeEditRect];
    [self deselectEditList];
    [self setRedrawMeasures:[controller editList]];
    [[SCORE cPageView] setNeedsDisplay:YES];
}
/*************************************/
- (void)editBuildPedalMidEnd
{
	int startMNum, endMNum,startStaffNum, endStaffNum, i;
	float startX, endX;
	NWGraphics *image;
	ScoreView *score = SCORE;
	BOOL stillLooping = YES;
	PageView *pageView = [score cPageView];
    [UNDOER setUndoType:ADD_IMAGE];
    if ([score whatFlag] == SELECT_SCORE) {
		startMNum = [pageView startMNum];
		endMNum = [pageView endMNum];
		startStaffNum = [pageView startStaffNum];
		endStaffNum = [pageView endStaffNum];
		startX = [pageView startX];
		endX = [pageView endX];	
		i = startStaffNum;
		while (stillLooping) {
			image = [self createPedal:startX :startMNum :endX :endMNum  :i inScore:score withType:PED_MID_END];
			[UNDOER addNextImage:image];			
			if (i == endStaffNum) stillLooping = NO;
			else {
				i = [score nextGlobalStaff:i];
				if (i == NO_STAFF) stillLooping = NO;
			}
		}
    }
    [[SCORE pageView] removeEditRect];
    [self deselectEditList];
    [self setRedrawMeasures:[controller editList]];
    [[SCORE cPageView] setNeedsDisplay:YES];

}
/*************************************/
- (void)editBuildPedalEnd
{
	int startMNum, endMNum,startStaffNum, endStaffNum, i;
	float startX, endX;
	NWGraphics *image;
	ScoreView *score = SCORE;
	BOOL stillLooping = YES;
	PageView *pageView = [score cPageView];
    [UNDOER setUndoType:ADD_IMAGE];
    if ([score whatFlag] == SELECT_SCORE) {
		startMNum = [pageView startMNum];
		endMNum = [pageView endMNum];
		startStaffNum = [pageView startStaffNum];
		endStaffNum = [pageView endStaffNum];
		startX = [pageView startX];
		endX = [pageView endX];	
		i = startStaffNum;
		while (stillLooping) {
			image = [self createPedal:startX :startMNum :endX :endMNum  :i inScore:score withType:BRACKET_SINGLE_UP];
			[UNDOER addNextImage:image];			
			if (i == endStaffNum) stillLooping = NO;
			else {
				i = [score nextGlobalStaff:i];
				if (i == NO_STAFF) stillLooping = NO;
			}
		}
    }
    [[SCORE pageView] removeEditRect];
    [self deselectEditList];
    [self setRedrawMeasures:[controller editList]];
    [[SCORE cPageView] setNeedsDisplay:YES];

}
/*************************************/
#define ARP_OFFSET ([image pointSize] / 8.0)
#define ARP_INSET ([image pointSize] / 6.0)
- (void)editBuildArpeggio
{
    NSMutableArray *eList = [controller editList];
    NSMutableArray *chordList = [NSMutableArray arrayWithCapacity:2];
    NSEnumerator *enum1 = [eList objectEnumerator];
    NWNote *image;
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            if ([image chord]) {
                if ([chordList indexOfObject:[image chord]] == NSNotFound) [chordList addObject:[image chord]];
            }
            else if ([chordList indexOfObject:image] == NSNotFound) [chordList addObject:image];
        }
    }
    [SCORE clearEditList];
    enum1 = [chordList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isAChord([image routineCode])) {
            float headTop = [[[(NWChord *)image noteList] objectAtIndex:0] y1];
            float headBottom = [[[(NWChord *)image noteList] lastObject] y1];
            float left = [(NWChord *)image furthestLeftPosition];
            NWGraphics *arp = [[controller chooser] createArp:left - ARP_INSET :headBottom - ARP_OFFSET :left - ARP_INSET :headTop + ARP_OFFSET];
            [[SCORE cPageView] setNeedsDisplayInRect:[arp getExtendedEraseRect]];
            [[controller editList] addObject:arp];
            [arp setIsSelected:YES];
        }
        else {
            float headTop = [image y1];
            float left = [image furthestLeftPosition];
            NWGraphics *arp = [[controller chooser] createArp:left - ARP_INSET :headTop - ARP_OFFSET :left - ARP_INSET :headTop + ARP_OFFSET];
            [[SCORE cPageView] setNeedsDisplayInRect:[arp getExtendedEraseRect]];
            [[controller editList] addObject:arp];
            [arp setIsSelected:YES];
        }
    }
    [chordList removeAllObjects];
}
/*************************************/
- (void)editBuildLine
{
	int startMNum, endMNum,startStaffNum, endStaffNum, i;
	float startX, endX;
	NWGraphics *image;
	ScoreView *score = SCORE;
	BOOL stillLooping = YES;
	PageView *pageView = [score cPageView];
    [UNDOER setUndoType:ADD_IMAGE];
    if ([score whatFlag] == SELECT_SCORE) {
		startMNum = [pageView startMNum];
		endMNum = [pageView endMNum];
		startStaffNum = [pageView startStaffNum];
		endStaffNum = [pageView endStaffNum];
		startX = [pageView startX];
		endX = [pageView endX];	
		i = startStaffNum;
		while (stillLooping) {
			image = [self createLine:startX :startMNum :endX :endMNum  :i inScore:score];
			[UNDOER addNextImage:image];
			
			if (i == endStaffNum) stillLooping = NO;
			else {
				i = [score nextGlobalStaff:i];
				if (i == NO_STAFF) stillLooping = NO;
			}
		}
    }
    [[SCORE pageView] removeEditRect];
    [self deselectEditList];
    [self setRedrawMeasures:[controller editList]];
    [[SCORE cPageView] setNeedsDisplay:YES];
}
/**************************************/
- (void)editBuildTrill
{
	int startMNum, endMNum,startStaffNum, endStaffNum, i;
	float startX, endX;
	NWGraphics *image;
	ScoreView *score = SCORE;
	BOOL stillLooping = YES;
	PageView *pageView = [score cPageView];
    [UNDOER setUndoType:ADD_IMAGE];
    if ([score whatFlag] == SELECT_SCORE) {
		startMNum = [pageView startMNum];
		endMNum = [pageView endMNum];
		startStaffNum = [pageView startStaffNum];
		endStaffNum = [pageView endStaffNum];
		startX = [pageView startX];
		endX = [pageView endX];	
		i = startStaffNum;
		while (stillLooping) {
			image = [self createTrill:startX :startMNum :endX :endMNum :i inScore:score];
			[UNDOER addNextImage:image];			
			if (i == endStaffNum) stillLooping = NO;
			else {
				i = [score nextGlobalStaff:i];
				if (i == NO_STAFF) stillLooping = NO;
			}
		}
    }
    [[SCORE pageView] removeEditRect];
    [self deselectEditList];
    [self setRedrawMeasures:[controller editList]];
    [[SCORE cPageView] setNeedsDisplay:YES];
	
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)editBuildDecresc
{
	int startMNum, endMNum,startStaffNum, endStaffNum, i;
	float startX, endX;
	NWGraphics *image;
	ScoreView *score = SCORE;
	BOOL stillLooping = YES;
	PageView *pageView = [score cPageView];
    [UNDOER setUndoType:ADD_IMAGE];
    if ([score whatFlag] == SELECT_SCORE) {
		startMNum = [pageView startMNum];
		endMNum = [pageView endMNum];
		startStaffNum = [pageView startStaffNum];
		endStaffNum = [pageView endStaffNum];
		startX = [pageView startX];
		endX = [pageView endX];	
		i = startStaffNum;
		while (stillLooping) {
			image = [self createCresc:endX :endMNum :startX :startMNum :i inScore:score];
			[UNDOER addNextImage:image];

			if (i == endStaffNum) stillLooping = NO;
			else {
				i = [score nextGlobalStaff:i];
				if (i == NO_STAFF) stillLooping = NO;
			}
		}
    }
    [[SCORE pageView] removeEditRect];
    [self deselectEditList];
    [self setRedrawMeasures:[controller editList]];
    [[SCORE cPageView] setNeedsDisplay:YES];
}
/*******************************/
#define DEF_TRILL_STEPS 15
#define DEF_OCTAVA_STEPS 15
#define DEF_OCTAVA_BASSO_STEPS -6
/*******************************/
- (NWGraphics *)createTrill:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score
{
    int vNum;
	float y1, y2;
    NWGraphics *theImage = [[NWGraphics alloc] init];
	NWStaff *staff1 = [score findGStaffOfMeasure:mNum1 :staffNum];  // these are already global- staves...
	NWStaff *staff2 = [score findGStaffOfMeasure:mNum2 :staffNum];
    [theImage setRoutineCode:TRILL];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
	y1 = [staff1 y1] + ([staff1 staffSpace] * DEF_TRILL_STEPS);
	y2 = [staff2 y1] + ([staff2 staffSpace] * DEF_TRILL_STEPS);
    vNum = ([staff1 gStaffNum] * [score voicesPerStaff]) + [score whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage setMeasureNum:mNum1];
    [theImage setMeasureNum2:mNum2];
    [theImage setBeatPos:[score getBeatPosFromX:x1 inMeasure:mNum1]];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
	if (staff1 == staff2) {
		[theImage setStaffAssoc:staff1];
		[theImage setStaffAssoc2:staff2];
		[theImage setSteps:DEF_TRILL_STEPS];
		[theImage setSteps2:DEF_TRILL_STEPS];
		[theImage sety1:y1];
		[theImage sety2:y2];
	}
	else {
		[theImage setStaffAssoc:staff1];
		[theImage setStaffAssoc2:staff2];
		[theImage setIsSplit:SPLIT_TRILL];
		[theImage sety1:y1];
		[theImage sety2:y2];
		[theImage setSteps:DEF_TRILL_STEPS];
		[theImage setSteps2:DEF_TRILL_STEPS];
		[score addSplitGraphic:theImage];
	}	
	[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum1]
		addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum1]];
    return theImage;
}
/*******************************/
- (NWGraphics *)createOctava:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score
{
    int vNum;
	float y1, y2;
    NWGraphics *theImage = [[NWGraphics alloc] init];
	NWStaff *staff1 = [score findGStaffOfMeasure:mNum1 :staffNum];
	NWStaff *staff2 = [score findGStaffOfMeasure:mNum2 :staffNum];
    [theImage setRoutineCode:OCTAVA];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
	y1 = [staff1 y1] + ([staff1 staffSpace] * DEF_OCTAVA_STEPS);
	y2 = [staff2 y1] + ([staff2 staffSpace] * DEF_OCTAVA_STEPS);
    vNum = ([staff1 gStaffNum] * [score voicesPerStaff]) + [score whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage setMeasureNum:mNum1];
    [theImage setMeasureNum2:mNum2];
    [theImage setBeatPos:[score getBeatPosFromX:x1 inMeasure:mNum1]];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
	if (staff1 == staff2) {
		[theImage setStaffAssoc:staff1];
		[theImage setStaffAssoc2:staff2];
		[theImage setSteps:DEF_OCTAVA_STEPS];
		[theImage setSteps2:DEF_OCTAVA_STEPS];
		[theImage sety1:y1];
		[theImage sety2:y2];
	}
	else {
		[theImage setStaffAssoc:staff1];
		[theImage setStaffAssoc2:staff2];
		[theImage setIsSplit:SPLIT_OCT];
		[theImage sety1:y1];
		[theImage sety2:y2];
		[theImage setSteps:DEF_OCTAVA_STEPS];
		[theImage setSteps2:DEF_OCTAVA_STEPS];
		[score addSplitGraphic:theImage];
	}	
	[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum1]
	 addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum1]];
    return theImage;
}
/*******************************/
- (NWGraphics *)createOctavaBasso:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score
{
    int vNum;
	float y1, y2;
    NWGraphics *theImage = [[NWGraphics alloc] init];
	NWStaff *staff1 = [score findGStaffOfMeasure:mNum1 :staffNum];
	NWStaff *staff2 = [score findGStaffOfMeasure:mNum2 :staffNum];
    [theImage setRoutineCode:OCTAVAB];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
	y1 = [staff1 y1] + ([staff1 staffSpace] * DEF_OCTAVA_BASSO_STEPS);
	y2 = [staff2 y1] + ([staff2 staffSpace] * DEF_OCTAVA_BASSO_STEPS);
    vNum = ([staff1 gStaffNum] * [score voicesPerStaff]) + [score whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage setMeasureNum:mNum1];
    [theImage setMeasureNum2:mNum2];
    [theImage setBeatPos:[score getBeatPosFromX:x1 inMeasure:mNum1]];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
	if (staff1 == staff2) {
		[theImage setStaffAssoc:staff1];
		[theImage setStaffAssoc2:staff2];
		[theImage setSteps:DEF_OCTAVA_BASSO_STEPS];
		[theImage setSteps2:DEF_OCTAVA_BASSO_STEPS];
		[theImage sety1:y1];
		[theImage sety2:y2];
	}
	else {
		[theImage setStaffAssoc:staff1];
		[theImage setStaffAssoc2:staff2];
		[theImage setIsSplit:SPLIT_OCTB];
		[theImage sety1:y1];
		[theImage sety2:y2];
		[theImage setSteps:DEF_OCTAVA_BASSO_STEPS];
		[theImage setSteps2:DEF_OCTAVA_BASSO_STEPS];
		[score addSplitGraphic:theImage];
	}	
	[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum1]
	 addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum1]];
    return theImage;
}
/*******************************/
- (NWGraphics *)createLine:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score
{
    int vNum;
	float y1, y2;
    NWGraphics *theImage = [[NWGraphics alloc] init];
	NWStaff *staff1 = [score findGStaffOfMeasure:mNum1 :staffNum];
	NWStaff *staff2 = [score findGStaffOfMeasure:mNum2 :staffNum];
    [theImage setRoutineCode:LINEHOR];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
	y1 = [staff1 y1] + ([staff1 staffSpace] * DEF_OCTAVA_STEPS);
	y2 = [staff2 y1] + ([staff2 staffSpace] * DEF_OCTAVA_STEPS);
    vNum = ([staff1 gStaffNum] * [score voicesPerStaff]) + [score whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage setMeasureNum:mNum1];
    [theImage setMeasureNum2:mNum2];
    [theImage setBeatPos:[score getBeatPosFromX:x1 inMeasure:mNum1]];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
	
	
	[theImage setLineWidth:[controller lineWidth]];
	[theImage setLineColor:[controller lineColor]];
    [theImage setTheLineType:[controller lineType]];
    [theImage setIsDottedLine:[controller isSolidOrDashed]];
	
	if (staff1 == staff2) {
		[theImage setStaffAssoc:staff1];
		[theImage setStaffAssoc2:staff2];
		[theImage setSteps:DEF_OCTAVA_STEPS];
		[theImage setSteps2:DEF_OCTAVA_STEPS];
		[theImage sety1:y1];
		[theImage sety2:y2];
	}
	else {
		[theImage setStaffAssoc:staff1];
		[theImage setStaffAssoc2:staff2];
		[theImage setIsSplit:SPLIT_LINE];
		[theImage sety1:y1];
		[theImage sety2:y2];
		[theImage setSteps:DEF_OCTAVA_STEPS];
		[theImage setSteps2:DEF_OCTAVA_STEPS];
		[score addSplitGraphic:theImage];
	}	
	[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum1]
	 addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum1]];
    return theImage;
}
/*******************************/
- (NWGraphics *)createPedal:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score withType:(int)pType
{
    int vNum;
	float y1, y2;
    NWGraphics *theImage = [[NWGraphics alloc] init];
	NWStaff *staff1 = [score findGStaffOfMeasure:mNum1 :staffNum];
	NWStaff *staff2 = [score findGStaffOfMeasure:mNum2 :staffNum];
	int steps = [self calcStepsBelow:x1 :mNum1 :x2 :mNum2 :staffNum inScore:score] - 2;
    [theImage setRoutineCode:LINEHOR];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
	y1 = [staff1 y1] + ([staff1 staffSpace] * steps);
	y2 = [staff2 y1] + ([staff2 staffSpace] * steps);
    vNum = ([staff1 gStaffNum] * [score voicesPerStaff]) + [score whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage setMeasureNum:mNum1];
    [theImage setMeasureNum2:mNum2];
    [theImage setBeatPos:[score getBeatPosFromX:x1 inMeasure:mNum1]];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
	[theImage setLineWidth:0.75];
	[theImage setLineColor:[controller lineColor]];
    [theImage setTheLineType:pType];
    [theImage setIsDottedLine:0];	
	if (staff1 == staff2) {
		[theImage setStaffAssoc:staff1];
		[theImage setStaffAssoc2:staff2];
		[theImage setSteps:steps];
		[theImage setSteps2:steps];
		[theImage sety1:y1];
		[theImage sety2:y2];
	}
	else {
		[theImage setStaffAssoc:staff1];
		[theImage setStaffAssoc2:staff2];
		[theImage setIsSplit:SPLIT_LINE];
		[theImage sety1:y1];
		[theImage sety2:y2];
		[theImage setSteps:steps];
		[theImage setSteps2:steps];
		[score addSplitGraphic:theImage];
	}	
	[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum1]
	 addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum1]];
    return theImage;
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)editShowRests
{
    NSMutableArray  *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    id image;
    [self setEraseRect:imageList inScore:SCORE]; 
    [[SCORE pageView] removeEditRect];
    [UNDOER setUndoType:HIDE_RESTS];
    while ((image = [enum1 nextObject])) {
        if (isAnyRest([image routineCode])) {
            [UNDOER addNextImage:image];
            [image toggleRest];
        }
    }
    [self setRedrawMeasures:imageList];
    [[SCORE cPageView] setNeedsDisplay:YES];

}
/*---------------------------------------*/
/*---------------------------------------*/

#define CRESC_BELOW_OFFSET 3
- (int)calcStepsBelow:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score
{
    int lowestStep = [CONTROLLER dynamicSteps];
	int startVoice = staffNum * [score voicesPerStaff];
	NSMutableArray *aVoice;
	int i, j, steps;
	id image;
	float pos;
	NSEnumerator *enum1;
	for (i = startVoice; i < startVoice + [score voicesPerStaff]; ++i) {
		aVoice = [[score voices] objectAtIndex:i];
		for (j = mNum1; j <= mNum2; ++j) {
			enum1 = [[[aVoice objectAtIndex:j] noteList] objectEnumerator];
			while ((image = [enum1 nextObject])) {
				if (isAnyNote([image routineCode])) {
					if (mNum1 == mNum2) {
						if ([image x1] > x1 && [image x1] < x2) {
							pos = min([image y1], [image y2]);
							steps = ((pos - [[image staffAssoc] y1]) / [[image staffAssoc] staffSpace]) - CRESC_BELOW_OFFSET;
							if (steps < lowestStep) lowestStep = steps;
						}
					}
					else {
						if (([image measureNum] == mNum1 && [image x1] > x1) ||
							([image measureNum] == mNum2 && [image x2] < x2) ||
							([image measureNum] > mNum1 && [image measureNum] < mNum2)) {
							pos = min([image y1], [image y2]);
							steps = ((pos - [[image staffAssoc] y1]) / [[image staffAssoc] staffSpace]) - CRESC_BELOW_OFFSET;
							if (steps < lowestStep) lowestStep = steps;
						}
					}
				}
			}
		}
	}
	return lowestStep;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NWGraphics *)createCresc:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score
{
    int vNum;
	float y1, y2, height;
	BOOL hasNiente = NO;
    int steps = [CONTROLLER dynamicSteps];
    NWGraphics *theImage = [[NWGraphics alloc] init];
	NWStaff *staff1 = [score findGStaffOfMeasure:mNum1 :staffNum];  // these are already global- staves...
	NWStaff *staff2 = [score findGStaffOfMeasure:mNum2 :staffNum];
	NSEvent *event = [NSApp currentEvent];
    if ([event modifierFlags] & NSEventModifierFlagShift) hasNiente = YES;
	height = [PREFERENCES crescWidth] * [staff1 staffSpace];
    [theImage setRoutineCode:CRESC];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
	if (mNum1 < mNum2 || (mNum1 == mNum2 && x2 > x1)) steps = [self calcStepsBelow:x1 :mNum1 :x2 :mNum2 :staffNum inScore:score];
	else steps = [self calcStepsBelow:x2 :mNum2 :x1 :mNum1 :staffNum inScore:score];
	
	y1 = [staff1 y1] + ([staff1 staffSpace] * steps);
	y2 = [staff2 y1] + ([staff2 staffSpace] * steps) + height;
    [theImage sety1:y1];
    [theImage sety2:y2];
    vNum = ([staff1 gStaffNum] * [score voicesPerStaff]) + [score whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage setMeasureNum:mNum1];
    [theImage setMeasureNum2:mNum2];
    [theImage setBeatPos:[score getBeatPosFromX:x1 inMeasure:mNum1]];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
	[theImage setHasNiente:hasNiente];
	if (staff1 == staff2) {
		[theImage setStaffAssoc:staff1];
		[theImage setSteps:steps];
		[theImage countSteps2];
		[theImage setCrescMidY:y1];
		
	}
	else if (mNum2 > mNum1) {
		[theImage setStaffAssoc:staff1];
		[theImage setStaffAssoc2:staff2];
		[theImage setIsSplit:SPLIT_CRESC];
		[theImage setSteps:steps];
		[theImage countSteps2];
		[theImage setCrescMidY:[staff2 y1] + (steps * [staff2 staffSpace])];
		[theImage setSplitCrescCoords];
		[score addSplitGraphic:theImage];		
	}	
	else {
		[theImage setStaffAssoc:staff1];
		[theImage setStaffAssoc2:staff2];
		[theImage setIsSplit:SPLIT_DECRESC];
		[theImage setSteps:steps];
		[theImage countSteps2];
		[theImage setCrescMidY:[staff2 y1] + (steps * [staff2 staffSpace])];
		[theImage setSplitCrescCoords];
		[score addSplitGraphic:theImage];
	}	
	[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum1]
	 addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum1]];
    return theImage;
}
/**********************************/
/**********************************/
/**********************************/
/**********************************/
- (void)spatialPaste:(ScoreView *)inScore
{
	int startMeasure = [inScore cMeasure];
	float startBeat = [inScore beatCounter];
	int staffNum = [inScore gStaffNumber];
	NSString *currType;
	NSMutableArray *beatPosArray = [[NSMutableArray alloc] initWithCapacity:8];
	NSMutableArray *actualBeatArray = [[NSMutableArray alloc] initWithCapacity:8];
	[self buildBeatPosArray:inScore :startMeasure :startBeat :staffNum :beatPosArray :actualBeatArray];
	NSPasteboard *pb = [NSPasteboard generalPasteboard];
	NSData	*data;
	NSArray *types = [pb types];
	NSMutableArray *pasteList;
	[controller setActivity:EXACT_PASTING];
	NSInteger typeCount = [types count];
	int index = 0;
	while (index < typeCount) {
		currType = [types objectAtIndex:index];
		if ([currType isEqual:NoteAbilityPboardType]) {
			data = [pb dataForType:currType];
			pasteList = [NSUnarchiver unarchiveObjectWithData:data];
			[self recreateBeams:pasteList];
			[self recreateTuplets:pasteList];
			[self recreateTies:pasteList];
			[self mapPasteList:pasteList :startMeasure :startBeat :staffNum :inScore into:beatPosArray and:actualBeatArray];
			[self setRedrawMeasures:pasteList];
		 	[[inScore pageView] removeEditRect];
		}
		index++;
	}
	[controller setActivity:NULL_ACTIVITY];
	[beatPosArray removeAllObjects];
	[actualBeatArray removeAllObjects];
}
/**********************************/
#define TS_ABOVE_OFFSET 17
/**********************************/
- (NSInteger)findIndexOfBeat:(float)pasteOffset in:(NSMutableArray *)actualBeatArray
{
	int counter;
	for (counter = 0; counter < [actualBeatArray count]; ++counter) {
		if (pasteOffset == 0.0) return 0;
		if (pasteOffset < [[actualBeatArray objectAtIndex:counter] floatValue]) return counter - 1;
	}
	return NSNotFound;
}
/**********************************/
- (void)mapPasteList:(NSMutableArray *)pArray :(int)startMeasure :(float)startBeat :(int)staffNum :(ScoreView *)score into:(NSMutableArray *)beatPosArray and:(NSMutableArray *)actualBeatArray
{
	float beatOffsetStart, beatOffsetEnd, deltaDur;
	float beatStretch = 1.0;
	float cOffset, newOffset;
	NSMutableArray *tempArray = [[NSMutableArray alloc] initWithCapacity:8];
	NSInteger bCounter = 0;
	int sVoice;
	id image, newImage;
	int counter = 0;
	float eBeat = 0.0;
	NWMoveableTimeSig *ts;
	SpatialTimeView *stv = [controller spatialTimeView];
	int stepsAbove = (stv ? [stv stepsAbove] : TS_ABOVE_OFFSET);
	float tsSize = (stv ? [stv fontSize] : 24.0);
//	float maxBeatOffset = ([actualBeatArray count] ? [[actualBeatArray lastObject] floatValue] : 0.0);
	
	if ([beatPosArray count] > 1) {
		for (counter = 0; counter < [pArray count]; ++counter) {
			image = [pArray objectAtIndex:counter];
			
            NSLog(@"routineCode is %d", [image routineCode]);
		
			// we have to find the beat number that the image should be pasted into...
			// then we can get the OffsetStart and the offsetEnd from the actualBeatArray
			bCounter = [self findIndexOfBeat:[image pasteOffset] in:actualBeatArray];
//			NSLog(@" the index is %d", bCounter);
			if (bCounter < [beatPosArray count] - 1 && bCounter != NSNotFound) {
				beatOffsetStart = [[beatPosArray objectAtIndex:bCounter] floatValue];
				beatOffsetEnd = [[beatPosArray objectAtIndex:bCounter + 1] floatValue];
				float beatDiffStart = [[actualBeatArray objectAtIndex:bCounter] floatValue];
				float beatDiffEnd = [[actualBeatArray objectAtIndex:bCounter + 1] floatValue];
//				NSLog(@"beatDif is %f %f", beatDiffStart, beatDiffEnd);
//				NSLog(@"offsetDif is %f %f", beatOffsetStart, beatOffsetEnd);

				beatStretch = (beatOffsetEnd - beatOffsetStart) / (beatDiffEnd - beatDiffStart);
//				NSLog(@"stretch is %f", beatStretch);
				
				cOffset = [image pasteOffset] - beatDiffStart;

				newOffset = durRound((cOffset  * beatStretch) + beatOffsetStart);
				
				if (newOffset > eBeat) eBeat = newOffset;
				if ([image routineCode] == TIMESIG) {
					ts = [[NWMoveableTimeSig alloc] init]; 
					[ts setRoutineCode:MOVETIMESIG];
					[ts setSaveStaffNum:[image saveStaffNum]];
					[ts setNum:[image num]];
					[ts setTSType:[image timeSigType]];
					[ts setNAScore:[image score]];
					[ts setImageID:[[image score] nextID]];
					[ts setPointSize:tsSize];
					[ts setPasteOffset:newOffset];
					[ts setSteps:stepsAbove];
					[pArray replaceObjectAtIndex:counter withObject:ts];
				}
				else if (isANote([image routineCode])) {
					newImage = [image convertToGraphicNote];
					if ([image startsTie] && [newImage startsTie]) {
						[newImage setTiedTo:[image tiedTo]];
						[[newImage tiedTo] setTiedFrom:newImage];
					}
					if ([image endsTie] && [newImage endsTie]) {
						[newImage setTiedFrom:[image tiedFrom]];
						[[newImage tiedFrom] setTiedTo:newImage];
					}
					[newImage setPasteOffset:newOffset];
					[newImage setSaveStaffNum:[image saveStaffNum]];
					[newImage setNADuration:[image noteDuration] * beatStretch];
					if (newOffset + ([image noteDuration] * beatStretch) > eBeat) eBeat = newOffset + ([image noteDuration] * beatStretch);
					[pArray replaceObjectAtIndex:counter withObject:newImage];
				}
				else if (isARest([image routineCode])) {
					newImage = [image convertToGraphicRest];
					[newImage setPasteOffset:newOffset];
					[newImage setNADuration:[image noteDuration] * beatStretch];
					if (newOffset + ([image noteDuration] * beatStretch) > eBeat) eBeat = newOffset + ([image noteDuration] * beatStretch);
					[pArray replaceObjectAtIndex:counter withObject:newImage];
				}
				else {
					[image setPasteOffset:newOffset];
				}
			}
			else {
				[pArray removeObjectAtIndex:counter];
				counter--;
			}
		}
		sVoice = staffNum * [score voicesPerStaff];
		
		deltaDur = eBeat - 0.25;

		[UNDOER setUndoType:DELETE_IMAGE];
		
		[self deleteImagesFrom:sVoice :sVoice for:deltaDur];
		[UNDOER setUndoType:ADD_PASTE];	
		[self exactPasteImages:pArray];
		[self adjustTimeSigPositions:pArray :stv];
	}
	[tempArray removeAllObjects];
}
/**********************************/
#define OFFSET_PROPORTION -12.0

- (void)adjustTimeSigPositions:(NSMutableArray *)pArray :(SpatialTimeView *)stv
{
	NSEnumerator *enum1 = [pArray objectEnumerator];
	id ts;
	float tsXOff = (stv ? [stv tsXOffset] : OFFSET_PROPORTION);
	float barlineXOff = (stv ? [stv barlineXOffset]  : OFFSET_PROPORTION);
	while ((ts = [enum1 nextObject])) {
		if ([ts routineCode] == MOVETIMESIG) {
			[ts setx1:[ts x1] + tsXOff];
			[ts setBeatPos:[[ts score] getBeatPosFromX:[ts x1] inMeasure:[ts measureNum]]];
		}
		else if ([ts routineCode] == MOVEBARLINE) {
			[ts setx1:[ts x1] + barlineXOff];
			[ts setBeatPos:[[ts score] getBeatPosFromX:[ts x1] inMeasure:[ts measureNum]]];
		}	
	}
}
/**********************************/
#define QUARTER_BEAT_VEL 70
#define QUARTER_BEAT_PITCH 60
#define SIXTEEN_BEAT_VEL 80
#define SIXTEEN_BEAT_PITCH 60
- (void)buildBeatPosArray:(ScoreView *)theScore :(int)startMeasure :(float)startBeat :(int)staffNum :(NSMutableArray *)beatPosArray :(NSMutableArray *)actualBeatArray
{
	id firstNote, prevNote;
	float beatPos = 0.0;
	float prevBeatPos = 0.0;
	BOOL isSixteenth = NO;
	int mNum = startMeasure;
	float beatIncrementer = 0.0;
	if (staffNum < [[theScore voices] count] / [theScore voicesPerStaff]) {
		firstNote = [theScore findFirstNoteOrRestIn:mNum++ onStaff:staffNum];
		while (!firstNote && mNum < [[theScore mInfoList] count]) {
			firstNote = [theScore findFirstNoteOrRestIn:mNum++ onStaff:staffNum];
		}
		if (firstNote) {
			if (isAnyNote([firstNote routineCode])) {
				if ([(NWNote *)firstNote velocity] == SIXTEEN_BEAT_VEL) {
					isSixteenth = YES;
				}
				else isSixteenth = NO;			
			}			
			beatPos = roundThree([[controller editor] calcDurFrom:startMeasure :startBeat to:[firstNote measureNum] :[firstNote beatPos] inScore:theScore]);
			if (beatPos >= 0.0) {
				[beatPosArray addObject:[NSNumber numberWithFloat:beatPos]];
				[actualBeatArray addObject:[NSNumber numberWithFloat:beatIncrementer]];
				if (isSixteenth) beatIncrementer += 0.25;
				else beatIncrementer += 1.0;
			}
			
			prevNote = firstNote;
			prevBeatPos = beatPos;
			while ((firstNote = [theScore findNextNoteOrRestAfter:prevNote])) {
				if (isAnyNote([firstNote routineCode])) {
					if ([(NWNote *)firstNote velocity] == SIXTEEN_BEAT_VEL) {
						isSixteenth = YES;
					}
					else isSixteenth = NO;			
				}
				beatPos = roundThree([[controller editor] calcDurFrom:[prevNote measureNum] :[prevNote beatPos] to:[firstNote measureNum] :[firstNote beatPos] inScore:theScore]);
				beatPos += prevBeatPos;
				[beatPosArray addObject:[NSNumber numberWithFloat:beatPos]];
				[actualBeatArray addObject:[NSNumber numberWithFloat:beatIncrementer]];
				if (isSixteenth) beatIncrementer += 0.25;
				else beatIncrementer += 1.0;
				prevNote = firstNote;
				prevBeatPos = beatPos;
			}
		}
	}
	[actualBeatArray addObject:[NSNumber numberWithFloat:beatIncrementer]];
//	NSLog(@"building beat position array");
//	int i;
//	for (i = 0; i < [beatPosArray count]; ++i) {
//		NSLog(@"BEAT IS %f  beatPos %.3f", [[actualBeatArray objectAtIndex:i] floatValue], [[beatPosArray objectAtIndex:i] floatValue]);
//	}
}
/**********************************/
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void)doPasteExactAt:(int)mNum :(float)bPos :(int)sNum
{
    NSInteger typeCount, index;
    NSPasteboard *pb = [NSPasteboard generalPasteboard];
    NSData	*data;
    NSArray *types = [pb types];
    NSMutableArray 	*pasteList;
   	NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
	typeCount = [types count];
	index = 0;
	while (index < typeCount) {
		NSString *currType = [types objectAtIndex:index];
		if ([currType isEqual:NoteAbilityPboardType]) {
			[UNDOER setUndoType:ADD_PASTE];
			data = [pb dataForType:currType];
			pasteList = [NSUnarchiver unarchiveObjectWithData:data];
			[self removeTimeSig:pasteList];
			[self recreateTies:pasteList];
			[self recreateGliss:pasteList];
			[self recreateTremoloBeam:pasteList];
			[self buildChords:pasteList :newList];
			[self recreateBeams:newList];
			[self recreateTuplets:newList];
			[self exactPasteImages:newList at:mNum :bPos :sNum];
			[self setRedrawMeasures:newList];
			break;
		}
		index++;
	}
	[[SCORE pageView] removeEditRect];
	[newList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)exactPasteImages:(NSMutableArray *)imageList at:(int)mNum :(float)beatPos :(int)sNum
{
    NSEnumerator *enum1;
    float durDistance,pinPos,calcPos;
    int pinMeasure,pinStaffNum, calcMeasure, newStaffNum;
    NWImage *image;
    int startStaff = sNum;
    float newBPos = [[[SCORE mInfoList] objectAtIndex:mNum] realBeat:beatPos];
    id firstImage = [self findFirstNote:imageList];
    if (firstImage) {
        NSMutableArray *mInfoList = [[firstImage score] mInfoList];
        pinMeasure = [firstImage measureNum];
        pinPos = [[mInfoList objectAtIndex:pinMeasure] realBeat:[firstImage beatPos]];
        pinStaffNum = [firstImage saveStaffNum];
        enum1 = [imageList objectEnumerator];
        while ((image = [enum1 nextObject])) {
            calcMeasure = mNum;
            durDistance = [image pasteOffset];
            if (isAGraceNote([image routineCode]) && [image pointSize] < DEFAULT_PTSIZE) {
                calcPos = [self calcNewPosGrace:&calcMeasure with:newBPos + durDistance];
            }
            else calcPos = [self calcNewPos:&calcMeasure with:newBPos + durDistance];
            newStaffNum = (startStaff + ([image saveStaffNum] - pinStaffNum));
            if (calcMeasure >= 0) [self directInsertImage:image at:calcMeasure :calcPos on:newStaffNum inScore:SCORE];
        }
        [self checkLyrics:imageList];
        [self reconnectSlurs:imageList];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (NWImage *)findTrueFirstNote:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NWImage *image;
    NWImage *returnImage = nil;
    float calcMB;
    float currentMB = 10000.0;
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            calcMB = ([image measureNum] * MEASURE_MULT) + [image beatPos];
            if (calcMB < currentMB) {
                currentMB = calcMB;
                returnImage = image;
            }
        }
    }
    return returnImage;
}
/**********************************/
- (NWImage *)findTrueLastNote:(NSMutableArray *)imageList
{
    NSEnumerator *enum1 = [imageList objectEnumerator];
    NWImage *image;
    NWImage *returnImage = nil;
    float calcMB;
    float currentMB = -1.0;
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            calcMB = ([image measureNum] * MEASURE_MULT) + [image beatPos];
            if (calcMB > currentMB) {
                currentMB = calcMB;
                returnImage = image;
            }
        }
    }
    return returnImage;
}
/**********************************/
/**********************************/
/**********************************/
/**********************************/
- (void)editBuildNewPedal:(int)pType
{
	int startMNum, endMNum,startStaffNum, endStaffNum;
	float startX, endX;
	NWExtendedPedal *image;
	ScoreView *score = SCORE;
	PageView *pageView = [score cPageView];
    [UNDOER setUndoType:ADD_IMAGE];
    if ([score whatFlag] == SELECT_SCORE) {
		startMNum = [pageView startMNum];
		endMNum = [pageView endMNum];
		endStaffNum = startStaffNum = [pageView startStaffNum];
		startX = [pageView startX];
		endX = [pageView endX];
		image = [self createNewPedal:startX :startMNum :endX :endMNum :startStaffNum inScore:score];
		[image setPedalType:pType];
		[UNDOER addNextImage:image];
    }
    [[SCORE pageView] removeEditRect];
    [self deselectEditList];
    [self setRedrawMeasures:[controller editList]];
    [[SCORE cPageView] setNeedsDisplay:YES];
}
/**********************************/
- (NWExtendedPedal *)createNewPedal:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum inScore:(ScoreView *)score
{
    int vNum;
	float y1, y2;
    NWExtendedPedal *theImage = [[NWExtendedPedal alloc] init];
	NWStaff *staff1 = [score findGStaffOfMeasure:mNum1 :staffNum];
	NWStaff *staff2 = [score findGStaffOfMeasure:mNum2 :staffNum];
	int steps = [self calcStepsBelow:x1 :mNum1 :x2 :mNum2 :staffNum inScore:score] - 2;
    [theImage setRoutineCode:EXTENDED_PEDAL];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
	y1 = [staff1 y1] + ([staff1 staffSpace] * steps);
	y2 = [staff2 y1] + ([staff2 staffSpace] * steps);
    vNum = ([staff1 gStaffNum] * [score voicesPerStaff]) + [score whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage setMeasureNum:mNum1];
    [theImage setMeasureNum2:mNum2];
    [theImage setBeatPos:[score getBeatPosFromX:x1 inMeasure:mNum1]];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
	[theImage setLineWidth:0.75];
	[theImage setLineColor:[controller lineColor]];
    [theImage setIsDottedLine:0];
	if (staff1 == staff2) {
		[theImage setStaffAssoc:staff1];
		[theImage setStaffAssoc2:staff2];
		[theImage countSteps];
		[theImage countSteps2];
		System *system1 = [score findSystemFromMeasure:mNum1];
		[theImage sety1:[[system1 lyricButtonOn:staff1] yPos]];
		[theImage sety2:[[system1 lyricButtonOn:staff2] yPos]];
	}
	else {
		[theImage setStaffAssoc:staff1];
		[theImage setStaffAssoc2:staff2];
		System *system1 = [score findSystemFromMeasure:mNum1];
		System *system2 = [score findSystemFromMeasure:mNum2];
		[theImage sety1:[[system1 lyricButtonOn:staff1] yPos]];
		[theImage sety2:[[system2 lyricButtonOn:staff2] yPos]];
		[theImage countSteps];
		[theImage countSteps2];
	}
	[theImage setIsSplit:SPLIT_PEDAL];
	[score addSplitGraphic:theImage];
	[[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum1]
	 addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum1]];
    return theImage;
}
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void)convertToAncient:(NSMutableArray *)eList
{
    NSMutableArray *noteList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    id image;
    NSEnumerator *enum1 = [eList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isANoteOrRest([image routineCode])) {
            [noteList addObject:image];
        }
    }
    NSMutableArray *insertArray = [[NSMutableArray alloc] initWithCapacity:[noteList count]];
    enum1 = [noteList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        id returnImage = [self createNewAncientUsing:image];
        if (returnImage) [insertArray addObject:returnImage];
    }
    [UNDOER setUndoType:ADD_PASTE];
    if ([insertArray count]) {
        enum1 = [insertArray objectEnumerator];
        while ((image = [enum1 nextObject])) {
            [UNDOER addNextImage:image];
        }
    }
    [self doDeleteWithList:noteList];
    [noteList removeAllObjects];
    [insertArray removeAllObjects];

}
/*---------------------------------------*/
/*---------------------------------------*/

- (NWAncient *)createNewAncientUsing:(id)image
{
    ScoreView *score = SCORE;
    if (score) {
        int mNum = [image measureNum];
        int vNum = [image voiceNum];
        float bPos = [image beatPos];
        NWStaff *staff = [image staffAssoc];
        int pitch = (isAnyNote([image routineCode]) ? [image keyNote] : 0);
        float dur = [image noteDuration];
        int tuplet = [image tuplet];
        int inTimeOf = [image inTimeOf];
        if (dur > 1.5) dur = 1.0;
        if (pitch < 58 && pitch != 0) return nil;
        if (pitch > 81) return nil;
        if (isAnyNote([image routineCode]) && [image tiedFrom] != nil) return nil;  // if it is part of a tie don't include it
        NWAncient *theImage = [[NWAncient alloc] init];
        [theImage setRoutineCode:ANCIENT];
        [theImage setPointSize:[score currentImageSize] * .75];
        [theImage setNAScore:score];
        [theImage setImageID:[score nextID]];
        [theImage setStaffAssoc:staff];
        [theImage setSteps:MID_STAFF_STEPS - (0 * VERTICAL_STEPS)];
        [theImage setVoiceNum:vNum];
        [theImage setBeatPos:bPos];
 //     [theImage setPitch:pitch];
        [theImage setNADuration:dur];
        [theImage setMeasureNum:mNum];
        [theImage setTupletValue:tuplet];
        [theImage setInTimeOf:inTimeOf];
        [theImage setx1:[score getXPosFromBeatPos:bPos inMeasure:mNum]];
        [theImage createAncientFrom:image];
        [theImage adjustToStaff];
        [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:theImage :bPos];
        [theImage getExtendedEraseRect];
        return theImage;
    }
    return nil;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)convertToWestern:(NSMutableArray *)eList
{
    NSMutableArray *noteList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    id image;
    NSEnumerator *enum1 = [eList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == CYPHER) {
            [noteList addObject:image];
        }
    }
    NSMutableArray *insertArray = [[NSMutableArray alloc] initWithCapacity:[noteList count]];
    enum1 = [noteList objectEnumerator];
    while ((image = [enum1 nextObject])) {
		id newImage = [[controller chooser] createNewNoteUsing:image];
        if (newImage) [insertArray addObject:newImage];
    }
    [UNDOER setUndoType:ADD_PASTE];
    if ([insertArray count]) {
        enum1 = [insertArray objectEnumerator];
        while ((image = [enum1 nextObject])) {
            [UNDOER addNextImage:image];
        }
    }
    [self doDeleteWithList:noteList];
    [noteList removeAllObjects];
    [insertArray removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)convertToCyperFromAncient:(NSMutableArray *)eList
{
    NSMutableArray *noteList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    id image;
    NSEnumerator *enum1 = [eList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == ANCIENT) {
            [noteList addObject:image];
        }
    }
    NSMutableArray *insertArray = [[NSMutableArray alloc] initWithCapacity:[noteList count]];
    enum1 = [noteList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        id newImage = [[controller chooser] createNewNoteFromAncientUsing:image];
        if (newImage) [insertArray addObject:newImage];
    }
    [UNDOER setUndoType:ADD_PASTE];
    if ([insertArray count]) {
        enum1 = [insertArray objectEnumerator];
        while ((image = [enum1 nextObject])) {
            [UNDOER addNextImage:image];
        }
    }
    [self doDeleteWithList:noteList];
    [noteList removeAllObjects];
    [self convertToCypher:insertArray inKey:0];
    [insertArray removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/


- (void)convertToCypher:(NSMutableArray *)eList inKey:(int)key
{
    NSMutableArray *noteList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    id image;
    NSEnumerator *enum1 = [eList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if (isANoteOrRest([image routineCode])) {
            [noteList addObject:image];
        }
    }
    NSMutableArray *insertArray = [[NSMutableArray alloc] initWithCapacity:[noteList count]];
    enum1 = [noteList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        [insertArray addObject:[self createNewCypherUsing:image inKey:key]];
        if ([image noteDuration] >= 2.0) {
            [insertArray addObject:[self createExtender:image :1.0 :key]];
        }
        if ([image noteDuration] >= 3.0) {
            [insertArray addObject:[self createExtender:image :2.0 :key]];
        }
        if ([image noteDuration] >= 4.0) {
            [insertArray addObject:[self createExtender:image :3.0 :key]];
        }
    }
    [UNDOER setUndoType:ADD_PASTE];
    if ([insertArray count]) {
        enum1 = [insertArray objectEnumerator];
        [self checkForCypherChords:insertArray];
        [self resetExtensions:insertArray];
        while ((image = [enum1 nextObject])) {
            [UNDOER addNextImage:image];
        }
    }
    [self doDeleteWithList:noteList];
    [noteList removeAllObjects];
    [insertArray removeAllObjects];
    
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)resetExtensions:(NSMutableArray *)array
{
    NSEnumerator *enum1 = [array objectEnumerator];
    NWCypher *image;
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == CYPHER && [[image cypher] pitch] == -1) {
            [image setPitch: -1];
            [[image cypher] setScaleDegree:EXTENDER];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void)checkForCypherChords:(NSMutableArray *)array
{
    int i, j;
    NWCypher *cImage, *checkImage;
    for (i = 0; i < [array count] - 1; ++i) {
        cImage = [array objectAtIndex:i];
        for (j = i+1; j < [array count]; ++j) {
            checkImage = [array objectAtIndex:j];
            if ([cImage measureNum] == [checkImage measureNum] &&
                [[cImage staffAssoc] gStaffNum] == [[checkImage staffAssoc] gStaffNum] &&
                [cImage beatPos] == [checkImage beatPos]) {
                if ([cImage pitch] > [checkImage pitch]) [checkImage setSteps:[checkImage steps] - VERTICAL_STEPS];  // remove the duration as well...
                else [cImage setSteps:[cImage steps] + VERTICAL_STEPS];
                [cImage adjustToStaff];
                [checkImage adjustToStaff];
               
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (NWCypher *)createExtender:(id)image :(float)beatOffset :(int)key
{
    ScoreView *score = SCORE;
    if (score) {
        int mNum = [image measureNum];
        int vNum = [image voiceNum];
        float bPos = [image beatPos];
        NWStaff *staff = [image staffAssoc];
        int pitch = (isAnyNote([image routineCode]) ? [image keyNote] : 0);
        float dur = 1.0;
        int tuplet = [image tuplet];
        int inTimeOf = [image inTimeOf];
        NWCypher *theImage = [[NWCypher alloc] init];
        [theImage setRoutineCode:CYPHER];
        [theImage setPointSize:[score currentImageSize] * .75];
        [theImage setNAScore:score];
        [theImage setImageID:[score nextID]];
        [theImage setStaffAssoc:staff];
        [theImage setSteps:MID_STAFF_STEPS - (0 * VERTICAL_STEPS)];
        [theImage setVoiceNum:vNum];
        [theImage setBeatPos:bPos + beatOffset];
        [theImage setPitch:pitch];
        [theImage setNADuration:dur];
        [theImage setMeasureNum:mNum];
        [theImage setTupletValue:tuplet];
        [theImage setInTimeOf:inTimeOf];
        [theImage setx1:[score getXPosFromBeatPos:bPos + beatOffset inMeasure:mNum]];
        [theImage createExtenderCypherFrom:image inKey:key];
        [theImage adjustToStaff];
        [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:theImage :bPos + beatOffset];
        [theImage getExtendedEraseRect];
        return theImage;
    }
    return nil;
}
/*---------------------------------------*/
/*---------------------------------------*/

NWCypher *previousTie;

- (NWCypher *)createNewCypherUsing:(id)image inKey:(int)key
{
     ScoreView *score = SCORE;
     if (score) {
        int mNum = [image measureNum];
        int vNum = [image voiceNum];
        float bPos = [image beatPos];
        NWStaff *staff = [image staffAssoc];
         int pitch = (isAnyNote([image routineCode]) ? [image keyNote] : 0);
        float dur = [image noteDuration];
        int tuplet = [image tuplet];
        int inTimeOf = [image inTimeOf];
         if (dur > 1.5) dur = 1.0;   // make it a quarter note...
         
        NWCypher *theImage = [[NWCypher alloc] init];
        [theImage setRoutineCode:CYPHER];
        [theImage setPointSize:[score currentImageSize] * .75];
        [theImage setNAScore:score];
        [theImage setImageID:[score nextID]];
        [theImage setStaffAssoc:staff];
        [theImage setSteps:MID_STAFF_STEPS - (0 * VERTICAL_STEPS)];
        [theImage setVoiceNum:vNum];
        [theImage setBeatPos:bPos];
        [theImage setPitch:pitch];
        [theImage setNADuration:dur];
        [theImage setMeasureNum:mNum];
        [theImage setTupletValue:tuplet];
        [theImage setInTimeOf:inTimeOf];
        [theImage setx1:[score getXPosFromBeatPos:bPos inMeasure:mNum]];
        [theImage createCypherFrom:image inKey:key];
        [theImage adjustToStaff];
         if (isAnyNote([image routineCode])) {
             if ([image tiedFrom] && previousTie != nil) {
                 NSLog(@"join the ties");
                 [theImage setTiedFrom:previousTie];
                 [previousTie setStartsTie:YES];
                 [previousTie setTiedTo:theImage];
             }
            if ([image startsTie] && [image tiedTo]) previousTie = theImage;
             else previousTie = nil;
         }
        [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum] addImage:theImage :bPos];
        [theImage getExtendedEraseRect];
         return theImage;
    }
    return nil;
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doDeleteWithList:(NSMutableArray *)imageList
{
    NSEnumerator *enum1;
    NWImage *image;
    [[SCORE pageView] removeEditRect];
    [self setEraseRect:imageList inScore:SCORE];
    [self removeTimeSig:imageList];
    enum1 = [imageList objectEnumerator];
    [UNDOER setUndoType:DELETE_IMAGE];
    while ((image = [enum1 nextObject])) {
        if (!isATuplet([image routineCode])) {
            [UNDOER addNextImage:image];
            [[[[SCORE voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] reversibleRemoveImage:image];
        }
    }
    [[SCORE pageView] removeEditRect];
    [SCORE clearEditListAndUpdate];
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)tieCypherNotes:(NSMutableArray *)eList
{
    if ([eList count]) {
        if ([eList count] == 1) {
            [self addPreviousCypher:eList];
        }
        if ([eList count] > 1) {
            [UNDOER setUndoType:TIE_NOTES];
            [UNDOER emptyCopyList];
            [UNDOER saveList:eList];
            [self doCypherTies:eList];
            [[SCORE pageView] removeEditRect];
            [self setRedrawMeasures:eList];
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)addPreviousCypher:(NSMutableArray *)imageList
{
    NSMutableArray *voices = [SCORE voices];
    id note = [imageList objectAtIndex:0];
    int vNum = [note voiceNum];
    int mNum = [note measureNum];
    id prevNote = [[[voices objectAtIndex:vNum] objectAtIndex:mNum]
                   cypherBefore:[note beatPos] withSteps:[note steps]];
    if (prevNote == nil && mNum > 0) {
        prevNote = [[[voices objectAtIndex:vNum] objectAtIndex:mNum - 1]
                    lastCypherInMeasureWithSteps:[note steps]];
    }
    if (prevNote) {
       [imageList insertObject:prevNote atIndex:0];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doCypherTies:(NSMutableArray *)imageList
{
    register int i, j;
    id image1, image2;
    if ([imageList count] > 1) {
        for (i = 0; i < [imageList count]-1; i++) {
            image1 = [imageList objectAtIndex:i];
            if ([image1 routineCode] == CYPHER) {
                for (j = i+1; j < [imageList count]; j++) {
                    image2 = [imageList objectAtIndex:j];
                    if ([image2 routineCode] == CYPHER) {
                        if ([controller forceTie] ||
                            ([image1 steps] == [image2 steps] &&
                             [image1 voiceNum] == [image2 voiceNum] &&
                             khAbs([image1 measureNum] - [image2 measureNum]) < 5)) {
                                [image1 setTiedTo:image2];
                                [image2 setTiedFrom:image1];
                                [image1 setStartsTie:YES];
                                [image2 setEndsTie:YES];
                                [image1 setDottedTie:[CONTROLLER getTieType]];
                                break;
                            }
                    }
                }
            }
        }
    }
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)convertToWesternFromAncient:(NSMutableArray *)eList
{
    NSMutableArray *noteList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    id image;
    NSEnumerator *enum1 = [eList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        if ([image routineCode] == ANCIENT) {
            [noteList addObject:image];
        }
    }
    NSMutableArray *insertArray = [[NSMutableArray alloc] initWithCapacity:[noteList count]];
    enum1 = [noteList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        id newImage = [[controller chooser] createNewNoteFromAncientUsing:image];
        if (newImage) [insertArray addObject:newImage];
    }
    [UNDOER setUndoType:ADD_PASTE];
    if ([insertArray count]) {
        enum1 = [insertArray objectEnumerator];
        while ((image = [enum1 nextObject])) {
            [UNDOER addNextImage:image];
        }
    }
    [self doDeleteWithList:noteList];
    [noteList removeAllObjects];
    [insertArray removeAllObjects];
}

/*---------------------------------------*/
/*---------------------------------------*/

- (void)deleteAllImagesInScore:(ScoreView *)score
{
    NSMutableArray *voices = [score voices];
    NSEnumerator *enum1 = [[score mInfoList] objectEnumerator];
    NSEnumerator *enum2;
    NSMutableArray *aVoice;
    Measure *vm;
    
    MeasureInfo *mInfo;
    while ((mInfo = [enum1 nextObject])) {
        if ([mInfo displayTimeSig] == YES) {
            [score forceRemoveTimeSigOn:[mInfo measureNum]];
        }
    }
    enum1 = [voices objectEnumerator];
   
     while ((aVoice = [enum1 nextObject])) {
        enum2 = [aVoice objectEnumerator];
        while ((vm = [enum2 nextObject])) {
            if ([vm isKindOfClass:[Measure class]]) {
                [vm preRelease];
                [[vm noteList] removeAllObjects];
            }
        }
     }
}
/*---------------------------------------*/
/*---------------------------------------*/

// used for Open Music import
- (void)exactPasteImagesFromBeginning:(NSMutableArray *)imageList inScore:(ScoreView *)score
{
    NSEnumerator *enum1;
    float durDistance,pinPos,calcPos;
    int pinMeasure,pinStaffNum, calcMeasure, newStaffNum;
    NWImage *image;
    int startStaff = 0;
    float newBPos = 0.0;
    pinMeasure = 0;
    pinPos = 0.0;
    pinStaffNum = 0;
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        calcMeasure = 0;
        durDistance = [image pasteOffset];
        if (isAGraceNote([image routineCode]) && [image pointSize] < DEFAULT_PTSIZE) {
            calcPos = [self calcNewPosGrace:&calcMeasure with:newBPos + durDistance];
        }
        else calcPos = [self calcNewPos:&calcMeasure with:newBPos + durDistance inScore:score];
        newStaffNum = (startStaff + ([image saveStaffNum] - pinStaffNum));
        if (calcMeasure >= 0) [self directInsertImage:image at:calcMeasure :calcPos on:newStaffNum inScore:score];
    }
    [self checkLyrics:imageList];
    [self reconnectSlurs:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

/*---------------------------------------*/
/*---------------------------------------*/

- (void)exactPasteImages:(NSMutableArray *)imageList inScore:(ScoreView *)score
{
    NSEnumerator *enum1;
    float durDistance,pinPos,calcPos;
    int pinMeasure,pinStaffNum, calcMeasure, newStaffNum;
    NWImage *image;
    int startStaff = [score staffNumber];
    float newBPos = [[[score mInfoList] objectAtIndex:[score cMeasure]]
                     realBeat:[score beatCounter]];
    pinMeasure = 0;
    pinPos = 0.0;
    pinStaffNum = 0;
    enum1 = [imageList objectEnumerator];
    while ((image = [enum1 nextObject])) {
        calcMeasure = [score cMeasure];
        durDistance = [image pasteOffset];
        if (isAGraceNote([image routineCode]) && [image pointSize] < DEFAULT_PTSIZE) {
            calcPos = [self calcNewPosGrace:&calcMeasure with:newBPos + durDistance];
        }
        else calcPos = [self calcNewPos:&calcMeasure with:newBPos + durDistance inScore:score];
        newStaffNum = (startStaff + ([image saveStaffNum] - pinStaffNum));
        if (calcMeasure >= 0) [self directInsertImage:image at:calcMeasure :calcPos on:newStaffNum inScore:score];
    }
    [self checkLyrics:imageList];
    [self reconnectSlurs:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (void)doSingleBeamWith:(NSMutableArray *)origList inScore:(ScoreView *)score
{
    int vNum,mNum;
    System *system;
    NWBeam *theBeam;
    id image;
    NSEnumerator *enum1 = [origList objectEnumerator];
    NSMutableArray *imageList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NSMutableArray *newList = [[NSMutableArray alloc] initWithCapacity:BEAM_LIST];
    NWImage *firstNote = [self firstNote:origList];
    if (firstNote) {
        vNum = [firstNote voiceNum];
        mNum = [firstNote measureNum];
        system = [score findSystemFromMeasure:[firstNote measureNum]];
        while ((image = [enum1 nextObject])) {
            if (isAnyNoteOrRest([image routineCode])
                && ([score findSystemFromMeasure:[image measureNum]] == system)) {
                [imageList addObject:image];
            }
        }
        if ([imageList count] > 1) {
            [UNDOER saveList:imageList];
            enum1 = [imageList objectEnumerator];
            while ((image = [enum1 nextObject])) {
                if ([image isBeamed]) {
                    theBeam = [image beam];
                    [UNDOER addExtraImages:[theBeam noteList]];
                    [theBeam removeBeam];
                    [theBeam softRemoveSubBeams];
                }
            }
            [self transferImages:imageList :newList toVoice:vNum];
            [self sortNotes:newList];
            [[controller chooser] makeBeamNoDraw:newList inScore:score];
        }
    }
    [imageList removeAllObjects];
    [newList removeAllObjects];
}
/*---------------------------------------*/
/*---------------------------------------*/

- (float)calcNewPos:(int *)stMeasure with:(float)addDist inScore:(ScoreView *)score
{
    id page;
    float maxDur = [[[score mInfoList] objectAtIndex:*stMeasure] fullMeasureDur];
    if (addDist < MIN_BEAT) {
        while (addDist < MIN_BEAT && *stMeasure >= 0) {
            *stMeasure = *stMeasure - 1;
            if (*stMeasure < 0) {
                *stMeasure = 0;
                return 0.0;
            }
            maxDur = [[[score mInfoList] objectAtIndex:*stMeasure] fullMeasureDur];
            addDist += maxDur;
        }
        return addDist;
    }
    else {
        while (addDist >= maxDur) {
            *stMeasure = *stMeasure + 1;
            addDist -= maxDur;
            page = [score findPageOfMeasure:*stMeasure];
            maxDur = [[[score mInfoList] objectAtIndex:*stMeasure] fullMeasureDur];
        }
        return addDist;
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
// in this version, there are no new imageIDs generated so slurs can be reconnected
// since all the images have been removed already there should be no issues
// with duplicated imageIDs
/*---------------------------------------*/
/*---------------------------------------*/
- (void)directInsertImageShift:(NWImage *)image at:(int)calcMeasure :(float)calcPos
                              on:(int)newStaffNum inScore:(id)pasteScore
{
    int saveStaff, chordStaff;
    NWStaff *wStaff;
    id cImage;
    NSEnumerator *enum1;
    NSMutableArray *staffList = [[pasteScore findSystemFromMeasure:calcMeasure] staffList];
    if (newStaffNum >= 0 && newStaffNum < [staffList count]) {
        wStaff = [staffList objectAtIndex:newStaffNum];
        [image setMeasureNum:calcMeasure];
        [image setBeatPos:[[[pasteScore mInfoList] objectAtIndex:calcMeasure]
                        beatsFromDuration:calcPos]];
//        [image setNAScore:pasteScore];
//        if (isAChord([image routineCode])) {
//            enum1 = [[(NWChord *)image noteList] objectEnumerator];
//            while ((cImage = [enum1 nextObject])) {
//                [cImage setImageID:[pasteScore nextID]];
//            }
//        }
//        [image setImageID:[pasteScore nextID]];
        saveStaff = [image saveStaffNum];
        if (isAChord([image routineCode])) {
            [image setStaffAssoc:wStaff];
            enum1 = [[(NWChord *)image noteList] objectEnumerator];
            while ((cImage = [enum1 nextObject])) {
                chordStaff = [cImage saveStaffNum];
                if (chordStaff != saveStaff) {
                    chordStaff = (chordStaff - saveStaff) + newStaffNum;
                    if (chordStaff >= 0 && chordStaff < [staffList count]) {
                        [cImage setStaffAssoc:[staffList objectAtIndex:chordStaff]];
                    }
                }
            }
        }
        else [image setStaffAssoc:wStaff];
        [image setVoiceNum:([image voiceNum] % [pasteScore voicesPerStaff]) +
            ([[image staffAssoc] gStaffNum] * [pasteScore voicesPerStaff])];
        if (isAnyNote([image routineCode]) || isANoteWriterNote([image routineCode]))
            [self recalcNote:(NWNote *)image on:wStaff inScore:pasteScore];
        if (isAnyRest([image routineCode])) [self recalcRest:(NWRest *)image inScore:pasteScore];
        if (isAGraphic([image routineCode])) [self recalcGraphic:(NWGraphics *)image inScore:pasteScore];
        if (isASlur([image routineCode])) [self recalcSlur:(NWSlur *)image inScore:pasteScore];
        [image adjustToStaff];
        [image adjustToSpine];
        if (isATextImage([image routineCode])) {
//            if ([image steps] > STEPS_ABOVE) [image setSteps:STEPS_ABOVE];
//            else if ([image steps] < STEPS_BELOW) [image setSteps:STEPS_BELOW];
            [(NWText *)image adjustNewText];
        }
        if ([image routineCode] == IMPORT_BPF) {
            [(NWImportBPF *)image setbpfID:[pasteScore nextID]];
            [(NWImportBPF *)image adjustNewBPF];
        }
        [[[[pasteScore voices] objectAtIndex:[image voiceNum]] objectAtIndex:[image measureNum]] addAnyImage:image];
//        [[pasteScore undoer] addNextImage:image];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)editBuildLineWithType:(int)lType :(BOOL)hasDash
{
    int startMNum, endMNum,startStaffNum, endStaffNum, i;
    float startX, endX;
    NWGraphics *image;
    ScoreView *score = SCORE;
    BOOL stillLooping = YES;
    PageView *pageView = [score cPageView];
    NSMutableArray *imageList = [NSMutableArray arrayWithCapacity:2];
    [UNDOER setUndoType:ADD_IMAGE];
    if ([score whatFlag] == SELECT_SCORE) {
        startMNum = [pageView startMNum];
        endMNum = [pageView endMNum];
        startStaffNum = [pageView startStaffNum];
        endStaffNum = [pageView endStaffNum];
        startX = [pageView startX];
        endX = [pageView endX];
        i = startStaffNum;
        while (stillLooping) {
            image = [self createLine:startX :startMNum :endX :endMNum :i :lType :hasDash inScore:score];
            [UNDOER addNextImage:image];
            
            if (i == endStaffNum) stillLooping = NO;
            else {
                i = [score nextGlobalStaff:i];
                if (i == NO_STAFF) stillLooping = NO;
            }
        }
    }
    [[SCORE pageView] removeEditRect];
    [self setRedrawMeasures:imageList];
    [imageList removeAllObjects];
    [[SCORE cPageView] setNeedsDisplay:YES];
    
}
/*---------------------------------------*/
/*---------------------------------------*/
- (NWGraphics *)createLine:(float)x1 :(int)mNum1 :(float)x2 :(int)mNum2 :(int)staffNum :(int)lType :(BOOL)hasDash inScore:(ScoreView *)score
{
    int vNum;
    float y1, y2;
    NWGraphics *theImage = [[NWGraphics alloc] init];
    NWStaff *staff1 = [score findGStaffOfMeasure:mNum1 :staffNum];
    NWStaff *staff2 = [score findGStaffOfMeasure:mNum2 :staffNum];
    [theImage setRoutineCode:LINEHOR];
    [theImage setPointSize:[score currentImageSize]];
    [theImage setx1:x1];
    [theImage setx2:x2];
    [theImage setNAScore:score];
    [theImage setImageID:[score nextID]];
    y1 = [staff1 y1] + ([staff1 staffSpace] * DEF_OCTAVA_STEPS);
    y2 = [staff2 y1] + ([staff2 staffSpace] * DEF_OCTAVA_STEPS);
    vNum = ([staff1 gStaffNum] * [score voicesPerStaff]) + [score whichStemButton];
    [theImage setVoiceNum:vNum];
    [theImage setMeasureNum:mNum1];
    [theImage setMeasureNum2:mNum2];
    [theImage setBeatPos:[score getBeatPosFromX:x1 inMeasure:mNum1]];
    [theImage setBeatPos2:[score getBeatPosFromX:x2 inMeasure:mNum2]];
    
    
    [theImage setLineWidth:[controller lineWidth]];
    [theImage setLineColor:[controller lineColor]];
    [theImage setTheLineType:lType];
    [theImage setIsDottedLine:hasDash];
    
    if (staff1 == staff2) {
        [theImage setStaffAssoc:staff1];
        [theImage setStaffAssoc2:staff2];
        [theImage setSteps:DEF_OCTAVA_STEPS];
        [theImage setSteps2:DEF_OCTAVA_STEPS];
        [theImage sety1:y1];
        [theImage sety2:y2];
    }
    else {
        [theImage setStaffAssoc:staff1];
        [theImage setStaffAssoc2:staff2];
        [theImage setIsSplit:SPLIT_LINE];
        [theImage sety1:y1];
        [theImage sety2:y2];
        [theImage setSteps:DEF_OCTAVA_STEPS];
        [theImage setSteps2:DEF_OCTAVA_STEPS];
        [score addSplitGraphic:theImage];
    }
    [[[[score voices] objectAtIndex:vNum] objectAtIndex:mNum1]
     addImage:theImage :[score getBeatPosFromX:x1 inMeasure:mNum1]];
    return theImage;
}
/*---------------------------------------*/
/*---------------------------------------*/
-  (void)deselectEditList
{
    NSMutableArray *eList = [controller editList];
    for (NWImage *image in eList) {
        [image clearSelectedCP];
        [image setIsSelected:NO];
    }
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)editSetTuning:(int)cents
{
    NWNote *image;
    ScoreView *score = SCORE;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    [self setEraseRect:imageList inScore:score];
    [[score undoer] setUndoType:UNDO_TUNING];
    [[score undoer] setNAScore:score];
    [[score undoer] emptyCopyList];
    [[score pageView] removeEditRect];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [[score undoer] saveCopy:image];
            [image setTuningValue:cents];
        }
    }
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/
- (void)editClearTuning
{
    NWNote *image;
    ScoreView *score = SCORE;
    NSMutableArray *imageList = [controller editList];
    NSEnumerator *enum1 = [imageList objectEnumerator];
    [self setEraseRect:imageList inScore:score];
    [[score undoer] setUndoType:UNDO_TUNING];
    [[score undoer] setNAScore:score];
    [[score undoer] emptyCopyList];
    [[score pageView] removeEditRect];
    while ((image = [enum1 nextObject])) {
        if (isAnyNote([image routineCode])) {
            [[score undoer] saveCopy:image];
            [image setTuningValue:0];
        }
    }
    [self setRedrawMeasures:imageList];
}
/*---------------------------------------*/
/*---------------------------------------*/
// gather all extra notes into the EditList and cut them...

- (void)editCleanupPart:(NSInteger)whichPart
{
    ScoreView *score = SCORE;
    if (score) {
        [score clearEditList];
        NSMutableArray *eList = [CONTROLLER editList];
        NSMutableArray *voices = [score voices] ;
        for (NSMutableArray *voiceList in voices) {
            for (Measure *m in voiceList) {
                for (NWImage *image in [m noteList]) {
                    if (isAChord([image routineCode])) {
                        [(NWChord *)image cleansePart:eList :(int)whichPart];
                    }
                }
            }
        }
        if ([eList count]) {
            [self doCut];
        }
    }
}
@end
