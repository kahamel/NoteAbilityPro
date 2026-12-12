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

@class CounterView;

@interface ScoreView(Toolbar)


- (void)setupToolbar;
- (void)setWhat:sender;
- (void)setTool:sender;
- (void)setWhatFlag:(int)mode;
- (void)changeMode:(int)newMode;
- (void)changeWhatFlag:(int)newFlag;
- (void)setThePage:sender;
- (void)setTheMeasure:sender;
- (void)setBeat:sender;
- (void)setStaff:sender;
- (void)nextPage:sender;
- (void)nextMeasure:sender;
- (void)nextBeat:sender;
- (void)nextStaff:sender;
- (void)jumpToPage:(int)newPage;
- (void)setStemDir:sender;
- (int)whichStemButton;
- (id)stemDirOutlet;
- (IBAction)toolbarPlayFrom:(id)sender;
- (IBAction)toolbarPlay:(id)sender;
- (IBAction)toolbarPause:(id)sender;
- (void)toolbarPlayButtons:(int)whichButton;
- (id)toolPlay;
- (id)toolPlayFrom;
- (id)toolPause;
- (IBAction)setScale:(id)sender;
- (id)scaleButton;
- (void)alterScale:(float)scaleValue;
- (id)undoOutlet;
- (id)redoOutlet;
- (IBAction)redo:(id)sender;
- (IBAction)undo:(id)ender;
- (id)counterOutlet;
- (id)realMeasureOutlet;
- (IBAction)toggleMultiPage:(id)sender;
- (CounterView *)counterView;

- (IBAction)formatSystem:(id)sender;
- (IBAction)formatPage:(id)sender;
- (IBAction)insertRest:(id)sender;
- (IBAction)stepBack:(id)sender;
- (IBAction)slurNotes:(id)sender;
- (IBAction)beamNotes:(id)sender;
- (IBAction)tieNotes:(id)sender;
- (id)activityText;
- (id)measureBeatOutlet;
- (IBAction)hideAccidental:(id)sender;
- (IBAction)showAccidental:(id)sender;
- (IBAction)passHotButton:(id)sender;
- (void)setHotButton:(int)whichHB;
- (IBAction)showAudioUnitPanel:(id)sender;
- (void)reorderPalette;
- (void)setToolImageAt:(int)index with:(int)whichImage;
- (void)jumpMeasure:(int)mNum;
- (void)zoom:(int)direction;
@end
