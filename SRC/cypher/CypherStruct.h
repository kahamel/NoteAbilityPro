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
#import "OrnStruct.h"
#import "CypherSymbol.h"



@interface CypherStruct : NSObject {
	
	int scaleDegree;
	int octave;
	int noteType;
	int cypherAccidental;
    int pitch;
    int key;
    int noteSize;
    BOOL durationBar;
    BOOL accBracketOn;
    OrnStruct *orn1;
    OrnStruct *orn2;
    OrnStruct *orn3;
    OrnStruct *gift;
	NSMutableArray *symbols;
}

- (id)init;
- (void)setScaleDegree:(int)sd;
- (int)scaleDegree;

- (void)setOctave:(int)oct;
- (int)octave;

- (void)setNoteType:(int)nt;
- (int)noteType;

- (void)setPitch:(int)p;
- (int)pitch;

- (void)setKey:(int)k;
- (int)key;


- (void)setNoteSize:(int)ns;
- (int)noteSize;


- (void)setDurationBar:(BOOL)db;
- (BOOL)durationBar;


- (void)setCypherAccidental:(int)ca;
- (int)cypherAccidental;

- (void)addSymbol:(CypherSymbol *)gr;
- (CypherSymbol *)symbolAt:(int)index;

- (BOOL) hasAugDot;

- (NSInteger)numQuarters;
- (BOOL)hasAccidental;

- (void)setAccBracketOn:(BOOL)yesOrNo;
- (BOOL)accBracketOn;
- (void)passOrnStruct:(OrnStruct *)orn :(int)whichOrn;
- (OrnStruct *)orn1;
- (OrnStruct *)orn2;
- (OrnStruct *)orn3;
- (OrnStruct *)gift;
- (NSMutableArray *)symbols;
- (void)setSymbols:(NSMutableArray *)s;


@end
