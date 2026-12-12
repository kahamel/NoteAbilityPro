/*********************************************************************/
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import "NWAll.h"
#import "AntescofoConverter.h"
#import "AntescofoType.h"
#import "GFWDController.h"
#import "GFWD.h"
#import "NWTypes.h"
#import "GFWDData.h"

#define EDITOR [controller editor]
#define SCORE [controller scoreView]
#define PREFS [controller getPreferences]

#define MINDUR 0.000011
@implementation AntescofoConverter

/***********************************************/
extern NSMutableString *gString;
extern char guidoString[];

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
    [super init];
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

enum {AS_OFF, AS_MEASURE, AS_VERBOSE};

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
	int last = [[SCORE mInfoList] count];
	int j;
	for (j = first; j < last; j++) {
		perfArray[counter++] = j;
	}
	perfArray[counter] = DONE_MEASURES;
	[self addTempoMapFrom:0 :last-1 withDelay:0.0 :&perfArray];
}
/**************************************/
- (void)addTempoMapFrom:(int)sMeasure :(int)eMeasure withDelay:(float)delay
                       :(perfList *)perfArray
{
    int mNum = sMeasure;
    int prevMNum = sMeasure - 1;
    int i = 0;
    float bMult;
    float startTime = 0.0;
    NSMutableArray *mInfoList = [SCORE mInfoList];
	[measureList addObject:[NSNumber numberWithFloat:0.0]];
    if ([controller tempoPanel] == nil)  [controller loadMaps];
    while ((*perfArray)[i] != DONE_MEASURES && (*perfArray)[i] <= eMeasure) {
        mNum = (*perfArray)[i++];
        bMult = [[mInfoList objectAtIndex:mNum] beatMultiplier];		
        [self sendTempoChangesIn:mNum :prevMNum at:startTime + delay with:bMult];
        startTime += [[mInfoList objectAtIndex:mNum] fullMeasureDur];
		[measureList addObject:[NSNumber numberWithFloat:startTime]];
        prevMNum = mNum;
    }
}
/***************************/
#define TEMPO_RESOLUTION .25
#define TEMPO_INC_PER_BEAT 4
#define NO_MEASURE -1
/***************************/
- (void)createInterpolation:(int)interpStart :(int)mNum at:(float)time with:(float)bMult
{
    float maxBeats = [[[SCORE mInfoList] objectAtIndex:mNum] numBeats];
    float newTempo, bNum;
    register int i;
    newTempo = [controller interpolateBetween:interpStart-1 and:interpStart with:mNum :0.0];
    bNum = 0.0 * bMult;
	[tempoList addObject:[NSNumber numberWithFloat:newTempo]];
	[timeList addObject:[NSNumber numberWithFloat:(time + bNum)]];
    for (i = 1; i < maxBeats * TEMPO_INC_PER_BEAT; i++) {
		interpStart = [controller findTempoInterp:mNum :(i * TEMPO_RESOLUTION) :YES];
        if (interpStart != NO_MEASURE) 
            newTempo = [controller interpolateBetween:interpStart-1 and:interpStart with:mNum :i*TEMPO_RESOLUTION];
        bNum = (i * TEMPO_RESOLUTION) * bMult;
		[tempoList addObject:[NSNumber numberWithFloat:newTempo]];
		[timeList addObject:[NSNumber numberWithFloat:(time + bNum)]];
    }
}

/***************************/
- (void)sendTempoChangesIn:(int)mNum :(int)pNum at:(float)time with:(float)bMult
{
    float tempo;
    float bNum;
    int interpStart = [controller findTempoInterp:mNum :0.0 :YES];
    int mCounter = [controller findTempoInMeasure:mNum :YES];
   if (interpStart != NO_MEASURE) {
        [self createInterpolation:interpStart :mNum at:time with:bMult];
	}
	else if (mCounter != NO_MEASURE) {
        bNum = ([controller getTempoBeat:mCounter] - 1.0) * bMult;	
        tempo = [controller getTempoTempo:mCounter];
		if (tempo) {
			[tempoList addObject:[NSNumber numberWithFloat:(float)tempo]];
			[timeList addObject:[NSNumber numberWithFloat:(time + bNum)]];
		}
        mCounter++;
        while (mCounter < MAX_TEMPO_LIST3 && mNum
               == ([controller getTempoMeasure:mCounter] - 1)) {
            bNum = ([controller getTempoBeat:mCounter] - 1.0) * bMult;
            tempo = [controller getTempoTempo:mCounter];
			[tempoList addObject:[NSNumber numberWithFloat:(float)tempo]];
			[timeList addObject:[NSNumber numberWithFloat:(time + bNum)]];
            mCounter++;
        }
    }
    else if (mNum != pNum + 1) {
        tempo = [controller getTempoAt:mNum :0.0 :YES];
		[tempoList addObject:[NSNumber numberWithFloat:tempo]];
		[timeList addObject:[NSNumber numberWithFloat:time]];
    }
}

/**************************************/
/**************************************/
// we want to make sure that all notes are placed in front of FWDS and GFWDS at the same location...

- (void)sortArray
{

	NSEnumerator *enum1 = [asArray objectEnumerator];
	AntescofoType *data, *save;
	int whichElement = 0;
	float prevLocation = -1.0;
	int counter = 0;
	while ((data = [enum1 nextObject])) {
		if ([self isFwdType:data]) {
			if (prevLocation != [data startPos]) {
				prevLocation = [data startPos];
				whichElement = counter;
			}
		}
		else if ([self isNoteRest:data] && [data startPos] == prevLocation) {
			save = [asArray objectAtIndex:whichElement];
			[asArray replaceObjectAtIndex:whichElement withObject:data];
			[asArray replaceObjectAtIndex:counter withObject:save];
		}
		counter++;
	}
	
}
/**************************************/
- (void)loadMacros:(int)verbose
{
	GFWDController *gfc = [[NSApp delegate] gfwdController];
	int dataCount = [gfc dataCount];
	NSString *name, *code;
	int i, type;
	BOOL foundMacro = NO;
	BOOL foundFunc = NO;
	for (i = 0; i < dataCount; ++i) {
		type = [gfc typeAt:i];
		if (type == FUNC_TYPE) {
			if (!foundFunc) {
				if (verbose != AS_OFF)  [self setMessage:@"\n; ----------- defined functions ----------\n\n"];
				foundFunc = YES;
			}
			name = [gfc nameAt:i];
			code = [gfc codeAt:i];
			[self setMessage:[NSString stringWithFormat:@"@FUN_DEF %@ \n{\n%@\n}\n", name, code]];			
		}
	}
	if (verbose != AS_OFF && foundFunc)  [self setMessage:@"\n; -------- end defined functions ---------\n\n"];
	for (i = 0; i < dataCount; ++i) {
		type = [gfc typeAt:i];
		if (type == MACRO_TYPE) {
			if (!foundMacro) {
				if (verbose != AS_OFF)  [self setMessage:@"\n; ------------- defined macros ------------\n\n"];
				foundMacro = YES;
			}
			name = [gfc nameAt:i];
			code = [gfc codeAt:i];
			[self setMessage:[NSString stringWithFormat:@"@MACRO_DEF %@ \n{\n%@\n}\n", name, code]];			
		}
	}
	if (verbose != AS_OFF && foundMacro)  [self setMessage:@"\n; ---------- end defined macros -----------\n\n"];

}
/**************************************/
- (void)addMeasureMarkers:(int *)mCounter :(float)nextBeatLocation :(int *)tCounter :(int)tempoMax
 {
	int measureMax = [measureList count];

	while (*mCounter < measureMax && [[measureList objectAtIndex:*mCounter] floatValue] <= nextBeatLocation) {
		[self setMessage:[NSString stringWithFormat:@"\n; ---------- measure %d beat %.2f ---------\n\n", *mCounter + 1, 
			[[measureList objectAtIndex:*mCounter] floatValue]]];
		*mCounter = *mCounter + 1;
		
		[self addTempoMarkers:tCounter :nextBeatLocation :*mCounter :tempoMax];		
	}
}
/**************************************/
- (void)addTempoMarkers:(int *)tCounter :(float)nextBeatLocation :(int)mCounter :(int)tempoMax
{
	BOOL includeTempo = [controller asIncludeTempo];
	while (*tCounter < tempoMax && [[timeList objectAtIndex:*tCounter] floatValue] <= nextBeatLocation &&
		[[timeList objectAtIndex:*tCounter] floatValue] <= [[measureList objectAtIndex:mCounter-1] floatValue]) {
		
		if (includeTempo) {
			[self setMessage:[NSString stringWithFormat:@"BPM %f @modulate\n", [[tempoList objectAtIndex:*tCounter] floatValue]]];
		}
		*tCounter = *tCounter + 1;
	}
}	
/**************************************/
- (void)generateASFile
{
	ScoreView *score = [controller scoreView];
	AntescofoType *data;
	int i;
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
//	BOOL includeTempo = [controller asIncludeTempo];
	int counter = 0;
	int maxCounter;
	int maxGCounter;
	float lastEventTime = 0.0;

	tempoList = [[[NSMutableArray allocWithZone:[self zone]] initWithCapacity:2] retain];
	timeList = [[[NSMutableArray allocWithZone:[self zone]] initWithCapacity:2] retain];
	measureList = [[[NSMutableArray allocWithZone:[self zone]] initWithCapacity:2] retain];
	
 	[self generateTempoList];
	
	if ([controller asIncludeHeader])  [self setHeader:[score scoreName]];
	
	if ([tempoList count] < 2)
		[self setMessage:[NSString stringWithFormat:@"BPM %.2f\n", [score scoreTempo]]];
	else {
		tempoMax = [tempoList count];
		tempoValue = [tempoList objectAtIndex:tempoCounter];
		timeValue = [timeList objectAtIndex:tempoCounter++];
		[self setMessage:[NSString stringWithFormat:@"BPM %.2f\n", [tempoValue floatValue]]];
	}
	
	measureMax = [measureList count];
//	maxCounter = [asArray count];
	maxCounter = [finalArray count];
	maxGCounter = [gfwdArray count];

	[self loadMacros:verbose];
	if (maxGCounter && [[gfwdArray objectAtIndex:0] startPos] == 0.0) {
		while (gfwdCounter < maxGCounter && [[gfwdArray objectAtIndex:gfwdCounter] startPos] == 0.0) {
			[self parseFWDMessage:[gfwdArray objectAtIndex:gfwdCounter] :verbose :lastEventLocation :lastGFWDLocation];
			lastGFWDLocation = [[gfwdArray objectAtIndex:gfwdCounter] startPos];
			gfwdCounter++;
		}
	}
	for (counter = 0; counter < maxCounter; ++counter) {
//		data = [asArray objectAtIndex:counter];
		data = [finalArray objectAtIndex:counter];
		
		
		if (verbose != AS_OFF) {
			[self addTempoMarkers:&tempoCounter :prevBeatLocation :measureCounter :tempoMax];
			[self addMeasureMarkers:&measureCounter :prevBeatLocation :&tempoCounter :tempoMax];
			
//			while (tempoCounter < tempoMax && [[timeList objectAtIndex:tempoCounter] floatValue] < prevBeatLocation && 
//				[[timeList objectAtIndex:tempoCounter] floatValue] < [[measureList objectAtIndex:measureCounter] floatValue]) {

//				if (includeTempo) {
//					[self setMessage:[NSString stringWithFormat:@"BPM %f @modulate\n", [[tempoList objectAtIndex:tempoCounter] floatValue]]];
//				}

//				tempoCounter++;
//			}				
//			while (measureCounter < measureMax && [[measureList objectAtIndex:measureCounter] floatValue] <= prevBeatLocation) {

//				[self setMessage:[NSString stringWithFormat:@"\n; ---------- measure %d beat %.2f ---------\n\n", measureCounter + 1, 
//								  [[measureList objectAtIndex:measureCounter] floatValue]]];
//				measureCounter++;
//				while (tempoCounter < tempoMax && [[timeList objectAtIndex:tempoCounter] floatValue] <= prevBeatLocation &&
//					   [[timeList objectAtIndex:tempoCounter] floatValue] <= [[measureList objectAtIndex:measureCounter-1] floatValue]) {

//					if (includeTempo) {
//						[self setMessage:[NSString stringWithFormat:@"BPM %f @modulate\n", [[tempoList objectAtIndex:tempoCounter] floatValue]]];
//					}
//					tempoCounter++;
//				}
//			}
		}				
		else {
			[self addTempoMarkers:&tempoCounter :prevBeatLocation :measureCounter :tempoMax];
			
//			while (tempoCounter < tempoMax && [[timeList objectAtIndex:tempoCounter] floatValue] <= prevBeatLocation) {
//				if (includeTempo) {
//					[self setMessage:[NSString stringWithFormat:@"BPM %f @modulate\n", [[tempoList objectAtIndex:tempoCounter] floatValue]]];
//				}
//				tempoCounter++;
//			}
		}
		if ([data startPos] > prevBeatLocation) {
			if ([data startPos] - prevBeatLocation <= 0.0001) {
				addition = [data startPos] - prevBeatLocation;
			}
			else {
				if ([data asType] == AS_NOTE || [data asType] == AS_TRILL) {				
					while (gfwdCounter < maxGCounter && [[gfwdArray objectAtIndex:gfwdCounter] startPos] < prevBeatLocation) {
						[self parseFWDMessage:[gfwdArray objectAtIndex:gfwdCounter] :verbose :lastEventLocation :lastGFWDLocation];
						lastGFWDLocation = [[gfwdArray objectAtIndex:gfwdCounter] startPos];
						gfwdCounter++;
					}
					if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"NOTE 0 %.4f space\n", [data startPos] - prevBeatLocation]];
					else [self setMessage:[NSString stringWithFormat:@"NOTE 0 %.4f\n", [data startPos] - prevBeatLocation]];
					lastEventLocation = prevBeatLocation;
					while (gfwdCounter < maxGCounter && [[gfwdArray objectAtIndex:gfwdCounter] startPos] < [data startPos]) {
						[self addMeasureMarkers:&measureCounter :[data startPos] :&tempoCounter :tempoMax];
						
//						while (measureCounter < measureMax && [[measureList objectAtIndex:measureCounter] floatValue] <= [data startPos]) {							
//							[self setMessage:[NSString stringWithFormat:@"\n; ---------- measure %d beat %.2f ---------\n\n", measureCounter + 1, 
//											  [[measureList objectAtIndex:measureCounter] floatValue]]];
//							measureCounter++;
//							while (tempoCounter < tempoMax && [[timeList objectAtIndex:tempoCounter] floatValue] <= lastGFWDLocation &&
//								   [[timeList objectAtIndex:tempoCounter] floatValue] <= [[measureList objectAtIndex:measureCounter-1] floatValue]) {								
//								if (includeTempo) {
//									[self setMessage:[NSString stringWithFormat:@"BPM %f @modulate\n", [[tempoList objectAtIndex:tempoCounter] floatValue]]];
//								}
//								tempoCounter++;
//							}
//						}

						[self parseFWDMessage:[gfwdArray objectAtIndex:gfwdCounter] :verbose :lastEventLocation :lastGFWDLocation];
						lastGFWDLocation = [[gfwdArray objectAtIndex:gfwdCounter] startPos];
						gfwdCounter++;
					}
				}
			}
		}
		if (verbose != AS_OFF) {
			[self addTempoMarkers:&tempoCounter :prevBeatLocation :measureCounter :tempoMax];
			[self addMeasureMarkers:&measureCounter :prevBeatLocation :&tempoCounter :tempoMax];

//			while (tempoCounter < tempoMax && [[timeList objectAtIndex:tempoCounter] floatValue] < prevBeatLocation && 
//					[[timeList objectAtIndex:tempoCounter] floatValue] < [[measureList objectAtIndex:measureCounter] floatValue]) {
//				if (includeTempo) {
//					[self setMessage:[NSString stringWithFormat:@"BPM %f @modulate\n", [[tempoList objectAtIndex:tempoCounter] floatValue]]];
//				}
//				tempoCounter++;	
//			}				
//			while (measureCounter < measureMax && [[measureList objectAtIndex:measureCounter] floatValue] <= prevBeatLocation) {
//				[self setMessage:[NSString stringWithFormat:@"\n; ---------- measure %d beat %.2f ---------\n\n", measureCounter + 1, 
//								  [[measureList objectAtIndex:measureCounter] floatValue]]];
//				measureCounter++;
//				while (tempoCounter < tempoMax && [[timeList objectAtIndex:tempoCounter] floatValue] <= prevBeatLocation &&
//					[[timeList objectAtIndex:tempoCounter] floatValue] <= [[measureList objectAtIndex:measureCounter] floatValue]) {
//					if (includeTempo) {
//						[self setMessage:[NSString stringWithFormat:@"BPM %f @modulate\n", [[tempoList objectAtIndex:tempoCounter] floatValue]]];
//					}
//					tempoCounter++;	
//				}
//			}
		}				
		else {
			[self addTempoMarkers:&tempoCounter :prevBeatLocation :measureCounter :tempoMax];

//			while (tempoCounter < tempoMax && [[timeList objectAtIndex:tempoCounter] floatValue] <= prevBeatLocation) {	
//				if (includeTempo) {
//					[self setMessage:[NSString stringWithFormat:@"BPM %f\n", [[tempoList objectAtIndex:tempoCounter] floatValue]]];
//				}
//				tempoCounter++;	
//			}

		}
		hasFerm = [data hasFermata];
		if (hasFerm) [self setMessage:@"TEMPO OFF\n"];
		switch ([data asType])	{
			case AS_NOTE:
				if (verbose != AS_OFF) {
					[self addTempoMarkers:&tempoCounter :[data startPos] :measureCounter :tempoMax];
					[self addMeasureMarkers:&measureCounter :[data startPos] :&tempoCounter :tempoMax];
				}
				else { 
					[self addTempoMarkers:&tempoCounter :[data startPos] :measureCounter :tempoMax];
				}
				while (gfwdCounter < maxGCounter && [[gfwdArray objectAtIndex:gfwdCounter] startPos] < [data startPos]) {
					[self parseFWDMessage:[gfwdArray objectAtIndex:gfwdCounter] :verbose :lastEventLocation :lastGFWDLocation];
					lastGFWDLocation = [[gfwdArray objectAtIndex:gfwdCounter] startPos];
					gfwdCounter++;
				}				
				if ([data message]) [self setMessage:[NSString stringWithFormat:@"%@\n",[data message]]];
				if ([data pitchCount] > 1) {
					[self setMessage:[NSString stringWithFormat:@"CHORD ( "]];
					for (i = 0; i < [data pitchCount]; ++i) {
						[self setMessage:[NSString stringWithFormat:@"%d ", [data getPitchAt:i]]];					
					}
					if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@") %.4f chord%d_%.2f\n", [data duration] + addition, noteCounter++, [data startPos]]];
					else [self setMessage:[NSString stringWithFormat:@") %.4f\n", [data duration]]];
					lastEventLocation = [data startPos];
					prevBeatLocation = [data startPos] + [data duration];
					}
				else {
					if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"NOTE %d %.4f note%d_%.2f\n", [data getPitchAt:0], [data duration] + addition, noteCounter++, [data startPos]]];
					else [self setMessage:[NSString stringWithFormat:@"NOTE %d %.4f\n", [data getPitchAt:0], [data duration] + addition]];
					lastEventLocation = [data startPos];
					prevBeatLocation = [data startPos] + [data duration];
				}
				break;
			case AS_REST:
				break;
			case AS_HOOK:
				[self setMessage:@"0 0.001 HOOK\n"];
				break;
			case AS_TRILL:
				while (gfwdCounter < maxGCounter && [[gfwdArray objectAtIndex:gfwdCounter] startPos] < [data startPos]) {
					[self parseFWDMessage:[gfwdArray objectAtIndex:gfwdCounter] :verbose :lastEventLocation :lastGFWDLocation];
					lastGFWDLocation = [[gfwdArray objectAtIndex:gfwdCounter] startPos];
					gfwdCounter++;
				}				
				if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"TRILL ( %d %d ) %.4f trill_%.2f\n", [data getPitchAt:0],  [data trillInterval], [data duration] + addition, [data startPos]]];
				else [self setMessage:[NSString stringWithFormat:@"TRILL ( %d %d ) %.4f \n", [data getPitchAt:0], [data getPitchAt:0], [data duration] + addition]];
				lastEventLocation = [data startPos];
				prevBeatLocation = [data startPos] + [data duration];
				break;
			case AS_FWD:
				[self parseFWDMessage:data :verbose :lastEventLocation :lastGFWDLocation];
				lastGFWDLocation = [data startPos];
				break;
			case AS_PFWD:
				[self parseFWDMessage:data :verbose :lastEventLocation :lastGFWDLocation];
				lastGFWDLocation = [data startPos];
				break;
			case AS_GFWD:
				[self parseFWDMessage:data :verbose :lastEventLocation :lastGFWDLocation];
				lastGFWDLocation = [data startPos];
				break;
			case AS_LFWD:
				[self parseFWDMessage:data :verbose :lastEventLocation :lastGFWDLocation];
				lastGFWDLocation = [data startPos];
				break;
			case AS_KILLFWD:
				[self parseFWDMessage:data :verbose :lastEventLocation :lastGFWDLocation];
				lastGFWDLocation = [data startPos];
				break;
			case AS_GFWDNOTE:
				[self parseFWDMessage:data :verbose :lastEventLocation :lastGFWDLocation];
				lastGFWDLocation = [data startPos];
				break;
				
		}
		if (hasFerm) {
			[self setMessage:@"TEMPO ON\n"];
			hasFerm = NO;
		}
		
		[self addTempoMarkers:&tempoCounter :prevBeatLocation :measureCounter :tempoMax ];

//		while (tempoCounter < tempoMax && [[timeList objectAtIndex:tempoCounter] floatValue] <= prevBeatLocation) {
//			if (includeTempo) {
//				[self setMessage:[NSString stringWithFormat:@"BPM %.2f @modulate\n", [[tempoList objectAtIndex:tempoCounter] floatValue]]];
//			}
//			tempoCounter++;	
//		}				
		addition = 0.0;
	}
	if (gfwdCounter < maxGCounter) {
		lastEventTime = [[gfwdArray objectAtIndex:maxGCounter-1] startPos];
		if (lastEventTime - prevBeatLocation > 0.0) {
			if (verbose == AS_VERBOSE) [self setMessage:[NSString stringWithFormat:@"NOTE 0 %.4f space\n", lastEventTime - prevBeatLocation]];
			else [self setMessage:[NSString stringWithFormat:@"NOTE 0 %.4f\n", lastEventTime - prevBeatLocation]];
			
//	rests are still supposed to be event locations...
				lastEventLocation = prevBeatLocation;

		}
		while (gfwdCounter < maxGCounter) {
			[self parseFWDMessage:[gfwdArray objectAtIndex:gfwdCounter] :verbose :lastEventLocation :lastGFWDLocation];
			lastGFWDLocation = [[gfwdArray objectAtIndex:gfwdCounter] startPos];
			gfwdCounter++;
		}
	}
	[asArray removeAllObjects];
	[asArray release];
	asArray = nil;
	
	[finalArray removeAllObjects];
	[finalArray release];
	finalArray = nil;
	
	[gfwdArray removeAllObjects];
	[gfwdArray release];
	gfwdArray = nil;
	[tempoList removeAllObjects];
	[timeList removeAllObjects];
	[measureList removeAllObjects];
	[tempoList release];
	[timeList release];
	[measureList release];
	[gfwdNoteArray removeAllObjects];
	[gfwdNoteArray release];
	gfwdNoteArray = nil;
	
}
/**************************************/
- (void)parseFWDMessage:(AntescofoType *)data :(int)verbose :(float)pinPosition :(float)lastGFWD
{
	int type = [data asType];
	NSString *code;
	float duration = 0.0;
	float loopTime = 0.0;
	NSString *newString;	
	if (lastGFWD > pinPosition) pinPosition = lastGFWD;
	float durDiff = [data startPos] - pinPosition;
	if (type == AS_FWD) {	
		if ([[data message] characterAtIndex:0] == '@') {
			if (durDiff > 0.0) {
				[self setMessage:[NSString stringWithFormat:@"%.2f %@\n", durDiff, [data message]]];
			}
			else {
				[self setMessage:[NSString stringWithFormat:@"%@\n", [data message]]];
			}		
		}
		else {
			if (durDiff > 0.0) {
				[self setMessage:[NSString stringWithFormat:@"GFWD %.2f event%d \n\{\n%@\n}\n", durDiff, fwdCounter++, [data message]]];
			}
			else {
				[self setMessage:[NSString stringWithFormat:@"GFWD event%d \n\{\n%@\n}\n", fwdCounter++, [data message]]];
			}
		}
	}
	else if (type == AS_GFWD) {
		newString = [self stripGFWDName:[data message] :&duration];
		durDiff += duration;
		code = [[[NSApp delegate] gfwdController] findCodeWithName:newString];
		if (code) {
			if (durDiff > 0.0) {
				[self setMessage:[NSString stringWithFormat:@"GFWD %.2f %@\n{\n", durDiff, newString]];
				[self setMessage:[NSString stringWithString:code]];
				[self setMessage:@"\n}\n"];
			}
			else {
				[self setMessage:[NSString stringWithFormat:@"GFWD %@\n{\n", newString]];
				[self setMessage:[NSString stringWithString:code]];
				[self setMessage:@"\n}\n"];
			}
		}
	}
	else if (type == AS_LFWD) {
		code = [[[NSApp delegate] gfwdController] findCodeWithName:[data message]];
		newString = [self stripLFWDName:[data message] :&loopTime];
		if (code && newString && loopTime > 0.0) {
			if (durDiff > 0.0) {
				[self setMessage:[NSString stringWithFormat:@"LFWD %.2f %@ %.3f\n{\n", durDiff, newString, loopTime]];
				[self setMessage:[NSString stringWithString:code]];
				[self setMessage:@"\n}\n"];
			}
			else {
				[self setMessage:[NSString stringWithFormat:@"LFWD %@ %.3f\n{\n", newString, loopTime]];
				[self setMessage:[NSString stringWithString:code]];
				[self setMessage:@"\n}\n"];
			}
		}
	}
	else if (type == AS_KILLFWD) {
		newString = [self stripGFWDName:[data message] :&duration];
		durDiff += duration;
		if (durDiff > 0.0) {
			[self setMessage:[NSString stringWithFormat:@"KILLFWD %.2f %@\n", durDiff, newString]];
		}
		else {
			[self setMessage:[NSString stringWithFormat:@"KILLFWD %@\n", newString]];
		}
	}
	else if (type == AS_GFWDNOTE) {
		newString = [data message];
		if (durDiff > 0.0) {
			[self setMessage:[NSString stringWithFormat:@"GFWD %.2f %@ \n\{\n", durDiff, newString]];
		}
		else {
			[self setMessage:[NSString stringWithFormat:@"GFWD %@ \n\{\n", newString]];
		}
		[self findGFWDNotes:newString at:[data startPos] inList:gfwdNoteArray];
		[self setMessage:[NSString stringWithString:@"\n}\n"]];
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
	int counter = 0;
	int len = [line length];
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
/**************************************/
// return YES if the adjustment has been made
- (BOOL)checkChordDouble:(AntescofoType *)newData
{
	NSEnumerator *enum1 = [asArray objectEnumerator];
	AntescofoType *data;
	float endPos = [newData startPos] + [newData duration];
	while ((data = [enum1 nextObject]) && [data startPos] < endPos) {
		if ([data startPos] == [newData startPos] && [data duration] == [newData duration])  {// CHORD WITH EQUAL DURS
			if (([data asType] == AS_REST) && ([newData asType] == AS_REST)) {
				return YES;
			}
			if (([data asType] == AS_REST) && ([newData asType] == AS_NOTE)) {
				[asArray replaceObjectAtIndex:[asArray indexOfObject:data] withObject:newData];
				return YES;
			}
			if (([data asType] == AS_NOTE) && ([newData asType] == AS_REST)) 
				 return YES;
			if (([data asType] == AS_NOTE) && ([newData asType] == AS_NOTE)) {
				[data addPitch:[newData getPitchAt:0]];
				if ([newData message] && ![data message]) {
					[data setMessage:[newData message]];
				}
				return YES;
			}
		}
	}
	return NO;
}
/**************************************/

- (void)addPitchToExistingData:(AntescofoType *)newData
{
	NSEnumerator *enum1 = [asArray objectEnumerator];
	AntescofoType *data;
	float lastEndPos = 0.0;
	float durRemaining = [newData duration];
	while ((data = [enum1 nextObject])) {
		if ([data startPos] >= [newData startPos]) {
			if ([data endPos] <= [newData endPos]) {
				if (lastEndPos > MINDUR && lastEndPos < [data startPos]) {
					[self insertASData:AS_NOTE :[newData getPitchAt:0] :lastEndPos :[data startPos] - lastEndPos :NO :nil :0 :0.0];				
					lastEndPos = [data startPos];
					durRemaining -= [data startPos] - lastEndPos;				
				}
			 	if ([data asType] == AS_NOTE) {
					[data addPitch:[newData getPitchAt:0]];					
					if ([newData message] && ![data message]) {
						[data setMessage:[newData message]];
					}					
					durRemaining -= [data duration];
					lastEndPos = [data endPos];
				}
				else if ([data asType] == AS_REST) {
					[data setASType:AS_NOTE];
					[data addPitch:[newData getPitchAt:0]];
					if ([newData message] && ![data message]) {
						[data setMessage:[newData message]];
					}					
					durRemaining -= [data duration];
					lastEndPos = [data endPos];				
				}
			}
		}
	}
	if (durRemaining > MINDUR) {
		if (lastEndPos == 0.0) {
			[self insertASData:AS_NOTE :[newData getPitchAt:0] :[newData startPos] :durRemaining :NO :nil :0 :0.0];
		}
		else {
			[self insertASData:AS_NOTE :[newData getPitchAt:0] :lastEndPos :durRemaining :NO :nil :0 :0.0];
		}

	}	
}
/**************************************/
// new notes starts after another note is still sounding
- (void)checkOverlapPost:(AntescofoType *)oldData :(AntescofoType *)newData :(int)index
{
	float diff, endPos;
	AntescofoType *copy, *copy2;
    if ([oldData endPos] - [newData startPos] < MINDUR) {
		[oldData setDuration:[oldData duration] - ([oldData endPos] - [newData startPos])];
		[asArray insertObject:newData atIndex:index+1];
	}
	else {
		if ([oldData endPos] == [newData endPos]) {
			if ([oldData asType] == AS_NOTE && [newData asType] == AS_REST) return;
			diff = [oldData duration] - [newData duration];
			copy = [oldData copy];
			[oldData setDuration:[newData startPos] - [oldData startPos]];	
			[copy pushLater:diff];
			[copy addPitch:[newData getPitchAt:0]];			
			[asArray insertObject:copy atIndex:index+1];
			return;		
		}
		else if ([oldData endPos] > [newData endPos]) {
			if ([oldData asType] == AS_NOTE && [newData asType] == AS_REST) return;
			else if ([newData asType] == AS_NOTE) {
				diff = [newData startPos] - [oldData startPos];
				copy = [oldData copy];
				copy2 = [oldData copy];
				[oldData setDuration:diff];
				if (diff > MINDUR) [copy pushLater:diff];
				[copy setDuration:[newData duration]];
				[copy addPitch:[newData getPitchAt:0]];			
				[asArray insertObject:copy atIndex:index+1];
				diff = [copy endPos] - [oldData startPos];
				if (diff > MINDUR) {
					if ([copy2 duration] - diff > MINDUR) {
						[copy2 pushLater:diff];
						[asArray insertObject:copy2 atIndex:index+2];
					}
				}
				if ([oldData duration] < MINDUR) {
					[asArray removeObject:oldData];
				}
				return;	
			}
			else if ([self isFwdType:newData]) {
				if ([oldData asType] == AS_NOTE) {
					[asArray insertObject:newData atIndex:index+1];					
					return;
				}
				else if ([oldData asType] == AS_REST) {
					[oldData setDuration:[newData startPos] - [oldData startPos]];
					[asArray insertObject:newData atIndex:index+1];
					return;				
				}
			}
		}
		else if ([oldData endPos] < [newData endPos]) {
			if ([newData asType] == AS_REST) {
				diff = [oldData endPos] - [newData startPos];
				if (diff > MINDUR) {
					[newData pushLater:diff];
					[self insertASData:AS_REST :0 :[newData startPos] :[newData duration] :NO :nil :0 :0.0];
				}
				return;
			}
			else if ([newData asType] == AS_NOTE) {
				endPos = [oldData endPos];
				diff = [newData startPos] - [oldData startPos];	
				copy = [oldData copy];
				[oldData setDuration:diff];
				[copy pushLater:diff];
				if ([copy duration] > MINDUR) {
					[copy addPitch:[newData getPitchAt:0]];	
					[asArray insertObject:copy atIndex:index+1];
				}
				if ([oldData duration] < MINDUR) {
					[asArray removeObject:oldData];
				}
				diff = [newData endPos] - endPos;
				if (diff > MINDUR) {
					[self insertASData:AS_NOTE :[newData getPitchAt:0] :endPos :diff :NO :nil :0 :0.0];
				}
				return;		
			}
		}
	}
}
/**************************************/
- (NSString *)extractDurationFrom:(NSString *)line adding:(float)addition
{
	NSScanner *scan = [NSScanner scannerWithString:line];
	int counter = 0;
	float floatValue = 0.0;
	NSString *newString;
	int len = [line length];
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
// new note starts before but overlaps next notes
- (void)checkOverlapPre:(AntescofoType *)oldData :(AntescofoType *)newData :(int)index
{
	AntescofoType *copy;
	float diff, endPos;
	
	if ([oldData endPos] == [newData endPos]  || fabs ([oldData endPos] - [newData endPos] < MINDUR)) {
		if ([newData asType] == AS_REST) {
			diff = [oldData startPos] - [newData startPos];
			[newData setDuration:[oldData startPos] - [newData startPos]];
			if ([newData duration] > MINDUR) [asArray insertObject:newData atIndex:index]; 
			return;
		}
		else if ([newData asType] == AS_NOTE) {
			endPos = [newData endPos];
			diff = [oldData startPos] - [newData startPos];
			copy = [newData copy];
			if (diff > MINDUR) {
				[newData setDuration:diff];
				[asArray insertObject:newData atIndex:index]; // SHORTEN NOTE
				[copy pushLater:diff];
				[self addPitchToExistingData:copy];	
			}
			return;		
		}
	}
	else if ([oldData endPos] < [newData endPos]) {
		if ([newData asType] == AS_REST) {
			diff = [oldData startPos] - [newData startPos];
			if (diff > MINDUR) {
				[newData setDuration:diff];
				[asArray insertObject:newData atIndex:index];
			}
			return;			
		}
		else if ([newData asType] == AS_NOTE) {
			endPos = [newData endPos];
			diff = [oldData startPos] - [newData startPos];
			if (diff > MINDUR) {
				copy = [newData copy];
				[newData setDuration:diff];
				[asArray insertObject:newData atIndex:index];
				[copy pushLater:diff];
				[self addPitchToExistingData:copy];	
			}
			return;		
		}
	}
	else {
		if ([newData asType] == AS_REST) {
			diff = [oldData startPos] - [newData startPos];
			if (diff > MINDUR) {
				[newData setDuration:[oldData startPos] - [newData startPos]];
				[asArray insertObject:newData atIndex:index];
			}
			return;			
		}
		else if ([newData asType] == AS_NOTE) {
			endPos = [newData endPos];
			diff = [oldData startPos] - [newData startPos];
			if (diff > MINDUR) {
				copy = [newData copy];
				[newData setDuration:diff];
				[asArray insertObject:newData atIndex:index];
				[copy pushLater:diff];
				[self addPitchToExistingData:copy];	
			}
			return;	
		}
	}
}
/**************************************/
- (void)placeLastAtLocation:(AntescofoType *)data
{
	int counter = [asArray count] - 1;
	float startPos = [data startPos];
	while (counter >= 0) {
		if ([[asArray objectAtIndex:counter] startPos] < startPos) {
			[asArray insertObject:data atIndex:counter+1];
			return;
		}
		counter--;
	}
	[asArray insertObject:data atIndex:0];
}
/**************************************/
- (void)checkDoubleStartPos:(AntescofoType *)oldData :(AntescofoType *)newData :(int)index
{
	AntescofoType *copy;
	float dur, diff;
	if ([self isFwdType:newData]) {
		[self placeLastAtLocation:newData];
		return;
	}
	if ([oldData endPos] > [newData endPos]) {
		if ([newData asType] == AS_REST) return; 
		if (([oldData asType] == AS_REST) && ([newData asType] == AS_NOTE)) {
			[oldData pushLater:[newData duration]];
			[asArray insertObject:newData atIndex:index];
			return;
		}
		if (([oldData asType] == AS_NOTE) && ([newData asType] == AS_NOTE)) {
			copy = [oldData copy];
			[copy pushLater:[newData duration]];			
			[asArray insertObject:copy atIndex:index+1];
			[oldData addPitch:[newData getPitchAt:0]];
			[oldData setDuration:[newData duration]];
			return;
		}
	}
	else if ([oldData endPos] < [newData endPos]) {
		if ([newData asType] == AS_REST) {
			diff = [newData duration] - [oldData duration];
			[newData setStartPos:[oldData endPos]];
			[newData setDuration:diff];
			[self insertASData:AS_REST :0 :[newData startPos] :diff :NO :nil :0 :0.0];			
			return;
		}
		else if ([newData asType] == AS_NOTE) {
			if ([oldData asType] == AS_REST) {
				dur = [oldData duration];
				diff = [newData duration] - dur;
				copy = [newData copy];
				[copy pushLater:dur];
				[copy setDuration:diff];
				[newData setDuration:dur];
				[asArray replaceObjectAtIndex:[asArray indexOfObject:oldData] withObject:newData];
				[self addPitchToExistingData:copy];
			}
			else {
				dur = [oldData duration];
				diff = [newData duration] - dur;
				[oldData addPitch:[newData getPitchAt:0]];
				copy = [newData copy];
				[copy pushLater:dur];
				[copy setDuration:diff];
				[self addPitchToExistingData:copy];
							
			}
		}
	}
	else if ([oldData endPos] == [newData endPos]) {
		[asArray insertObject:newData atIndex:index+1];
	}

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
- (void)newInsertASData:(int)type :(int)value :(float)beatPos :(float)duration :(BOOL)hasFerm :(NSString *)asMessage :(int)trill :(float)yPos
{
	int index = 0;
	NSEnumerator *enum1 = [asArray objectEnumerator];
	AntescofoType *oldData;
	AntescofoType *data;
	duration = durRound(duration);  // round it now...
	beatPos = durRound(beatPos);	// round it now...
	data = [[AntescofoType allocWithZone:[self zone]] init];
	[data setASType:type];
	if (type == AS_NOTE || type == AS_TRILL) [data addPitch:value];
	[data setDuration:duration];
	[data setStartPos:beatPos];
	[data setHasFermata:hasFerm];
	[data setYPos:yPos];
	
	if (type == AS_TRILL) [data setTrillInterval:trill];
	if (asMessage) [data setMessage:asMessage];  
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
- (void)insertASData:(int)type :(int)value :(float)beatPos :(float)duration :(BOOL)hasFerm :(NSString *)asMessage :(int)trill :(float)yPos
{
	BOOL result = NO;
	int index = 0;

	NSEnumerator *enum1 = [asArray objectEnumerator];

	AntescofoType *oldData;
	AntescofoType *data;
	if (duration <= MINDUR) {
//		NSLog(@"minimum duration error...");
	}
	else {
		data = [[AntescofoType allocWithZone:[self zone]] init];
		[data setASType:type];
		if (type == AS_NOTE || type == AS_TRILL) [data addPitch:value];
		[data setDuration:duration];
		[data setStartPos:beatPos];
		[data setHasFermata:hasFerm];
		[data setYPos:yPos];
		
		if (type == AS_TRILL) [data setTrillInterval:trill];
		if (asMessage) { 
			[data setMessage:asMessage];  
		}
		if ([self isFwdType:data]) {
			[self insertFWDData:data];
			return;
		}
		result = [self checkChordDouble:data];
		if (!result) {
			while ((oldData = [enum1 nextObject])) {
				if ([self isNoteRest:oldData] && [self isNoteRest:data] || [self isNoteRest:oldData] && [self isFwdType:data]) {
					if ([oldData startPos] == [data startPos]) {
						[self checkDoubleStartPos:oldData :data :index];
						return;
					}
					else if ([oldData startPos] < [data startPos] && [oldData endPos] > [data startPos]) {
						[self checkOverlapPost:oldData :data :index];
						return;
					}
					else if ([oldData startPos] > [data startPos] && [oldData startPos] < [data endPos]) {
						[self checkOverlapPre:oldData :data :index];
						return;
					}
					if ([oldData startPos] > [data startPos]) {
						[asArray insertObject:data atIndex:index];
						return;
					}
				}
				if ([oldData startPos] > [data startPos]) {
					[asArray insertObject:data atIndex:index];
					return;		
				}
				index++;
			}
			[asArray addObject:data];
		}
	}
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
- (void)parseScore:(ScoreView *)score
{
	NSEnumerator *enum1, *enum2, *enum3;
    NSMutableArray *aVoice;
	float fullDuration = 0.0;
	float glissInterval, startPitch, endPitch;
	int i, j, trans, trillInterval;
    id image, measure, cNote;
	float beatsFromStart = 0.0;
//	int noteCount = 1;
//	BOOL foundVoice = NO;
	BOOL hasFerm = NO;
	BOOL hasTrill = NO;
	float prevBeatLocation = 0.0;
	tempScore = score;
	NSMutableArray *voiceList = [score voices];
	asArray = [[[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8] retain];
	gfwdArray = [[[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8] retain];
	gfwdNoteArray = [[[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8] retain];
	finalArray = [[[NSMutableArray allocWithZone:[self zone]] initWithCapacity:8] retain];
	
//	[self setHeader:[score scoreName]];
    for (i = 0; i < [voiceList count]; i++) {
		if ([score voiceContainsNotes:i]) {		
			if ([self shouldIncludeVoice:i]) {
				aVoice = [voiceList objectAtIndex:i];
				trans = [[score controller] playbackTransAt:(i / [score voicesPerStaff])];
				enum1 = [aVoice objectEnumerator];
				while ((measure = [enum1 nextObject])) {
					enum2 = [[measure noteList] objectEnumerator];
					while ((image = [enum2 nextObject])) {
						if (isAnyNoteOrRest([image routineCode])) {						
							beatsFromStart = durRound([EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);	
							if (isAChord([image routineCode])) {
								if ([image hasFermata] && [image fermata]) {
									if ([[image fermata] routineCode] >= FERMNORM && [[image fermata] routineCode] <= FERMEXTRA) hasFerm = YES;
								}
								enum3 = [[image noteList] objectEnumerator];
								while ((cNote = [enum3 nextObject])) {
									fullDuration = durRound([cNote fullDuration]);
									if (isAnyNote([cNote routineCode]) && [cNote isGFWDNote]) {
										if ([cNote isMainGFWDNote]) {
											[self newInsertASData:AS_GFWDNOTE :0 :beatsFromStart :0.0 :NO :[[cNote getGFWDData] gfwdName] :0 :0.0];
											[gfwdNoteArray addObject:cNote];
										}
										else {
											[gfwdNoteArray addObject:cNote];
										}
									}
									else if (fullDuration > MINDUR && ![cNote isMuted] && ![cNote endsTie]) {
										[self newInsertASData:AS_NOTE :[cNote antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[cNote antescofoData] :0 :0.0];
									}
								}
								prevBeatLocation = durRound(beatsFromStart + fullDuration);
							}		
							else if (isAnyNote([image routineCode])) {
								fullDuration = durRound([image fullDuration]);
								if ([image isGFWDNote]) {
									if ([image isMainGFWDNote]){
										[self newInsertASData:AS_GFWDNOTE :0 :beatsFromStart :0.0 :NO :[[image getGFWDData] gfwdName] :0 :0.0];
										[gfwdNoteArray addObject:image];
									}
									else{
										[gfwdNoteArray addObject:image];
									}
								}
								else if (fullDuration > MINDUR && ![image isMuted] && ![image endsTie]) {
									if ([image hasFermata] && [image fermata]) {
										if ([[image fermata] routineCode] >= FERMNORM && [[image fermata] routineCode] <= FERMEXTRA) hasFerm = YES;
										else if ([[image fermata] routineCode] == SYMBOLTRILL) hasTrill = YES;
									}
									if (hasTrill) {
										trillInterval = [image calculateTrillInterval];
										[self newInsertASData:AS_TRILL :[image antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :trillInterval :0.0];									
										hasTrill = NO;
									}
									else if ([image startsGliss] && [[image glissTo] keyNote] != [image keyNote]) {
										endPitch = (float)([[image glissTo] antescofoPitch] + (trans * CENTS));
										startPitch = (float) ([image antescofoPitch] + (trans * CENTS));
										glissInterval = (endPitch - startPitch) / 2.0;
										fullDuration = [EDITOR calcDurFrom:[image measureNum] :[image beatPos] to:[[image glissTo] measureNum] :[[image glissTo] beatPos] inScore:score];
										fullDuration = durRound(fullDuration);
										[self newInsertASData:AS_NOTE :(int)startPitch :beatsFromStart :(fullDuration/2.0) :hasFerm :[image antescofoData] :0 :0.0];									
										[self newInsertASData:AS_NOTE :(int)(startPitch + glissInterval) :beatsFromStart + (fullDuration /2.0) :(fullDuration/2.0) :hasFerm :[image antescofoData] :0 :0.0];									
										prevBeatLocation = durRound(beatsFromStart + fullDuration);
									}
									else {
										[self newInsertASData:AS_NOTE :[image antescofoPitch] + (trans * CENTS) :beatsFromStart :fullDuration :hasFerm :[image antescofoData] :0 :0.0];									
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
							[self newInsertASData:AS_HOOK :0 :beatsFromStart :0.0 :NO :nil :0 :0.0];									
						}
						else if ([image routineCode] == AS_FWDTEXT) {
							beatsFromStart = durRound([EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);						
							[self newInsertASData:AS_FWD :0 :beatsFromStart :0.0 :NO :[[image text] string] :0 :[image y1]];
							prevBeatLocation = beatsFromStart;								
						}						
						else if ([image routineCode] == AS_PFWDTEXT) {
							beatsFromStart = durRound([EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);						
							[self newInsertASData:AS_PFWD :0 :beatsFromStart :0.0 :NO :[[image text] string] :0 :[image y1]];
							prevBeatLocation = beatsFromStart;								
						}						
						else if ([image routineCode] == AS_GFWDTEXT) {
							beatsFromStart = durRound([EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);						
							[self newInsertASData:AS_GFWD :0 :beatsFromStart :0.0 :NO :[[image text] string] :0 :[image y1]];
							prevBeatLocation = beatsFromStart;								
						}						
						else if ([image routineCode] == AS_LFWDTEXT) {
							beatsFromStart = durRound([EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);						
							[self newInsertASData:AS_LFWD :0 :beatsFromStart :0.0 :NO :[[image text] string] :0 :[image y1]];
							prevBeatLocation = beatsFromStart;								
						}						
						else if ([image routineCode] == AS_KILLFWDTEXT) {
							beatsFromStart = durRound([EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);						
							[self newInsertASData:AS_KILLFWD :0 :beatsFromStart :0.0 :NO :[[image text] string] :0 :[image y1]];
							prevBeatLocation = beatsFromStart;								
						}	
						else if ([image routineCode] == IMPORT_BPF && [controller asShouldIncludeBPF] && [image shouldPlayBPF]) {
							beatsFromStart = durRound([EDITOR calcDurFrom:0 :0.0 to:[image measureNum] :[image beatPos] inScore:score]);
							for (j = [image numLayers] -1 ; j >= 0; --j) {			
								[self newInsertASData:AS_FWD :0 :beatsFromStart :0.0 :NO :[image generateGFWDAtResolution:[controller asBPFBeatResolution] inLayer:j] :0 :[image y1]];
							}
							prevBeatLocation = beatsFromStart;								
						}						
						
					}
				}
			}
		}
	}
	[self buildFinalArray];
	[self generateASFile];
	tempScore = nil;
}	

/**************************************/
- (void)setMessage:(NSString *)mess
{
	[gString appendFormat:mess];
}
/**************************************/
- (void)setHeader:(NSString *)scoreName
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
- (void)findGFWDNotes:(NSString *)name at:(float)beatPos inList:(NSMutableArray *)noteList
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
			if (![str isEqualToString:@""]) [self setMessage:[NSString stringWithFormat:@"%@ ", str]];					
		}
		[self setMessage:@"\n"];
	}
	[localList removeAllObjects];
	[localList release];
		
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
		if ([data asType] != AS_NOTE && [data asType] != AS_TRILL) [finalArray addObject:data];
	}
	for (i = 0; i < [asArray count]; ++i)  {
		data = [asArray objectAtIndex:i];
		if ([data asType] != AS_NOTE && [data asType] != AS_TRILL) [asArray removeObjectAtIndex:i];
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
	AntescofoType *newData = [[AntescofoType allocWithZone:[self zone]] init];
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
			if ([data message]) [newData setMessage:[data message]];
			if ([data asType] == AS_TRILL) {
				[newData setASType:AS_TRILL];
				[newData setTrillInterval:[data trillInterval]];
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
#ifdef DEBUG_NA
	NSLog(@"DEALLOC AntescofoConverter\n");
#endif	
	[super dealloc];
	return;
}
/****************************************/
@end
