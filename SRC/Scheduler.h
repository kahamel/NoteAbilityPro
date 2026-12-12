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

#import <Foundation/Foundation.h>
#import "ConductorEvent.h"
#import "ScoreView.h"

@class KHConductor;

@interface Scheduler : NSObject {

    NSTimer	*masterTimer;
    NSMutableArray *eventList;
    float 	timeInterval;
    ConductorEvent *cEvent;
	float currentTimeDelay;
	ScoreView *cScore;
	BOOL isPaused;
    double prevConductorBeat;
    NSEnumerator __strong *eventEnumerator;
    KHConductor __weak *conductor;
}


- (void)startScheduler:(float)beatDelay;
- (void)stopScheduler;
- (void)addEvent:(int)eCode at:(float)time with:(int)arg;
- (void)addFloatEvent:(int)eCode at:(float)time with:(float)arg;
- (void)poleConductor:(id)timer;
- (void)insertObjectInList:(ConductorEvent *)ev;
- (void)performEvent:(ConductorEvent *)ev;
- (void)releaseEventList:(NSTimer *)obj;
- (void)pauseScheduler;
- (void)resumeScheduler;
- (void)releaseEventList;
- (void)setConductor:(KHConductor *)c;
@end
