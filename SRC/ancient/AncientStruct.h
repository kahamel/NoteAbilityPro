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


#import <Cocoa/Cocoa.h>



@interface AncientStruct : NSObject {
	
	int scaleDegree;
	int noteType;
    int pitch;
    int circleType;
    int addition;
    int ancientAccidental;
    BOOL hasTie;
}

- (id)init;
- (void)setScaleDegree:(int)sd;
- (int)scaleDegree;

- (void)setNoteType:(int)nt;
- (int)noteType;

- (void)setPitch:(int)p;
- (int)pitch;

- (void)setAddition:(int)p;
- (int)addition;


- (void)setCircleType:(int)cType;
- (int)circleType;

- (void)setHasTie:(BOOL)yesOrNo;
- (BOOL)hasTie;

/************************/
- (void)setAncientAccidental:(int)ca;
- (int)ancientAccidental;

- (int)numQuarters;


@end
