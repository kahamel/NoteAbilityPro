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

#import "NWAll.h"
#import "AntescofoConverter.h"
#import "AntescofoType.h"
#import "GFWDController.h"
#import "GFWD.h"
#import "NWTypes.h"
#import "GFWDData.h"


#define MINDUR 0.000011
@implementation AntescofoConverter

/***********************************************/
//extern NSMutableString *gString;
extern char guidoString[];
extern float globalTempoMult;

static perfList perfArray;
static NSMutableArray *tempoList;
static NSMutableArray *timeList;
static NSMutableArray *measureList;
static NSMutableArray *gfwdArray;
static NSMutableArray *gfwdNoteArray;
static ScoreView *tempScore = nil;
static int fwdCounter = 0;
/**************************************/
static float closeRound(float value)
{
	return ((khRound(value * 10000.0))/ 10000.0);
}
/**************************************/
- init
{
    self = [super init];
    return self;
}
/**************************************/
- (int)countNoteTo:(id)imageMatch inScore:(ScoreView *)score
{
	int noteCount = 1;
	int vNum = [imageMatch voiceNum];
	id aVoice = [[score voices] objectAtIndex:vNum];
	id measure, image, cNote;
	float fullDuration;
	NSEnumerator *enum1, *enum2;
	enum1 = [aVoice objectEnumerator];
	if (isAnyRest([imageMatch routineCode])) return 0;
	if ([imageMatch routineCode] == HOOK) return 0;
	while ((measure = [enum1 nextObject])) {
		enum2 = [[measure noteList] objectEnumerator];
		while ((image = [enum2 nextObject])) {
			if (isAnyNote([image routineCode])) {						
				if (isAChord([image routineCode])) {
					cNote = [[image noteList] objectAtIndex:0];
					if (cNote == imageMatch) return noteCount;
				}
				if (image == imageMatch) return noteCount;
				if ([image hasAntescofoData]) noteCount++;
				else {
					fullDuration = [image fullDuration];
					if (fullDuration > MINDUR && ![image isMuted]) noteCount++;
				}
			}
		}
	}
	return noteCount;
}
/**************************************/
#define ANTESCOFO_NUM_STAVES 2

enum {AS_OFF, AS_MEASURE, AS_VERBOSE, AS_MEASURELABEL};

/**************************************/
- (BOOL)isNoteRest:(AntescofoType *)data
{
	if ([data asType] == AS_NOTE) return YES;
	if ([data asType] == AS_REST) return YES;
	return NO;
}
/**************************************/
- (BOOL)isFwdType:(AntescofoType *)data
{
	if ([data asType] == AS_FWD) return YES;
	if ([data asType] == AS_PFWD) return YES;
	if ([data asType] == AS_GFWD) return YES;
	if ([data asType] == AS_LFWD) return YES;
	if ([data asType] == AS_KILLFWD) return YES;
	if ([data asType] == AS_GFWDNOTE) return YES;
	return NO;
}
/**************************************/
- (void)generateTempoList
{
	int counter = 0;
	int first = 0;
	ScoreView *score = SCORE;
	int last = (int)[[score mInfoList] count];
	int j;
	for (j = first; j < last; j++) {
		perfArray[counter++] = j;
	}
	perfArray[counter] = DONE_MEASURES;
	[self addModifiedTempoFrom:0 :last-1 withDelay:0.0 :&perfArray inScore:score];
}
/**************************************/
- (void)addModifiedTempoFrom:(int)sMeasure :(int)eMeasure withDelay:(float)delay :(perfList *)perfArray inScore:(ScoreView *)score
{
    NSMutableArray *mInfoList = [SCORE mInfoList];
    int mNum = sMeasure;
    int prevMNum = sMeasure - 1;
    int i = 0;
    float bMult;
    float startTime = 0.0;
	float prevTempoMult = 1.0;
	float newTempo;
	MeasureInfo *mInfo;
	globalTempoMult = 1.0;	// assume it is always 1.0 to start....
	[measureList addObject:[NSNumber numberWithFloat:0.0]];
    while ((*perfArray)[i] != DONE_MEASURES && (*perfArray)[i] <= eMeasure) {
        mNum = (*perfArray)[i++];
		mInfo = [mInfoList objectAtIndex:mNum];
        bMult = [mInfo beatMultiplier];
		globalTempoMult = [mInfo tempoMultiplier];
		if (globalTempoMult != prevTempoMult) {
			prevTempoMult = globalTempoMult;
			newTempo = [score getTempoAt:mNum :0.0 :YES];
			[tempoList addObject:[NSNumber numberWithFloat:newTempo]];
			[timeList addObject:[NSNumber numberWithFloat:startTime]];
		}
        [self sendTempoChangesIn:mNum :prevMNum at:startTime + delay with:bMult inScore:score];
		startTime += [mInfo fullMeasureDur];
 		[measureList addObject:[NSNumber numberWithFloat:startTime]];
        prevMNum = mNum;
    }
}
/***************************/
#define TEMPO_RESOLUTION .25
#define TEMPO_INC_PER_BEAT 4
#define NO_MEASURE -1
/***************************/
/***************************/
- (void)createInterpolation:(int)interpStart :(int)mNum at:(float)time with:(float)bMult startingBeat:(float)sBeat inScore:(ScoreView *)score
{
	float maxBeats = [[[SCORE mInfoList] objectAtIndex:mNum] numBeats];
	float newTempo, bNum;
	register int i;
	newTempo = [score interpolateBetween:interpStart-1 and:interpStart with:mNum :sBeat];
	bNum = sBeat * bMult;
	[tempoList addObject:[NSNumber numberWithFloat:newTempo]];
	[timeList addObject:[NSNumber numberWithFloat:(time + bNum)]];
	for (i = (sBeat * TEMPO_INC_PER_BEAT) + 1; i < maxBeats * TEMPO_INC_PER_BEAT; i++) {
		interpStart = [score findTempoInterp:mNum :(i * TEMPO_RESOLUTION) :YES];
		if (interpStart != NO_MEASURE) {
			newTempo = [score interpolateBetween:interpStart-1 and:interpStart with:mNum :i*TEMPO_RESOLUTION];
			bNum = (i * TEMPO_RESOLUTION) * bMult;
			[tempoList addObject:[NSNumber numberWithFloat:newTempo]];
			[timeList addObject:[NSNumber numberWithFloat:(time + bNum)]];
		}
		else {
			newTempo = [score getTempoAt:mNum :i*TEMPO_RESOLUTION :YES];		
			bNum = (i * TEMPO_RESOLUTION) * bMult;
			[tempoList addObject:[NSNumber numberWithFloat:newTempo]];
			[timeList addObject:[NSNumber numberWithFloat:(time + bNum)]];
			break;
		}
	}
}
/***************************/
- (void)checkNextTempo:(int)mCounter :(float)startTime :(int)mNum :(float)bMult inScore:(ScoreView *)score
{
	float realBeat = [score getTempoBeat:mCounter] - 1.0;
	float bNum = realBeat * bMult;
	float aTempo = [score getModifiedTempoTempo:mCounter] * globalTempoMult;
	if (mCounter+1 < MAX_TEMPO_LIST3 && [score getMapType:mCounter] != 0 && realBeat != 0.0) {
		[self createInterpolation:mCounter+1 :mNum at:startTime with:bMult startingBeat:realBeat inScore:score];
	}
	else {
		if (aTempo) {
			[tempoList addObject:[NSNumber numberWithFloat:(float)aTempo]];
			[timeList addObject:[NSNumber numberWithFloat:(startTime + bNum)]];
		}
	}
}
/***************************/
- (void)checkTempoSameMeasure:(int)mNum :(int)mCounter :(float)bMult :(float)time inScore:(ScoreView *)score
{
	mCounter++;
	while (mCounter < MAX_TEMPO_LIST3 && mNum == ([score getTempoMeasure:mCounter] - 1)) {
		[self checkNextTempo:mCounter :time :mNum :bMult inScore:score];
		mCounter++;
	}		
}
/***************************/
- (void)sendTempoChangesIn:(int)mNum :(int)pNum at:(float)time with:(float)bMult inScore:(ScoreView *)score
{
	float aTempo;
	int interpStart = [score findTempoInterp:mNum :0.0 :YES];
	int mCounter = [score findTempoInMeasure:mNum :YES];
	if (interpStart != NO_MEASURE) {		
		[self createInterpolation:interpStart :mNum at:time with:bMult startingBeat:0.0 inScore:score];
		[self checkTempoSameMeasure:mNum:mCounter :bMult :time inScore:score];
	}
	else if (mCounter != NO_MEASURE) {
		[self checkNextTempo:mCounter :time :mNum :bMult inScore:score];
		mCounter++;
		while (mCounter < MAX_TEMPO_LIST3 && mNum == ([score getTempoMeasure:mCounter] - 1) && [score getMapType:mCounter-1] == 0) {
			[self checkNextTempo:mCounter :time :mNum :bMult inScore:score];
			mCounter++;
		}
	}
	else if (mNum != pNum + 1) {
		aTempo = [score getTempoAt:mNum :0.0 :YES];
		[tempoList addObject:[NSNumber numberWithFloat:aTempo]];
		[timeList addObject:[NSNumber numberWithFloat:time]];
	}
}
/**************************************/
/**************************************/
- (void)loadMacros:(int)verbose :(NSMutableString *)gString
{
	GFWDController *gfc = [CONTROLLER gfwdController];
	int dataCount = [gfc dataCount];
	NSString *name, *code;
	int i, type;
	BOOL foundMacro = NO;
	BOOL foundFunc = NO;
	for (i = 0; i < dataCount; ++i) {
		type = [gfc typeAt:i];
		if (type == FUNC_TYPE) {
			if (!foundFunc) {
                if (verbose != AS_OFF)  [self setMessage:@"\n; ----------- defined functions ----------\n\n" :gString];
				foundFunc = YES;
			}
			name = [gfc nameAt:i];
			code = [gfc codeAt:i];
			if (name && [name length] && code && [code length])
                [self setMessage:[NSString stringWithFormat:@"@FUN_DEF %@ \n{\n%@\n}\n", name, code] :gString];
		}
	}
    if (verbose != AS_OFF && foundFunc)  [self setMessage:@"\n; -------- end defined functions ---------\n\n" :gString];
	for (i = 0; i < dataCount; ++i) {
		type = [gfc typeAt:i];
		if (type == MACRO_TYPE) {
			if (!foundMacro) {
				if (verbose != AS_OFF)  [self setMessage:@"\n; ------------- defined macros ------------\n\n" :gString];
				foundMacro = YES;
			}
			name = [gfc nameAt:i];
			code = [gfc codeAt:i];
			if (name && [name length] && code && [code length])
                [self setMessage:[NSString stringWithFormat:@"@MACRO_DEF %@ \n{\n%@\n}\n", name, code] :gString];
		}
	}
	if (verbose != AS_OFF && foundMacro)  [self setMessage:@"\n; ---------- end defined macros -----------\n\n" :gString];

}
/**************************************/
- (void)addMeasureMarkers:(int *)mCounter :(float)nextBeatLocation :(int *)tCounter :(int)tempoMax :(NSMutableString *)gString
 {
	int measureMax = (int)[measureList count];

	while (*mCounter < measureMax && [[measureList objectAtIndex:*mCounter] floatValue] <= nextBeatLocation) {
		[self setMessage:[NSString stringWithFormat:@"\n; ---------- measure %d beat %.2f ---------\n\n", *mCounter + 1, 
			[[measureList objectAtIndex:*mCounter] floatValue]] :gString];
		*mCounter = *mCounter + 1;
	}
}
/**************************************/
- (void)addTempoMarkers:(int *)tCounter :(float)nextBeatLocation :(int)mCounter :(int)tempoMax :(NSMutableString *)gString
{
	BOOL includeTempo = [controller asIncludeTempo];
	while (*tCounter < tempoMax && [[timeList objectAtIndex:*tCounter] floatValue] < nextBeatLocation ) {
		if (includeTempo) {
			[self setMessage:[NSString stringWithFormat:@"BPM %f @modulate\n", [[tempoList objectAtIndex:*tCounter] floatValue]] :gString];
		}
		*tCounter = *tCounter + 1;
	}
}	
/**************************************/
// is it possible to write rationals in some cases - by looking at the duration and the tuplet information
//
#define TUPLET_TEST 9
static int tArray[TUPLET_TEST] = {1, 3, 4, 5, 7, 9, 11, 13, 15};
static int timeArray[TUPLET_TEST] = {1, 2, 3, 4, 4, 8, 8, 8, 9};
/**************************************/
static double myfmod(double value, double divider) 
{
	int newVal = (iRound)(value * 1000.0);
	int newDivider = (iRound)(divider * 1000.0);
	int inMod = newVal % newDivider;
	if (inMod == 1 || inMod == newDivider - 1) inMod = 0;
	return ((double)inMod) / 1000.0;
}
/**************************************/
static void rationalize(int *num, int *denom)
{
	*num = *num * 4.0;  // revert it to a single beat...
    long int r;
    long int a = abs(*num);
    long int b = abs(*denom);	
    if (!(a == 0) || (b == 0)){
        while (b > 0){
            r = a % b;
            a = b;
            b = r;
        }
		*num = *num / a;
		*denom = *denom / a;
        return;
    }
    return;
}
/**************************************/
- (void)calculateRestRational:(float)end :(float)start :(int *)num :(int *)denom
{
	int i, tuplet, inTimeOf;
	double tDuration;
	double dur = durRound(end - start);
	for (i = 0; i < TUPLET_TEST; ++i) {
		tuplet = tArray[i];
		inTimeOf = timeArray[i];
		tDuration = durRound(dur * (float)tuplet * (float)inTimeOf);
		if (myfmod(dur, 4.0) == 0.0) {
			*num = tDuration / 4.0;
			*denom = 1 * tuplet * inTimeOf;
			rationalize(num, denom);
			return;
		}
		else if (myfmod(tDuration, 2.0) == 0.0) {
			*num = iRound(tDuration / 2.0);
			*denom = 2 * tuplet * inTimeOf;
			rationalize(num, denom);
			return;
		}
		else if (myfmod(tDuration, 1.0) == 0.0) {
			*num = iRound(tDuration / 1.0);
			*denom = 4 * tuplet * inTimeOf;
			rationalize(num, denom);
			return;
		}
		else if (myfmod(tDuration, 0.5) == 0.0) {
			*num = iRound(tDuration / 0.5);
			*denom = 8 * tuplet * inTimeOf;
			rationalize(num, denom);
			return;
		}
		else if (myfmod(tDuration, 0.25) == 0.0) {
			*num = iRound(tDuration / 0.25);
			*denom = 16 * tuplet * inTimeOf;
			rationalize(num, denom);
			return;
		}
		else if (myfmod(tDuration, 0.125) == 0.0) {
			*num = iRound(tDuration / 0.125);
			*denom = 32 * tuplet * inTimeOf;
			rationalize(num, denom);
			return;
		}
		else if (myfmod(tDuration, 0.0625) == 0.0) {
			*num = iRound(tDuration / 0.0625);
			*denom = 64 * tuplet * inTimeOf;
			rationalize(num, denom);
			return;
		}
	}
}
/**************************************/
- (void)calculateRational:(AntescofoType *)data :(int *)num :(int *)denom
{
	float tDuration = 0.0;
	float dur = [data duration];
	int i;
	int tuplet = [data tupletValue];
	int inTimeOf = [data inTimeOf];
	if (tuplet != 1 && inTimeOf != 1) {
		tDuration = roundFour(dur * (float)tuplet / (float)inTimeOf);
		if (myfmod(tDuration, 4.0) == 0.0) {
			*num = iRound(tDuration / 4.0);
			*denom = 1 * tuplet / inTimeOf;
		}
		else if (myfmod(tDuration, 2.0) == 0.0) {
			*num = iRound(tDuration / 2.0);
			*denom = 2 * tuplet / inTimeOf;
		}
		else if (myfmod(tDuration, 1.0) == 0.0) {
			*num = iRound(tDuration / 1.0);
			*denom = 4 * tuplet / inTimeOf;
		}
		else if (myfmod(tDuration, 0.5) == 0.0) {
			*num = iRound(tDuration / 0.5);
			*denom = 8 * tuplet / inTimeOf;
		}
		else if (myfmod(tDuration, 0.25) == 0.0) {
			*num = iRound(tDuration / 0.25);
			*denom = 16 * tuplet / inTimeOf;
		}
		else if (myfmod(tDuration, 0.125) == 0.0) {
			*num = iRound(tDuration / 0.125);
			*denom = 32 * tuplet / inTimeOf;
		}
		else if (myfmod(tDuration, 0.062) == 0.0) {
			*num = iRound(tDuration / 0.062);
			*denom = 64 * tuplet / inTimeOf;
		}
		else if (myfmod(tDuration, 0.063) == 0.0) {
			*num = iRound(tDuration / 0.063);
			*denom = 64 * tuplet / inTimeOf;
		}
	} 
	if (*num == 0 && *denom == 0) {
		for (i = 0; i < TUPLET_TEST; ++i) {
			tuplet = tArray[i];
			inTimeOf = timeArray[i];
			tDuration = durRound(dur * (float)tuplet * (float)inTimeOf);
			if (myfmod(dur, 4.0) == 0.0) {
				*num = tDuration / 4.0;
				*denom = 1 * tuplet * inTimeOf;
				break;
			}
			else if (myfmod(tDuration, 2.0) == 0.0) {
				*num = iRound(tDuration / 2.0);
				*denom = 2 * tuplet * inTimeOf;
				break;
			}
			else if (myfmod(tDuration, 1.0) == 0.0) {
				*num = iRound(tDuration / 1.0);
				*denom = 4 * tuplet * inTimeOf;
				break;
			}
			else if (myfmod(tDuration, 0.5) == 0.0) {
				*num = iRound(tDuration / 0.5);
				*denom = 8 * tuplet * inTimeOf;
				break;
			}
			else if (myfmod(tDuration, 0.25) == 0.0) {
				*num = iRound(tDuration / 0.25);
				*denom = 16 * tuplet * inTimeOf;
				break;
			}
			else if (myfmod(tDuration, 0.125) == 0.0) {
				*num = iRound(tDuration / 0.125);
				*denom = 32 * tuplet * inTimeOf;
				break;
			}
			else if (myfmod(tDuration, 0.0625) == 0.0) {
				*num = iRound(tDuration / 0.0625);
				*denom = 64 * tuplet * inTimeOf;
				break;
			}
		}
	}
	if (*num && *denom) rationalize(num, denom);
}
/**************************************/
- (void)generateASFile:(NSMutableString *)gString
{
	ScoreView *score = [controller scoreView];
	AntescofoType *data;
	int i, num, denom;
	NSNumber *tempoValue, *timeValue;
	int tempoMax = 0;
	int measureMax = 0;
	int tempoCounter = 0;
	int noteCounter = 1;
	int measureCounter = 0;
	BOOL hasFerm = NO;
	float prevBeatLocation = 0.0;
	float lastEventLocation = 0.0;
	float lastGFWDLocation = 0.0;
	int gfwdCounter = 0;
	int verbose = [controller asVerbose];
	float addition = 0.0;
	int counter = 0;
	int maxCounter;
	int maxGCounter;
	int tInterval;
	float lastEventTime = 0.0;
	BOOL isFirst = YES;
	BOOL hasMT = NO;
	int lastMeasure = 0;
	float displayDur = 0.0;
	BOOL useRationals = [controller asUseRationals];
	tempoList = [[NSMutableArray alloc] initWithCapacity:2] ;
	timeList = [[NSMutableArray alloc] initWithCapacity:2];
	measureList = [[NSMutableArray alloc] initWithCapacity:2];
	
 	[self generateTempoList];
	
	if ([controller asIncludeHeader])  [self setHeader:gString];
    [self identify:[score scoreName] :gString];
	
	if ([tempoList count] < 2)
		[self setMessage:[NSString stringWithFormat:@"BPM %.2f\n", [score scoreTempo]]:gString];
	else {
		tempoMax = (int)[tempoList count];
		tempoValue = [tempoList objectAtIndex:tempoCounter];
		timeValue = [timeList objectAtIndex:tempoCounter++];
        [self setMessage:[NSString stringWithFormat:@"BPM %.2f\n", [tempoValue floatValue]] :gString];
	}
	
	measureMax = (int)[measureList count];
//	maxCounter = [asArray count];
	maxCounter = (int)[finalArray count];
	maxGCounter = (int)[gfwdArray count];

    [self loadMacros:verbose :gString];
	if (maxGCounter && [[gfwdArray objectAtIndex:0] startPos] == 0.0) {
		while (gfwdCounter < maxGCounter && [[gfwdArray objectAtIndex:gfwdCounter] startPos] == 0.0) {
			[self parseFWDMessage:[gfwdArray objectAtIndex:gfwdCounter] :verbose :lastEventLocation :lastGFWDLocation :gString];
			lastGFWDLocation = [[gfwdArray objectAtIndex:gfwdCounter] startPos];
			gfwdCounter++;
		}
	}
	for (counter = 0; counter < maxCounter; ++counter) {
		hasMT = NO;
		data = [finalArray objectAtIndex:counter];
		if (verbose != AS_OFF) {
            [self addTempoMarkers:&tempoCounter :prevBeatLocation :measureCounter :tempoMax :gString];
			[self addMeasureMarkers:&measureCounter :prevBeatLocation :&tempoCounter :tempoMax :gString];
		}				
		else {
            [self addTempoMarkers:&tempoCounter :prevBeatLocation :measureCounter :tempoMax :gString];
		}
		if (measureCounter > lastMeasure) {
			isFirst = YES;
		}
		if ([data startPos] > prevBeatLocation) {
			if ([data startPos] - prevBeatLocation <= 0.0002) {
				addition = [data startPos] - prevBeatLocation;
			}
			else {
				num = 0;
				denom = 0;
				[self calculateRestRational:[data startPos] :prevBeatLocation :&num :&denom];				
				if ([data asType] == AS_NOTE || [data asType] == AS_TRILL || [data asType] == AS_MULTI || [data asType] == AS_GRACENOTE ||[data asType] == AS_GRACECHORDSTART) {				
					while (gfwdCounter < maxGCounter && [[gfwdArray objectAtIndex:gfwdCounter] startPos] < prevBeatLocation) {
						[self parseFWDMessage:[gfwdArray objectAtIndex:gfwdCounter] :verbose :lastEventLocation :lastGFWDLocation :gString];
						lastGFWDLocation = [[gfwdArray objectAtIndex:gfwdCounter] startPos];
						gfwdCounter++;
					}
					if (num && denom && useRationals) {
                        if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"NOTE 0 %d/%d space\n", num, denom] :gString];
						else if (verbose == AS_MEASURELABEL && isFirst) {
							[self setMessage:[NSString stringWithFormat:@"NOTE 0 %d/%d Measure%d\n", num, denom, measureCounter]:gString];
							lastMeasure = measureCounter;
							isFirst = NO;
						}
						else [self setMessage:[NSString stringWithFormat:@"NOTE 0 %d/%d\n", num, denom]:gString];
					}
					else {
						if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"NOTE 0 %.4f space\n", [data startPos] - prevBeatLocation]:gString];
						else if (verbose == AS_MEASURELABEL && isFirst) {
							[self setMessage:[NSString stringWithFormat:@"NOTE 0 %.4f Measure%d\n", [data startPos] - prevBeatLocation, measureCounter]:gString];
							lastMeasure = measureCounter;
							isFirst = NO;
						}
						else [self setMessage:[NSString stringWithFormat:@"NOTE 0 %.4f\n", [data startPos] - prevBeatLocation]:gString];
					}
 // KAH ADDED THIS
                    lastEventLocation = [data startPos];
                    prevBeatLocation = [data startPos] + [data duration];
// TO HERE...
//					lastEventLocation = prevBeatLocation;

					while (gfwdCounter < maxGCounter && [[gfwdArray objectAtIndex:gfwdCounter] startPos] < [data startPos]) {
						[self addMeasureMarkers:&measureCounter :[data startPos] :&tempoCounter :tempoMax :gString];
						[self parseFWDMessage:[gfwdArray objectAtIndex:gfwdCounter] :verbose :lastEventLocation :lastGFWDLocation :gString];
						lastGFWDLocation = [[gfwdArray objectAtIndex:gfwdCounter] startPos];
						gfwdCounter++;
					}
					if (measureCounter > lastMeasure) {
						isFirst = YES;
					}					
				}
			}
		}
		if (verbose != AS_OFF) {
			[self addTempoMarkers:&tempoCounter :prevBeatLocation :measureCounter :tempoMax :gString];
			[self addMeasureMarkers:&measureCounter :prevBeatLocation :&tempoCounter :tempoMax :gString];
		}				
		else {
			[self addTempoMarkers:&tempoCounter :prevBeatLocation :measureCounter :tempoMax:gString];
		}
		if (measureCounter > lastMeasure) {
			isFirst = YES;
		}		
		hasFerm = [data hasFermata];
		if (hasFerm) [self setMessage:@"TEMPO OFF\n" :gString];
		if ([data asType] == AS_GRACENOTE || [data asType] == AS_GRACECHORDSTART || [data asType] == AS_HOOK  || [data duration]  >= 0.0002) {
             switch ([data asType])	{
				case AS_GRACENOTE:
				case AS_GRACECHORDSTART:
				case AS_NOTE:
					displayDur = ([data asType] == AS_NOTE ?  [data duration] + addition : 0.0);
					if (verbose != AS_OFF) {
						[self addTempoMarkers:&tempoCounter :[data startPos] :measureCounter :tempoMax :gString];
						[self addMeasureMarkers:&measureCounter :[data startPos] :&tempoCounter :tempoMax :gString];
					}
					else { 
						[self addTempoMarkers:&tempoCounter :[data startPos] :measureCounter :tempoMax:gString];
					}
					if (measureCounter > lastMeasure) {
						isFirst = YES;
					}				
					while (gfwdCounter < maxGCounter && [[gfwdArray objectAtIndex:gfwdCounter] startPos] < [data startPos]) {
						[self parseFWDMessage:[gfwdArray objectAtIndex:gfwdCounter] :verbose :lastEventLocation :lastGFWDLocation :gString];
						lastGFWDLocation = [[gfwdArray objectAtIndex:gfwdCounter] startPos];
						gfwdCounter++;
					}				
                    if ([data message]) [self setMessage:[NSString stringWithFormat:@"%@\n",[data message]] :gString];
					num = 0;
					denom = 0;
					[self calculateRational:data :&num :&denom];
									
					
					if ([data pitchCount] > 1) {
						[self setMessage:[NSString stringWithFormat:@"CHORD ( "]:gString];
						for (i = 0; i < [data pitchCount]; ++i) {
							[self setMessage:[NSString stringWithFormat:@"%d ", [data getPitchAt:i]]:gString];
						}
						if (num && denom && useRationals) {
							if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@") %d/%d chord%d_%.2f\n", num, denom, noteCounter++, [data startPos]]:gString];
							else if (verbose == AS_MEASURELABEL && isFirst) {
								[self setMessage:[NSString stringWithFormat:@") %d/%d Measure%d\n", num, denom, measureCounter]:gString];
								lastMeasure = measureCounter;
								isFirst = NO;
							}
							else [self setMessage:[NSString stringWithFormat:@") %d/%d\n", num, denom]:gString];
						}
						else {
							if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@") %.4f chord%d_%.2f\n", displayDur, noteCounter++, [data startPos]]:gString];
							else if (verbose == AS_MEASURELABEL && isFirst) {
								[self setMessage:[NSString stringWithFormat:@") %.4f Measure%d\n", displayDur, measureCounter]:gString];
								lastMeasure = measureCounter;
								isFirst = NO;
							}
							else [self setMessage:[NSString stringWithFormat:@") %.4f\n", displayDur]:gString];
						}
						lastEventLocation = [data startPos];
						prevBeatLocation = [data startPos] + displayDur;
					}
					else {
						if (num && denom && useRationals) {
							if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"NOTE %d %d/%d note%d_%.2f\n", [data getPitchAt:0], num, denom, noteCounter++, [data startPos]]:gString];
							else if (verbose == AS_MEASURELABEL && isFirst) {
								[self setMessage:[NSString stringWithFormat:@"NOTE %d %d/%d Measure%d\n", [data getPitchAt:0], num, denom, measureCounter]:gString];
								lastMeasure = measureCounter;
								isFirst = NO;
							}
							else [self setMessage:[NSString stringWithFormat:@"NOTE %d %d/%d\n", [data getPitchAt:0], num, denom]:gString];
						}
						else {
							if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"NOTE %d %.4f note%d_%.2f\n", [data getPitchAt:0], displayDur, noteCounter++, [data startPos]]:gString];
							else if (verbose == AS_MEASURELABEL && isFirst) {
								[self setMessage:[NSString stringWithFormat:@"NOTE %d %.4f Measure%d\n", [data getPitchAt:0], displayDur, measureCounter]:gString];
								lastMeasure = measureCounter;
								isFirst = NO;
							}
							else [self setMessage:[NSString stringWithFormat:@"NOTE %d %.4f\n", [data getPitchAt:0], displayDur]:gString];
						}
						lastEventLocation = [data startPos];
						prevBeatLocation = [data startPos] + [data duration];
					}
					break;
				case AS_REST:
					break;
				case AS_HOOK:
					[self setMessage:@"0 0.001 HOOK\n":gString];
					break;
				case AS_TRILL:
					num = 0;
					denom = 0;
					[self calculateRational:data :&num :&denom];

                    
					while (gfwdCounter < maxGCounter && [[gfwdArray objectAtIndex:gfwdCounter] startPos] < [data startPos]) {
						[self parseFWDMessage:[gfwdArray objectAtIndex:gfwdCounter] :verbose :lastEventLocation :lastGFWDLocation :gString];
						lastGFWDLocation = [[gfwdArray objectAtIndex:gfwdCounter] startPos];
						gfwdCounter++;
					}				
                    
                    
                   if ([data message]) [self setMessage:[NSString stringWithFormat:@"%@\n",[data message]]:gString];

					if ([data pitchCount] > 1) {
						if ([data getPitchAt:0] == [data getTrillAt:0]) {  // since the note and trill are the same - this is a tremolo...
							[self setMessage:[NSString stringWithFormat:@"TRILL ( ( "]:gString];
							for (i = 0; i < [data pitchCount]; ++i) {
								[self setMessage:[NSString stringWithFormat:@"%d ", [data getPitchAt:i]]:gString];  // we are going to assume that the trill value is the same as the pitch value
							}
							[self setMessage:@" ) ) ":gString];
							if (num && denom && useRationals) {
								if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"%d/%d trill_%.2f\n", num, denom, [data startPos]]:gString];
								else if (verbose == AS_MEASURELABEL && isFirst) {
									[self setMessage:[NSString stringWithFormat:@"%d/%d Measure%d\n", num, denom, measureCounter]:gString];
									lastMeasure = measureCounter;
									isFirst = NO;
								}
								else [self setMessage:[NSString stringWithFormat:@"%d/%d \n", num, denom]:gString];
							}
							else {
								if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"%.4f trill_%.2f\n", [data duration] + addition, [data startPos]]:gString];
								else if (verbose == AS_MEASURELABEL && isFirst) {
									[self setMessage:[NSString stringWithFormat:@"%.4f Measure%d\n", [data duration] + addition, measureCounter]:gString];
									lastMeasure = measureCounter;
									isFirst = NO;
								}
								else [self setMessage:[NSString stringWithFormat:@"%.4f \n", [data duration] + addition]:gString];
							}
						}
						else {  // it is a fingered tremolo between chords and or notes
							[self setMessage:[NSString stringWithFormat:@"TRILL ( ( "]:gString];
							for (i = 0; i < [data pitchCount]; ++i) {
								[self setMessage:[NSString stringWithFormat:@"%d ", [data getPitchAt:i]]:gString];
							}
							[self setMessage:@") ( ":gString];
							for (i = 0; i < [data trillCount]; ++i) {
								[self setMessage:[NSString stringWithFormat:@"%d ", [data getTrillAt:i]]:gString];
							}
							if (num && denom && useRationals) {
								if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@") ) %d/%d trill_%.2f\n", num, denom, [data startPos]]:gString];
								else if (verbose == AS_MEASURELABEL && isFirst) {
									[self setMessage:[NSString stringWithFormat:@") ) %d/%d Measure%d\n", num, denom, measureCounter]:gString];
									lastMeasure = measureCounter;
									isFirst = NO;
								}
								else [self setMessage:[NSString stringWithFormat:@") ) %d/%d \n", num, denom]:gString];
							}
							else {
								if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@") ) %.4f trill_%.2f\n", [data duration] + addition, [data startPos]]:gString];
								else if (verbose == AS_MEASURELABEL && isFirst) {
									[self setMessage:[NSString stringWithFormat:@") ) %.4f Measure%d\n", [data duration] + addition, measureCounter]:gString];
									lastMeasure = measureCounter;
									isFirst = NO;
								}
								else [self setMessage:[NSString stringWithFormat:@") ) %.4f \n", [data duration] + addition]:gString];
							}
						}
					}
					else {
						tInterval = [data trillInterval];
						if ([data getPitchAt:0] == tInterval) {
							if (num && denom && useRationals) {
								if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"TRILL ( %d ) %d/%d trill_%.2f\n", [data getPitchAt:0],  num, denom, [data startPos]]:gString];
								else if (verbose == AS_MEASURELABEL && isFirst) {
									[self setMessage:[NSString stringWithFormat:@"TRILL ( %d ) %d/%d Measure%d\n", [data getPitchAt:0], num, denom, measureCounter]:gString];
									lastMeasure = measureCounter;
									isFirst = NO;
								}
								else [self setMessage:[NSString stringWithFormat:@"TRILL ( %d ) %d/%d \n", [data getPitchAt:0], num, denom]:gString];
							}
							else {
								if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"TRILL ( %d ) %.4f trill_%.2f\n", [data getPitchAt:0],  [data duration] + addition, [data startPos]]:gString];
								else if (verbose == AS_MEASURELABEL && isFirst) {
									[self setMessage:[NSString stringWithFormat:@"TRILL ( %d ) %.4f Measure%d\n", [data getPitchAt:0], [data duration] + addition, measureCounter]:gString];
									lastMeasure = measureCounter;
									isFirst = NO;
								}
								else [self setMessage:[NSString stringWithFormat:@"TRILL ( %d ) %.4f \n", [data getPitchAt:0], [data duration] + addition]:gString];
							}
						}
						else {
							if (num && denom && useRationals) {
								if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"TRILL ( %d %d ) %d/%d trill_%.2f\n", [data getPitchAt:0],  tInterval, num, denom, [data startPos]]:gString];
								else if (verbose == AS_MEASURELABEL && isFirst) {
									[self setMessage:[NSString stringWithFormat:@"TRILL ( %d %d )  %d/%d Measure%d\n", [data getPitchAt:0],  tInterval, num, denom, measureCounter]:gString];
									lastMeasure = measureCounter;
									isFirst = NO;
								}
								else [self setMessage:[NSString stringWithFormat:@"TRILL ( %d %d ) %d/%d \n", [data getPitchAt:0], tInterval, num, denom]:gString];
							}
							else {
								if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"TRILL ( %d %d ) %.4f trill_%.2f\n", [data getPitchAt:0],  tInterval, [data duration] + addition, [data startPos]]:gString];
								else if (verbose == AS_MEASURELABEL && isFirst) {
									[self setMessage:[NSString stringWithFormat:@"TRILL ( %d %d )  %.4f Measure%d\n", [data getPitchAt:0],  tInterval, [data duration] + addition, measureCounter]:gString];
									lastMeasure = measureCounter;
									isFirst = NO;
								}
								else [self setMessage:[NSString stringWithFormat:@"TRILL ( %d %d ) %.4f \n", [data getPitchAt:0], tInterval, [data duration] + addition]:gString];
							}
						}
					}
					lastEventLocation = [data startPos];
					prevBeatLocation = [data startPos] + [data duration];
					break;
				case AS_MULTI:
					hasMT = [data multiTrill];
					num = 0;
					denom = 0;
					[self calculateRational:data :&num :&denom];
                    
                    
					while (gfwdCounter < maxGCounter && [[gfwdArray objectAtIndex:gfwdCounter] startPos] < [data startPos]) {
						[self parseFWDMessage:[gfwdArray objectAtIndex:gfwdCounter] :verbose :lastEventLocation :lastGFWDLocation :gString];
						lastGFWDLocation = [[gfwdArray objectAtIndex:gfwdCounter] startPos];
						gfwdCounter++;
					}				
                    
                    
                   if ([data message]) [self setMessage:[NSString stringWithFormat:@"%@\n",[data message]]:gString];
					if ([data pitchCount] > 1) {
						[self setMessage:[NSString stringWithFormat:@"MULTI ( ( "]:gString];
						for (i = 0; i < [data pitchCount]; ++i) {
							[self setMessage:[NSString stringWithFormat:@"%d ", [data getPitchAt:i]]:gString];
						}
						if (hasMT)[self setMessage:@" )'->( ":gString];
						else [self setMessage:@")->( ":gString];
						for (i = 0; i < [data trillCount]; ++i) {
							[self setMessage:[NSString stringWithFormat:@"%d ", [data getTrillAt:i]]:gString];
						}
						if (hasMT)[self setMessage:@")' ) ":gString];
						else [self setMessage:@") ) ":gString];
						if (num && denom && useRationals) {
							if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"%d/%d multi%d_%.2f\n", num, denom, noteCounter++, [data startPos]]:gString];
							else if (verbose == AS_MEASURELABEL && isFirst) {
								[self setMessage:[NSString stringWithFormat:@"%d/%d Measure%d\n", num, denom, measureCounter]:gString];
								lastMeasure = measureCounter;
								isFirst = NO;
							}
							else [self setMessage:[NSString stringWithFormat:@"%d/%d\n", num, denom]:gString];
						}
						else {
							if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"%.4f multi%d_%.2f\n", displayDur, noteCounter++, [data startPos]]:gString];
							else if (verbose == AS_MEASURELABEL && isFirst) {
								[self setMessage:[NSString stringWithFormat:@"%.4f Measure%d\n", displayDur, measureCounter]:gString];
								lastMeasure = measureCounter;
								isFirst = NO;
							}
							else [self setMessage:[NSString stringWithFormat:@"%.4f\n", displayDur]:gString];
						}
						lastEventLocation = [data startPos];
						prevBeatLocation = [data startPos] + displayDur;
					}
					else {
						tInterval = [data trillInterval];
						if (hasMT) [self setMessage:[NSString stringWithFormat:@"MULTI ( %d'->%d' ) ", [data getPitchAt:0],  tInterval]:gString];
						else [self setMessage:[NSString stringWithFormat:@"MULTI ( %d->%d ) ", [data getPitchAt:0],  tInterval]:gString];
						if (num && denom && useRationals) {
							if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"%d/%d multi%d_%.2f\n", num, denom, noteCounter++, [data startPos]]:gString];
							else if (verbose == AS_MEASURELABEL && isFirst) {
								[self setMessage:[NSString stringWithFormat:@"%d/%d Measure%d\n", num, denom, measureCounter]:gString];
								lastMeasure = measureCounter;
								isFirst = NO;
							}
							else [self setMessage:[NSString stringWithFormat:@"%d/%d \n", num, denom]:gString];
						}
						else {
							if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"%.4f multi%d_%.2f\n", [data duration] + addition, noteCounter++, [data startPos]]:gString];
							else if (verbose == AS_MEASURELABEL && isFirst) {
								[self setMessage:[NSString stringWithFormat:@"%.4f Measure%d\n", [data duration] + addition, measureCounter]:gString];
								lastMeasure = measureCounter;
								isFirst = NO;
							}
							else [self setMessage:[NSString stringWithFormat:@"%.4f \n", [data duration] + addition]:gString];
						}
						lastEventLocation = [data startPos];
						prevBeatLocation = [data startPos] + [data duration];
					}
					break;
				case AS_FWD:
					[self parseFWDMessage:data :verbose :lastEventLocation :lastGFWDLocation :gString];
					lastGFWDLocation = [data startPos];
					break;
				case AS_PFWD:
					[self parseFWDMessage:data :verbose :lastEventLocation :lastGFWDLocation :gString];
					lastGFWDLocation = [data startPos];
					break;
				case AS_GFWD:
					[self parseFWDMessage:data :verbose :lastEventLocation :lastGFWDLocation :gString];
					lastGFWDLocation = [data startPos];
					break;
				case AS_LFWD:
					[self parseFWDMessage:data :verbose :lastEventLocation :lastGFWDLocation :gString];
					lastGFWDLocation = [data startPos];
					break;
				case AS_KILLFWD:
					[self parseFWDMessage:data :verbose :lastEventLocation :lastGFWDLocation :gString];
					lastGFWDLocation = [data startPos];
					break;
				case AS_GFWDNOTE:
					[self parseFWDMessage:data :verbose :lastEventLocation :lastGFWDLocation :gString];
					lastGFWDLocation = [data startPos];
					break;
					
			}
			if (hasFerm) {
				[self setMessage:@"TEMPO ON\n" :gString];
				hasFerm = NO;
			}		
			[self addTempoMarkers:&tempoCounter :prevBeatLocation :measureCounter :tempoMax :gString];
			addition = 0.0;
		}
	}
	if (gfwdCounter < maxGCounter) {
		lastEventTime = [[gfwdArray objectAtIndex:maxGCounter-1] startPos];
		if (lastEventTime - prevBeatLocation > 0.0) {
			if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"NOTE 0 %.4f space\n", lastEventTime - prevBeatLocation]:gString];
			else [self setMessage:[NSString stringWithFormat:@"NOTE 0 %.4f\n", lastEventTime - prevBeatLocation]:gString];
			lastEventLocation = prevBeatLocation;
		}
		while (gfwdCounter < maxGCounter) {
			[self parseFWDMessage:[gfwdArray objectAtIndex:gfwdCounter] :verbose :lastEventLocation :lastGFWDLocation :gString];
			lastGFWDLocation = [[gfwdArray objectAtIndex:gfwdCounter] startPos];
			gfwdCounter++;
		}
	}
	[asArray removeAllObjects];
	asArray = nil;
	[finalArray removeAllObjects];
	finalArray = nil;
	[gfwdArray removeAllObjects];
	gfwdArray = nil;
	[tempoList removeAllObjects];
	[timeList removeAllObjects];
	[measureList removeAllObjects];
	[gfwdNoteArray removeAllObjects];
	gfwdNoteArray = nil;
	
}
/**************************************/
- (void)parseFWDMessage:(AntescofoType *)data :(int)verbose :(float)pinPosition :(float)lastGFWD :(NSMutableString *)gString
{
	int type = [data asType];
	NSString *code;
	float duration = 0.0;
	float loopTime = 0.0;
	NSString *newString;	
	if (lastGFWD > pinPosition) pinPosition = lastGFWD;
	float durDiff = [data startPos] - pinPosition;
	if (type == AS_FWD) {	
		if ([[data message] length] > 0) {
			if ([[data message] characterAtIndex:0] == '@') {
				if (durDiff > 0.0) {
					[self setMessage:[NSString stringWithFormat:@"%.2f %@\n", durDiff, [data message]]:gString];
				}
				else {
					[self setMessage:[NSString stringWithFormat:@"%@\n", [data message]] :gString];
				}
			}
			else  {
				if (durDiff > 0.0) {
					[self setMessage:[NSString stringWithFormat:@"GFWD %.2f event%d \n\{\n%@\n}\n", durDiff, fwdCounter++, [data message]]:gString];
				}
				else {
					[self setMessage:[NSString stringWithFormat:@"GFWD event%d \n\{\n%@\n}\n", fwdCounter++, [data message]]:gString];
				}
			}
		}
	}
	else if (type == AS_GFWD) {
		newString = [self stripGFWDName:[data message] :&duration];
		durDiff += duration;
		code = [[CONTROLLER gfwdController] findCodeWithName:newString];
		if (code) {
			if (durDiff > 0.0) {
                [self setMessage:[NSString stringWithFormat:@"GFWD %.2f %@\n{\n", durDiff, newString] :gString];
				[self setMessage:[NSString stringWithString:code] :gString];
				[self setMessage:@"\n}\n" :gString];
			}
			else {
				[self setMessage:[NSString stringWithFormat:@"GFWD %@\n{\n", newString] :gString];
				[self setMessage:[NSString stringWithString:code] :gString];
				[self setMessage:@"\n}\n" :gString];
			}
		}
	}
	else if (type == AS_LFWD) {
		code = [[CONTROLLER gfwdController] findCodeWithName:[data message]];
		newString = [self stripLFWDName:[data message] :&loopTime];
		if (code && newString && loopTime > 0.0) {
			if (durDiff > 0.0) {
				[self setMessage:[NSString stringWithFormat:@"LFWD %.2f %@ %.3f\n{\n", durDiff, newString, loopTime] :gString];
				[self setMessage:[NSString stringWithString:code] :gString];
				[self setMessage:@"\n}\n" :gString];
			}
			else {
				[self setMessage:[NSString stringWithFormat:@"LFWD %@ %.3f\n{\n", newString, loopTime] :gString];
				[self setMessage:[NSString stringWithString:code] :gString];
				[self setMessage:@"\n}\n" :gString];
			}
		}
	}
	else if (type == AS_KILLFWD) {
		newString = [self stripGFWDName:[data message] :&duration];
		durDiff += duration;
		if (durDiff > 0.0) {
			[self setMessage:[NSString stringWithFormat:@"KILLFWD %.2f %@\n", durDiff, newString] :gString];
		}
		else {
			[self setMessage:[NSString stringWithFormat:@"KILLFWD %@\n", newString] :gString];
		}
	}
	else if (type == AS_GFWDNOTE) {
		newString = [data message];
		if (durDiff > 0.0) {
			[self setMessage:[NSString stringWithFormat:@"GFWD %.2f %@ \n\{\n", durDiff, newString] :gString];
		}
		else {
			[self setMessage:[NSString stringWithFormat:@"GFWD %@ \n\{\n", newString] :gString];
		}
        [self findGFWDNotes:newString at:[data startPos] inList:gfwdNoteArray :gString];
		[self setMessage:@"\n}\n" :gString];
	}
}
/**************************************/
- (NSString *)stripLFWDName:(NSString *)inString :(float *)loop
{
	NSArray *strings = [inString componentsSeparatedByString:@"*"];
	NSString *line = [strings objectAtIndex:0];
	NSScanner *scan;
	if ([strings count] > 1) {
		scan = [NSScanner scannerWithString:[strings objectAtIndex:1]];
		[scan scanFloat:loop];
	}
	return line;
}
/**************************************/
- (NSString *)stripGFWDName:(NSString *)inString :(float *)dur
{
	NSArray *strings = [inString componentsSeparatedByString:@"\n"];
	NSString *line = [strings objectAtIndex:0];
	NSScanner *scan = [NSScanner scannerWithString:line];
	NSInteger counter = 0;
	NSInteger len = [line length];
	if (len > 0) {
		if (isANumber([line characterAtIndex:counter])) {
			[scan scanFloat:dur];
			counter = [scan scanLocation];
			counter++;
		}
	}
	return [line substringWithRange:NSMakeRange(counter, len - counter)];
}
/**************************************/
/**************************************/
- (NSString *)extractDurationFrom:(NSString *)line adding:(float)addition
{
	NSScanner *scan = [NSScanner scannerWithString:line];
	NSInteger counter = 0;
	float floatValue = 0.0;
	NSString *newString;
	NSInteger len = [line length];
	if (isANumber([line characterAtIndex:counter])) {
		[scan scanFloat:&floatValue];
		counter = [scan scanLocation];
		counter++;
		newString = [NSString stringWithFormat:@"%.2f %@", floatValue + addition, [line substringWithRange:NSMakeRange(counter, len - counter)]];
	}
	else {
		newString = [NSString stringWithFormat:@"%.2f %@", addition, line]; 
	}
	return newString;
}
/**************************************/
- (void)fixFWDOverlap:(AntescofoType *)fwdData :(AntescofoType *)noteData :(int)index
{
	int i;
	NSMutableString *buildString = [NSMutableString stringWithString:@""];
	float adjustDistance = [fwdData startPos] - [noteData startPos];
	NSArray *strings = [[fwdData message] componentsSeparatedByString:@"\n"];
	for (i = 0; i < [strings count]; ++i) {
		if (i > 0) [buildString appendString:@"\n"];
		[buildString appendString:[self extractDurationFrom:[strings objectAtIndex:i] adding:adjustDistance]];
	}
	[fwdData setMessage:buildString];
	[fwdData setStartPos:[noteData startPos]];	
	while (index < [asArray count] - 1 && [self isFwdType:[asArray objectAtIndex:index+1]]) index++;
	[asArray insertObject:fwdData atIndex:index+1];
}
/**************************************/
- (void)insertFWDData:(AntescofoType *)data
{	
	float startPos = [data startPos];
	float yPos = [data yPos];
	AntescofoType *oldData;
	int counter = 0;
	while (counter < [gfwdArray count]) {
		oldData = [gfwdArray objectAtIndex:counter];
		if (startPos > [oldData startPos] || ([oldData startPos] == startPos && yPos < [oldData yPos])) {
			counter++;
		}
		else {
			[gfwdArray insertObject:data atIndex:counter];
			return;
		}
	}
	[gfwdArray addObject:data];
}
/**************************************/
// just add all the data objects -- the only ones we want to group are the chords.... otherwise we can parse later to extract all the chords....
// we can build a new asArray from the existing array...

/**************************************/

- (void)newInsertASData:(int)type :(int)value :(float)beatPos :(float)duration :(BOOL)hasFerm :(NSString *)asMessage :(int)trill :(float)yPos :(BOOL)mt :(int)tuplet :(int)inTimeOf
{
	int index = 0;
	NSEnumerator *enum1 = [asArray objectEnumerator];
	NSEnumerator *enum2 = [asArray reverseObjectEnumerator];
	AntescofoType *oldData;
	AntescofoType *data;
	duration = durRound(duration);  
	beatPos = durRound(beatPos);	
	data = [[AntescofoType alloc] init];
	[data setASType:type];
	if (type == AS_NOTE || type == AS_TRILL || type == AS_MULTI || type == AS_GRACENOTE || type == AS_GRACECHORDSTART) [data addPitch:value];
	[data setDuration:duration];
	[data setMultiTrill:mt];
	[data setStartPos:beatPos];
	[data setHasFermata:hasFerm];
	[data setYPos:yPos];
	[data setTupletValue:tuplet];
	[data setInTimeOf:inTimeOf];
    if (asMessage)
        [data setMessage:asMessage];

	if (type == AS_TRILLADD) {	
		while ((oldData = [enum2 nextObject])) {
			if ([oldData startPos] == [data startPos] && [oldData asType] == AS_TRILL) {
				[oldData addPitch:value];
				if (trill) [oldData addTrillInterval:trill];
				return;
			}
		}
	}		
	if (type == AS_TRILLINTERVALONLY) {	
		while ((oldData = [enum2 nextObject])) {
			if ([oldData startPos] == [data startPos] && [oldData asType] == AS_TRILL) {
				[oldData addTrillInterval:trill];
				return;
			}
		}
	}		
	if (type == AS_MULTIADD) {	
		while ((oldData = [enum2 nextObject])) {
			if ([oldData startPos] == [data startPos] && [oldData asType] == AS_MULTI) {
				[oldData addPitch:value];
				[oldData addTrillInterval:trill];
				return;
			}
		}
	}	
	if (type == AS_GRACECHORDADD) {	
		while ((oldData = [enum2 nextObject])) {
			if ([oldData startPos] == [data startPos] && [oldData asType] == AS_GRACECHORDSTART) {
				[oldData addPitch:value];
				return;
			}
		}
	}	
	if (type == AS_TRILL || type == AS_MULTI) [data setTrillInterval:trill];
	if ([self isFwdType:data]) {
		[self insertFWDData:data];
		return;
	}
	while ((oldData = [enum1 nextObject])) {
		if ([oldData startPos] > [data startPos]) {
			[asArray insertObject:data atIndex:index];
			return;
		}
		index++;
	}
	[asArray addObject:data];
}
/**************************************/
enum {AS_TOPSTAFF, AS_STAFFN, AS_TOPSTAVES, AS_ALLSTAVES};
/**************************************/
- (BOOL)shouldIncludeVoice:(int)whichVoice
{
	int i;
	int voicesPerStaff = [SCORE voicesPerStaff];
	int extractionMode = [controller asExtractFrom];
	int staffN = [controller asWhichStaff] - 1;
	int stavesN = [controller asTopStaves];
	int staffID = [[SCORE topStaffOnPage:0] gStaffNum];
	NSMutableArray *staffList;
	switch (extractionMode) {
		case AS_TOPSTAFF:
			if (whichVoice >= staffID * voicesPerStaff && whichVoice < (staffID + 1) * voicesPerStaff) return YES;
			else return NO;
			break;
		case AS_STAFFN:
			if (whichVoice >= staffN * voicesPerStaff && whichVoice < (staffN + 1) * voicesPerStaff) return YES;
			else return NO;
			break;
		case AS_TOPSTAVES:
			staffList = [[SCORE findSystemFromMeasure:0] staffList];
			for (i = 0; i < stavesN; ++i) {
				if (i < [staffList count]) {
					staffID = [[staffList objectAtIndex:i] gStaffNum];
					if (whichVoice >= staffID * voicesPerStaff && whichVoice < (staffID + 1) * voicesPerStaff) return YES;				
				}
			}
			return NO;
			break;
		case AS_ALLSTAVES:
			return YES;
			break;
	}
	return NO;
}
/**************************************/
- (float)roundCheck:(float)dur :(float)beatPos
{
	return dur;
}
/**************************************/
- (void)parseScore:(ScoreView *)score :(NSMutableString *)gString
{
	NSEnumerator *enum1, *enum2, *enum3;
    NSMutableArray *aVoice;
	float fullDuration = 0.0;
	float startPitch, endPitch;
	int i, j, trans, trillInterval;
	int tuplet, inTimeOf;
    id image, measure, cNote, image2;
	float beatsFromStart = 0.0;
//	int noteCount = 1;
//	BOOL foundVoice = NO;
	BOOL hasFerm = NO;
	BOOL hasTrill = NO;
	BOOL hasTremolo = NO;
	BOOL hasGliss = NO;
	BOOL hasTremoloBeam = NO;
	float prevBeatLocation = 0.0;
	tempScore = score;
	NSMutableArray *voiceList = [score voices];
	asArray = [[NSMutableArray alloc] initWithCapacity:8];
	gfwdArray = [[NSMutableArray alloc] initWithCapacity:8];
	gfwdNoteArray = [[NSMutableArray alloc] initWithCapacity:8];
	finalArray = [[NSMutableArray alloc] initWithCapacity:8];
	
    for (i = 0; i < [voiceList count]; i++) {
		if ([score voiceContainsNotes:i]) {		
			if ([self shouldIncludeVoice:i]) {
				aVoice = [voiceList objectAtIndex:i];
				trans = [score  playbackTransAt:(i / [score voicesPerStaff])];
				enum1 = [aVoice objectEnumerator];
				while ((measure = [enum1 nextObject])) {
					enum2 = [[measure noteList] objectEnumerator];
					while ((image = [enum2 nextObject])) {
						if (isAnyGraceNote([image routineCode])){
							if (![image isMuted]) {
								if ([image routineCode] == GRACECHORD) {
									for (i = 0; i <  [[image noteList] count]; ++i) {
										cNote = [[image noteList] objectAtIndex:i];
										if (i == 0) [self newInsertASData:AS_GRACECHORDSTART :[cNote antescofoPitch] + (trans * CENTS) :prevBeatLocation :0.0 :hasFerm :[cNote antescofoData] :0 :0.0 :NO :1 :1];	
										else [self newInsertASData:AS_GRACECHORDADD :[cNote antescofoPitch] + (trans * CENTS) :prevBeatLocation :0.0 :hasFerm :[cNote antescofoData] :0 :0.0 :NO :1 :1];	
									}
								}
								else {
									[self newInsertASData:AS_GRACENOTE :[image antescofoPitch] + (trans * CENTS) :prevBeatLocation :0.0 :hasFerm :[image antescofoData] :0 :0.0 :NO :1 :1];	
								}
							}
						}
						else if (isAnyNoteOrRest([image routineCode])) {						
							beatsFromStart = durRound([EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);
							if ([image tremoloBeam] && [image startsTremoloBeam]) {
								fullDuration = durRound([image fullDuration]);
								image2 = ([[[image tremoloBeam] endNote] chord] ? [[[image tremoloBeam] endNote] chord] : [[image tremoloBeam] endNote]);
								if (isAChord([image routineCode]) || [image chord]) {
									if (isAChord([image2 routineCode])) {
										cNote = [[image noteList] objectAtIndex:0];
										tuplet = [cNote tuplet];
										inTimeOf = [cNote inTimeOf];
									//	if (tuplet == 1 && inTimeOf == 1 && [cNote tiedTo]) {
									//		tuplet = [[cNote tiedTo] tuplet];
									//		inTimeOf = [[cNote tiedTo] inTimeOf];
									//	}
										trillInterval = [[[image2 noteList] objectAtIndex:0] antescofoPitch];
										[self newInsertASData:AS_TRILL :[cNote antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :trillInterval :0.0 :NO :tuplet :inTimeOf];									
										for (i = 1; i < [[image noteList] count]; ++i) {
											[self newInsertASData:AS_TRILLADD :[cNote antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :0 :0.0 :NO :tuplet :inTimeOf];									
										}
										for (i = 1; i < [[image2 noteList] count]; ++i) {
											trillInterval = [[[image2 noteList] objectAtIndex:i] antescofoPitch];
											[self newInsertASData:AS_TRILLINTERVALONLY :0 :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :trillInterval :0.0 :NO :tuplet :inTimeOf];	// pass 0																		
										}
									}
									else {
										cNote = [[image noteList] objectAtIndex:0];
										tuplet = [cNote tuplet];
										inTimeOf = [cNote inTimeOf];
									//	if (tuplet == 1 && inTimeOf == 1 && [cNote tiedTo]) {
									//		tuplet = [[cNote tiedTo] tuplet];
									//		inTimeOf = [[cNote tiedTo] inTimeOf];
									//	}
										trillInterval = [image2 antescofoPitch];
										[self newInsertASData:AS_TRILL :[cNote antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :trillInterval :0.0 :NO :tuplet :inTimeOf];									
										for (i = 1; i < [[image noteList] count]; ++i) {
											cNote = [[image noteList] objectAtIndex:i];
											[self newInsertASData:AS_TRILLADD :[cNote antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :0 :0.0 :NO :tuplet :inTimeOf];									
										}									
									}	
								}
								else {
									tuplet = [image tuplet];
									inTimeOf = [image inTimeOf];
								//	if (tuplet == 1 && inTimeOf == 1 && [image tiedTo]) {
								//		tuplet = [[image tiedTo] tuplet];
								//		inTimeOf = [[image tiedTo] inTimeOf];
								//	}
									if (isAChord([image2 routineCode])) {
										trillInterval = [[[image2 noteList] objectAtIndex:0] antescofoPitch];
										[self newInsertASData:AS_TRILL :[image antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :trillInterval :0.0 :NO :tuplet :inTimeOf];	
										for (i = 1; i < [[image2 noteList] count]; ++i) {
											trillInterval = [[[image2 noteList] objectAtIndex:i] antescofoPitch];
											[self newInsertASData:AS_TRILLINTERVALONLY :0 :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :trillInterval :0.0 :NO :1 :1];	// pass 0								
										}									
										
									}
									else {
										trillInterval = [[[image tremoloBeam] endNote] antescofoPitch];
										[self newInsertASData:AS_TRILL :[image antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :trillInterval :0.0 :NO :[image tuplet] :[image inTimeOf]];									
									}
								}
								prevBeatLocation = durRound(beatsFromStart + fullDuration);
							}
							
							else if (isAChord([image routineCode])) {
								if ([image hasFermata] && [image fermata]) {
									if ([[image fermata] routineCode] >= FERMNORM && [[image fermata] routineCode] <= FERMEXTRA) hasFerm = YES;
									else hasFerm = NO;
								}
								enum3 = [[image noteList] objectEnumerator];
								hasGliss = NO;
								hasTremoloBeam = NO;
								hasTremolo = NO;
								while ((cNote = [enum3 nextObject])) {
									fullDuration = durRound([cNote fullDuration]);
									tuplet = [cNote tuplet];
									inTimeOf = [cNote inTimeOf];
							//		if (tuplet == 1 && inTimeOf == 1 && [cNote tiedTo]) {
							//			tuplet = [[cNote tiedTo] tuplet];
							//			inTimeOf = [[cNote tiedTo] inTimeOf];
							//		}
									if (isAnyNote([cNote routineCode]) && [cNote isGFWDNote]) {
										if ([cNote isMainGFWDNote]) {
											[self newInsertASData:AS_GFWDNOTE :0 :beatsFromStart :0.0 :NO :[[cNote getGFWDData] gfwdName] :0 :0.0 :NO :1 :1];
											[gfwdNoteArray addObject:cNote];
										}
										else {
											[gfwdNoteArray addObject:cNote];
										}
									}
									if ([cNote startsGliss] && [[cNote glissTo] keyNote] != [cNote keyNote]) {
										if (!hasGliss) {
											endPitch = (float)([[cNote glissTo] antescofoPitch] + (trans * CENTS));
											startPitch = (float) ([cNote antescofoPitch] + (trans * CENTS));
											fullDuration = [EDITOR calcDurFrom:[cNote measureNum] :[cNote beatPos] to:[[cNote glissTo] measureNum] :[[cNote glissTo] beatPos] inScore:score];
											fullDuration = durRound(fullDuration);
											if ([cNote tremolo] || [[cNote chord] tremolo]) [self newInsertASData:AS_MULTI :(int)startPitch :beatsFromStart :fullDuration :hasFerm :[cNote antescofoData] :endPitch :0.0 :YES :tuplet :inTimeOf];	
											else  [self newInsertASData:AS_MULTI :(int)startPitch :beatsFromStart :fullDuration :hasFerm :[cNote antescofoData] :endPitch :0.0 :NO :tuplet :inTimeOf];							
											prevBeatLocation = durRound(beatsFromStart + fullDuration);
											hasGliss = YES;
										}
										else {
											endPitch = (float)([[cNote glissTo] antescofoPitch] + (trans * CENTS));
											startPitch = (float) ([cNote antescofoPitch] + (trans * CENTS));
											fullDuration = [EDITOR calcDurFrom:[cNote measureNum] :[cNote beatPos] to:[[cNote glissTo] measureNum] :[[cNote glissTo] beatPos] inScore:score];
											fullDuration = durRound(fullDuration);
											[self newInsertASData:AS_MULTIADD :(int)startPitch :beatsFromStart :fullDuration :hasFerm :[cNote antescofoData] :endPitch :0.0 :NO :tuplet :inTimeOf];								
										}
									}
									else if ([cNote tremolo] || [[cNote chord] tremolo]) {
										if (!hasTremolo) {
											[self newInsertASData:AS_TRILL :[cNote antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[cNote antescofoData] :[cNote antescofoPitch] + (trans * CENTS) :0.0 :NO :tuplet :inTimeOf];	
											hasTremolo = YES;
										}
										else {
											[self newInsertASData:AS_TRILLADD :[cNote antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[cNote antescofoData] :[cNote antescofoPitch] + (trans * CENTS) :0.0 :NO :tuplet :inTimeOf];	
										}
									}
									else if (fullDuration > MINDUR && ![cNote isMuted] && ![cNote endsTie] && ![image endsTremoloBeam]) {
										[self newInsertASData:AS_NOTE :[cNote antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[cNote antescofoData] :0 :0.0 :NO :tuplet :inTimeOf];
									}
								}
								prevBeatLocation = durRound(beatsFromStart + fullDuration);
							}		
							else if (isAnyNote([image routineCode])) {
								fullDuration = durRound([image fullDuration]);
								tuplet = [image tuplet];
								inTimeOf = [image inTimeOf];
						//		if (tuplet == 1 && inTimeOf == 1 && [image tiedTo]) {
						//			tuplet = [[image tiedTo] tuplet];
						//			inTimeOf = [[image tiedTo] inTimeOf];
						//		}
								if ([image isGFWDNote]) {
									if ([image isMainGFWDNote]){
										[self newInsertASData:AS_GFWDNOTE :0 :beatsFromStart :0.0 :NO :[[image getGFWDData] gfwdName] :0 :0.0 :NO :tuplet :inTimeOf];
										[gfwdNoteArray addObject:image];
									}
									else{
										[gfwdNoteArray addObject:image];
									}
								}
								else if (fullDuration > MINDUR && ![image isMuted] && ![image endsTie] && ![image endsTremoloBeam]) {
									if ([image hasFermata] && [image fermata]) {
										if ([[image fermata] routineCode] >= FERMNORM && [[image fermata] routineCode] <= FERMEXTRA) hasFerm = YES;
										else if ([[image fermata] routineCode] == SYMBOLTRILL) hasTrill = YES;
									}
									if ([image tremolo]) hasTremolo = YES;
									else hasTremolo = NO;
									if ([image startsGliss] && [[image glissTo] keyNote] != [image keyNote]) {
										endPitch = (float)([[image glissTo] antescofoPitch] + (trans * CENTS));
										startPitch = (float) ([image antescofoPitch] + (trans * CENTS));
										fullDuration = [EDITOR calcDurFrom:[image measureNum] :[image beatPos] to:[[image glissTo] measureNum] :[[image glissTo] beatPos] inScore:score];
										fullDuration = durRound(fullDuration);
										if (hasTremolo) [self newInsertASData:AS_MULTI :(int)startPitch :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :endPitch :0.0 :YES :tuplet :inTimeOf];								
										else [self newInsertASData:AS_MULTI :(int)startPitch :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :endPitch :0.0 :NO :tuplet :inTimeOf];	
										prevBeatLocation = durRound(beatsFromStart + fullDuration);
									}
									else if (hasTremolo) {
										[self newInsertASData:AS_TRILL :[image antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :[image antescofoPitch] + (trans * CENTS) :0.0 :NO :tuplet :inTimeOf];									
										hasTremolo = NO;
									}
									else if (hasTrill) {
										trillInterval = [image calculateTrillInterval];
										[self newInsertASData:AS_TRILL :[image antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :trillInterval :0.0 :NO :tuplet :inTimeOf];									
										hasTrill = NO;
									}
									else if ([image tremoloBeam] && [image startsTremoloBeam]) {
										trillInterval = [[[image tremoloBeam] endNote] antescofoPitch];
										[self newInsertASData:AS_TRILL :[image antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :trillInterval :0.0 :NO :tuplet :inTimeOf];									
										prevBeatLocation = durRound(beatsFromStart + fullDuration);
									}
									else {
										[self newInsertASData:AS_NOTE :[image antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :0 :0.0 :NO :tuplet :inTimeOf];									
										prevBeatLocation = durRound(beatsFromStart + fullDuration);
									}
								}
							}
							else if (isAnyRest([image routineCode])) {
								if ([image hasFermata] && [image fermata]) hasFerm = YES;
									fullDuration = durRound([image noteDuration]);									
					// KAH TEMPORARILY REMOVED
					//				[self newInsertASData:AS_REST :0 :beatsFromStart :fullDuration :hasFerm :nil :0 :0.0];
					// KAH TEMPORARILY REMOVED
									prevBeatLocation = durRound(beatsFromStart + fullDuration);
							}
						}
						if (hasFerm) hasFerm = NO;	
						if ([image routineCode] == HOOK) {
							[self newInsertASData:AS_HOOK :0 :beatsFromStart :0.0 :NO :nil :0 :0.0 :NO :1 :1];									
						}
						else if ([image routineCode] == AS_FWDTEXT) {
							beatsFromStart = durRound([EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);						
							[self newInsertASData:AS_FWD :0 :beatsFromStart :0.0 :NO :[[(NWText *)image text] string] :0 :[image y1] :NO :1 :1];
							prevBeatLocation = beatsFromStart;
						}						
						else if ([image routineCode] == AS_PFWDTEXT) {
							beatsFromStart = durRound([EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);						
							[self newInsertASData:AS_PFWD :0 :beatsFromStart :0.0 :NO :[[(NWText *)image text] string] :0 :[image y1] :NO :1 :1];
							prevBeatLocation = beatsFromStart;
						}						
						else if ([image routineCode] == AS_GFWDTEXT) {
							beatsFromStart = durRound([EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);						
							[self newInsertASData:AS_GFWD :0 :beatsFromStart :0.0 :NO :[[(NWText *)image text] string] :0 :[image y1] :NO :1 :1];
							prevBeatLocation = beatsFromStart;
						}						
						else if ([image routineCode] == AS_LFWDTEXT) {
							beatsFromStart = durRound([EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);						
							[self newInsertASData:AS_LFWD :0 :beatsFromStart :0.0 :NO :[[(NWText *)image text] string] :0 :[image y1] :NO :1 :1];
							prevBeatLocation = beatsFromStart;
						}						
						else if ([image routineCode] == AS_KILLFWDTEXT) {
							beatsFromStart = durRound([EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);						
							[self newInsertASData:AS_KILLFWD :0 :beatsFromStart :0.0 :NO :[[(NWText *)image text] string] :0 :[image y1] :NO :1 :1];
							prevBeatLocation = beatsFromStart;								
						}	
						else if ([image routineCode] == IMPORT_BPF && [controller asShouldIncludeBPF] && [image shouldPlayBPF]) {
							beatsFromStart = durRound([EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);
							for (j = [image numLayers] -1 ; j >= 0; --j) {			
								[self newInsertASData:AS_FWD :0 :beatsFromStart :0.0 :NO :[image generateGFWDAtResolution:[controller asBPFBeatResolution] inLayer:j] :0 :[image y1] :NO :1 :1];
							}
							prevBeatLocation = beatsFromStart;								
						}						
						
					}
				}
			}
		}
	}
	[self buildFinalArray];
    [self generateASFile:gString];
	tempScore = nil;
}	

/**************************************/
- (void)setMessage:(NSString *)mess :(NSMutableString *)gString
{
	[gString appendString:mess];
}
/**************************************/
- (void)setHeader:(NSMutableString *)gString
{
	[gString appendFormat:@"%s", "; This is a sample score for AnteScofo - Anticipatory Score Following\n"];
	[gString appendFormat:@"%s", "; Common messages include:\n"];
	[gString appendFormat:@"%s", "; 	BPM <float> : indicating tempo in BPM\n"];
	[gString appendFormat:@"%s", ";	<float1> <float2> <string> : indicate PITCH (MIDI or MIDIcent) + BEAT DURATION + CUENAME\n"];
	[gString appendFormat:@"%s", ";		The Beat duration can be ZERO, indicating a GRACE NOTE or \"hors-temps\" events.\n"];
	[gString appendFormat:@"%s", ";		A Pitch value of ZERO indicates silence.\n"];
	[gString appendFormat:@"%s", ";	TRILL	( <float1> <float2> ... <floatN> ) <floatN+> <string>: Indicate a Trill class\n"];
	[gString appendFormat:@"%s", ";		with based notes of <float-i> in MIDIcents. A trill, in this terminology is ONE event that\n"];
	[gString appendFormat:@"%s", ";		possess several sub-events in time - but all these sub-events contribute to one global event\n"];
	[gString appendFormat:@"%s", ";		in time. <floatN+> is the duration in beats and <string> is the cue name.\n"];
	[gString appendFormat:@"%s", ";		The trill class can successfully encode multi-phonics when used with yin~ or fiddle~\n"];
	[gString appendFormat:@"%s", ";	MULTI	( <float1> <float2> ... <floatN> ) <floatN+> <string>\n"];
	[gString appendFormat:@"%s", ";		Multi class is the same as Trills except that we want access to EACH of the events indicated\n"];
	[gString appendFormat:@"%s", ";		by <float-i>s. Think of the floats (MIDIcents) between parenthesis as a table of values in\n"];
	[gString appendFormat:@"%s", ";		time.\n"];
	[gString appendFormat:@"%s", ";		The Multi class can successfully encode continuous events such as Glissandi.\n"];
	[gString appendFormat:@"%s", ";	AUDIO OFF: Turns off audio so that events will be triggered automatically using the current\n"];
	[gString appendFormat:@"%s", ";		detected TEMPO and their corresponding score beat duration. It must be turned ON afterwards.\n"];
	[gString appendFormat:@"%s", ";		AUDIO OFF/ON can successfully detect problematic repeated notes!\n"];
	[gString appendFormat:@"%s", ";		AUDIO OFF/ON can be thought of as some sort of tempo locked Q-list.\n"];
	[gString appendFormat:@"%s", ";	TEMPO ON/OFF:	Turns tempo decoding on or off for places in the score where the tempo should not\n"];
	[gString appendFormat:@"%s", ";		be updated. A typical example is a FERMATA.\n"];
	[gString appendFormat:@"%s", "; NOTE: Note the space after and before the opening and closing parenthesis for TRILL and MULTI classes.\n;\n"];
}
/**************************************/
- (void)identify:(NSString *)scoreName :(NSMutableString *)gString
{
	[gString appendFormat:@"%s%@\n", "; Transferred from NoteAbilityPro score: ", scoreName];
	
	CFLocaleRef locale = CFLocaleGetSystem();
	CFDateFormatterRef formatter = CFDateFormatterCreate(
														 kCFAllocatorDefault, locale, kCFDateFormatterLongStyle, kCFDateFormatterLongStyle);
	CFDateRef date = CFDateCreate(kCFAllocatorDefault, CFAbsoluteTimeGetCurrent());
	CFStringRef dateAsString = CFDateFormatterCreateStringWithDate(kCFAllocatorDefault,formatter, date);
	[gString appendFormat:@"%s%@\n;\n", "; Date: ", dateAsString];
	CFRelease(date);
	CFRelease(locale);
	CFRelease(formatter);
	CFRelease(dateAsString);
}	
/********************************/
- (void)findGFWDNotes:(NSString *)name at:(float)beatPos inList:(NSMutableArray *)noteList :(NSMutableString *)gString
{
	NSMutableArray *localList = [[NSMutableArray alloc] initWithCapacity:8];
	NSEnumerator *enum1 = [noteList objectEnumerator];
	NSString *str;
	GFWDData *data;
	BOOL isFirst = YES;
	int i, j;
	float startBeatPos = 0.0;
	id image, tempImage;
	while ((image = [enum1 nextObject])) {
		if (isAnyNote([image routineCode])) {
			if ([image isGFWDNote] && [[[image getGFWDData] gfwdName] isEqualToString:name] ) {
				[image setPasteOffset:[EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:[image score]]];
				[localList addObject:image];
			}
		}
	}
	if ([localList count] > 1) {
		for (i = 0; i < [localList count] - 1; ++i) {
			for (j = i; j < [localList count]; ++j) {
				if ([[localList objectAtIndex:j] pasteOffset] < [[localList objectAtIndex:i] pasteOffset]) {
					tempImage = [localList objectAtIndex:i];
					[localList replaceObjectAtIndex:i withObject:[localList objectAtIndex:j]];
					[localList replaceObjectAtIndex:j withObject:tempImage];
				}
			}
		}
	}
	enum1 = [localList objectEnumerator];
	while ((image = [enum1 nextObject])) {
		if (isFirst) {
			startBeatPos = [image pasteOffset];
			isFirst = NO;
		}
		data = [image getGFWDData];
		startBeatPos = [image pasteOffset];
		for (i = 0 ; i < gfwdDataArraySize; ++i) {
			str = [data getDataAt:i];
			if (![str isEqualToString:@""]) [self setMessage:[NSString stringWithFormat:@"%@ ", str] :gString];
		}
        [self setMessage:@"\n" :gString];
	}
	[localList removeAllObjects];
}
/***************************************/
// 1 -- copy all the non-note elements from the array to the finalArray
// 2 -- build new array elements by copying the necessary data and adding pitches...
// 3 - sort the final array...
/***************************************/
- (void)buildFinalArray
{
	float startPos = -1.0;
	float endPos = -1.0;
	NSEnumerator *enum1 = [asArray objectEnumerator];
	AntescofoType *data;
	int i;
	while ((data = [enum1 nextObject])) {
		if ([data asType] != AS_NOTE && [data asType] != AS_TRILL && [data asType] != AS_MULTI && [data asType] ) [finalArray addObject:data];
	}
	for (i = 0; i < [asArray count]; ++i)  {
		data = [asArray objectAtIndex:i];
		if ([data asType] != AS_NOTE && [data asType] != AS_TRILL && [data asType] != AS_MULTI && [data asType] ) [asArray removeObjectAtIndex:i];
	}
	if (startPos == -1.0) startPos = [self findNextMarkerAfter:startPos];	
	while (startPos != 10000.0) {
		endPos = [self findNextMarkerAfter:startPos];
		[self collectAllNotesBetween:startPos :endPos];
		startPos = endPos;
	}
	[finalArray sortUsingSelector:@selector(compareWithObject:)];
	enum1 = [finalArray objectEnumerator];
}
/***************************************/
- (float)findNextMarkerAfter:(float)sPos
{
	AntescofoType *data;
	float closest = 10000.0;
	float testPos;
	NSEnumerator *enum1 = [asArray objectEnumerator];

	while ((data = [enum1 nextObject])) {
		testPos = closeRound([data startPos]);
		if (testPos > sPos) {
			if (testPos < closest) closest = testPos;
		}
		testPos = closeRound([data endPos]);
		if (testPos > sPos) {
			if (testPos < closest) closest = testPos;
		}
	}
	return closest;
}
/***************************************/
- (void)collectAllNotesBetween:(float)start :(float)end
{
	NSEnumerator *enum1 = [asArray objectEnumerator];
	AntescofoType *data;
	float sPos, ePos;
	int i;
	AntescofoType *newData = [[AntescofoType alloc] init];
	[newData setASType:AS_NOTE];
	while ((data = [enum1 nextObject])) {
		sPos = closeRound([data startPos]);
		ePos = closeRound([data endPos]);
		if (sPos <= start && ePos >= end) {
			[newData addPitch:[data getPitchAt:0]];
			[newData setHasFermata:[data hasFermata]];
			[newData setStartPos:start];
			[newData setDuration:end - start];
			[newData setYPos:[data yPos]];
			[newData setMultiTrill:[data multiTrill]];
			if ([newData tupletValue] == 1 && [newData inTimeOf] == 1) {
				[newData setTupletValue:[data tupletValue]];
				[newData setInTimeOf:[data inTimeOf]];
			}
			if ([data message]) [newData setMessage:[data message]];
			if ([data asType] == AS_GRACENOTE) [newData setASType:AS_GRACENOTE];
			if ([data asType] == AS_GRACECHORDSTART) [newData setASType:AS_GRACECHORDSTART];
			if ([data asType] == AS_TRILL) {
				[newData setASType:AS_TRILL];
				for (i = 1; i < [data pitchCount]; ++i) [newData addPitch:[data getPitchAt:i]];
				for (i = 0; i < [data trillCount]; ++i) [newData addTrillInterval:[data getTrillAt:i]];
			}
			if ([data asType] == AS_MULTI) {
				[newData setASType:AS_MULTI];
				for (i = 1; i < [data pitchCount]; ++i) [newData addPitch:[data getPitchAt:i]];
				for (i = 0; i < [data trillCount]; ++i) [newData addTrillInterval:[data getTrillAt:i]];
			}
		}
	}
	if ([newData pitchCount]) {
		[finalArray addObject:newData];	
	}
}	
/****************************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/****************************************/
- (void)dealloc
{

}
/****************************************/
@end
