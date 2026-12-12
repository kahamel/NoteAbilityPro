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

@class AnteScrollingView;


@interface NWSimpleNote : NWImage
/*******************************/
{
	int staffNum;
    int pitch;
    int velocity;
    int accidental;
    int missedEvent;
    float duration;
    NSString *label;
    BOOL isLabel;
    BOOL isGFWD;
    NSTimeInterval xAbsolute;  // this is time offset from the start...
}
/*******************************/
- (void)drawImage:(float)scale :(float)origin :(float)roof :(float)floor with:(NSMutableArray *)staffList inKey:(int)key;
- (void)drawNoteAt:(float)xPos :(float)bottom :(float)scale using:(NSMutableArray *)staffList inKey:(int)key;
- (void)drawGFWD:(float)scale :(float)origin :(float)topStaff :(float)staffSpacing;

- (void)setPitch:(int)p andVel:(int)vel inKey:(int)key :(float)timeDiff;
- (int)pitch;
- (int)velocity;
- (int)countSteps:(int)keyNum :(int)clefType :(int)kSig;
- (void)drawLedgersAt:(float)x :(float)y on:(NWStaff *)staff;
- (void)drawHead:(float)xPos :(float)yPos;
- (void)setMissedEvent:(int)event;
- (void)setLabel:(NSString *)s :(float)time;
- (void)setGFWD:(NSString *)s :(float)time;

- (void)doNoteOff:(float)time;
- (float)duration;
- (BOOL)regularNote;
- (NSTimeInterval) xAbsolute;
- (void)drawMissedEvent:(float)xPos :(float)yPos :(float)bottom;
- (void)setPitch:(int)p andVel:(int)vel inKey:(int)key atTime:(float)time;
- (void)setStaffNum:(int)sNum;
- (int)staffNum;
- (void)setColorForStaff;
- (NSString *)label;
- (void)setDuration:(float)dur;
- (NSString *)printData:(AnteScrollingView *)view;

@end
