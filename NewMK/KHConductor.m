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


#import "KHConductor.h"
#import "Player.h"
#import <AppKit/AppKit.h>
#import "pthread.h"

#define MK_ENDOFTIME (6000000000.0) /* A long time, but not as long as MK_FOREVER */


@implementation KHConductor

@synthesize score;

static NSTimer *masterTimer = nil;
static BOOL loopRunning = NO;
static NSThread *khThread;
static double beatSize = 1.0;
static double tempo = 120.0;
static BOOL isPaused = NO;
BOOL inPerformance = NO;;
static double totalPauseTime;
static double lastClockTime;
static double nextBeatTime;
static double thisBeatTime;
static double thisClockTime;
static double nextClockTime;
static double currentTimeDelay;
static double elapsedTime;
static NSEnumerator *enumerator;
static KHNote *nextNote;
static BOOL usesSeparateThread = YES;
static pthread_t khThread2 = nil;
Player *player = nil;
static NSDate *lastBeatCall = nil;
static NSDate * startTime = nil;  /* Start of performance time. */
static NSDate * pauseTime = nil;  /* Time last paused. */

static NSLock *threadLock = nil;
static pthread_mutex_t mutex;

#define TIME_INTERVAL 0.01

#define SELF [[CONTROLLER player] defaultConductor]
void finishPerformance(void);
void stopThread(void);
void doThread(void);

/*-----------------------------*/
/*-----------------------------*/
- (id)init
{
    self = [super init];
    tempo = 60.0;
    beatSize = 1.0;
    totalPauseTime = 0.0;
    isPaused = NO;
    usesSeparateThread = YES;
    lastBeatCall = nil;
    threadLock = [[NSLock alloc] init];
    pthread_mutex_init(&mutex, NULL);
    return self;
}
/*-----------------------------*/
/*-----------------------------*/
- startPerformance
{
    if (inPerformance) return self;
    inPerformance = YES;
    isPaused = NO;
    totalPauseTime = 0.0;
    [self startScheduler];
    return self;
}
/*-----------------------------*/
- finishPerformance
{
    if (!inPerformance) return nil;
    inPerformance = NO;
    if (usesSeparateThread) [self stopThread];
    else [self stopScheduler];
    enumerator = nil;
    if (player) {
        [player performSelectorOnMainThread:@selector(stopPlayBack) withObject:nil waitUntilDone:NO];
    }
    loopRunning = NO;
    currentTimeDelay = 0.0;
    return self;
}
/*-----------------------------*/
void finishPerformance(void)
{
    if (!inPerformance) return;
    inPerformance = NO;
    if (usesSeparateThread) stopThread();
    else [SELF stopScheduler];  // never will be called
    enumerator = nil;
    if (player) [player performSelectorOnMainThread:@selector(stopPlayBack) withObject:nil waitUntilDone:NO];
    currentTimeDelay = 0.0;
}
/*-----------------------------*/
/*-----------------------------*/
- (void)setTempo:(double)newTempo
{
    double previousTempo = tempo;
    tempo = newTempo;
    beatSize = (60.0 / newTempo);
//    if (!isPaused && inPerformance && nextNote && lastClockTime > 0.0) {
    if (!isPaused && inPerformance && nextNote) {
        double ratio = newTempo / previousTempo;
        double now = ([[NSDate date] timeIntervalSinceDate:startTime] - totalPauseTime) - currentTimeDelay;
        double clockDelay = nextClockTime - now;
        nextClockTime = now + (clockDelay / ratio);
    }
 }
/*-----------------------------*/
/*-----------------------------*/
- (BOOL)inPerformance { return inPerformance; }

/*-----------------------------*/

- (double)timeInBeats
{
    if (thisBeatTime >  0.0) {
        double delay = [[NSDate date] timeIntervalSinceDate:lastBeatCall];
        lastBeatCall = [NSDate date];
        thisBeatTime = thisBeatTime + (delay *  tempo / 60.0);

    }
    
    
/*
This only returns the beat time when there was an actual event - since the pauseHooks are put in
every 0.25 beats this is the resolution unless there was another event entered.
So, we can calculate the amount of time since the last timeInBeats call and we can calculate what the beat
would be based on the tempo
lastCall was 0.125 ago then the actual beatTime is thisBeatTime + (0.125 * 60 / tempo)
*/
    
    return thisBeatTime;
}
/*-----------------------------*/
- (double)timeInSeconds
{
    if (isPaused) return lastClockTime;
    else if (inPerformance) {
        lastClockTime = ([[NSDate date] timeIntervalSinceDate:startTime] - totalPauseTime) - currentTimeDelay;
        return lastClockTime;
    }
    else return 0.0;
}
/*-----------------------------*/
- (void)resume
{
    if (!isPaused) return;
    isPaused = NO;
    if (pauseTime) {
        totalPauseTime += [[NSDate date] timeIntervalSinceDate:pauseTime];
        pauseTime = nil;
    }
    lastBeatCall = [NSDate date];
}
/*-----------------------------*/
/*-----------------------------*/
- (void)pause
{
    if (isPaused) return;
    pauseTime = [NSDate date];
    isPaused = YES;
}
/*-----------------------------*/
/*-----------------------------*/
-(void)useSeparateThread:(BOOL)yesOrNo
{
    usesSeparateThread = yesOrNo;
}
/*-----------------------------*/
/*-----------------------------*/
- (void)stopThread
{
    loopRunning = NO;
    pthread_cancel(khThread2);
}

void stopThread(void)
{
    loopRunning = NO;
    pthread_cancel(khThread2);
}
/*-----------------------------*/
/*-----------------------------*/
void *threadLoop(void * param)
{
     doPThread();
    return NULL;
}
/*-----------------------------*/
/*-----------------------------*/
- (void)createSeparateThread
{
    loopRunning = YES;
    pthread_attr_t qosAttribute;
    pthread_attr_init(&qosAttribute);
    pthread_attr_set_qos_class_np(&qosAttribute, QOS_CLASS_USER_INITIATED, 0);

    pthread_create(&khThread2, &qosAttribute, threadLoop, NULL);
}
/*-----------------------------*/
/*-----------------------------*/
- (void)separateThreadLoop
{
    while (loopRunning) {
        if (!isPaused) {
            elapsedTime  = ([[NSDate date] timeIntervalSinceDate:startTime] - totalPauseTime) - currentTimeDelay;
            
            
            if (nextNote) {
                while (elapsedTime >= nextClockTime && nextNote) {
                    
                    if (player)
                        [player performSelectorOnMainThread:@selector(realizeNote:) withObject:nextNote waitUntilDone:NO];
                    
                    nextNote = [enumerator nextObject];
                    if (nextNote) {
                        thisBeatTime = nextBeatTime;
                        thisClockTime = nextClockTime;
                        nextBeatTime = nextNote.timeTag;
                        nextClockTime = nextClockTime + ((nextBeatTime - thisBeatTime) * beatSize);
                    }
                    else [self finishPerformance];
                }
            }
            else [self finishPerformance];
        }
    }
}
/*-----------------------------*/
/*-----------------------------*/
- (void)startScheduler
{
    isPaused = NO;
    startTime = [NSDate date];
    thisBeatTime = 0.0;
    lastBeatCall = [NSDate date];

    if (score) {
        enumerator = [[score noteList] objectEnumerator];
        nextNote = [enumerator nextObject];
        if (nextNote) {
            nextBeatTime = nextNote.timeTag;
            thisClockTime = 0.0;
            nextClockTime = 0.0;
            if (usesSeparateThread) [self createSeparateThread];
            else {
                masterTimer = [NSTimer scheduledTimerWithTimeInterval:TIME_INTERVAL target:self
                selector:@selector(poleConductor:) userInfo:nil repeats:YES];
            }
        }
    }
 }
/*-----------------------------*/
/*-----------------------------*/
- (void)stopScheduler
{
    if (masterTimer && [masterTimer isValid]) {
        [masterTimer invalidate];
        masterTimer = nil;
    }
}
/*-----------------------------*/
/*-----------------------------*/
- (void)poleConductor:(id)timer
{
    if (!isPaused) {
        elapsedTime  = ([[NSDate date] timeIntervalSinceDate:startTime] - totalPauseTime) - currentTimeDelay;

        if (nextNote) {
            while (elapsedTime >= nextClockTime && nextNote) {
                
                if (player) [player realizeNote:nextNote];
                
                nextNote = [enumerator nextObject];
                if (nextNote) {
                    thisBeatTime = nextBeatTime;
                    lastBeatCall = [NSDate date];  // update the lastBeatCall since we reset thisBeatTime
                    thisClockTime = nextClockTime;
                    nextBeatTime = nextNote.timeTag;
                    nextClockTime = nextClockTime + ((nextBeatTime - thisBeatTime) * beatSize);
                }
                else [self finishPerformance];
            }
        }
        else [self finishPerformance];
    }
}
/*-----------------------------*/
/*-----------------------------*/
void doPThread(void)
{
    while (loopRunning) {
        if (!isPaused) {
            elapsedTime  = ([[NSDate date] timeIntervalSinceDate:startTime] - totalPauseTime) - currentTimeDelay;
 
            if (nextNote) {
                while (elapsedTime >= nextClockTime && nextNote) {
                    
                    if (player) {
                         [player performSelectorOnMainThread:@selector(realizeNote:) withObject:nextNote waitUntilDone:NO];
                    }
                    nextNote = [enumerator nextObject];
                    if (nextNote) {
                        thisBeatTime = nextBeatTime;
                        
 //                       pthread_mutex_lock(&mutex);  // have added a lock
                        
                        lastBeatCall = [NSDate date];  // update the lastBeatCall since we reset thisBeatTime
                        
 //                       pthread_mutex_unlock(&mutex); // have added an unlock

                        thisClockTime = nextClockTime;
                        nextBeatTime = nextNote.timeTag;
                        nextClockTime = nextClockTime + ((nextBeatTime - thisBeatTime) * beatSize);
                    }
                    else finishPerformance();
                }
            }
            else finishPerformance();
        }
    }
}
/*-----------------------------*/
- (void)setUsesSeparateThread:(BOOL)yesOrNo
{
    usesSeparateThread = yesOrNo;
}
/*-----------------------------*/
- (void)dealloc
{
//    NSLog(@"dealloc KHConductor");
}
/*-----------------------------*/
- (void)setPlayer:(Player *)p { player = p; }
/*-----------------------------*/
- (void)setTimeDelay:(double)td
{
    currentTimeDelay = td;
//    currentTimeDelay = 0.0;
}
/*-----------------------------*/
/*-----------------------------*/
@end
