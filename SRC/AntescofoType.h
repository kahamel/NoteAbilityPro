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
interface for AntescofoType (subClass of Object)
*************/
/*********************************************************************/
#import <AppKit/AppKit.h>

enum { AS_NO_TYPE = -1, AS_NOTE, AS_REST, AS_MULTI, AS_HOOK, AS_TRILL, AS_FWD, AS_PFWD, AS_GFWD, AS_LFWD, AS_KILLFWD, AS_GFWDNOTE, 
AS_GRACENOTE, AS_GRACECHORDSTART, AS_GRACECHORDADD, AS_MULTIADD, AS_TRILLADD, AS_TRILLINTERVALONLY};

@interface AntescofoType:NSObject
{
    int asType;
	NSMutableArray *pitchList;
	NSMutableArray *trillList;
	float startPos;
	float duration;
	BOOL hasFermata;
	NSString *message;
	int trillInterval;
	float yPos;  // needed to sort order of gfwds and fwds
	BOOL multiTrill;
	int tuplet;
	int inTimeOf;
}

- (id)init;
- (void)setASType:(int)theType;
- (int)asType;
- (void)setStartPos:(float)st;
- (float)startPos;
- (void)setDuration:(float)dur;
- (float)duration;
- (void)addPitch:(int)pitch;
- (int)pitchCount;
- (int)getPitchAt:(int)index;
- (BOOL)hasFermata;
- (void)setHasFermata:(BOOL)yesOrNo;
- (float)endPos;
- (void)pushLater:(float)dur;
- (NSString *)message;
- (void)setMessage:(NSString *)antescofoMessage;
- (int)trillInterval;
- (void)setTrillInterval:(int)trill;
- (void)setYPos:(float)y;
- (float)yPos;
- (NSComparisonResult)compareWithObject:(id)otherObject;
- (void)addTrillInterval:(int)tInterval;
- (int)trillCount;
- (int)getTrillAt:(int)index;
- (void)setMultiTrill:(BOOL)yesOrNO;
- (BOOL)multiTrill;
- (int)tupletValue;
- (int)inTimeOf;
- (void)setTupletValue:(int)tp;
- (void)setInTimeOf:(int)ito;

@end


