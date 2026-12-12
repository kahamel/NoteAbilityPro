/********************************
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
********************************/


#import <Cocoa/Cocoa.h>
#import "NWTypes.h"
#import "NWImportBPF.h"
#import "KHMarker.h"
@class NWImportBPF;

@interface BreakPointView : NSView
{
	NSFont *font;
	NWImportBPF *currentBPF;
	NSTextField *messageOutlet;
	NSTextField *rangeOutlet;
	NSTextField *domainOutlet;
	NSTextField *rangeOffsetOutlet;
	NSTextField *yOutlet;
	NSTextField *xOutlet;
	NSTextField *markerOutlet;
	NSMatrix *displayLayerOutlet;
	NSTextField *bpfDurationOutlet;
	NSTextField *whichMarkerOutlet;
	NSStepper *markerStepper;
	int displayLayer;
}
- (void)incrementWhichMarker:(id)sender;
- (void)shiftMarker:(id)sender;
- (void)removeLastMarker:(id)sender;
- (void)removeAllMarkers:(id)sender;
- (void)removeThisMarker:(id)sender;
- (void)generateMarkers:(id)sender;
- (void)setDisplayLayer:(id)sender;
- (void)update:(id)sender;
- (NWImportBPF *)currentBPF;
- (void)loadBPF:(NWImportBPF *)bpf;
- (void)loadNextBPF:(id)sender;
- (void)saveBPFData:(id)sender;
- (void)clearBPF:(id)sender;
- (int)findHitBP:(NSPoint)cPoint :(NSMutableArray *)theArray;
- (void)constrainPoint:(NSPoint *)pos :(int)index :(float)dom :(NSMutableArray *)theArray;
- (int)insertNewPointAt:(NSPoint)pos :(float)d :(float)r :(float)rOff :(NSMutableArray *)theArray;
- (void)removePoint:(int)index :(NSMutableArray *)theArray;
- (void)pasteBPF:(id)sender;
- (void)newBPF:(id)sender;
- (void)stretchWindow:(id)sender;
- (void)shrinkWindow:(id)sender;
- (void)drawMarkers:(NSRect)frame :(float)domain;
- (void)constrainMarkerPoint:(NSPoint *)pos :(int)index :(float)dom;
- (void)adjustMarker:(KHMarker *)mark at:(int)index from:(float)previousX to:(float)currentX using:(float)width :(float)domain;
- (void)adjustBeatPointsFrom:(float)prevX to:(float)currentX withMarker:(int)index :(float)domain;
- (int)findHitMarker:(NSPoint)cPoint;
- (void)insertNewMarkerAt:(NSPoint)pos :(float)d;
- (void)insertNewMarkerAt:(float)xPos using:(NSString *)autoName;
- (void)countMarkers;
- (float)findMaxY;

@end
