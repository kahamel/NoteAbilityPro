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
@class Controller;
/*********************************************************************/
@interface Transposer:NSObject
/*********************************************************************/
{
	int transInterval;
	int transDirection;
	int toKeyValue;
	int fromKeyValue;
	int semitone;
}
@property (nonatomic, assign) Controller *controller;
/*********************************************************************/
- (id)init;
- (void)setController:(Controller *)theController;
- (void)transpose:(id)theNote byInterval:(int)clemNum;
- (int)clementsOfStep:(int)diaSteps withAcc:(int)acc;
- (int)accFromClements:(int)clemNum;
- (int)stepsFromClements:(int)clemNum;
- (int)indexFrom:(int)clemNum;
- (NSString *)getTransposeText:(int)index;
- (NSString *)getKeyFromText:(int)index;
- (NSString *)getKeyToText:(int)index;
- (void)setTransDirection:sender;
- (void)calcIntervalFromKey;
- (int)transInterval;
- (int)transDirection;
- (void)transposeOtherImage:theImage byInterval:(int)clemNum :(int)dir;
- (void)doPitchMap:(id)mPFrom :(id)mPTo :(id)mPDir :(NSMutableArray *)eList;
- (void)parseMaps:(id)mPFrom :(id)mPTo;
- (void)setDirections:(id)mPFrom :(id)mPTo :(id)mPDir;
- (int)findPC:(int)keyNum;
- (int)semitone;
/**************************/
@end
