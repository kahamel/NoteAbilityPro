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

#import "NWAll.h"
#ifdef NA_VERSION_3
#import "ScoreWindow.h"
#endif

@implementation Clavier

@synthesize controller;
/************************/
- (id)init
{
    self = [super init];
    if (self) {
        [[NSBundle mainBundle] loadNibNamed:@"clavier" owner:self topLevelObjects:nil];
        octave = 3;
        [(PianoOctave *)pianoOctave1 setTag:0];
        [(PianoOctave *)pianoOctave2 setTag:1];
        [(PianoOctave *)pianoOctave3 setTag:2];
        [(PianoOctave *)pianoOctave4 setTag:3];
    }
    return self;
}
/************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/************************/
- (NSWindow *)window
{
    return window;
}
/************************/
- (void)takeOctaveFrom:sender
{
    static char str[] = "C0";
    octave = MAX(MIN(octave + (int)[(NSButton *)[sender selectedCell] tag],7),1);
    sprintf (str, "C%d", octave-2);
    [octaveDisplayer setStringValue:[NSString stringWithCString:str encoding:NSUTF8StringEncoding]];
    [pianoOctave1 display];
    [pianoOctave2 display];
    [pianoOctave3 display];
    [pianoOctave4 display];
}
/************************/
- (void)takeKeyValueFrom:sender
{
    int key = [sender intValue];
    int keyNum = key + SEMITONES_PER_OCTAVE * (octave+(int)[(NSButton *)sender tag]);
    if ([(NSButton *)sender state] == ON) {
        [[controller player] playScreenNote:keyNum];
        [controller keyboardNote:keyNum];
    }
    else {
        [[controller player] lastNoteOff];
    }
}
/************************/
- (id)controller
{
    return controller;
}
/************************/
- (void)takeVoiceValue:sender
{
    [[self score] scoreNextVoice:(int)[sender selectedTag]];
}
/************************/
- (void)takeStaffValue:sender
{
    [[self score] scoreNextStaff:(int)[sender selectedTag]];
}
/************************/
- (id)voiceDisplayer
{
    return voiceDisplayer;
}
/************************/
- (id)staffDisplayer
{
    return staffDisplayer;
}
/************************/
- (ScoreView *)score
{
	return SCORE;
/*
#ifdef NA_VERSION_2
	return [[NSApp mainWindow] contentView];
#else
	id theWindow = [NSApp mainWindow];
	if ([theWindow isKindOfClass:[ScoreWindow class]]) return [theWindow scoreDocument];
	return nil;
#endif
*/
}
/************************/
- (BOOL)forceAccOn
{
    return [(NSButton *)forceAccOutlet state];
}
/************************/
- (BOOL) isBlackNote:(int)keyNum
{
    int semiTones = keyNum % SEMITONES_PER_OCTAVE;
    if (semiTones == 1 || semiTones == 3 || semiTones == 6 ||
        semiTones == 8 || semiTones == 10) return YES;
    return NO;
}
/************************/
- (void)goBack:sender
{
    [controller stepBack:sender];
}
/************************/
- (void)clearTuplets:sender
{
    [controller clearTuplets:sender];
}
/************************/
- (void)checkClavierAccidental:(NWNote *)note
{
    int nAcc = [note accidental];
    int kAcc = [self whichAccFrom:[note keyNote]];
    if (nAcc == FLAT && kAcc == SHARP)
        [[[controller editor] transposer] transpose:note byInterval:ENHARMONIC * DOWN];
    else if (nAcc == SHARP && kAcc == FLAT)
        [[[controller editor] transposer] transpose:note byInterval:ENHARMONIC * UP];
}
/************************/
- (int)whichAccFrom:(int)keyNum
{
    int semiTones = keyNum % SEMITONES_PER_OCTAVE;
    switch (semiTones) {
        case 1: return (int)[acc1Outlet selectedTag];
        case 3: return (int)[acc2Outlet selectedTag];
        case 6: return (int)[acc3Outlet selectedTag];
        case 8: return (int)[acc4Outlet selectedTag];
        case 10: return (int)[acc5Outlet selectedTag];
        default: return NOACC;
    }
    return NOACC;
}
/************************/
- (id)hotButton12
{
    return hotButton12;
}
/************************/
- (id)hotButton13
{
    return hotButton13;
}
/************************/
- (int)octave
{
    return octave;
}
/************************/
- (void)doHotButton:sender
{
    [controller doHotButton:sender];
}
/************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC Clavier\n");
#endif
    controller = nil;
}
/************************/

@end
