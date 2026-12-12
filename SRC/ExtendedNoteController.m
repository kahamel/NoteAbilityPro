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

#import "ExtendedNoteController.h"
#import "ExtendedData.h"
#import "NWAll.h"

/***************************************/
/***************************************/

@implementation ExtendedNoteController

static id lastImage = nil;
/***************************************/
- (void)openExtendedNotePanel
{
	if ([extendedNotePanel isVisible]) 	[extendedNotePanel orderOut:self];
	else {
		[extendedNotePanel setFloatingPanel:YES];
		[extendedNotePanel orderFront:self];
		if (lastImage) [self getFirstImage:self];
	}
}
/***************************************/
- (BOOL)isVisible 
{
	return [extendedNotePanel isVisible];
}
/***************************************/
- (void)setDefaultValues:(id)sender
{
	[[extendedNoteDataOutlet cellAtRow:ED_PITCH column:0] setIntValue:DEFAULT_DATA_PITCH];
	[[extendedNoteDataOutlet cellAtRow:ED_VELOCITY column:0] setIntValue:DEFAULT_DATA_VEL];
	[[extendedNoteDataOutlet cellAtRow:ED_CHANNEL column:0] setIntValue:DEFAULT_DATA_CHAN];
	[[extendedNoteDataOutlet cellAtRow:ED_DURATION column:0] setIntValue:DEFAULT_DATA_DURATION];
	[[extendedNoteDataOutlet cellAtRow:ED_PITCH_FRAC column:0] setFloatValue:DEFAULT_DATA_PFRAC];
	[[extendedNoteDataOutlet cellAtRow:ED_PAN_LR column:0] setFloatValue:DEFAULT_DATA_PAN_LR];
	[[extendedNoteDataOutlet cellAtRow:ED_PAN_FB column:0] setFloatValue:DEFAULT_DATA_PAN_FB];
	[[extendedNoteDataOutlet cellAtRow:ED_PAN_BT column:0] setFloatValue:DEFAULT_DATA_PAN_BT];
	[[extendedNoteDataOutlet cellAtRow:ED_C2M column:0] setFloatValue:DEFAULT_DATA_C2M];
	[[extendedNoteDataOutlet cellAtRow:ED_C2M2 column:0] setFloatValue:DEFAULT_DATA_C2M2];
	[[extendedNoteDataOutlet cellAtRow:ED_STRETCH_FACTOR column:0] setFloatValue:DEFAULT_DATA_STRETCH];
	[[extendedNoteDataOutlet cellAtRow:ED_GRAIN_SIZE column:0] setIntValue:DEFAULT_DATA_GRAIN];
	[[extendedNoteDataOutlet cellAtRow:ED_EXTRA1 column:0] setIntValue:0];
	[[extendedNoteDataOutlet cellAtRow:ED_EXTRA2 column:0] setIntValue:0];
	[[extendedNoteDataOutlet cellAtRow:ED_EXTRAF1 column:0] setFloatValue:0.0];
	[[extendedNoteDataOutlet cellAtRow:ED_EXTRAF2 column:0] setFloatValue:0.0];
}	
/***************************************/
- (IBAction)convertFromExtendedNote:(id)sender
{
	NSMutableArray *eList = [CONTROLLER editList];
	NSEnumerator *enum1 = [eList objectEnumerator];
	id image;
	[EDITOR setEraseRect:eList inScore:SCORE]; 
	[UNDOER setUndoType:CONVERT_TO_REGULAR];
	[UNDOER setNAScore:SCORE];
	[UNDOER emptyCopyList];
	if ([eList count]) {
		while ((image = [enum1 nextObject])) {
			if (isAnyNote([image routineCode])) {
				[UNDOER saveCopy:image];
				[image removeExtendedNote];
			}
		}
	}
	[[SCORE pageView] removeEditRect];
	[EDITOR setRedrawMeasures:eList];
}
/***************************************/
- (IBAction)convertToExtendedNote:(id)sender
{
	NSMutableArray *eList = [CONTROLLER editList];
	NSEnumerator *enum1 = [eList objectEnumerator];
	id image;
	[EDITOR setEraseRect:eList inScore:SCORE]; 
	[UNDOER setUndoType:CONVERT_TO_EXTENDED];
	[UNDOER setNAScore:SCORE];
	[UNDOER emptyCopyList];
	if ([eList count]) {
		while ((image = [enum1 nextObject])) {
			if (isAnyNote([image routineCode]) && ![image endsTie]) {
				[UNDOER saveCopy:image];
				[image makeExtendedNote:extendedNoteDataOutlet];
			}
		}
	}
	[[SCORE pageView] removeEditRect];
	[EDITOR setRedrawMeasures:eList];
}
/***************************************/
- (id)findNextImage:(id)prevImage
{
    id note;
    NSEnumerator *enum1 = [[CONTROLLER editList] objectEnumerator];
    BOOL passedOld = NO;
    if (prevImage == nil) passedOld = YES;
    while ((note = [enum1 nextObject])) {
        if (note == prevImage) passedOld = YES;
        else if (passedOld) {
			if (isAnyNote([note routineCode]) && [note isExtendedNote]) return note;
		}
    }
	return nil;
}
/***************************************/
- (void)getFirstImage:(id)sender
{
    lastImage = [self findNextImage:nil];
    [self loadExtendedData:lastImage];
}
/***************************************/
- (void)getNextImage:(id)sender
{
    lastImage = [self findNextImage:lastImage];
    [self loadExtendedData:lastImage];
}
/***************************************/
- (void)loadExtendedData:(id)image
{
	register int i;
	extendedDataStruct *data;
	if (isAnyNote([image routineCode]) && [image isExtendedNote]) {
		data = [[image getExtendedData] extendedNoteData];
		if (data) {
			[[extendedNoteDataOutlet cellAtRow:ED_PITCH column:0] setIntValue:data->pitch];
			[[extendedNoteDataOutlet cellAtRow:ED_VELOCITY column:0] setIntValue:data->velocity];
			[[extendedNoteDataOutlet cellAtRow:ED_CHANNEL column:0] setIntValue:data->channel];
			[[extendedNoteDataOutlet cellAtRow:ED_DURATION column:0] setIntValue:data->duration];
			[[extendedNoteDataOutlet cellAtRow:ED_PITCH_FRAC column:0] setFloatValue:data->pitchFraction];
			[[extendedNoteDataOutlet cellAtRow:ED_PAN_LR column:0] setFloatValue:data->panLR];
			[[extendedNoteDataOutlet cellAtRow:ED_PAN_FB column:0] setFloatValue:data->panFB];
			[[extendedNoteDataOutlet cellAtRow:ED_PAN_BT column:0] setFloatValue:data->panBT];
			[[extendedNoteDataOutlet cellAtRow:ED_C2M column:0] setFloatValue:data->c2M];
			[[extendedNoteDataOutlet cellAtRow:ED_C2M2 column:0] setFloatValue:data->c2M2];
			[[extendedNoteDataOutlet cellAtRow:ED_STRETCH_FACTOR column:0] setFloatValue:data->stretchFactor];
			[[extendedNoteDataOutlet cellAtRow:ED_GRAIN_SIZE column:0] setIntValue:data->grainSize];
			[[extendedNoteDataOutlet cellAtRow:ED_EXTRA1 column:0] setIntValue:data->extra1];
			[[extendedNoteDataOutlet cellAtRow:ED_EXTRA2 column:0] setIntValue:data->extra2];
			[[extendedNoteDataOutlet cellAtRow:ED_EXTRAF1 column:0] setFloatValue:data->extraF1];
			[[extendedNoteDataOutlet cellAtRow:ED_EXTRAF2 column:0] setFloatValue:data->extraF2];
		}
	}
	else if (image == nil) {
		for (i = 0; i < 16; i++) [[extendedNoteDataOutlet cellAtRow:i column:0] setIntValue:0];
	}
}
/***************************************/
- (IBAction)setExtendedNoteData:(id)sender
{
	if (lastImage && [[extendedNoteDataOutlet cellAtRow:ED_PITCH column:0] intValue]) {
		[lastImage forceExtendedNote:extendedNoteDataOutlet];
		[self getNextImage:self];
	}
}
/***************************************/
- (IBAction)setParameter:(id)sender
{
	float pValue = [parameterValueOutlet floatValue];
	int pNum = [parameterNumOutlet intValue];
	NSMutableArray *eList = [CONTROLLER editList];
	NSEnumerator *enum1 = [eList objectEnumerator];
	id image;
	extendedDataStruct *data;
	[EDITOR setEraseRect:eList inScore:SCORE]; 
	[UNDOER setUndoType:MOVE_IMAGE];
	[UNDOER setNAScore:SCORE];
	[UNDOER emptyCopyList];
	if ([eList count]) {
		while ((image = [enum1 nextObject])) {
			if (isAnyNote([image routineCode]) && [image isExtendedNote]) {
				[UNDOER saveCopy:image];
				data = [[image getExtendedData] extendedNoteData];
				switch(pNum) {
					case 1: data->pitch = (int)pValue; break;
					case 2: data->velocity = (int)pValue; break;
					case 3: data->channel = (int)pValue; break;
					case 4: data->duration = (int)pValue; break;
					case 5: data->pitchFraction = (float)pValue; break;
					case 6: data->panLR = (float)pValue; break;
					case 7: data->panFB = (float)pValue; break;
					case 8: data->panBT = (float)pValue; break;
					case 9: data->c2M = (float)pValue; break;
					case 10: data->c2M2 = (float)pValue; break;
					case 11: data->stretchFactor = (float)pValue; break;
					case 12: data->grainSize = (int)pValue; break;
					case 13: data->extra1 = (int)pValue; break;
					case 14: data->extra2 = (int)pValue; break;
					case 15: data->extraF1 = (float)pValue; break;
					case 16: data->extraF2 = (float)pValue; break;
					default: break;
				}
			}
		}
	}
	[[SCORE pageView] removeEditRect];
	[EDITOR setRedrawMeasures:eList];
}
/***************************************/
- (id) extendedNotePanel
{
	return extendedNotePanel;
}
/***************************************/
- (void)awakeFromNib
{
	[self setDefaultValues:self];
	[extendedNotePanel setDelegate:CONTROLLER];
}
/***************************************/
@end
