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
	interface for InspectorPanel (subClass of Panel)
*************/
/*********************************************************************/

#import <AppKit/NSPanel.h>

@interface InspectorPanel:NSPanel
{
	id	inspectorView;
	id	offscreenWindow;
        id	imageTypeOutlet;
        id	imageForm;
        id	noteForm;	
		NSPopUpButton	*inspectorItems;
        NSPopUpButton	*inspectorItems2;
    	id	accidentalsPane;
        id	articulationsPane;
        id	barlinesPane;
        id	beamsPane;
        id	beatGroupingPane;
        id	bracesPane;
        id	deletePane;
        id	graphicsPane;
        id	infoPane;
        id	insertClefPane;
        id	keySigPane;
        id	lineTypesPane;
        id	measurePane;
        id	mNumPane;
        id	mNum2Pane;
		id 	noteAttributesPane;
        id 	pageNumbersPane;
        id	playbackPane;
        id	shiftImagesPane;
        id	staffAddPane;
        id	staffAttributesPane;
        id	staffHidePane;
        id	staffSpacingPane;
        id	symbolsPane;
        id	systemsPane;
        id	tiesPane;
        id	timeSigPane;
        id	mTimeSigPane;
        id	transpositionPane;
        id	tremoloPane;	
        id	mapPitchesPane;
        id	partialMeasurePane;
        id 	fillPane;
        id	glissPane;
        id 	editFilterPane;
        id	fermataPane;
}
- (void)showInspector:(int)inspectNum;
- (void)updateInspector:sender;
- (void)findNextImage:sender;
- (void)getFirstBeam;
- (void)getFirstImage;
- (void)forceMenu:(int)menuNum;
- (void)loadImageData:(id)theImage;
- (void)loadPanes;

@end
