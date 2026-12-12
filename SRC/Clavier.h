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
	interface for Clavier (subClass of Object)
*************/
/*********************************************************************/
@class Controller;

@interface Clavier:NSObject
{
//    Controller *controller;
    id	noteSender;
    id	octaveDisplayer;
    id	window;
    id	voiceDisplayer;
    id	pianoOctave1;
    id	pianoOctave2;
    id	pianoOctave3;
    id	pianoOctave4;
    id	staffDisplayer;
    int	octave;
	 id	forceAccOutlet;
	 id	acc1Outlet;
	 id	acc2Outlet;
	 id	acc3Outlet;
	 id	acc4Outlet;
	 id	acc5Outlet;
	 id 	hotButton12;
	 id	hotButton13;
    NSArray *clavierObjects;
}
@property (nonatomic, assign) Controller *controller;

- (ScoreView *)score;
- (NSWindow *)window;
- (void)setController:(Controller *)theController;
- (void)takeOctaveFrom:sender;
- (void)takeVoiceValue:sender;
- (void)takeStaffValue:sender;
- (id)voiceDisplayer;
- (id)staffDisplayer;
- (BOOL)forceAccOn;
- (BOOL)isBlackNote:(int)keyNum;
- (void)goBack:sender;
- (void)clearTuplets:sender;
- (void)checkClavierAccidental:(NWNote *)note;
- (int)whichAccFrom:(int)keyNum;
- (id)hotButton12;
- (id)hotButton13;
- (void)doHotButton:sender;
- (int)octave;
@end
