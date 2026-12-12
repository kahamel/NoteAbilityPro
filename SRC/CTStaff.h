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
@class NWGraphics;
@class DynamicMarker;

@interface CTStaff : NSObject

{
    int staffID;
    NSMutableArray *dynamicMarkers;
}

- (void)setStaffID:(int)theID;
- (int)staffID;
- (void)addDynamicMarker:(int)dyn :(float)bPos :(int)device;
- (void)addCrescMarker:(float)scoreStart :(float)scoreDur;
- (float)findVelocityAt:(float)sPos;
- (NSMutableArray *)dynamicMarkers;
- (void)addMarker:(DynamicMarker *)dyn;
+ (float)valueFromDynamic:(int)dyn;
+ (float)valueFromCTDynamic:(int)dyn;
+ (BOOL)isDoubleDynamic:(int)dyn;
+ (float)secondValueFromDynamic:(int)dyn;
+ (float)secondValueFromCTDynamic:(int)dyn;

@end
