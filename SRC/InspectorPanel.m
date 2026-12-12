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
CONTENTS OF FILE:	implementation of InspectorPanel (subClass of Panel)
*************/
/*********************************************************************/
#import <strings.h>
#import "NWAll.h"
/***************************************/
#define FIRST_LIST 0
#define SECOND_LIST 18
#define ACCIDENTAL_VIEW 0
#define ARTICULATION_VIEW 1
#define BARLINE_VIEW 2
#define EDIT_BEAM_VIEW 3
#define BEAT_GROUPING_VIEW 4
#define DELETE_PAGE_VIEW 7
#define EDITFILTER_VIEW 8
#define FERMATA_VIEW 9
#define FILLDOWN_VIEW 10
#define GLISS_VIEW 11
#define GRAPHICS_VIEW 12
#define INFO_VIEW 13
#define KEYSIG_VIEW 14
#define LINETYPES_VIEW 15
#define MAPPITCH_VIEW 16
#define MEASURESIN_VIEW 17
#define MNUM_VIEW 18
#define MNUM_VIEW2 19
#define NOTE_ATTRIBUTES_VIEW 20
#define MIDI_VIEW 23
#define TIMESIG_VIEW 32
#define MTIMESIG_VIEW 33
#define NUM_INFO_FIELDS 8
/***************************************/
@implementation InspectorPanel
/***************************************/
/***************************************/
static NWImage	*lastImage = nil;
static NSFont *plainFont, *boldFont;
static	NSMutableArray	*paneList = nil;

#import "imageInfo.h"
/***************************************/
- (void)loadPanes
{
    boldFont = [NSFont fontWithName:@"LucidaGrande-Bold" size:12.0];
    plainFont = [NSFont fontWithName:@"LucidaGrande" size:12.0];
    paneList = [[NSMutableArray alloc] initWithCapacity:36]; //MAR09
    [paneList addObject:accidentalsPane];
    [paneList addObject:articulationsPane];
    [paneList addObject:barlinesPane];
    [paneList addObject:beamsPane];
    [paneList addObject:beatGroupingPane];
    [paneList addObject:bracesPane];
    [paneList addObject:insertClefPane];
    [paneList addObject:deletePane];
    [paneList addObject:editFilterPane];
    [paneList addObject:fermataPane];
    [paneList addObject:fillPane];
    [paneList addObject:glissPane];
    [paneList addObject:graphicsPane];
    [paneList addObject:infoPane];
    [paneList addObject:keySigPane];
    [paneList addObject:lineTypesPane];
    [paneList addObject:mapPitchesPane];
    [paneList addObject:measurePane];
    [paneList addObject:mNumPane];
    [paneList addObject:mNum2Pane];
    [paneList addObject:noteAttributesPane];
    [paneList addObject:pageNumbersPane];
    [paneList addObject:partialMeasurePane];
    [paneList addObject:playbackPane];
    [paneList addObject:shiftImagesPane];
    [paneList addObject:staffAddPane];
    [paneList addObject:staffAttributesPane];
    [paneList addObject:staffHidePane];
    [paneList addObject:staffSpacingPane];
    [paneList addObject:symbolsPane];
    [paneList addObject:systemsPane];
    [paneList addObject:tiesPane];
    [paneList addObject:timeSigPane];
    [paneList addObject:mTimeSigPane];
    [paneList addObject:transpositionPane];
    [paneList addObject:tremoloPane];
}
/***************************************/
- (void)showInspector:(int)inspectNum
{
    if (!paneList) [self loadPanes];
    [inspectorView setDocumentView:[paneList objectAtIndex:inspectNum]];
    if (inspectNum == INFO_VIEW) [self getFirstImage];
    else if (inspectNum == EDIT_BEAM_VIEW) [self getFirstBeam];
    else if (inspectNum == TIMESIG_VIEW) [CONTROLLER resetTSView];
    else if (inspectNum == MTIMESIG_VIEW) [CONTROLLER resetMTSView];
    else if (inspectNum == BEAT_GROUPING_VIEW) [CONTROLLER setBeatGroupView];
    else if (inspectNum == DELETE_PAGE_VIEW)[CONTROLLER setDeletePage];
}
/***************************************/
- (void)updateInspector:sender
{
    int itemNum = (int)[(NSButton *)sender tag];
    if (!paneList) [self loadPanes];
    [self showInspector:itemNum];
    [self forceMenu:itemNum];
    [inspectorView display];
    [[NSApp mainWindow] makeKeyWindow];
}
/***************************************/
- (void)forceMenu:(int)menuNum
{
    if (menuNum < SECOND_LIST) {
        [inspectorItems setFont:boldFont];
        [inspectorItems2 setFont:plainFont];
    }
    else {
        [inspectorItems setFont:plainFont];
        [inspectorItems2 setFont:boldFont];
    }
}
/***************************************/
- (void)getFirstBeam
{
    NWBeam *theBeam = [CONTROLLER nextBeam:nil];
    [[CONTROLLER beamView] fillArrayFrom:theBeam];
}
/***************************************/
- (void)getFirstImage
{
    lastImage = [CONTROLLER nextImage:nil];
    [self loadImageData:lastImage];
}
/***************************************/
- (void)findNextImage:sender
{
    lastImage = [CONTROLLER nextImage:lastImage];
    [self loadImageData:lastImage];
}
/***************************************/
- (void)loadImageData:(id)theImage
{
}
/***************************************/

@end
