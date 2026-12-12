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


/************ 
CONTENTS OF FILE:
	interface for PageStruct (subclass of Object)
*************/
/*********************************************************************/
/*********************************************************************/
#import "NWTypes.h"

@interface PageStruct:NSObject
{
	 int startingMeasure;
	 int numMeasures;
	 BOOL isLastPage;
	 GuidoPageData pageData;
	 BOOL topMarginSet;
	float leftIndent;
	float rightIndent;
} 
/*********************************************************************/
- (id)init;
- (void)setStartingMeasure:(int)sm;
- (int)startingMeasure;
- (void)setNumMeasures:(int)nm;
- (int)numMeasures;
- (void)setIsLastPage:(BOOL)yesOrNo;
- (BOOL)isLastPage;
- (void)setPageData:(GuidoPageData *)pd;
- (GuidoPageData *)pageData;
- (float)pageWidth;
- (float)pageHeight;
- (float)topMargin;
- (void)adjustTopMarginBy:(float)topOffset;
- (void)setLeftIndent:(float)lm;
- (float)leftIndent;
- (void)setRightIndent:(float)rm;
- (float)rightIndent;
- (BOOL)topMarginSet;
/*********************************************************************/
@end
