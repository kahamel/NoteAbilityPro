//
//  KHConductor.m
//  NAPro
//
//  Created by Keith Hamel on 5/11/20.
//

#import "KHConductor.h"
#import "Player.h"
#import <UIKit/UIKit.h>
#import "LinkedList.h"
#import "LinkedListNode.h"


#define NONRECURSIVE_LOCKING 0
#define RECURSIVE_LOCKING 1
#define NOTIMEDENTRY nil
#define lockPerformance(marker) { [performanceLock lock]; lockingThread = [NSThread currentThread]; }
#define unlockPerformance(marker, recursiveness) { lockingThread = nil; [performanceLock unlock]; }
#define MK_ENDOFTIME (6000000000.0) /* A long time, but not as long as MK_FOREVER */
#define _MK_DPSPRIORITY NSDefaultRunLoopMode     /*sb: or is it NSEventTrackingRunLoopMode? */
#define MK_ABORTED_PLAYING 1
#define MK_PLAYING_UNINTERRUPTED 0


@implementation KHConductor

@synthesize player, enumerator, nextNote, score, node;

static NSRecursiveLock *performanceLock = nil;
static NSThread *performanceThread = nil;
static NSThread *lockingThread = nil;
static NSConditionLock *abortPlayLock = nil;    // Used to abort a playing separate thread.

static NSTimer *timedEntry = NOTIMEDENTRY;
static NSDate * startTime = nil;  /* Start of performance time. */
static NSDate * pauseTime = nil;  /* Time last paused. */
static double clockTime = 0.0;    /* Clock time. */
static double oldClockTime = 0.0;
static BOOL separateThread = YES;
/*-----------------------------*/
/*-----------------------------*/
double _MKTheTimeToWait(double nextMsgTime)
{
    double t;
    t = [[NSDate date] timeIntervalSinceDate:startTime];
    t = nextMsgTime - t;
    t = MIN(t, MK_ENDOFTIME);
    t = MAX(t,0);
    return t;
}
/*-----------------------------*/
/*-----------------------------*/
- (id)init
{
    self = [super init];
    tempo = 60.0;
    inverseBeatSize = 1.0;
    beatSize = 1.0;
    totalPauseTime = 0.0;
    isPaused = NO;
    lastClockTime = 0.0;
    
    performanceLock = [[NSRecursiveLock alloc] init];
    abortPlayLock = [[NSConditionLock alloc] initWithCondition: MK_PLAYING_UNINTERRUPTED];

    return self;
}
/*-----------------------------*/
/*-----------------------------*/
- (void)setTime:(double)newTime
{
    oldClockTime = clockTime;
    clockTime = newTime;
}
/*-----------------------------*/
/*-----------------------------*/
void _MKLock(void)
{
    lockPerformance(1);
}
/*-----------------------------*/
/*-----------------------------*/
void _MKUnlock(void)
{
    unlockPerformance(1, RECURSIVE_LOCKING);
}
/*-----------------------------*/
/*-----------------------------*/
- (void)adjustTime
{
    if (inPerformance && !isPaused) {
        double newTime;
        newTime = [[NSDate date] timeIntervalSinceDate:startTime];
        time = newTime;
//        time = MIN(time, nextMsgTime);
//        time = MAX(time, clockTime);
        [self setTime:newTime];
    }
}
/*-----------------------------*/
- (void) wakeUpMKThread
{
    if (separateThread) {
        [abortPlayLock lock];
        [abortPlayLock unlockWithCondition: MK_ABORTED_PLAYING];
    }
}

/*-----------------------------*/
- (void)adjustTimedEntry:(double)nextTime
{
    
    if (separateThread) [self wakeUpMKThread];
    else {
        if (!inPerformance || isPaused) return;
        if (timedEntry != NOTIMEDENTRY) {
            [timedEntry invalidate];
            timedEntry = nil;
        }
        timedEntry = [NSTimer timerWithTimeInterval:[self khBeatToClock:nextTime - time]
                   target: self
                   selector: @selector(masterConductorBody:)
                   userInfo: nil
                   repeats: NO];
        [[NSRunLoop currentRunLoop] addTimer: timedEntry forMode: _MK_DPSPRIORITY];
    }
    nextMsgTime = nextTime;
}
/*-----------------------------*/
- (double)calculateTime:(double)nowBeat :(double)nextBeat
{
    return [self khBeatToClock:(nextBeat - nowBeat)];
}
/*-----------------------------*/
- (double)beatToClock:(float)newBeat
{
    double newClockTime;
    double beatDiff = newBeat - time;
    newClockTime = (MAX(beatDiff, 0.0));
    return MAX(newClockTime, clockTime);
}

/*-----------------------------*/
- startPerformance
{
    if (inPerformance) return self;
    inPerformance = YES;
    isPaused = NO;
    totalPauseTime = 0.0;
    [self setTime:(clockTime = 0.0)];
    if (score)
    enumerator = [[score noteList] objectEnumerator];
    nextNote = [enumerator nextObject];
    
    if (nextNote) nextMsgTime = nextNote.timeTag;

    [self startScheduler:0.0];
    
/*
    if (!separateThread) {
        timedEntry = [NSTimer timerWithTimeInterval:[self khBeatToClock:nextMsgTime - time]
                          target: self
                        selector: @selector(masterConductorBody:)
                        userInfo: nil
                         repeats: YES];
        [[NSRunLoop currentRunLoop] addTimer:timedEntry forMode: _MK_DPSPRIORITY];
    }
    startTime = [NSDate date];
    if (separateThread) {
        [self launchThread];
    }
 */
    return self;
}
/*-----------------------------*/
- (double)khBeatToClock:(double)deltaBeat
{
    return deltaBeat * beatSize;
}
/*-----------------------------*/
- finishPerformance
{
    double lastTime;
    if (!inPerformance) return nil;
    inPerformance = NO;
    lastTime = clockTime;
    oldClockTime = lastTime;
    [self stopScheduler];
    enumerator = nil;
  /*
    if (separateThread)
        [self removeTimedEntry];
    else if (timedEntry != NOTIMEDENTRY) {
        [timedEntry invalidate];
    }
    timedEntry = NOTIMEDENTRY;
   */
    [self setTime:(clockTime = 0.0)];  // this forces oldClockTime to 0.0 also.
    if (player) {
        [player performSelectorOnMainThread:@selector(stopPlayBack) withObject:nil waitUntilDone:NO];
    }
    return self;
}
/*-----------------------------*/
/*-----------------------------*/
- lockPerformance
{
    lockPerformance(2);
//    if (inPerformance)
//        [self adjustTime];
    return self;
}
/*-----------------------------*/
/*-----------------------------*/
- unlockPerformance
{
    unlockPerformance(2, RECURSIVE_LOCKING);
    return self;
}
/*-----------------------------*/
/*-----------------------------*/
- (void)masterConductorBody:(nullable NSTimer *) unusedTimer
{
    _MKLock();
    if(!inPerformance) {
        _MKUnlock();
        return;
    }
    if (nextNote) {
        time = nextMsgTime; // this should now be the current beat time.
        
//        node = node.next;
//        if (node) nextNote = (KHNote *)node.value;
//        else nextNote = nil;

        
        nextNote = [enumerator nextObject];
        if (nextNote) nextMsgTime = nextNote.timeTag; // this is the next beat time.
//        NSLog(@"time is %f", [[NSDate date] timeIntervalSinceDate:startTime]);
        if (player) [player realizeNote: nextNote fromScore:score];
        while (nextNote && nextNote.timeTag == time) {
            time = nextMsgTime;
            if (player) [player realizeNote: nextNote fromScore:score];
            
//            node = node.next;
//            if (node) nextNote = (KHNote *)node.value;
//           else nextNote = nil;

           nextNote = [enumerator nextObject];
            
            if (nextNote) nextMsgTime = nextNote.timeTag;
        }
        if (inPerformance && nextNote) {
//            NSLog(@"time is now %f", [[NSDate date] timeIntervalSinceDate:startTime]);

            [self adjustTimedEntry:nextMsgTime];
//            NSLog(@"beatDelay is %f", nextMsgTime - time);
        }
        if (!nextNote) [self finishPerformance];
    }
    else {
        [self finishPerformance];
    }
    _MKUnlock();
}
/*-----------------------------*/
/*-----------------------------*/
- (double)setBeatSize: (double) newBeatSize
{
    register double oldBeatSize = beatSize;
    beatSize = newBeatSize;
    inverseBeatSize = 1.0 / beatSize;
    return oldBeatSize;
}
/*-----------------------------*/
/*-----------------------------*/
- (void)setTempo:(double) newTempo
{
    tempo = newTempo;
    beatSize = (60.0 / newTempo);
}
/*-----------------------------*/
/*-----------------------------*/
- (BOOL)inPerformance { return inPerformance; }

/*-----------------------------*/
- (double)timeInBeats
{
    return thisBeatTime;
//    return time;
}
/*-----------------------------*/
- (double)timeInSeconds
{
    if (isPaused) return lastClockTime;
    else if (inPerformance) {
        lastClockTime = [[NSDate date] timeIntervalSinceDate:startTime] - totalPauseTime;
        return lastClockTime;
    }
    else return 0.0;
}
/*-----------------------------*/
- (void)setClocked:(BOOL)yesOrNo { isClocked = yesOrNo; }
- (BOOL)isClocked { return isClocked; }
/*-----------------------------*/
- (void)resume
{
    if (!isPaused) return;
    isPaused = NO;
    if (pauseTime) {
        totalPauseTime += [[NSDate date] timeIntervalSinceDate:pauseTime];
        pauseTime = nil;
    }
    [self adjustTimedEntry:nextMsgTime];
}
/*-----------------------------*/
- (void)pause
{
    if (isPaused) return;
    pauseTime = [NSDate date];
    isPaused = YES;
}

- (void)launchThread
{
    lockPerformance(7);                   // Make sure thread has had a chance to start up.
    [NSThread detachNewThreadSelector: @selector(separateThreadLoop) toTarget:self withObject: nil];
    unlockPerformance(7, NONRECURSIVE_LOCKING);
}

- (void)separateThreadLoop
{
@autoreleasepool {
    double timeToWait; // In fractions of seconds
    performanceThread = [NSThread currentThread];
    abortPlayLock = [abortPlayLock initWithCondition: MK_PLAYING_UNINTERRUPTED];
    lockPerformance(4); // Must be the first thing in this function
//    setPriority();           // if ever this does something, we may need to retrieve the currentRunLoop afterwards.

    while (inPerformance) {
        BOOL didAbort;

        // finishPerformance can be called from within the MusicKit thread
        // or from the application thread.  In both cases, inPerformance gets
        // set to NO. In the application thread case, we also set the MK_ABORTED_PLAYING
        // condition when unlocking abortPlayLock (in wakeUpMKThread) to kick the MusicKit
        // thread outta bed.

        timeToWait = (isPaused ? MK_ENDOFTIME :[self khBeatToClock:(nextMsgTime-time)]);

        unlockPerformance(4, RECURSIVE_LOCKING);
    
        // if we need to wait longer than 100 uSec, use the timed condition lock, this is just a zero check.
        if(timeToWait > 0.0001) {
            /**************************** GOODNIGHT ***************************/
            // This wakes up when an abort condition occurs arrives or until timeout.
            // On waking, the masterConductorBody will be performed.
            // NSLog(@"MK: Waiting to lock %@ when condition MK_ABORTED_PLAYING occurs\n", abortPlayLock);
            didAbort = [abortPlayLock lockWhenCondition: MK_ABORTED_PLAYING
                         beforeDate: [NSDate dateWithTimeIntervalSinceNow: timeToWait]];
            /**************************** IT'S MORNING! *************************/
            // If the desire is to exit the thread, this will be
            // accomplished by the setting of inPerformance to false.
            // If the desire is to pause the thread, this will be
            // accomplished by the setting of timedEntry to MK_ENDOFTIME.
            // If the desire is to reposition the thread, this will be
            // accomplished by the setting of timedEntry to the new
            // time.
        }
        else {
            // NSLog(@"Skipped locking due to timeToWait being so small");
            didAbort = NO;
        }
    // check if we aborted, preventing calling masterConductorBody
    if(!didAbort) {
        // NSLog(@"MK: Timed out, waiting on performance lock\n");
        lockPerformance(5);
        // NSLog(@"MK: Now have the performance thread lock %@\n", performanceLock);
        [self masterConductorBody: nil];
    }
    else {
        // NSLog(@"MK: Exited timed condition lock with abort condition, unlocking abortPlayLock\n");
        [abortPlayLock unlockWithCondition: MK_PLAYING_UNINTERRUPTED];
        // Now lock the performance lock to ensure we correctly unlock it after exiting the loop.
        // Note that we lock this after the abortPlayLock has been unlocked to avoid a deadlock.
        // NSLog(@"MK: Waiting on performance lock to lock for final exit\n");
        lockPerformance(6);
        // NSLog(@"MK: Now have the performance thread lock %@ before exit\n", performanceLock);
    }
    }
//    resetPriority();
    performanceThread = nil;
    unlockPerformance(5, NONRECURSIVE_LOCKING);
}
    [NSThread exit];
}

- (void)removeTimedEntry
{
    if (separateThread && performanceThread != nil) {
        [self killMusicKitThread];
    }
}

- (void) killMusicKitThread
{
    if (performanceThread == nil)
        return;
    lockPerformance(3);
    [self wakeUpMKThread];
    unlockPerformance(3, RECURSIVE_LOCKING);
}
/***************************************/
/***************************************/
static NSTimer *masterTimer = nil;
static float timeInterval = 0.01;
static float currentTimeDelay = 0.0;
static double elapsedTime = 0.0;
/***************************************/
- (void)startScheduler:(float)timeDelay
{
    isPaused = NO;
    currentTimeDelay = timeDelay;
    startTime = [NSDate date];
    thisBeatTime = 0.0;
    nextBeatTime = nextMsgTime;
    nextClockTime = 0.0;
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
//    [NSTimer scheduledTimerWithTimeInterval:0.5 target:self selector:@selector(releaseEventList:) userInfo:nil repeats:NO];
}

double nextBeatTime;
double thisBeatTime;
double nextDeltaTime;
double nextClockTime;

- (void)poleConductor:(id)timer
{
    if (!isPaused) {
        elapsedTime  = [[NSDate date] timeIntervalSinceDate:startTime] - totalPauseTime;
        if (nextNote) {
            while (elapsedTime >= nextClockTime && nextNote) {
                if (player) [player realizeNote:nextNote fromScore:score];
                nextNote = [enumerator nextObject];
                if (nextNote) {
                    thisBeatTime = nextBeatTime;
                    nextBeatTime = nextNote.timeTag;
                    nextClockTime = nextClockTime + ((nextBeatTime - thisBeatTime) * beatSize);
                }
                else [self finishPerformance];
            }
        }
        else [self finishPerformance];
    }
}

@end
