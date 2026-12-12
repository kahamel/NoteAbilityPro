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
	interface for BreakPoint (subclass of Object)
*************/
/*********************************************************************/
/*********************************************************************/
#import "guidoTypes.h"
#import "NWTypes.h"
#import "MeasureBuilder.h"

@interface ScoreBuilder:NSObject
{
	int totalStaves;
	NSMutableArray *measureArray;
	NSMutableArray *pageStartArray;
	NSMutableArray *systemStartArray;
	NSMutableArray *labelArray;
	NSMutableArray *braceArray;
	NSMutableArray *abbrevArray;

	int systemCounter;
	int pageCounter;
	float defaultSystemDistance;
	float defaultTopSystemDistance;
	float defaultStaffDistance;

//	GuidoPageData pageData;
} 
/*********************************************************************/
- (id)init;
- (void)passPageData:(GuidoPageData *)pd onPage:(int)pNum;
- (GuidoPageData *)pageData;
- (GuidoPageData *)pageDataOnPage:(int)index;
- (void)getPageRect:(NSRect *)rect;
- (void)setTotalStaves:(int)t;
- (int)totalStaves;
- (void)addMeasureData:(MeasureStruct *)ms;
- (void)replicateMeasuresTo:(float)bPos;
- (MeasureBuilder *)findMeasureBuilderEnding:(float)bPos;
- (MeasureBuilder *)findMeasureBuilderBeginning:(float)bPos;
- (void)addBarline:(int)type at:(float)bPos;
- (void)addKeySignature:(int)keySig at:(float)beatPos onStaff:(int)staffNum;
- (void)addClef:(int)clef at:(float)beatPos onStaff:(int)staffNum;
- (void)printData;
- (int)getFirstClefOnStaff:(int)staffNum;
- (int)getFirstKeySigOnStaff:(int)staffNum;
- (int)getFirstMeterNum;
- (int)getFirstMeterDenom;
- (int)getFirstBarlineType;
- (int)getLastMeasure;
- (int)getMeterNumForMeasure:(int)mNum;
- (int)getMeterDenomForMeasure:(int)mNum;
- (int)getKeySigInMeasure:(int)mNum onStaff:(int)sNum;
- (void)createClefData;
- (int)numberOfClefsInMeasure:(int)mNum :(int)staffNum;
- (ClefPoint *)getClefAtIndex:(int)index onStaff:(int)staffNum inMeasure:(int)mNum;
- (void)startNewSystem:(float)bPos;
- (void)startNewPage:(float)bPos;
- (void)initSystemData;
- (int)getSystemsOnPage:(int)index;
- (int)getMeasuresOnPage:(int)index;
- (int)getMeasuresOnSystem:(int)index;
- (int)getNumberOfPages;
- (void)setLastSystem;
- (void)setLastPage;
- (int)getBarlineTypeInMeasure:(int)mNum;
- (void)checkForShortMeasure:(float)bPos;
- (BOOL)isPartialMeasureAt:(int)index;
- (int)partialNumAt:(int)index;
- (int)partialDenomAt:(int)index;
- (void)setRepeatBegin:(float)beatPos;
- (BOOL)getRepeatBeginInMeasure:(int)mNum;
- (void)getPageRect:(NSRect *)rect onPage:(int)pNum;
- (void)createPageStruct;
- (void)createSystemStruct;
- (void)adjustSystemMarginsAt:(float)durPos :(int)lm :(int)rm :(int)sd;
- (MeasureBuilder *)findMeasureBuilderBeginningIfExists:(float)bPos;
- (int)getPageStartingAt:(float)bPos;
- (int)getSystemStartingAt:(float)bPos;
- (void)setDefaultMargins:(int)lm :(int)rm :(int)sd :(int)tsd;
- (float)topSystemDistance;
- (float)systemDistance;
- (float)getLeftIndentOnSystem:(int)sysNum;
- (float)getRightIndentOnSystem:(int)sysNum;
- (float)getSystemDistanceAboveSystem:(int)sysNum;
- (void)setDefaultStaffDistance:(int)sd;
- (float)staffDistance;
- (void)setStaffDistanceAt:(float)bPos :(int)num :(int)sd;
- (float)getStaffDistanceOnSystem:(int)sysNum aboveStaff:(int)sNum;
- (int)getMeterEncodeNumForMeasure:(int)mNum;
- (int)getMeterEncodeDenomForMeasure:(int)mNum;
- (void)passLabel:(char *)label forStaff:(int)staffNum;
- (NSString *)getLabelOfStaff:(int)staffNum;
- (float)topStaffOnPage:(int)whichPage;
- (void)addBraceFormat:(int)style :(int)start :(int)end :(BOOL)hasBarline;
- (NSMutableArray *)braceArray;
- (void)passAbbrev:(char *)label forStaff:(int)staffNum;
- (NSString *)getAbbrevOfStaff:(int)staffNum;
- (void)setHiddenStaff:(float)bPos :(int)sNum :(BOOL)onOff;
- (int)isStaffChanged:(int)sCounter :(int)whichStaff;
@end
