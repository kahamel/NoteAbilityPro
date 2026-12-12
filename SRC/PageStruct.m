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
implementation of PageStruct (subClass of Object)
*************/
/*********************************************************************/

#import "NWAll.h"
#import "PageStruct.h"
/*********************************************************************/

@implementation PageStruct

/*********************************************************************/
/*******************************/
- (id)init
{
    self = [super init];
    if (self) {
        startingMeasure = NO_PAGE;
        numMeasures = 0;
        isLastPage = NO;
        pageData.pageWidth = DEFAULT_PW;
        pageData.pageHeight = DEFAULT_PH;
        pageData.lMargin = DEFAULT_LM;
        pageData.rMargin = DEFAULT_RM;
        pageData.tMargin = DEFAULT_TM;
        pageData.bMargin = DEFAULT_BM;
        topMarginSet = NO;
        rightIndent = NO_MARGIN;
        leftIndent = NO_MARGIN;
    }
    return self;
}
/*******************************/
- (void)adjustTopMarginBy:(float)topOffset
{
	if (!topMarginSet) {
		pageData.tMargin += topOffset;
		topMarginSet = YES;
	}
}
/*******************************/
- (void)setStartingMeasure:(int)sm { startingMeasure = sm; }
- (int)startingMeasure { return startingMeasure; }
- (void)setNumMeasures:(int)nm { numMeasures = nm; }
- (int)numMeasures { return numMeasures; }
- (void)setIsLastPage:(BOOL)yesOrNo { isLastPage = yesOrNo; }
- (BOOL)isLastPage { return isLastPage; }
- (GuidoPageData *)pageData { return &pageData; }
- (float)pageWidth { return pageData.pageWidth; }
- (float)pageHeight { return pageData.pageHeight; }
- (float)topMargin { return pageData.tMargin; }
- (float)leftIndent { return leftIndent; }
- (float)rightIndent { return rightIndent; }
- (BOOL)topMarginSet { return topMarginSet; }
/*******************************/
- (void)setLeftIndent:(float)lm 
{ 
///	pageData.lMargin += lm;
	leftIndent = lm;
}
/*******************************/
- (void)setRightIndent:(float)rm 
{ 
//	pageData.rMargin += rm;	
	rightIndent = rm; 
}
/*******************************/
- (void)setPageData:(GuidoPageData *)pd
{
	pageData.pageWidth = pd->pageWidth;
	pageData.pageHeight = pd->pageHeight;
	pageData.lMargin = pd->lMargin;
	pageData.tMargin = pd->tMargin;
	pageData.rMargin = pd->rMargin;
	pageData.bMargin = pd->bMargin;
}

/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC PageStruct\n");
#endif	
}
/*******************************/
@end
