
/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/
#import "NWAll.h"
//#import "MusicKit.h"
#import "Scheduler.h"
#import "ConductorEvent.h"
#import "CounterView.h"
#import "MeasureBeatView.h"
/* pole the conductor at a regular interval... and check against the event list.... the event list contains.
1 - method (or method code)
2 - time (float)
3 - argument (always int for now)
for flash Beat - measure * 10000 + beat number
*/


/***************************************/
/***************************************/
@implementation Scheduler
/***************************************/
/***************************************/

//static float realTime = 0.0;
//static float realBeat = 0.0;


// KAH - try to create a new eventList each time we are going to perform....


- (id)init
{
    self = [super init];
    if (self) {
        timeInterval = 0.01;
        eventList = [[NSMutableArray alloc] initWithCapacity:16];
        masterTimer = nil;
        cScore = nil;
        isPaused = NO;
    }
    return self;
}
/***************************************/
#define FEEDER_THREAD_IMPORTANCE 6

// KAH RUN THIS ON A SEPARATE THREAD...... KAH
- (void)startCounters
{
    //[NSThread detachNewThreadSelector:@selector(runTheCounter:) toTarget:self withObject:nil];
}
/***************************************/
- (void)runTheCounter:(id)unused
 {
	int min;
	int hour = 0;
    float sec;
	float conductorBeat = 0.0;
	float conductorSec = -1.0;
	id scoreCounter = [cScore counterView];
/*
	MKConductor *cond = [MKConductor defaultConductor];
	while ([MKConductor inPerformance]) {
		[MKConductor lockPerformance];
		conductorBeat = [cond timeInBeats];
		conductorSec = [MKConductor timeInSeconds];
        [MKConductor unlockPerformance];
		conductorSec -= currentTimeDelay;
		if (conductorSec < 0.0) conductorSec = 0.0;
		min = (int)(conductorSec / 60.0);
		sec = fmod(conductorSec, 60.0);
		if (min > 59) {
			hour = (min / 60);
			min = (min % 60);
		}
		[scoreCounter setTime:hour :min :sec];
	}
 */
 }
/***************************************/
- (void)startScheduler:(float)timeDelay
{
	isPaused = NO;
	
	currentTimeDelay = timeDelay;

    eventEnumerator = [eventList objectEnumerator];
    cEvent = [eventEnumerator nextObject];
    cScore = SCORE;
    masterTimer = [NSTimer scheduledTimerWithTimeInterval:timeInterval target:self
	selector:@selector(poleConductor:) userInfo:nil repeats:YES];
 }
/***************************************/
- (void)stopScheduler
{
    if (masterTimer && [masterTimer isValid]) {
        [masterTimer invalidate];
        masterTimer = nil;
    }
	currentTimeDelay = 0.0;
}
/***************************************/  // WE SHOULD MAKE A NEW EVENT LIST....
- (void)releaseEventList:(NSTimer *)obj
{
    
 	if (eventList && [eventList count]) {
	    [eventList removeAllObjects];
	}
	if (eventEnumerator) {
		eventEnumerator = nil;
	}
}
/***************************************/
- (void)releaseEventList
{
	if (eventList && [eventList count]) {
	    [eventList removeAllObjects];
	}
	if (eventEnumerator) {
		eventEnumerator = nil;
	}
}
/***************************************/
- (void)addEvent:(int)eCode at:(float)time with:(int)arg
{
    ConductorEvent *ev = [[ConductorEvent alloc] init];
    [ev setEventInt:eCode :time :arg];
    [self insertObjectInList:ev];
}
/***************************************/
/***************************************/
- (void)addFloatEvent:(int)eCode at:(float)time with:(float)arg
{
    ConductorEvent *ev = [[ConductorEvent alloc] init];
    [ev setEventFloat:eCode :time :arg];
    [self insertObjectInList:ev];
}
/***************************************/
- (void)insertObjectInList:(ConductorEvent *)ev
{
    NSEnumerator *enum1 = [eventList reverseObjectEnumerator];
    float iTime = [ev eventBeat];
    NSInteger count = [eventList count];
    ConductorEvent *event;
	if (![eventList count] || [[eventList lastObject] eventBeat] <= iTime) {
		[eventList addObject:ev];
		return;
	}
    while ((event = [enum1 nextObject])) {
        if ([event eventBeat] <= iTime) {
            [eventList insertObject:ev atIndex:count];
            return;
        }
        count--;
    }
    [eventList insertObject:ev atIndex:0];
}
/***************************************/
//static float conductorTime = 0.0;
- (void)pauseScheduler
{
//	NSLog(@"pause -- should we stop the timer...");
//	MKConductor *cond = [MKConductor defaultConductor];
//	if ([MKConductor inPerformance]) {
//		[MKConductor lockPerformance];
//		conductorTime = [cond timeInBeats];
//		[MKConductor unlockPerformance];
//
//		NSLog(@"the current Conductor time is %f\n", conductorTime);
//	}
	isPaused = YES;
}
/***************************************/
- (void)resumeScheduler
{
//	NSLog(@"resume -- should we resume the timer...");
//	[[MKConductor defaultConductor] restartConductorAt:conductorTime];
	isPaused = NO; 
}
/***************************************/
- (void)poleConductor:(id)timer
{
    float conductorBeat;
    float conductorSec;
	int min;
	int hour = 0;
    float sec;
	if (cScore && !isPaused) {
		id scoreCounter = [cScore counterView];
		id measureBeatView = [cScore measureBeatOutlet];
		id transportCounter = [CONTROLLER transportCounter];
		id transportBeatCounter = [CONTROLLER transportBeatCounter];
		id lastTimeCounter = [cScore lastCounterView];
		id lastBeatCounter = [cScore lastBeatView];
/*
		MKConductor *cond = [MKConductor defaultConductor];
		if ([MKConductor inPerformance] && !isPaused) {
			[MKConductor lockPerformance];
			conductorBeat = [cond timeInBeats];
			conductorSec = [MKConductor timeInSeconds];
			[MKConductor unlockPerformance];
			
			conductorSec -= currentTimeDelay;
			conductorBeat += .1;  // keep ahead of the events...
			if (cEvent && cScore) {
				if ([cEvent eventBeat] <= conductorBeat) {
					[self performEvent:cEvent];
					cEvent = [eventEnumerator nextObject];
				}
				if ([cEvent eventBeat] <= conductorBeat) {
					[self performEvent:cEvent];
				cEvent = [eventEnumerator nextObject];
				}        
				if ([cEvent eventBeat] <= conductorBeat) {
					[self performEvent:cEvent];
				cEvent = [eventEnumerator nextObject];
				}        
				if ([cEvent eventBeat] <= conductorBeat) {
					[self performEvent:cEvent];
					cEvent = [eventEnumerator nextObject];
				}        
				if ([cEvent eventBeat] <= conductorBeat) {
					[self performEvent:cEvent];
					cEvent = [eventEnumerator nextObject];
				}        
			}
			if (conductorSec < 0.0) conductorSec = 0.0;
			min = (int)(conductorSec / 60.0);
			sec = fmod(conductorSec, 60.0);
			if (min > 59) {
				hour = (min / 60);
				min = (min % 60);
			}		 
			[scoreCounter setTime:hour :min :sec];
			if (transportCounter) [transportCounter setTime:hour :min :sec];
			if (transportBeatCounter) [transportBeatCounter calcMeasureBeatFrom:conductorBeat inScore:cScore];
			if (lastTimeCounter) [lastTimeCounter setTime:hour :min :sec];
			if (lastBeatCounter) [lastBeatCounter calcMeasureBeatFrom:conductorBeat inScore:cScore];
			[measureBeatView calcMeasureBeatFrom:conductorBeat inScore:cScore];
		}
 */
    }
}
/***************************************/
- (void)performEvent:(ConductorEvent *)ev
{
    switch ([ev eventCode]) {
         case FLASH_ONBEAT:
            [cScore flashBeat:[ev eventIntArg]];
             break;
        case FLASH_ONMEASURE:
            [cScore flashMeasure:[ev eventIntArg]];
             break;
        case FLASH_ONSUBBEAT:
            [cScore flashSubBeat:[ev eventFloatArg]];
			break;
		case METRO_STRONG:
			[cScore metroStrongButton:[ev eventIntArg]];
			break;
		case METRO_WEAK:
			[cScore metroWeakButton:[ev eventIntArg]];
			break;
		case PLAY_SOUNDFILE:
			[[CONTROLLER player] playSoundfile:[ev eventIntArg]];
			break;
        case JUMP_PAGE:
             [cScore jumpPage:[ev eventIntArg]];
             break;
         case UPDATE_TEMPO:
            [CONTROLLER changeTempoTo:[ev eventFloatArg]];
            break;
		case CHANGE_TEMPONOTE:
			[cScore autoChangeTempoNote:[ev eventIntArg]];
			break;
		case STOP_SCORE:
			[[CONTROLLER player] stopPlay];
			break;
    }
}
/***************************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC Scheduler\n");
#endif	
    [eventList removeAllObjects];
    if (masterTimer && [masterTimer isValid]) {
        [masterTimer invalidate];
        masterTimer = nil;
    }
}
/***************************************/
/***************************************/
@end
