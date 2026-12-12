//
//  KHConductor.h
//  NAPro
//
//  Created by Keith Hamel on 5/11/20.
//

#import <Foundation/Foundation.h>
#import "Player.h"
@class LinkedListNode;

NS_ASSUME_NONNULL_BEGIN

typedef enum _KHMessageType {
    KH_TempoMessage = 400,

} KHMessageType;

@interface KHConductor : NSObject
{
    double time;     // this is in b eats
    double nextMsgTime; // this is in beats
    double beatSize;
    double timeOffset;
    BOOL isPaused;
    BOOL inPerformance;
    double clockTime;  // this is real time
    double oldClockTime; // previous real time
    double tempo;
    double inverseBeatSize;
    BOOL isClocked;
    BOOL performanceIsPaused;
    double totalPauseTime;
    double lastClockTime;

}
@property (nonatomic, assign) Player *player;
@property (nonatomic, assign) KHScore *score;
@property (nonatomic, retain) NSEnumerator *enumerator;
@property (nonatomic, retain) KHNote *nextNote;
@property (nonatomic, retain) LinkedListNode *node;


- startPerformance;
- finishPerformance;
- (void)adjustTime;
- lockPerformance;
- unlockPerformance;
- (void)masterConductorBody: (nullable NSTimer *) unusedTimer;
- (BOOL)inPerformance;
- (void)setTempo:(double)newTempo;
- (void)setClocked:(BOOL)yesOrNo;
- (BOOL)isClocked;
- (void)setTime:(double)newTime;
- (double)timeInBeats;
- (double)timeInSeconds;
- (double)calculateTime:(double)nowBeat :(double)nextBeat;
- (double)khBeatToClock:(double)deltaBeat;
- (void)resume;
- (void)pause;
- (void)launchThread;
- (void)separateThreadLoop;
- (void)wakeUpMKThread;
- (void)removeTimedEntry;
- (void)killMusicKitThread;
- (void)startScheduler:(float)timeDelay;
- (void)stopScheduler;
- (void)poleConductor:(id)timer;

@end

NS_ASSUME_NONNULL_END
