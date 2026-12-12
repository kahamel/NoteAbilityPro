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
#import "Player.h"
#import "KHNote.h"
#import "KHScore.h"
@class Player;

@interface KHConductor : NSObject
{
//    NSDate *lastBeatCall;

}
//@property (nonatomic, weak) Player *player;
@property (nonatomic, weak) KHScore *score;



- (id)startPerformance;
- (id)finishPerformance;
- (void)setTempo:(double) newTempo;
- (BOOL)inPerformance;
- (double)timeInBeats;
- (double)timeInSeconds;
- (void)resume;
- (void)pause;
- (void)startScheduler;
- (void)stopScheduler;
- (void)poleConductor:(id)timer;
- (void)createSeparateThread;
- (void)separateThreadLoop;
- (void)setUsesSeparateThread:(BOOL)yesOrNo;
- (void)setPlayer:(Player *)p;
- (void)setTimeDelay:(double)td;
@end

