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

/************
CONTENTS OF FILE:
implementation of BeamView (subClass of View)
*************/
/*********************************************************************/
#import "NWAll.h"
/*********************************************************************/

@implementation BeamView

/*********************************************************************/

#ifdef NA_VERSION_2
	#define MAX_BEAMS 13
	#define MAX_SHORT_BEAMS 14
	#define START_X 15.0
	#define BETWEEN 20.0				
	#define BEAM_BETWEEN 21.0
	#define START_Y 48.0
	#define STEM_HEIGHT 35.0
	#define SBEAM_LENGTH 8.0
	#define BEAM_THICK 4.0
	#define BEAM_HEIGHT 6.0
#else
	#define MAX_BEAMS 13
	#define MAX_SHORT_BEAMS 14
	#define START_X 18.0
	#define BETWEEN 16.0				
	#define BEAM_BETWEEN 17.0
	#define START_Y 40.0
	#define STEM_HEIGHT 28.0
	#define SBEAM_LENGTH 8.0
	#define BEAM_THICK 4.0
	#define BEAM_HEIGHT 6.0
#endif
/*********************************************************************/
static int maxNotes;
static id lastBeam = nil;
/*********************************************************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    return self;


}
/***************************************/
#ifdef NA_VERSION_3
- (void)clearLastBeam
{
    lastBeam = nil;
}
#endif
/***************************************/
#ifdef NA_VERSION_3
- (void)loadNextBeam:sender
{    
    NWBeam *theBeam = [CONTROLLER nextBeam:lastBeam];
    if (theBeam) [self fillArrayFrom:theBeam];
    else lastBeam = nil;
}
#endif
/****************************/
- (void)clearArrays
{
    register int i;
    for (i = 0; i < MAX_BEAMS; i++) {
        [[mainBeams cellAtRow:0 column:i] setIntValue:0];
        [[shortBeams cellAtRow:0 column:i] setIntValue:0];
    }
    [[shortBeams cellAtRow:0 column:MAX_SHORT_BEAMS - 1] setIntValue:0];
}
/****************************/
- (void)doClear
{
    [self clear];
    [self display];
}
/****************************/
- (void)clearBeam:sender
{
    [self doClear];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/****************************/
- (void)clear
{
    register int i;
    for (i = 0; i < MAX_BEAMS; i++) {
        [[mainBeams cellAtRow:0 column:i] setIntValue:0];
        [[shortBeams cellAtRow:0 column:i] setIntValue:0];
    }
    [[shortBeams cellAtRow:0 column:MAX_SHORT_BEAMS - 1] setIntValue:0];
    [directionButtons setState:SB_RIGHT atRow:0 column:0];
    for (i = 1; i < MAX_SHORT_BEAMS; i++) {
        [directionButtons setState:SB_LEFT atRow:0 column:i];
    }
}
/****************************/
- (void)setNumNotes:(int)max
{
    register int i;
    maxNotes = max;
    for (i = 0; i < MAX_BEAMS; i++) {
        if (i < max - 1) [[mainBeams cellAtRow:0 column:i] setEnabled:YES];
        else [[mainBeams cellAtRow:0 column:i] setEnabled:NO];
    }
    for (i = 0; i < MAX_SHORT_BEAMS; i++) {
        if (i < max) [[shortBeams cellAtRow:0 column:i] setEnabled:YES];
        else [[shortBeams cellAtRow:0 column:i] setEnabled:NO];
    }
}
/****************************/
- (void)straightenBeam:sender
{
    if (lastBeam) {
        [self fixBeam:lastBeam];
        [[controller editor] redrawBeam:lastBeam];
        lastBeam = [controller nextBeam:lastBeam];
        [self clear];
        [self fillArrayFrom:lastBeam];
    }
    else {
        [self doClear];
    }
    /***********/
//    [[controller undoer] clearUndo];
    /***********/
    [[controller scoreView] setEditMode:NULL_MODE];
    [[[controller scoreView] pageView] removeEditRect];
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
}
/****************************/
- (void)changeBeam:sender
{
#ifdef NA_VERSION_2
	if (!lastBeam) {
        lastBeam = [controller nextBeam:nil];
        [self clear];
        [self fillArrayFrom:lastBeam];
    }
    else {
        [self alterBeam:lastBeam];
        [[controller editor] redrawBeam:lastBeam];
        lastBeam = [controller nextBeam:lastBeam];
        [self clear];
        [self fillArrayFrom:lastBeam];
    }
#else
    if (!lastBeam) {
        lastBeam = [controller nextBeam:nil];
        if (!lastBeam) {
            [self clear];
            [self setNumNotes:0];
            [self display];
        }
        else {
            [self clear];
            [self fillArrayFrom:lastBeam];
       }
    }
    if (lastBeam) {
        [self alterBeam:lastBeam];
        [[controller editor] redrawBeam:lastBeam];
        lastBeam = [controller nextBeam:lastBeam];
        if (!lastBeam) {
            [self clear];
            [self setNumNotes:0];
            [self display];
        }
        else {
            [self clear];
            [self fillArrayFrom:lastBeam];
        }
    }
#endif
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
    [[controller scoreView] setEditMode:NULL_MODE];
    [[[controller scoreView] pageView] removeEditRect];
}
/*******************************/
- (void)fillArrayFrom:(NWBeam *)beam
{
    int counter = 1;
    int bValue;
    id sNote,eNote, sBeam;
    NSEnumerator *enum1;
    maxNotes = 0;
    if (beam) {
        lastBeam = beam;
//        if ([[beam noteList] count] <= MAX_SHORT_BEAMS) {
            [self setNumNotes:(int)[[beam noteList] count]];
            enum1 = [[beam subBeams] objectEnumerator];
            while ((sBeam = [enum1 nextObject]) && counter <= MAX_SHORT_BEAMS ) {
                sNote = [sBeam startNote];
                eNote = [sBeam endNote];
                bValue = [sBeam numBeams];
                if (eNote == sNote) {
                    [[shortBeams cellAtRow:0 column:counter - 1] setIntValue:bValue];
                    [[directionButtons cellAtRow:0 column:counter - 1] setState:[sBeam shortBeamDirection]];
                }
                else {
                    while (counter < [[beam noteList] count] && ([[beam noteList] objectAtIndex:counter] != eNote)) {
                        [[mainBeams cellAtRow:0 column:counter - 1] setIntValue:bValue];
                        counter++;
                    }
                    [[mainBeams cellAtRow:0 column:counter - 1] setIntValue:bValue];
                    counter++;
                }
            }
//        }
    }
    [self display];
}
/****************************/
/* ask the main beam to straighten by deciding whether to adjust the last note up
or down depending on the beam direction
*/
/****************************/
- (void)fixBeam:(NWBeam *)beam
{
    int dir;
    NSMutableArray *nList;
    NWImage *sNote, *eNote;
    if (beam) {
        nList = [beam noteList];
        sNote = [nList objectAtIndex:0];
        eNote = [nList lastObject];
        dir = [beam startDirection];
        if (dir == DOWN) {
            if ([sNote y2] > [eNote y2])
                [beam adjust:eNote to:[sNote y2]];
            else [beam adjust:sNote to :[eNote y2]];
        }
        else {
            if ([sNote y2] < [eNote y2])
                [beam adjust:eNote to:[sNote y2]];
            else [beam adjust:sNote to :[eNote y2]];
        }
    }
}
/****************************/
- (void)alterBeam:(NWBeam *)beam
{
    int nCount,bCount,sCount,mainValue,shortValue, whichCell;
    NSMutableArray *nList,*sBeams;
    nCount = bCount = sCount = mainValue = shortValue = 0;
    if (beam) {
        nList = [beam noteList];
        sBeams = [beam subBeams];
        while (nCount < [nList count] - 1) {
			mainValue = [[mainBeams cellAtRow:0 column:nCount] intValue];
			shortValue = [[shortBeams cellAtRow:0 column:nCount] intValue];
			if (shortValue != 0 && shortValue != mainValue &&
				sCount == nCount) {
				[self checkBeamSize:beam :bCount];
				[[sBeams objectAtIndex:bCount] setNumBeams:shortValue];
				[[sBeams objectAtIndex:bCount] setStartNote:
					[nList objectAtIndex:nCount]];
				[[sBeams objectAtIndex:bCount] setEndNote:
					[nList objectAtIndex:nCount]];
				[[sBeams objectAtIndex:bCount] setShortBeamDirection:
					(int)[(NSButton *)[directionButtons cellAtRow:0 column:nCount] state]];
				bCount++;
				sCount++;
            }
            else {
                [self checkBeamSize:beam :bCount];
                [[sBeams objectAtIndex:bCount] setNumBeams:mainValue];
                [[sBeams objectAtIndex:bCount] setStartNote:[nList objectAtIndex:nCount]];
                nCount++;
                /**********/
                whichCell = nCount;
				if (whichCell > MAX_BEAMS - 1) {
					nCount = (int)[nList count] -1;
				}
				else {
					while (mainValue == [[mainBeams cellAtRow:0 column:whichCell] intValue] &&
							nCount < [nList count] - 1 &&
							([[shortBeams cellAtRow:0 column:whichCell] intValue] == mainValue ||
							[[shortBeams cellAtRow:0 column:whichCell] intValue] == 0)) {
						nCount++;
						if (whichCell < MAX_BEAMS - 1) whichCell++;
						else {
							nCount = (int)[nList count] -1;
						}
					}
                }
                /*********/
                [[sBeams objectAtIndex:bCount] setEndNote:[nList objectAtIndex:nCount]];
                bCount++;
                sCount = nCount;
            }
        }
        if (nCount == [nList count] - 1 && nCount < MAX_SHORT_BEAMS) {
            shortValue = [[shortBeams cellAtRow:0 column:nCount] intValue];
            if (shortValue != 0 && shortValue != mainValue) {
                [self checkBeamSize:beam :bCount];
                [[sBeams objectAtIndex:bCount] setNumBeams:shortValue];
                [[sBeams objectAtIndex:bCount] setStartNote:[nList objectAtIndex:nCount]];
                [[sBeams objectAtIndex:bCount] setEndNote:[nList objectAtIndex:nCount]];
                [[sBeams objectAtIndex:bCount] setShortBeamDirection:
                   (int)[(NSButton *)[directionButtons cellAtRow:0 column:nCount] state]];
                bCount++;
            }
        }
    }
    [self reduceBeamSize:beam :bCount];
    /***********/
//    [[controller undoer] clearUndo];
    /***********/
}
/****************************/
- (void)checkBeamSize:(NWBeam *)beam :(int)size
{
    NWSubBeam *newBeam;
    if ([[beam subBeams] count] <= size) {
        newBeam = [[NWSubBeam alloc] init];
        [newBeam setStartNote:[[beam noteList] lastObject]];
        [newBeam setEndNote:[[beam noteList] lastObject]];
        [newBeam setNumBeams:0];
        [newBeam setBeamDirection:[[[beam subBeams] lastObject] direction]];
        [newBeam setMasterBeam:beam];
        [[beam subBeams] addObject:newBeam];
    }
}
/****************************/
- (void)reduceBeamSize:(NWBeam *)beam :(int)size
{
    while ([[beam subBeams] count] > size) {
        [[beam subBeams] removeLastObject];
    }
}
/****************************/
- (void)displayBeam:sender
{
    [self display];
#ifdef NA_VERSION_2
    [[NSApp mainWindow] makeKeyAndOrderFront:self];
#endif
}
/****************************/
- (void)updateBeam:sender
{
    [self display];
}
/****************************/
- (void)drawRect:(NSRect)rects
{
    register int i,j;
    int numBeams = 0;
    int shorts = 0;
    float xPos = START_X;
    float yPos = START_Y;
    int drawMax = (maxNotes < MAX_SHORT_BEAMS ? maxNotes : MAX_SHORT_BEAMS);
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
#ifdef NA_VERSION_2
    [[NSColor blackColor] set];
#else
    [[NSColor blueColor] set];
#endif
    NSFrameRectWithWidth([self bounds], 1.0);
    for (i = 0; i < drawMax; i++) {
        [DRAWER drawRLineWithWidth:xPos : START_Y : 0.0 : -STEM_HEIGHT : 1.0];
        xPos += BETWEEN;
     }
    xPos = START_X;
    for (i = 0; i < drawMax - 1; i++) {
        yPos = START_Y + 2.0;
        numBeams = [[mainBeams cellAtRow:0 column:i] intValue];
        for (j = 0; j < numBeams; j++) {
            [DRAWER PSDrawBeam:xPos :yPos :xPos + BEAM_BETWEEN :yPos : -BEAM_THICK];
            yPos -= BEAM_HEIGHT;
        }
        shorts = [[shortBeams cellAtRow:0 column:i] intValue];
        if (shorts != 0 && shorts != numBeams) {
            [self shortBeam:xPos :START_Y + 2.0 :shorts
            :(int)[(NSButton *)[directionButtons cellAtRow:0 column:i] state]];
        }
        xPos += BETWEEN;
    }
    shorts = [[shortBeams cellAtRow:0 column:maxNotes - 1] intValue];
    if (shorts != 0 && shorts != numBeams) {
        [self shortBeam:xPos :START_Y + 2.0 :shorts :(int)[(NSButton *)[directionButtons cellAtRow:0 column:maxNotes - 1] state]];
    }
}
/****************************/
- (void)shortBeam:(float)xPos :(float)yPos :(int)numBeams :(int)whichSide
{
    register int i;
    for (i = 0; i < numBeams; i++) {
        if (whichSide == SB_RIGHT)
            [DRAWER PSDrawBeam:xPos :yPos :xPos + SBEAM_LENGTH : yPos : -BEAM_THICK];
        else [DRAWER PSDrawBeam:xPos :yPos :xPos - SBEAM_LENGTH : yPos : -BEAM_THICK];
        yPos -= BEAM_HEIGHT;
    }
}
/****************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/****************************/
@end
