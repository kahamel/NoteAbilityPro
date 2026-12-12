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

#import <stdio.h>
#import "NWAll.h"
#import "ScoreBuilder.h"

@implementation MeasureMaster

#define START_MEASURES 4 	/* set up for 8 measures */
#define START_VOICES 6		/* set up for 6 voices */

//#define DEBUG_NA
/******************************/
- (id)init
{
    self = [super init];
    if (self) {
        voiceList = [[NSMutableArray alloc] initWithCapacity:START_VOICES];
        measureInfoList = [[NSMutableArray alloc] initWithCapacity:START_MEASURES];
    }
    return self;
}
/******************************/
- (void)setNAScore:(ScoreView *)theScore
{
    score = theScore;
}
/******************************/
- (void)createVoices:(int)numVoices
{
    register int i;
    for (i = 0; i < numVoices; i++) {
        [voiceList addObject:[[NSMutableArray alloc] initWithCapacity:START_MEASURES]];
    }
}
/******************************/
- (void)addVoices:(int)newVoices inScore:(ScoreView *)theScore
{
    int i,j,vNum;
    Measure *newMeasure;
    int numMeasures = (int)[measureInfoList count];
    for (i = 0; i < newVoices; i++) {
        [voiceList addObject:[[NSMutableArray alloc] initWithCapacity:numMeasures]];
        vNum = (int)[voiceList count] - 1;
        for (j = 0; j < numMeasures; j++) {
            newMeasure = [[Measure alloc] init];
            [newMeasure setVoiceNum:vNum];
            [newMeasure setMeasureNum:j];
            [newMeasure setNAScore:theScore];
            [newMeasure setMInfo:[measureInfoList objectAtIndex:j]];
            [[voiceList lastObject] addObject:newMeasure];
        }
    }
}
/******************************/
- (void)addPageMeasures:(int)numOfMeasures :(int)num :(int)denom :(NSMutableArray *)keySigList
					   :(int)staves :(NSMutableArray *)cList :(id)theScore :(int)mNum :(System *)system
                       :(int)encodeN :(int)encodeD using:(ScoreBuilder *)sb
{
    int i,j;
    MeasureInfo *mInfo;
    Measure *newMeasure;
    int countNum = (mNum == 0 ? 0 : [[measureInfoList lastObject] countMeasureNum] + 1);
	int meterNum;
	int meterDenom;
    for (i = 0; i < numOfMeasures; i++) {
		mInfo = [[MeasureInfo alloc] init];
		meterNum = [sb getMeterNumForMeasure:mNum+i];
		meterDenom = [sb getMeterDenomForMeasure:mNum+i];
		encodeN = [sb getMeterEncodeNumForMeasure:mNum+i];
		encodeD = [sb getMeterEncodeDenomForMeasure:mNum+i];

		[mInfo setComplexTimeSig:meterNum :meterDenom];  // use this one... deals with complex meters better...
		[mInfo setEncode:encodeN :encodeD];
        [mInfo setMeasureNum:mNum + i];
        [mInfo setCountMeasureNum:countNum + i];
        [mInfo setNAScore:theScore];
        [mInfo copyKeySigType:keySigList];   // THIS SHOULD BE PASSED AS WELL....
        [measureInfoList addObject:mInfo];
    }
    for (i = 0; i < [voiceList count]; i++) {
        for (j = 0; j < numOfMeasures; j++) {
            newMeasure = [[Measure alloc] init];
            [newMeasure setVoiceNum:i];
            [newMeasure setMeasureNum:mNum + j];
            [newMeasure setNAScore:theScore];
            [newMeasure setMInfo:[measureInfoList objectAtIndex:mNum + j]];
            [[voiceList objectAtIndex:i] addObject:newMeasure];
        }
    }
    [self buildNumbers:numOfMeasures :mNum inSystem:system];
    [self buildClefData:numOfMeasures :mNum :cList];	/// AND THE CLEF DATA SHOULD BE USED AS WELL...
}

/******************************/
- (void)addPageMeasures:(int)numOfMeasures :(int)num :(int)denom :(NSMutableArray *)keySigList
                              :(int)staves :(NSMutableArray *)cList :(id)theScore :(int)mNum :(System *)system
                       :(int)encodeN :(int)encodeD
{
    int i,j;
    MeasureInfo *mInfo;
    Measure *newMeasure;
    int countNum = (mNum == 0 ? 0 :[[measureInfoList lastObject] countMeasureNum] + 1);
//	if ([[system score] spatialScore] && mNum == 0) countNum = -1;
    for (i = 0; i < numOfMeasures; i++) {
         mInfo = [[MeasureInfo alloc] init];
        [mInfo setTimeSig:num:denom];
        [mInfo setEncode:encodeN :encodeD];
        [mInfo setMeasureNum:mNum + i];
        [mInfo setCountMeasureNum:countNum + i];
        [mInfo setNAScore:theScore];
        [mInfo copyKeySigType:keySigList];
        [measureInfoList addObject:mInfo];
    }
    for (i = 0; i < [voiceList count]; i++) {
        for (j = 0; j < numOfMeasures; j++) {
            newMeasure = [[Measure alloc] init];
            [newMeasure setVoiceNum:i];
            [newMeasure setMeasureNum:mNum + j];
            [newMeasure setNAScore:theScore];
            [newMeasure setMInfo:[measureInfoList objectAtIndex:mNum + j]];
            [[voiceList objectAtIndex:i] addObject:newMeasure];
        }
    }
    [self buildNumbers:numOfMeasures :mNum inSystem:system];
    [self buildClefData:numOfMeasures :mNum :cList];
}
/******************************/
- (void)insertMeasuresAtBeginning:(int)numMeasures inScore:(ScoreView *)theScore
{
	register int i, j, k;
	int mNum = 0;
    MeasureInfo *prevMInfo = [measureInfoList objectAtIndex:mNum];
    int countNum = [prevMInfo countMeasureNum];
    MeasureInfo *newMInfo;
    Measure *newMeasure;
	for (k = 0; k < numMeasures; k++) {		
		newMInfo = [[MeasureInfo alloc] init];
		[newMInfo setTimeSig:[prevMInfo numBeats] :[prevMInfo typeBeats]];
		[newMInfo setEncode:[prevMInfo encodeNum] :[prevMInfo encodeDenom]];
		[newMInfo setMeasureNumOnly:mNum + k];
		[newMInfo setCountMeasureNum:countNum + k];
		[newMInfo setNAScore:theScore];
		[newMInfo copyKeySigType:[prevMInfo keySigTypeList]];
		[newMInfo createClefData:[prevMInfo clefDataList]];
		[newMInfo copyBeatArrayFrom:prevMInfo];
		[measureInfoList insertObject:newMInfo atIndex:mNum + k];
		for (i = 0; i < [voiceList count]; i++) {
			newMeasure = [[Measure alloc] init];
			[newMeasure setVoiceNum:i];
			[newMeasure setMeasureNum:mNum + k];
			[newMeasure setNAScore:theScore];
			[newMeasure setMInfo:[measureInfoList objectAtIndex:mNum + k]];
			[[voiceList objectAtIndex:i] insertObject:newMeasure atIndex:mNum + k];
		}
		for (i = 0; i < [voiceList count]; i++) {
			for (j = mNum; j < [measureInfoList count]; j++) {
				[[[voiceList objectAtIndex:i] objectAtIndex:j] changeMNumTo:j];
			}
		}
	}
	for (i = mNum + numMeasures; i < [measureInfoList count]; i++) {
		[[measureInfoList objectAtIndex:i] setMeasureNumOnly:i];
		[[measureInfoList objectAtIndex:i] setCountMeasureNum:
		 [[measureInfoList objectAtIndex:i] countMeasureNum] + numMeasures];
	}
}
/******************************/
- (void)insertMeasuresAfter:(int)mNum number:(int)numMeasures inScore:(ScoreView *)theScore
{
	register int i, j, k;
    MeasureInfo *prevMInfo = [measureInfoList objectAtIndex:mNum];
    int countNum = [prevMInfo countMeasureNum];
    MeasureInfo *newMInfo;
    Measure *newMeasure;
	for (k = 0; k < numMeasures; k++) {		
		newMInfo = [[MeasureInfo alloc] init];
		[newMInfo setTimeSig:[prevMInfo numBeats] :[prevMInfo typeBeats]];
		[newMInfo setEncode:[prevMInfo encodeNum] :[prevMInfo encodeDenom]];
		[newMInfo setMeasureNumOnly:mNum + k + 1];
		[newMInfo setCountMeasureNum:countNum + k + 1];
		[newMInfo setNAScore:theScore];
		[newMInfo copyKeySigType:[prevMInfo keySigTypeList]];
		[newMInfo createClefData:[prevMInfo clefDataList]];
		[newMInfo copyBeatArrayFrom:prevMInfo];
		[measureInfoList insertObject:newMInfo atIndex:mNum + k + 1];
		for (i = 0; i < [voiceList count]; i++) {
			newMeasure = [[Measure alloc] init];
			[newMeasure setVoiceNum:i];
			[newMeasure setMeasureNum:mNum + k + 1];
			[newMeasure setNAScore:theScore];
			[newMeasure setMInfo:[measureInfoList objectAtIndex:mNum + k + 1]];
			[[voiceList objectAtIndex:i] insertObject:newMeasure atIndex:mNum + k + 1];
		}
		for (i = 0; i < [voiceList count]; i++) {
			for (j = mNum + 1; j < [measureInfoList count]; j++) {
				[[[voiceList objectAtIndex:i] objectAtIndex:j] changeMNumTo:j];
			}
		}
	}
	for (i = mNum + numMeasures + 1; i < [measureInfoList count]; i++) {
		[[measureInfoList objectAtIndex:i] setMeasureNumOnly:i];
		[[measureInfoList objectAtIndex:i] setCountMeasureNum:
		 [[measureInfoList objectAtIndex:i] countMeasureNum] + numMeasures];
	}
}	
/******************************/
- (void)insertMeasuresBefore:(int)mNum number:(int)numMeasures inScore:(ScoreView *)theScore
{
	register int i, j, k;
    MeasureInfo *prevMInfo = [measureInfoList objectAtIndex:mNum];
    int countNum = [prevMInfo countMeasureNum];
    MeasureInfo *newMInfo;
    Measure *newMeasure;
	for (k = 0; k < numMeasures; k++) {		
		newMInfo = [[MeasureInfo alloc] init];
		[newMInfo setTimeSig:[prevMInfo numBeats] :[prevMInfo typeBeats]];
		[newMInfo setEncode:[prevMInfo encodeNum] :[prevMInfo encodeDenom]];
		[newMInfo setMeasureNumOnly:mNum + k ];
		[newMInfo setCountMeasureNum:countNum + k];
		[newMInfo setNAScore:theScore];
		[newMInfo copyKeySigType:[prevMInfo keySigTypeList]];
		[newMInfo createClefData:[prevMInfo clefDataList]];
		[newMInfo copyBeatArrayFrom:prevMInfo];
		[measureInfoList insertObject:newMInfo atIndex:mNum + k];
		for (i = 0; i < [voiceList count]; i++) {
			newMeasure = [[Measure alloc] init];
			[newMeasure setVoiceNum:i];
			[newMeasure setMeasureNum:mNum + k];
			[newMeasure setNAScore:theScore];
			[newMeasure setMInfo:[measureInfoList objectAtIndex:mNum + k]];
			[[voiceList objectAtIndex:i] insertObject:newMeasure atIndex:mNum + k];
		}
		for (i = 0; i < [voiceList count]; i++) {
			for (j = mNum; j < [measureInfoList count]; j++) {
				[[[voiceList objectAtIndex:i] objectAtIndex:j] changeMNumTo:j];
			}
		}
	}
	for (i = mNum + numMeasures; i < [measureInfoList count]; i++) {
		[[measureInfoList objectAtIndex:i] setMeasureNumOnly:i];
		[[measureInfoList objectAtIndex:i] setCountMeasureNum:
        [[measureInfoList objectAtIndex:i] countMeasureNum] + numMeasures];
	}
}	
/******************************/
- (void)insertMeasureAfter:(int)mNum inScore:(ScoreView *)theScore
{
    register int i, j;
    MeasureInfo *prevMInfo = [measureInfoList objectAtIndex:mNum];
    int countNum = [prevMInfo countMeasureNum];
    MeasureInfo *newMInfo = [[MeasureInfo alloc] init];
    Measure *newMeasure;
    [newMInfo setTimeSig:[prevMInfo numBeats] :[prevMInfo typeBeats]];
    [newMInfo setEncode:[prevMInfo encodeNum] :[prevMInfo encodeDenom]];
    [newMInfo setMeasureNumOnly:mNum + 1];
    [newMInfo setCountMeasureNum:countNum + 1];
    [newMInfo setNAScore:theScore];
    [newMInfo copyKeySigType:[prevMInfo keySigTypeList]];
    [newMInfo createClefData:[prevMInfo clefDataList]];
    [newMInfo copyBeatArrayFrom:prevMInfo];
    [measureInfoList insertObject:newMInfo atIndex:mNum + 1];
     for (i = mNum + 2; i < [measureInfoList count]; i++) {
        [[measureInfoList objectAtIndex:i] setMeasureNumOnly:i];
        [[measureInfoList objectAtIndex:i] setCountMeasureNum:
            [[measureInfoList objectAtIndex:i] countMeasureNum] + 1];
    }
    for (i = 0; i < [voiceList count]; i++) {
        newMeasure = [[Measure alloc] init];
        [newMeasure setVoiceNum:i];
        [newMeasure setMeasureNum:mNum + 1];
        [newMeasure setNAScore:theScore];
        [newMeasure setMInfo:[measureInfoList objectAtIndex:mNum + 1]];
        [[voiceList objectAtIndex:i] insertObject:newMeasure atIndex:mNum + 1];
    }
    for (i = 0; i < [voiceList count]; i++) {
        for (j = mNum + 1; j < [measureInfoList count]; j++) {
            [[[voiceList objectAtIndex:i] objectAtIndex:j] changeMNumTo:j];
        }
    }
}
/******************************/
- (void)deleteMeasure:(int)mNum inScore:(ScoreView *)theScore
{
    register int i, j;
    NSEnumerator *enum1;
    id aVoice;
#ifdef DEBUG_NA
	NSLog(@"deleteMeasure %d\n", mNum);
#endif
	if ([measureInfoList count] > mNum) {
		[self preReleaseMeasure:mNum through:mNum];  // ADDED KAH
		[measureInfoList removeObjectAtIndex:mNum];
		for (i = mNum; i < [measureInfoList count]; i++) {
			[[measureInfoList objectAtIndex:i] setMeasureNumOnly:i];
			[[measureInfoList objectAtIndex:i] setCountMeasureNum:
				[[measureInfoList objectAtIndex:i] countMeasureNum] - 1];
		}
		enum1 = [voiceList objectEnumerator];
		while ((aVoice = [enum1 nextObject])) [aVoice removeObjectAtIndex:mNum];
		enum1 = [voiceList objectEnumerator];
		while ((aVoice = [enum1 nextObject])) {
			for (j = mNum; j < [measureInfoList count]; j++) {
				[[aVoice objectAtIndex:j] changeMNumTo:j];
			}
		}
	}
}

/******************************/
- (void)copyPageMeasures:(int)numOfMeasures :(NSMutableArray *)mInfoCopy :(int)staves :(id)theScore :(int)mNum :(System *)system :(GArray *)gNumArray
{
    int i,j;
    MeasureInfo *mInfo;
    MeasureInfo *newMInfo;
    Measure *newMeasure;
    int countNum;
    if (mNum == 0) countNum = 0;
    else countNum = ([[measureInfoList lastObject] excluded] ?
                     [[measureInfoList lastObject] countMeasureNum] :
                     [[measureInfoList lastObject] countMeasureNum] + 1);
    for (i = 0; i < numOfMeasures; i++) {
        mInfo = (mNum + i >= [mInfoCopy count] ? [mInfoCopy lastObject] :
                 [mInfoCopy objectAtIndex:mNum + i]);
        newMInfo = [[MeasureInfo alloc] init];
        [newMInfo setTimeSig:[mInfo numBeats]
                            :[mInfo typeBeats]];
        [newMInfo setEncode:[mInfo encodeNum] :[mInfo encodeDenom]];
        [newMInfo setMeasureNum:mNum + i];
        if ([mInfo startCountAt] != NO_START_COUNT) countNum = [mInfo startCountAt];
        [newMInfo setCountMeasureNum:countNum];
        if (![mInfo excluded]) countNum++;
        else [newMInfo setExcluded:YES];
        [newMInfo setNAScore:theScore];
        [newMInfo createKeySigType:[mInfo keySigTypeList] :staves :gNumArray];
        [newMInfo createClefData:[mInfo clefDataList] :staves :gNumArray];
        [newMInfo copyBeatArrayFrom:mInfo];
        [measureInfoList addObject:newMInfo];
    }
    for (i = 0; i < [voiceList count]; i++) {
        for (j = 0; j < numOfMeasures; j++) {
            newMeasure = [[Measure alloc] init];
            [newMeasure setVoiceNum:i];
            [newMeasure setMeasureNum:mNum + j];
            [newMeasure setNAScore:theScore];
            [newMeasure setMInfo:[measureInfoList objectAtIndex:mNum + j]];
            [[voiceList objectAtIndex:i] addObject:newMeasure];
        }
    }
    [self buildNumbers:numOfMeasures :mNum inSystem:system];
}
/******************************/
- (void)buildNumbers:(int)numMeasures :(int)startNum inSystem:(System *)system
{
    register int i;
    for (i = 0; i < numMeasures; i++) {
        [[measureInfoList objectAtIndex:startNum + i] buildMeasureNumber:system];
    }
}
/******************************/
- (void)buildNumbersBeginningAt:(int)mNum
{
    int howMany = (int)[measureInfoList count] - mNum;
    [self buildNumbers:howMany :mNum];
}
/******************************/
- (void)buildNumbers:(int)numMeasures :(int)startNum
{
    register int i;
    System *system;
    for (i = 0; i < numMeasures; i++) {
        system = [score findSystemFromMeasure:startNum + i];
        [[measureInfoList objectAtIndex:startNum + i] buildMeasureNumber:system];
    }
}
/******************************/
- (void)recountMeasureNumbersFrom:(int)sNum to:(int)eNum
{
    int i;
    MeasureInfo *mInfo;
    int countNum = [[measureInfoList objectAtIndex:sNum] countMeasureNum];
    for (i = sNum; i <= eNum; i++) {
        mInfo = [measureInfoList objectAtIndex:i];
        if ([mInfo startCountAt] != NO_START_COUNT)
            countNum = [mInfo startCountAt];
        [mInfo setCountMeasureNum:countNum];
        if (![mInfo excluded]) countNum++;
    }
}
/******************************/
- (void)buildClefData:(int)numMeasures :(int)startNum :(NSMutableArray *)cTypeList
{
    register int i;
    for (i = 0; i < numMeasures; i++) {
        [[measureInfoList objectAtIndex:startNum + i]
                        buildClefData:cTypeList];
    }
}
/******************************/
- (void)insertGlobalClef:(int)theClef onStaff:(int)gNum
{
    NSEnumerator *enum1 = [measureInfoList objectEnumerator];
    id mInfo;
    while ((mInfo = [enum1 nextObject])) {
        [mInfo insertClefData:theClef on:gNum];
    }
}
/******************************/
- (void)addMeasuresToLastSystem:(int)addNum :(id)theScore
{
    register int i,j;
    MeasureInfo *newMInfo;
    Measure *newMeasure;
    int mNum = [[measureInfoList lastObject] measureNum];
    int countNum = [[measureInfoList lastObject] countMeasureNum];
    MeasureInfo *prevMInfo = [measureInfoList lastObject];
    System *system = [theScore findSystemFromMeasure:mNum];
    for (i = 0; i < addNum; i++) {
        newMInfo = [[MeasureInfo alloc] init];
        [newMInfo setTimeSig:[prevMInfo tSBeats] :[prevMInfo typeBeats]];
        [newMInfo setEncode:[prevMInfo encodeNum] :[prevMInfo encodeDenom]];
        [newMInfo setMeasureNum:mNum + 1 + i];
        [newMInfo setCountMeasureNum:countNum + 1 + i];
        [newMInfo setNAScore:theScore];
        [newMInfo copyKeySigType:[prevMInfo keySigTypeList]];
        [newMInfo buildMeasureNumber:system];
        [newMInfo createClefData:[prevMInfo clefDataList]];
        [newMInfo copyBeatArrayFrom:prevMInfo];
        [measureInfoList addObject:newMInfo];
        for (j = 0; j < [voiceList count]; j++) {
            newMeasure = [[Measure alloc] init];
            [newMeasure setVoiceNum:j];
            [newMeasure setMeasureNum:mNum + 1 + i];
            [newMeasure setNAScore:theScore];
            [newMeasure setMInfo:[measureInfoList lastObject]];
            [[voiceList objectAtIndex:j] addObject:newMeasure];
        }
    }
}
/******************************/
// SHOULD PROBABLY FIX THIS AS WELL..


- (void)deleteMeasuresFromLastSystem:(int)delNum
{
    register int i;
    NSEnumerator *enum1 = [voiceList objectEnumerator];
    id aVoice;
#ifdef DEBUG_NA
	NSLog(@"deleteMeasuresFromLastSystem %d\n", delNum);
#endif
    for (i = 0; i < delNum; i++) {
        [measureInfoList removeLastObject];
        enum1 = [voiceList objectEnumerator];
        while ((aVoice = [enum1 nextObject])) [aVoice removeLastObject];
    }
}
/******************************/
- (void)excludeMeasureFrom:(int)mNum
{
    register int i;
    for (i = mNum; i < [measureInfoList count]; i++) {
        [[measureInfoList objectAtIndex:i] setCountMeasureNum:
            [[measureInfoList objectAtIndex:i] countMeasureNum] - 1];
    }
}
/******************************/
- (void)includeMeasureFrom:(int)mNum
{
    register int i;
    for (i = mNum; i < [measureInfoList count]; i++) {
        [[measureInfoList objectAtIndex:i] setCountMeasureNum:
            [[measureInfoList objectAtIndex:i] countMeasureNum] + 1];
    }
}
/******************************/
- (NSMutableArray *)voiceList
{
    return voiceList;
}
/******************************/
- (NSMutableArray *)measureInfoList
{
    return measureInfoList;
}
/******************************/
- (void)addMissingMInfo:(ScoreView *)theScore
{
    MeasureInfo *newMInfo;
    int mNum = [[measureInfoList lastObject] measureNum];
    int countNum = [[measureInfoList lastObject] countMeasureNum];
    MeasureInfo *prevMInfo = [measureInfoList lastObject];
    System *system = [theScore findSystemFromMeasure:mNum];
    NSLog(@"Broken MeasureInfo.... fixing by adding more MeasureInfos\n");
    newMInfo = [[MeasureInfo alloc] init];
    [newMInfo setTimeSig:[prevMInfo tSBeats] :[prevMInfo typeBeats]];
    [newMInfo setEncode:[prevMInfo encodeNum] :[prevMInfo encodeDenom]];
    [newMInfo setMeasureNum:mNum + 1];
    [newMInfo setCountMeasureNum:countNum + 1];
    [newMInfo setNAScore:theScore];
    [newMInfo copyKeySigType:[prevMInfo keySigTypeList]];
    [newMInfo buildMeasureNumber:system];
    [newMInfo createClefData:[prevMInfo clefDataList]];
    [newMInfo copyBeatArrayFrom:prevMInfo];
    [measureInfoList addObject:newMInfo];
    if ([system mInSystem] != [newMInfo measureNum] - [system firstMeasure] + 1)
        [system createLastMeasures:1];
}
/******************************/
- (void)deleteExtraMeasures:(int)delNum
{
    register int i;
    NSEnumerator *enum1 = [voiceList objectEnumerator];
    id aVoice;
   NSLog(@"Broken MeasureInfo.... fixing by deleting extra Measures\n");
    for (i = 0; i < delNum; i++) {
        while ((aVoice = [enum1 nextObject])) [aVoice removeLastObject];
    }
}
/*********************************/
- (void)linkObjects:(ScoreView *)theScore
{
    register int i, count1, count2, vNum;
    NSMutableArray *aVoice;
    NSEnumerator *enum1, *enum2, *enum3;
    MeasureInfo *mInfo;
	Measure *vM, *newMeasure;
    score = theScore;
    count1 = (int)[measureInfoList count];
    count2 = (int)[[voiceList objectAtIndex:0] count];
	
	
#ifdef DEBUG_NA
    NSLog(@"MEASUREINFO %d VOICELIST %d\n", count1 , count2);
#endif
	
	if (count1 < count2) {
        for (i = count1; i < count2; i++) {
            [self deleteExtraMeasures:1];
        }
    }
	if (count1 > count2) {
		for (i = count2; i < count1; i++) {
			[measureInfoList removeLastObject];
		}
	}
	enum1 = [measureInfoList objectEnumerator];
    while ((mInfo = [enum1 nextObject])) [mInfo linkObjects:theScore];
    enum1 = [voiceList objectEnumerator];
	vNum = 0;
    while ((aVoice = [enum1 nextObject])) {
		enum2 = [aVoice objectEnumerator];
		enum3 = [measureInfoList objectEnumerator];
		while ((vM = [enum2 nextObject])) {
			mInfo = [enum3 nextObject];
			if (mInfo && vM) {
				if ([vM isKindOfClass:[Measure class]]) {
					[vM linkObjects:theScore :mInfo];
				}
				else {
					NSLog(@"RECONSTRUCTING MEASURE %d %d \n", [mInfo measureNum], vNum);
					newMeasure = [[Measure alloc] init];
					[newMeasure setVoiceNum:vNum];
					[newMeasure setMeasureNum:[mInfo measureNum]];
					[newMeasure setNAScore:theScore];
					[newMeasure setMInfo:mInfo];
					[aVoice replaceObjectAtIndex:[mInfo measureNum] withObject:newMeasure];
					[newMeasure linkObjects:theScore :mInfo];
				}
			}
            else NSLog(@"MISSING MEASURE INFO\n");
        }
		vNum++;
    }
}
/*******************************/
- (void)deleteMeasure:(int)fMeasure through:(int)lMeasure
{
    NSInteger i, j;
	
	[self preReleaseMeasure:fMeasure through:lMeasure];
	
#ifdef DEBUG_NA
	NSLog(@"deleteMeasure %d through %d\n", fMeasure, lMeasure);
#endif
    for (i = [voiceList count] - 1; i >= 0; i--) {
        for (j = lMeasure; j >= fMeasure; j--) {
			if (j < [[voiceList objectAtIndex:i] count]) {
				[[voiceList objectAtIndex:i] removeObjectAtIndex:j];
			}
        }
#ifdef DEBUG_NA
		NSLog(@"there are now: %d voicesMeasures \n",[[voiceList objectAtIndex:0] count]);		
#endif
    }
    for (j = lMeasure; j >= fMeasure; j--) {
        if (j < [measureInfoList count]) {
			[measureInfoList removeObjectAtIndex:j];
		}
    }
#ifdef DEBUG_NA
	NSLog(@"there are now:%d mInfos and %d voicesMeasures \n", [measureInfoList count], [[voiceList objectAtIndex:0] count]);
#endif
}
/******************************/
- (void)preReleaseMeasure:(int)fMeasure through:(int)lMeasure
{
    NSInteger i, j;
	Measure *vm;
    for (i = [voiceList count] - 1; i >= 0; i--) {
        for (j = lMeasure; j >= fMeasure; j--) {
			if (j < [[voiceList objectAtIndex:i] count]) {
				vm = [[voiceList objectAtIndex:i] objectAtIndex:j];
				[vm preRelease];
			}
        }
	}
}
/******************************/
- (void)adjustMeasuresStarting:(int)sMeasure by:(int)delMeasures
{
	register int i, j;
	NSEnumerator *enum1;
	NSMutableArray *aVoice;
	for (i = sMeasure; i < [measureInfoList count]; i++) {
		[[measureInfoList objectAtIndex:i] resetMeasureNumberBy:delMeasures];
	}
    enum1 = [voiceList objectEnumerator];
    while ((aVoice = [enum1 nextObject])) {
        for (j = sMeasure; j < [measureInfoList count]; j++) {
            [[aVoice objectAtIndex:j] changeMNumTo:j];
        }
    }
}
/******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {
  	  	measureInfoList = [aDecoder decodeObjectForKey:@"measureInfoList"];
 	   voiceList = [aDecoder decodeObjectForKey:@"voiceList"];
	}
	else {
		measureInfoList = [aDecoder decodeObject];
		voiceList = [aDecoder decodeObject];
	}
    return self;
}
/******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {    
	    [aCoder encodeObject:measureInfoList forKey:@"measureInfoList"];
	    [aCoder encodeObject:voiceList forKey:@"voiceList"];
	}
	else {
		[aCoder encodeObject:measureInfoList];
		[aCoder encodeObject:voiceList];
	}
}
/******************************/
/*******************************/
- (void)dealloc
{
    NSInteger i, j;
    NSEnumerator *enum1 = [voiceList objectEnumerator];
    NSMutableArray *aVoice;
    while ((aVoice = [enum1 nextObject])) {
        for (j = 0; j < [aVoice count]; j++) {
            [[aVoice objectAtIndex:j] preRelease];
        }
    }
    for (i = [voiceList count] - 1; i >= 0; i--) {
        [[voiceList objectAtIndex:i] removeAllObjects];
    }
    [measureInfoList removeAllObjects];
 }
/*******************************/
@end
