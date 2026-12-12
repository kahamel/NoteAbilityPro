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

/*******************************/
#import <AppKit/NSControl.h>
/*******************************/

@interface PianoOctave : NSControl
/*******************************/
    /* One octave of a piano keyboard view */
{
    NSRect keyRects[19];	/* The rects for the keys */
    int keyStates[12];		/* The state of the keys */
    int value;			/* The key being clicked on */
    id target;			/* Who gets tapped when a key goes down */
    SEL action;			/* The message that gets sent */
    NSInteger theState;
    int keyNum;
    int selectedKey;
}
/*******************************/
- (void)setKey:(int) keyNumber toState:(NSInteger) state;
- (void)setKeyNum:(int)theKeyNum;
- (NSInteger)state;
@end


