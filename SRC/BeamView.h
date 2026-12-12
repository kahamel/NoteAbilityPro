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
	interface for BeamView  (subClass of View)
*************/
/*********************************************************************/
#import <AppKit/NSView.h>
@class Controller;
/*********************************************************************/
@interface BeamView:NSView
{
    	Controller *controller;
    	id	mainBeams;
    	id	shortBeams;
	id	directionButtons;
}
/*********************************************************************/
- (id)initWithFrame:(NSRect)frameRect;
- (void)clearArrays;
- (void)setNumNotes:(int)max;
- (void)fillArrayFrom:(NWBeam *)beam;
- (void)displayBeam:sender;
- (void)updateBeam:sender;
- (void)clearBeam:sender;
- (void)checkBeamSize:(NWBeam *)beam :(int)size;
- (void)reduceBeamSize:(NWBeam *)beam :(int)size;
- (void)alterBeam:(NWBeam *)beam;
- (void)changeBeam:sender;
- (void)straightenBeam:sender;
- (void)shortBeam:(float)xPos :(float)yPos :(int)numBeams :(int)whichSide;
- (void)setController:(Controller *)theController;
- (void)clear;
- (void)doClear;
- (void)fixBeam:(NWBeam *)beam;
#ifdef NA_VERSION_3
- (void)loadNextBeam:sender;
- (void)clearLastBeam;
#endif
/*********************************************************************/
@end
