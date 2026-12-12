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

@interface NWKeySig : NWImage

{
BOOL	visible;
int	keySig;
int	clefType;
MSpine 	*mSpine;
NWSystemBarline *barline;
BOOL	useNaturals;
float 	width;
}

/*******************************/
- (id)init;
- (void)setUseNaturals:(BOOL)yesOrNo;
- (void)setKSClefType:(int)cType;
- (void)setKeySig:(int)theKeySig;
- (void)drawImage;
- (void)drawFlats:(int)numFlats startingAt:(float)startPos;
- (void)drawSharps:(int)numSharps startingAt:(float)startPos;
- (void)drawNaturals:(int)numNat startingAt:(float)startPos :(int)index;
- (void)drawCombination:(int)pKey;
- (void)drawCustomKeySig:(int)kSig :(float)startPos;
- (void)drawCustomKeySigNaturals:(int)kSig :(float)startPos;
- (void)calcCustomWidth;
- (int)countAccidentals:(int)kSig;
- (float)width; 
- (int)keySig;
- (int)routineCode;
- (void)setSpine:(MSpine *)theSpine;
- (void)setBarline:(id)theBarline;
- (id)barline;
- (void)setOffset;
- (BOOL)visible;
- (void)setVisible:(BOOL)yesOrNo;
- (void)calcWidth;
- (void)setWidth:(float)w;
- (void)writeNWImage:(NSMutableData *)outStream;
- (void)writeNWSharpKS:(int)numSharps :(NSMutableData *)outStream;
- (void)writeNWFlatKS:(int)numFlats :(NSMutableData *)outStream;
- (void)copyDataTo:(id)newObj;
- (id)copyWithZone:(NSZone *)zone;
- (void)encodeWithCoder:(NSCoder *)aCoder;
- (id)initWithCoder:(NSCoder *)aDecoder;
@end
