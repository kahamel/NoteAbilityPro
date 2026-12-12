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
implementation of ScoreBuilder (subClass of Object)
*************/
/*********************************************************************/
#import "NWAll.h"
#import "ScoreBuilder.h"
#import "MeasureBuilder.h"
#import "guidoTypes.h"
#import "PageStruct.h"
#import "SystemStruct.h"
#import "BraceStruct.h"



static MeasureStruct defaultData = {4, 4, 4, 4, 0, BARLINE, 0.0, NO, NO};
static GuidoPageData defaultPageData = {DEFAULT_PW, DEFAULT_PH, DEFAULT_LM, DEFAULT_TM, DEFAULT_RM, DEFAULT_BM };
	
/*********************************************************************/

@implementation ScoreBuilder

/*********************************************************************/
//static SystemStruct oldSystemArray[SYSTEMDATA];
//static int systemCounter = 0;
//static PageStruct oldPageStartArray[PAGEDATA];
//static int pageCounter = 0;

/*********************************************************************/
- (id)init
{
    self = [super init];
    if (self) {
        measureArray = [[NSMutableArray alloc] initWithCapacity:15];
        pageStartArray = [[NSMutableArray alloc] initWithCapacity:2];
        systemStartArray = [[NSMutableArray alloc] initWithCapacity:15];
        labelArray = [[NSMutableArray alloc] initWithCapacity:2];
        abbrevArray = [[NSMutableArray alloc] initWithCapacity:2];
        braceArray = [[NSMutableArray alloc] initWithCapacity:2];
        systemCounter = 0;
        pageCounter = 0;
        defaultSystemDistance = NO_MARGIN;
        defaultTopSystemDistance = NO_MARGIN;
        defaultStaffDistance = NO_MARGIN;
    }
    return self;
}
/*******************************/
- (void)initSystemData
{
	[self createPageStruct];
	[[pageStartArray objectAtIndex:0] setStartingMeasure:0];  // KAH - I CHANGED THESE TO 0
	[self createSystemStruct];
	[[systemStartArray objectAtIndex:0] setStartingMeasure:0]; // KAH - I CHANGED THESE TO 0
	systemCounter = 1;
	pageCounter = 1;
}
/*******************************/
- (void)addBraceFormat:(int)style :(int)start :(int)end :(BOOL)hasBarline
{
	BraceStruct *bs = [[BraceStruct alloc] init];
	[bs setData:style :start :end :hasBarline];
	[braceArray addObject:bs];
}
/*******************************/
- (NSMutableArray *)braceArray
{
	return braceArray;
}
/*******************************/
- (void)passAbbrev:(char *)label forStaff:(int)staffNum
{
	NSString *newString;
	while ([abbrevArray count] < staffNum) {
		newString = @"";
		[abbrevArray addObject:newString];
	}
	newString = [NSString stringWithUTF8String:label];
	if (staffNum < [abbrevArray count]) [abbrevArray replaceObjectAtIndex:staffNum withObject:newString];
	else [abbrevArray addObject:newString];
}
/*******************************/
- (NSString *)getAbbrevOfStaff:(int)staffNum
{
	if (staffNum >= [abbrevArray count]) return @"";
	else return [abbrevArray objectAtIndex:staffNum];
}
/*******************************/
- (void)passLabel:(char *)label forStaff:(int)staffNum
{
	NSString *newString;
	while ([labelArray count] < staffNum) {
		newString = @"";
		[labelArray addObject:newString];
	}
	newString = [NSString stringWithUTF8String:label];
	if (staffNum < [labelArray count]) [labelArray replaceObjectAtIndex:staffNum withObject:newString];
	else [labelArray addObject:newString];
}
/*******************************/
- (NSString *)getLabelOfStaff:(int)staffNum
{
	if (staffNum >= [labelArray count]) return @"";
	else return [labelArray objectAtIndex:staffNum];
}
/*******************************/
- (void)createPageStruct
{
	PageStruct *ps = [[PageStruct alloc] init];	
	[ps setPageData:&defaultPageData];
	[pageStartArray addObject:ps];
}
/*******************************/
- (void)createSystemStruct
{
	SystemStruct *ss = [[SystemStruct alloc] init];	
	[systemStartArray addObject:ss];
}
/*******************************/
- (void)startNewPage:(float)bPos
{
	int startPage, i;
	MeasureBuilder *mb;
//	if (bPos == 0.0 && [[pageStartArray objectAtIndex:0] startingMeasure] == 0) return;
	if (bPos == 0.0) return;
	mb = [self findMeasureBuilderBeginning:bPos];
	if (mb) {
		startPage = [mb measureNum];
		for (i = 0; i < pageCounter; i++) {
			if ([[pageStartArray objectAtIndex:i] startingMeasure] == startPage) return;
		}
		while (pageCounter >= [pageStartArray count]) [self createPageStruct];
		[[pageStartArray objectAtIndex:pageCounter] setStartingMeasure:startPage];
		[[pageStartArray objectAtIndex:pageCounter-1] setNumMeasures:startPage - [[pageStartArray objectAtIndex:pageCounter-1] startingMeasure]];
		pageCounter++;
	}
}
/*********************************************************************/
- (void)startNewSystem:(float)bPos
{
	int startMeasure, i;
	if (bPos == 0.0 && [[systemStartArray objectAtIndex:0] startingMeasure] == 0) return;
	MeasureBuilder *mb = [self findMeasureBuilderBeginning:bPos];
	if (mb) {
		startMeasure = [mb measureNum];
		for ( i = 0; i < systemCounter; i++ ) {
			if ([[systemStartArray objectAtIndex:i] startingMeasure] == startMeasure) return;
		}
		while (systemCounter >= [systemStartArray count]) [self createSystemStruct];
		[[systemStartArray objectAtIndex:systemCounter] setStartingMeasure:startMeasure];
		[[systemStartArray objectAtIndex:systemCounter-1] setNumMeasures:startMeasure - 
			[[systemStartArray objectAtIndex:systemCounter-1] startingMeasure]];
		systemCounter++;
	}
}
/*********************************************************************/
- (void)setLastSystem
{
	int mNum = [self getLastMeasure] + 1;
	if ([systemStartArray count] > 1) {
		[[systemStartArray objectAtIndex:systemCounter-1] setIsLastSystem:YES];
		[[systemStartArray objectAtIndex:systemCounter-1] setNumMeasures:mNum - [[systemStartArray objectAtIndex:systemCounter-1] startingMeasure]];
	}
}
/*********************************************************************/
- (void)setLastPage
{
	int mNum = [self getLastMeasure] + 1;
	PageStruct *ps = [pageStartArray objectAtIndex:pageCounter-1];
	[ps setNumMeasures:mNum - [ps startingMeasure]];
	[ps setIsLastPage:YES];
}
/*********************************************************************/
#define DEFAULT_MEASURES 3
/*********************************************************************/
- (int)getNumberOfPages
{
	int count = (int)[pageStartArray count];
	if (count > 0) return count; 
	else return 1;
}
//	int count = 0;
//	while (oldPageStartArray[count].startingMeasure != NO_PAGE) count++;
//	if (count > 0) return count;
//	else return 1;

/*********************************************************************/
- (int)getMeasuresOnSystem:(int)index onPage:(int)whichPage;
{
	int cMeasure = 0;
	int numMeasures;
	int startPage;
	if (whichPage >= [pageStartArray count]) return DEFAULT_MEASURES;
	startPage = [[pageStartArray objectAtIndex:whichPage] startingMeasure];
	if (startPage == NO_PAGE) return DEFAULT_MEASURES;
	while ([[systemStartArray objectAtIndex:cMeasure] startingMeasure] < startPage) cMeasure++;
	numMeasures = [[systemStartArray objectAtIndex:index + cMeasure] numMeasures];
	if (numMeasures == 0) return DEFAULT_MEASURES;
	else return (numMeasures);
}
/*********************************************************************/
- (int)getMeasuresOnSystem:(int)index
{
	int numMeasures;
	if (index >= [systemStartArray count]) return DEFAULT_MEASURES;
	numMeasures = [[systemStartArray objectAtIndex:index] numMeasures];
	if (numMeasures <= 0) return DEFAULT_MEASURES;
	else return (numMeasures);
}
/*********************************************************************/
- (int)getMeasuresOnPage:(int)index
{
	int numMeasures;
	if (index >= [pageStartArray count]) return NO_PAGE;
	numMeasures = [[pageStartArray objectAtIndex:index] numMeasures];
	if (numMeasures == 0) return NO_PAGE;
	else return (numMeasures);
}
/*********************************************************************/
- (int)getSystemsOnPage:(int)index
{
	int count = 0;
	int i, sm;
	int start, end;
	int maxPages = (int)[pageStartArray count];
	if (index >= maxPages) return NO_PAGE;
	if ([systemStartArray count]< 2) return NO_PAGE;
	start = [[pageStartArray objectAtIndex:index] startingMeasure];
	if (index == maxPages - 1) {
		for (i = 0; i < systemCounter; i++) {
			sm = [[systemStartArray objectAtIndex:i] startingMeasure];
			if (sm >= start) count++;
		}		
	}
	else {
		end = [[pageStartArray objectAtIndex:index + 1] startingMeasure];
		for (i = 0; i < systemCounter; i++) {
			sm = [[systemStartArray objectAtIndex:i] startingMeasure];
			if (sm >= start && sm < end) count++;
		}		
	}
	return count;
}
/*******************************/
- (void)passPageData:(GuidoPageData *)pd onPage:(int)pNum
{
	defaultPageData.pageWidth = pd->pageWidth;
	defaultPageData.pageHeight = pd->pageHeight;
	defaultPageData.tMargin = pd->tMargin;
	defaultPageData.bMargin = pd->bMargin;
	defaultPageData.lMargin = pd->lMargin;
	defaultPageData.rMargin = pd->rMargin;
	while (pNum >= [pageStartArray count]) [self createPageStruct];
	[[pageStartArray objectAtIndex:pNum] setPageData:pd];
}
/*******************************/
- (GuidoPageData *)pageData { return [[pageStartArray objectAtIndex:0] pageData]; }
- (GuidoPageData *)pageDataOnPage:(int)index 
{
	if (index >= [pageStartArray count]) return nil;
	else return [[pageStartArray objectAtIndex:index] pageData]; 
}
/*******************************/
- (int)getPageStartingAt:(float)bPos
{
	int counter = 0;
	int sm, checkStart;
	PageStruct *page;
	NSEnumerator *enum1;
	MeasureBuilder *mb = [self findMeasureBuilderBeginningIfExists:bPos];
	if (mb) {
		checkStart = [mb measureNum];
		enum1 = [pageStartArray objectEnumerator];
		if (checkStart == 0 & bPos > 0.0) return NO_PAGE;
		while ((page = [enum1 nextObject])) {
			sm = [page startingMeasure];
			if (sm == checkStart) return counter;
			if (sm > checkStart) return NO_PAGE;
			counter++;
		}
	}
	return NO_PAGE;
}
/*******************************/
- (int)getSystemStartingAt:(float)bPos
{
	int sm, checkStart;
	int counter = 0;
	SystemStruct *system;
	NSEnumerator *enum1;
	MeasureBuilder *mb = [self findMeasureBuilderBeginningIfExists:bPos];
	if (mb) {
		checkStart = [mb measureNum];
		enum1 = [systemStartArray objectEnumerator];
		if (checkStart == 0 && bPos != 0.0) return NO_SYSTEM;
		while ((system = [enum1 nextObject])) {
			sm = [system startingMeasure];
			if (sm == checkStart) return counter;
			if (sm > checkStart) return NO_SYSTEM;
			counter++;
		}
	}
	return NO_SYSTEM;
}
/*******************************/
- (void)adjustSystemMarginsAt:(float)bPos :(int)lm :(int)rm :(int)sd
{
	int startSystem;
	int startPage;
	startPage = [self getPageStartingAt:bPos];
	if (bPos == 0.0) startPage = 0;
	if (startPage != NO_PAGE) {
		[[pageStartArray objectAtIndex:startPage] adjustTopMarginBy:sd];
		if (lm != NO_MARGIN) [[pageStartArray objectAtIndex:startPage] setLeftIndent:(float)lm];
		if (rm != NO_MARGIN) [[pageStartArray objectAtIndex:startPage] setRightIndent:(float)rm];
	}
	startSystem = [self getSystemStartingAt:bPos];
	if (bPos == 0.0) startSystem = 0;
	if (startSystem != NO_SYSTEM) {		
		if (lm != NO_MARGIN) [[systemStartArray objectAtIndex:startSystem] setLeftIndent:(float)lm];
		if (rm != NO_MARGIN) [[systemStartArray objectAtIndex:startSystem] setRightIndent:(float)rm];
		if (sd != NO_MARGIN) [[systemStartArray objectAtIndex:startSystem] setTopDistance:(float)sd];
	}
}
/*******************************/
- (void)setStaffDistanceAt:(float)bPos :(int)num :(int)sd
{
	int startSystem = [self getSystemStartingAt:bPos];
	if (startSystem != NO_SYSTEM) {	
		[[systemStartArray objectAtIndex:startSystem] setStaffDistanceAbove:num with:sd];
	}
}
/*******************************/
- (void)setHiddenStaff:(float)bPos :(int)sNum :(BOOL)onOff
{
	int startSystem = [self getSystemStartingAt:bPos];
	if (startSystem != NO_SYSTEM) {	
		[[systemStartArray objectAtIndex:startSystem] hideShowStaff:sNum :onOff];
	}
}
/*******************************/
- (int)isStaffChanged:(int)sCounter :(int)whichStaff
{
	if (sCounter >= [systemStartArray count]) return NO_CHANGE;
	else return [[systemStartArray objectAtIndex:sCounter] isStaffChanged:whichStaff];
}
/*******************************/
- (void)setDefaultMargins:(int)lm :(int)rm :(int)sd :(int)tsd
{
	defaultSystemDistance = (float)sd;
	defaultTopSystemDistance = (float)tsd;
	if (lm != NO_MARGIN) defaultPageData.lMargin += lm;
	if (rm != NO_MARGIN) defaultPageData.rMargin += rm;
}
/*******************************/
- (void)setDefaultStaffDistance:(int)sd
{
//	fprintf(stderr, "defaultStaffDistance is %d", sd);	
	defaultStaffDistance = (float)sd;
}
/*******************************/
- (float)staffDistance{ return defaultStaffDistance; }
- (float)topSystemDistance{ return defaultTopSystemDistance; }
- (float)systemDistance{ return defaultSystemDistance; }
/*******************************/
- (float)topStaffOnPage:(int)whichPage
{
	PageStruct *ps;
	if (whichPage < [pageStartArray count]) {
		ps = [pageStartArray objectAtIndex:whichPage];
		if ([ps topMarginSet]) {
			return [ps pageHeight]  - [ps topMargin];
		}
		else return [ps pageHeight] - ([ps topMargin] + [self topSystemDistance]);
	}
	else {
		return defaultPageData.pageHeight - (defaultPageData.tMargin + [self topSystemDistance]);
	}
}
/*******************************/
- (void)getPageRect:(NSRect *)rect onPage:(int)pNum
{
	rect->origin.x = 0.0;
	rect->origin.y = 0.0;
	rect->size.width = [[pageStartArray objectAtIndex:pNum] pageWidth];
	rect->size.height = [[pageStartArray objectAtIndex:pNum] pageHeight];
}
/*******************************/
- (void)getPageRect:(NSRect *)rect
{
	rect->origin.x = 0.0;
	rect->origin.y = 0.0;
	rect->size.width = [[pageStartArray objectAtIndex:0] pageWidth];
	rect->size.height = [[pageStartArray objectAtIndex:0] pageHeight];
}
/*******************************/
- (void)createClefData
{
	MeasureBuilder *mb, *mb1;
	NSEnumerator *enum1;
	if ([measureArray count] == 0) {
		 mb1 = [[MeasureBuilder alloc] initWithMSData:&defaultData];
		 [mb1 setIsSet:NO];
		 [measureArray addObject:mb1];
	}
	enum1 = [measureArray objectEnumerator];
	while ((mb = [enum1 nextObject])) {
		[mb createDefaultClefData:totalStaves];
	}
}
/*******************************/
- (void)setTotalStaves:(int)t { totalStaves = t; }
- (int)totalStaves { return totalStaves; }
- (int)getFirstMeterNum { return [[measureArray objectAtIndex:0] meterNum]; }
- (int)getFirstMeterDenom { return [[measureArray objectAtIndex:0] meterDenom]; }
- (int)getFirstBarlineType { return [[measureArray objectAtIndex:0] barlineType]; }
/*******************************/
- (int)getLastMeasure 
{ 
	return [[measureArray lastObject] measureNum]; 
}
/*******************************/
- (int)getBarlineTypeInMeasure:(int)mNum
{
	if (![measureArray count]) return BARLINE;
	if (mNum >= [measureArray count]) return [[measureArray lastObject] barlineType];
	else return [[measureArray objectAtIndex:mNum] barlineType];	
}
/*******************************/
- (int)getMeterNumForMeasure:(int)mNum
{
	if (![measureArray count]) return 4;
	if (mNum >= [measureArray count]) return [[measureArray lastObject] meterNum];
	else return [[measureArray objectAtIndex:mNum] meterNum];
}
/*******************************/
- (int)getMeterDenomForMeasure:(int)mNum
{
	if (![measureArray count]) return 4;
	if (mNum >= [measureArray count]) return [[measureArray lastObject] meterDenom];
	else return [[measureArray objectAtIndex:mNum] meterDenom];
}
/*******************************/
- (int)getMeterEncodeNumForMeasure:(int)mNum
{
	if (![measureArray count]) return 4;
	if (mNum >= [measureArray count]) return [[measureArray lastObject] meterEncodeNum];
	else return [[measureArray objectAtIndex:mNum] meterEncodeNum];
}
/*******************************/
- (int)getMeterEncodeDenomForMeasure:(int)mNum
{
	if (![measureArray count]) return 4;
	if (mNum >= [measureArray count]) return [[measureArray lastObject] meterEncodeDenom];
	else return [[measureArray objectAtIndex:mNum] meterEncodeDenom];
}

/*******************************/
- (int)getFirstClefOnStaff:(int)staffNum
{
	return [[measureArray objectAtIndex:0] clefAt:staffNum];	
}
/*******************************/
- (int)numberOfClefsInMeasure:(int)mNum :(int)staffNum
{
	if (mNum > [measureArray count] - 1) return 0;
	return [[measureArray objectAtIndex:mNum] countClefsOn:staffNum];		
}
/*******************************/
- (ClefPoint *)getClefAtIndex:(int)index onStaff:(int)staffNum inMeasure:(int)mNum
{
	if (mNum > [measureArray count] - 1) return nil;
	return  [[measureArray objectAtIndex:mNum] clefAtIndex:index on:staffNum];
}
/*******************************/
- (int)getFirstKeySigOnStaff:(int)staffNum
{
	int keySig = [[measureArray objectAtIndex:0] keySigAt:staffNum];
	if (keySig == NO_KEY) return 0;
	else return keySig;
}
/*******************************/
- (float)getLeftIndentOnSystem:(int)sysNum
{
	if (sysNum >= [systemStartArray count]) return NO_MARGIN;
	else return [[systemStartArray objectAtIndex:sysNum] leftIndent];	
}
/*******************************/
- (float)getRightIndentOnSystem:(int)sysNum
{
	if (sysNum >= [systemStartArray count]) return NO_MARGIN;
	else return [[systemStartArray objectAtIndex:sysNum] rightIndent];
}
/*******************************/
- (float)getStaffDistanceOnSystem:(int)sysNum aboveStaff:(int)sNum
{
	float dist = NO_MARGIN;
	if (sysNum >= [systemStartArray count]) return defaultStaffDistance;
	else {
		dist = [[systemStartArray objectAtIndex:sysNum] staffDistanceAbove:sNum];
		if (dist == NO_MARGIN) return defaultStaffDistance;
	}
	return dist;
}
/*******************************/
- (float)getSystemDistanceAboveSystem:(int)sysNum
{
	float dist = NO_MARGIN;
	if (sysNum >= [systemStartArray count]) return defaultSystemDistance;
	else {
		dist = [[systemStartArray objectAtIndex:sysNum] topDistance];
		if (dist == NO_MARGIN) return defaultSystemDistance;
	}
	return dist;
}
/*******************************/
- (void)addMeasureData:(MeasureStruct *)ms
{
	MeasureBuilder *mb;
	float thisBeatPos = ms->beatPosStart;
	if ([measureArray count] == 0) {
		mb = [[MeasureBuilder alloc] initWithMSData:ms];
		[measureArray addObject:mb];
	}
	else if ([[measureArray lastObject] beatPosStart] >= thisBeatPos) {
		mb = [self findMeasureBuilderBeginning:thisBeatPos];
		if ([mb isSet]) {
		}
		else {
			[mb setMeter:ms->meterNum :ms->meterDenom];
			[mb setEncode:ms->meterEncodeNum :ms->meterEncodeDenom];
			[mb setIsSet:YES];			
		}
	}
	else {
		[self replicateMeasuresTo:thisBeatPos];
		mb = [measureArray lastObject];
		if (thisBeatPos == [mb beatPosStart]) {
		}
		[mb setMeter:ms->meterNum :ms->meterDenom ];
		[mb setEncode:ms->meterEncodeNum :ms->meterEncodeDenom];
		[mb setIsSet:YES];
	}
}
/***********************/
// should also check for long measures since the meter may have changed...
/***********************/
- (void)checkForShortMeasure:(float)bPos
{
	NSEnumerator *enum1 = [measureArray objectEnumerator];
	int count = 0;
	MeasureBuilder *mb, *newMb;
	float checkPos;
	int i;
	float reduction;
	while ((mb = [enum1 nextObject])) {
		if (bPos > [mb beatPosStart] && bPos < [mb beatPosEnd] && ![mb isIncomplete]) {
			[mb setIsIncomplete:YES];
			reduction = [mb measureDuration] - (bPos-[mb beatPosStart]);
			[mb reduceMeterBy:reduction];
			if (count == [measureArray count] - 1) {
				newMb = [mb copy];
				checkPos = [newMb beatPosStart] + [newMb measureDuration];
				[newMb incrementMeasureNumber];
				[newMb setBeatPosStart:checkPos];
				[measureArray addObject:newMb];
			}
			for (i = count+1; i < [measureArray count]; i++) {
				[[measureArray objectAtIndex:i] reduceStartPosBy:reduction];
			}
			return;
		}
		
		count++;
	}
	return;
}
/***********************/
- (BOOL)isPartialMeasureAt:(int)index
{
	if (index > [measureArray count] - 1) return NO;
	return [[measureArray objectAtIndex:index] isIncomplete];
}
/***********************/
- (int)partialNumAt:(int)index
{
	if (index > [measureArray count] - 1) return 0;
	return [[measureArray objectAtIndex:index] partialNum];
}
/***********************/
- (int)partialDenomAt:(int)index
{
	if (index > [measureArray count] - 1) return 0;
	return [[measureArray objectAtIndex:index] partialDenom];
}
/***********************/
- (void)addBarline:(int)type at:(float)bPos
{
	MeasureBuilder *mb = [self findMeasureBuilderEnding:bPos];
	[mb setBarlineType:type];
}
/***********************/
- (void)addKeySignature:(int)keySig at:(float)beatPos onStaff:(int)staffNum
{
	MeasureBuilder *mb = [self findMeasureBuilderBeginning:beatPos];
	if (mb) [mb setKeySigTo:keySig onStaff:staffNum];

}
/***********************/
- (int)getKeySigInMeasure:(int)mNum onStaff:(int)sNum
{
	MeasureBuilder *mb;
	if (mNum > [measureArray count] - 1) mb = [measureArray lastObject];
	else mb = [measureArray objectAtIndex:mNum];
	return [mb keySigOnStaff:sNum];
}
/***********************/
- (void)addClef:(int)clef at:(float)beatPos onStaff:(int)staffNum
{
	MeasureBuilder *mb = [self findMeasureBuilderBeginning:beatPos];
	if (mb) [mb setClefTo:clef at:beatPos onStaff:staffNum];	
}
/***********************/
- (BOOL)getRepeatBeginInMeasure:(int)mNum
{
	if (mNum > [measureArray count] - 1) return NO;
	return [[measureArray objectAtIndex:mNum] repeatBegin];	
}
/***********************/
// this should be at the end of the previous measure...
- (void)setRepeatBegin:(float)beatPos
{
	MeasureBuilder *mb = [self findMeasureBuilderBeginning:beatPos];
	if (mb) [mb setRepeatBegin:YES];
}
/***********************/
- (MeasureBuilder *)findMeasureBuilderBeginningIfExists:(float)bPos
{
	NSEnumerator *enum1;
	MeasureBuilder *mb;
	if (![measureArray count]) {
		mb = [[MeasureBuilder alloc] initWithMSData:&defaultData];
		[mb setIsSet:NO];
		[measureArray addObject:mb];		
	}		
	if (bPos > [[measureArray lastObject] beatPosStart]) {		
		return nil; 
	}
	enum1 = [measureArray objectEnumerator];
	while ((mb = [enum1 nextObject])) {
		if (bPos == [mb beatPosStart]) return mb;
	}
	return nil;
}
/***********************/
- (MeasureBuilder *)findMeasureBuilderBeginning:(float)bPos
{
	NSEnumerator *enum1;
	MeasureBuilder *mb;
	if (![measureArray count]) {
		mb = [[MeasureBuilder alloc] initWithMSData:&defaultData];
		[measureArray addObject:mb];		
	}	
	if (bPos > [[measureArray lastObject] beatPosStart]) {		
		[self replicateMeasuresTo:bPos]; 
	}
	enum1 = [measureArray objectEnumerator];
	while ((mb = [enum1 nextObject])) {
		if (bPos >= [mb beatPosStart] && bPos < [mb beatPosEnd]) return mb;
	}
	return nil;
}
/***********************/
- (MeasureBuilder *)findMeasureBuilderEnding:(float)bPos
{
	NSEnumerator *enum1;
	MeasureBuilder *mb;
	if (![measureArray count]) {
		mb = [[MeasureBuilder alloc] initWithMSData:&defaultData];
		[measureArray addObject:mb];		
	}
	if (bPos > [[measureArray lastObject] beatPosEnd]) {		
		[self replicateMeasuresTo:bPos];  // should be till not to...
	}

	enum1 = [measureArray objectEnumerator];
	while ((mb = [enum1 nextObject])) {
		if (bPos > [mb beatPosStart] && bPos <= [mb beatPosEnd]) return mb;
	}
	return nil;
}
/***********************/
- (void)replicateMeasuresTo:(float)bPos
{
	MeasureBuilder *mb, *cb;
	float checkPos = [[measureArray lastObject] beatPosStart];
	while (bPos > checkPos) {
		cb = [measureArray lastObject];
		mb = [cb copy];
		checkPos = [mb beatPosStart] + [mb measureDuration];
		[mb incrementMeasureNumber];
		[mb setBeatPosStart:checkPos];
		[measureArray addObject:mb];
	}
}
/*******************************/
- (void)printData
{
	NSEnumerator *enum1 = [measureArray objectEnumerator];
	MeasureBuilder *mb;
	PageStruct *st;
	while ((mb = [enum1 nextObject])) {
		if (totalStaves < 3)
			NSLog(@" MEASURE DATA \n number %d  Time %d %d beatPos %f KEY [ %d %d ] CLEF [ %d %d ]\n\n", 
				  [mb measureNum], [mb meterNum], [mb meterDenom], [mb beatPosStart], 
				  [mb keySigAt:0], [mb keySigAt:1],
				  [mb clefAt:0], [mb clefAt:1]);
		else 
			NSLog(@" MEASURE DATA \n number %d  Time %d %d beatPos %f KEY [ %d %d %d] CLEF [ %d %d %d]\n\n", 
				  [mb measureNum], [mb meterNum], [mb meterDenom], [mb beatPosStart], 
				  [mb keySigAt:0], [mb keySigAt:1], [mb keySigAt:2],
				  [mb clefAt:0], [mb clefAt:1], [mb clefAt:2]);
	}
	enum1 = [pageStartArray objectEnumerator];
	while ((st = [enum1 nextObject])) {
		NSLog(@"Page starts at %d", [st startingMeasure]);
	}
}
/*******************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC ScoreBuilder\n");
#endif	
	[measureArray removeAllObjects];
	[pageStartArray removeAllObjects];
	[systemStartArray removeAllObjects];
	[labelArray removeAllObjects];
	[abbrevArray removeAllObjects];
	[braceArray removeAllObjects];
}
/*******************************/
@end
