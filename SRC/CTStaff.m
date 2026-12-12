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



#import "CTStaff.h"
#import "DynamicMarker.h"
#import "RoutineCodes.h"
#import "Controller.h"

#define DEFAULT_CT_VEL 80.0


@implementation CTStaff


/*******************************/
- (id)init {
    self = [super init];
    if (self) {
        dynamicMarkers = [[NSMutableArray alloc] initWithCapacity:4];
        
    }
    return self;
}
/*******************************/

- (void)setStaffID:(int)theID { staffID = theID; }
- (int)staffID { return staffID; }
/*******************************/
- (void)addDynamicMarker:(int)dyn :(float)bPos :(int)device
{
    DynamicMarker *dynM = [[DynamicMarker alloc] init];
	if (device == CONTIMBRE_OUT) [dynM setDynamicValue:[CTStaff valueFromCTDynamic:dyn]];
	else [dynM setDynamicValue:[CTStaff valueFromDynamic:dyn]];
    [dynM setScorePos:bPos];
    if (bPos < 1.0 && [dynamicMarkers count] == 0) {
        DynamicMarker *dyn2 = [[DynamicMarker alloc] init];
        [dyn2 setDynamicValue:DEFAULT_CT_VEL];
        [dyn2 setScorePos:0.0];
        [self addMarker:dyn2];
    }
    [self addMarker:dynM];
	if ([CTStaff isDoubleDynamic:dyn]) {
    	DynamicMarker *dyn3 = [[DynamicMarker alloc] init];
		if (device == CONTIMBRE_OUT) [dyn3 setDynamicValue:[CTStaff secondValueFromCTDynamic:dyn]];
		else [dyn3 setDynamicValue:[CTStaff secondValueFromDynamic:dyn]];
		[dyn3 setScorePos:bPos + .25];  // .25 beats later
        [self addMarker:dyn3];
	}
}
/*******************************/
- (void)addMarker:(DynamicMarker *)dyn
{
    int counter = 0;
    float bPos = [dyn scorePos];
    if (![dynamicMarkers count]) [dynamicMarkers addObject:dyn];
    else {
        NSEnumerator *enum1 = [dynamicMarkers objectEnumerator];
        DynamicMarker *lastD;
        while ((lastD = [enum1 nextObject])) {
            if ([lastD scorePos] > bPos) {
                [dynamicMarkers insertObject:dyn atIndex:counter];
                return;
            }
            counter++;
        }
        [dynamicMarkers addObject:dyn];
    }
}
/*******************************/
- (void)addCrescMarker:(float)scoreStart :(float)scoreDur
{
    if (scoreDur > 0.0) {
        DynamicMarker *dyn1 = [[DynamicMarker alloc] init];
        [dyn1 setDynamicType:CRESC_START];
        [dyn1 setScorePos:scoreStart];
        [self addMarker:dyn1];
        DynamicMarker *dyn2 = [[DynamicMarker alloc] init];
        [dyn2 setDynamicType:CRESC_END];
        [dyn2 setScorePos:scoreStart + scoreDur];
        [self addMarker:dyn2];
    }
    else {
        DynamicMarker *dyn1 = [[DynamicMarker alloc] init];
        [dyn1 setDynamicType:DIM_START];
        [dyn1 setScorePos:scoreStart + scoreDur];
        [self addMarker:dyn1];
        DynamicMarker *dyn2 = [[DynamicMarker alloc] init];
        [dyn2 setDynamicType:DIM_END];
        [dyn2 setScorePos:scoreStart];
        [self addMarker:dyn2];
    }
}
/*******************************/
- (float)findVelocityAt:(float)sPos
{
    float velocity = DEFAULT_CT_VEL;
    NSEnumerator *enum1 = [dynamicMarkers objectEnumerator];
    DynamicMarker *lastD;
    while ((lastD = [enum1 nextObject])) {
        if ([lastD scorePos] > sPos) return velocity;
        velocity = [lastD dynamicValue];
    }
    return velocity;
    
}
/*******************************/

+ (float)valueFromCTDynamic:(int)dyn
{
    switch (dyn) {
        case FFFF: return 127.0;
        case FFF: return 127.0;
        case FF: return 112.0;
        case FORTE: return 96.0;
        case MF: return 80.0;
        case MP: return 64.0;
        case PIANO: return 48.0;
        case PP: return 32.0;
        case PPP: return 16.0;
        case PPPP: return 10.0;
        case SFZ: return 112.0;
        case SF: return 112.0;
        case SFFZ: return 127.0;
        case SFFP: return 127.0;
        case FZ: return 112.0;
        case SFP: return 112.0;
        case FP: return 96.0;
        case FFP: return 112.0;
        case FFFP: return 127.0;
        case FPP: return 96.0;
        case FFPP: return 112.0;
        case FFFPP: return 127.0;
        case FPPP: return 96.0;
        case FFPPP: return 112.0;
        case FFFPPP: return 127.0;
        default: return DEFAULT_CT_VEL;
    }
    return DEFAULT_CT_VEL;
}
/*******************************/
+ (float)valueFromDynamic:(int)dyn
{
	Controller *cont = CONTROLLER;
    switch (dyn) {
        case FFFF:
        case FFF:
        case FF:
        case FORTE:
        case MF:
        case MP:
        case PIANO:
        case PP:
        case PPP:
        case PPPP: return (float)[cont dynamicValue:dyn];
        case SFZ:
        case SF:
        case SFFZ:
        case SFFP:
        case FZ:
        case FFFPPP:
        case FFFPP:
        case FFFP:
        case SFP: return (float)[cont dynamicValue:FFF];
        case FFP:
        case FFPP:
        case FFPPP: return (float)[cont dynamicValue:FF];
        case FP:
		case FPP:
        case FPPP: return (float)[cont dynamicValue:FORTE];
        default: return DEFAULT_CT_VEL;
    }
    return DEFAULT_CT_VEL;
}
/*******************************/
+ (BOOL)isDoubleDynamic:(int)dyn
{
    switch (dyn) {
        case SFZ:
        case SF:
        case SFFZ:
        case SFFP:
        case FZ:
        case SFP:
        case FP:
        case FFP:
        case FFFP:
        case FPP:;
        case FFPP:
        case FFFPP:
        case FPPP:
        case FFPPP:
        case FFFPPP:
			return YES;
    }
    return NO;
}
/*******************************/
+ (float)secondValueFromCTDynamic:(int)dyn
{
    switch (dyn) {
        case FFFF: return 127.0;
        case FFF: return 127.0;
        case FF: return 112.0;
        case FORTE: return 96.0;
        case MF: return 80.0;
        case MP: return 64.0;
        case PIANO: return 48.0;
        case PP: return 32.0;
        case PPP: return 16.0;
        case PPPP: return 10.0;
        case SFZ: return 80.0;
        case SF: return 80.0;
        case SFFZ: return 80.0;
        case SFFP: return 48.0;
        case FZ: return 80.0;
        case SFP: return 48.0;
        case FP: return 48.0;
        case FFP: return 48.0;
        case FFFP: return 48.0;
        case FPP: return 32.0;
        case FFPP: return 32.0;
        case FFFPP: return 32.0;
        case FPPP: return 16.0;
        case FFPPP: return 16.0;
        case FFFPPP: return 16.0;
        default: return DEFAULT_CT_VEL;
    }
    return DEFAULT_CT_VEL;
}
/*******************************/
+ (float)secondValueFromDynamic:(int)dyn
{
	Controller *cont = CONTROLLER;
    switch (dyn) {
        case FFFF:
        case FFF:
        case FF:
        case FORTE:
        case MF:
        case MP:
        case PIANO:
        case PP:
        case PPP:
        case PPPP: return (float)[cont dynamicValue:dyn];
        case SFZ:
        case SF:
        case SFFZ:
        case FZ: return (float)[cont dynamicValue:MF];
        case SFP:
		case SFFP:
        case FP:
        case FFP:
        case FFFP: return (float)[cont dynamicValue:PIANO];
        case FPP:
        case FFPP:
        case FFFPP: return (float)[cont dynamicValue:PP];
        case FPPP:
        case FFPPP:
        case FFFPPP:  return (float)[cont dynamicValue:PPP];
        default: return DEFAULT_CT_VEL;
    }
    return DEFAULT_CT_VEL;
}

/*******************************/
- (NSMutableArray *)dynamicMarkers { return dynamicMarkers; }
/**********************/
- (void)dealloc
{
    if (dynamicMarkers) {
        [dynamicMarkers removeAllObjects];
    }
}
/*******************************/

@end
