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


#import <AppKit/AppKit.h>

@interface PreviewView : NSView
{
	float lastvp, lasthp;
	NSMutableArray *hGuideList;
	NSMutableArray *vGuideList;

}

- (void)undrawEditRect:(int)numRects :(int *)pList :(const NSRect *)rList;
- (void)drawAllEditRects:(int)numRects :(int *)pList :(const NSRect *)rList last:(BOOL)drawLast;

@end

@interface PreviewView(Ruler)

- (void)setRulerOffsets;
- (void)removeRulers;
- (void)createRulers;
- (void)updateRuler;
- (void)updateRulers:(NSPoint)thePoint;
- (void)loadGuides;
- (void)saveGuides;
- (void)saveVGuides:(NSRulerView *)aRuler;
- (void)saveHGuides:(NSRulerView *)aRuler;

- (BOOL)rulerView:(NSRulerView *)aRulerView
    shouldMoveMarker:(NSRulerMarker *)aMarker;
- (float)rulerView:(NSRulerView *)aRulerView
    willMoveMarker:(NSRulerMarker *)aMarker
    toLocation:(float)location;
- (void)rulerView:(NSRulerView *)aRulerView
    didMoveMarker:(NSRulerMarker *)aMarker;
- (BOOL)rulerView:(NSRulerView *)aRulerView
    shouldRemoveMarker:(NSRulerMarker *)aMarker;
- (void)rulerView:(NSRulerView *)aRulerView
    didRemoveMarker:(NSRulerMarker *)aMarker;
- (BOOL)rulerView:(NSRulerView *)aRulerView
    shouldAddMarker:(NSRulerMarker *)aMarker;
- (float)rulerView:(NSRulerView *)aRulerView
    willAddMarker:(NSRulerMarker *)aMarker
    atLocation:(float)location;
- (void)rulerView:(NSRulerView *)aRulerView
    didAddMarker:(NSRulerMarker *)aMarker;
- (void)rulerView:(NSRulerView *)aRulerView
    handleMouseDown:(NSEvent *)theEvent;
- (void)rulerView:(NSRulerView *)aRulerView
    willSetClientView:(NSView *)newClient;


@end
