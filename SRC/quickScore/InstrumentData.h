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


@interface InstrumentData : NSObject
{

	int patch;
	int category;
	int numStaves;
	int transposition;
	int clef1;
	int clef2;
	int clef3;
	int device;
	int key;
	int staffType;
	NSString *label;
	NSString *abbreviation;

}
- (void)getAttributesFrom:(int)cat :(int)item;

- (void)category0:(int)whichInst;
- (void)category1:(int)whichInst;
- (void)category2:(int)whichInst;
- (void)category3:(int)whichInst;
- (void)category4:(int)whichInst;
- (void)category5:(int)whichInst;
- (void)category6:(int)whichInst;
- (void)category7:(int)whichInst;
- (void)category8:(int)whichInst;

- (int)key;
- (int)transposition;
- (NSString *)label;
- (NSString *)abbreviation;
- (NSString *)instrumentName;
- (int)numStaves;
- (int)patch;
- (int)device;
- (int)category;
- (int)clef1;
- (int)clef2;
- (int)clef3;
- (int)firstClef:(BOOL)isTransposed;
- (int)secondClef:(BOOL)isTransposed;
- (int)thirdClef:(BOOL)isTransposed;
- (int)staffType;
- (void)setLabel:(NSString *)s;
- (void)setAbbrev:(NSString *)s;
- (void)setPatch:(int)p;
- (void)setCategory:(int)c ;
- (void)setNumStaves:(int)n;
- (void)setTransposition:(int)t;
- (void)setClef1:(int)c;
- (void)setClef2:(int)c;
- (void)setClef3:(int)c;
- (void)setDevice:(int)d;
- (void)setKey:(int)k;
- (void)setStaffType:(int)s ;


@end
