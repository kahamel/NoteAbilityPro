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
//#import "MusicKit.h"
#import "Scheduler.h"
#import "ConductorEvent.h"
#import "CounterView.h"
#import "MeasureBeatView.h"
#import "KHConductor.h"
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


// KAH - try to create a new eventList each time we are going to perform....



- (id)init
{
    self = [super init];
    if (self) {
        timeInterval = 0.01;
        masterTimer = nil;
        cScore = nil;
        isPaused = NO;
        eventList = [[NSMutableArray alloc] initWithCapacity:16];
        eventEnumerator = [[NSEnumerator alloc] init];
        prevConductorBeat = -1.0;
    }
    return self;
}
/***************************************/
#define FEEDER_THREAD_IMPORTANCE 6

- (void)setConductor:(KHConductor *)c { conductor = c; }
/***************************************/
- (void)startScheduler:(float)timeDelay  // this is a time delay in beats
{
	isPaused = NO;
    currentTimeDelay = timeDelay; // set to 0.0;
    eventEnumerator = [eventList objectEnumerator];
    cEvent = [eventEnumerator nextObject];
    cScore = SCORE;
    prevConductorBeat = -1.0;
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
    [NSTimer scheduledTimerWithTimeInterval:0.5 target:self selector:@selector(releaseEventList:) userInfo:nil repeats:NO];
}
/***************************************/  // WE SHOULD MAKE A NEW EVENT LIST....
- (void)releaseEventList:(NSTimer *)obj
{
}
/***************************************/
- (void)releaseEventList
{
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
- (void)pauseScheduler
{
	isPaused = YES;
}
/***************************************/
- (void)resumeScheduler
{
	isPaused = NO;
}



- (void)poleConductor:(id)timer
{
    double conductorBeat;
    double conductorSec;
    double checkBeat;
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
        if (conductor) {
            if ([conductor inPerformance] && !isPaused) {
               conductorBeat = [[CONTROLLER player] timeInBeats];  // YIKES THIS WAS CHANGED
                conductorSec = [conductor timeInSeconds];
                checkBeat = conductorBeat;
                if (cEvent && cScore) {
                    if ([cEvent eventBeat] <= checkBeat) {
                        [self performEvent:cEvent];
                        cEvent = [eventEnumerator nextObject];
                    }
                    if (cEvent && [cEvent eventBeat] <= checkBeat) {
                        [self performEvent:cEvent];
                    cEvent = [eventEnumerator nextObject];
                    }
                    if (cEvent && [cEvent eventBeat] <= checkBeat) {
                        [self performEvent:cEvent];
                    cEvent = [eventEnumerator nextObject];
                    }
                    if (cEvent && [cEvent eventBeat] <= checkBeat) {
                        [self performEvent:cEvent];
                        cEvent = [eventEnumerator nextObject];
                    }
                    if (cEvent && [cEvent eventBeat] <= checkBeat) {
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
                if (lastTimeCounter) [lastTimeCounter setTime:hour :min :sec];
                if (prevConductorBeat != conductorBeat) {
                    if (transportBeatCounter) [transportBeatCounter calcMeasureBeatFrom:conductorBeat+ 1.0 inScore:cScore];
                    if (lastBeatCounter) [lastBeatCounter calcMeasureBeatFrom:conductorBeat + 1.0 inScore:cScore];
                    [measureBeatView calcMeasureBeatFrom:conductorBeat+ 1.0 inScore:cScore];
                }
                prevConductorBeat = conductorBeat;
            }
		}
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
