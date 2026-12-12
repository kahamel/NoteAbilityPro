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

@class VelocityData;
@class ScoreView;



@interface VelocityView : NSView


{
    float magScale;
    float maxLoc;
    NSFont *font;
    NSMutableArray *localList;
    NSMutableArray *measureList;
    NSMutableArray *playList;
    IBOutlet NSScrollView *enclosingScrollView;
    IBOutlet NSTextField *velocityLabel;
    IBOutlet NSButton *playButton;
    int selectedTool;
    NSColor *measureColor;
    NSRect selectionRect;
    BOOL isPlaying;
    
    
    
}
- (void)setSelected:(BOOL)yesOrNo;
- (void)drawVelocities;
- (void)drawMeasures;

- (IBAction)loadNotes:(id)sender;
- (IBAction)clearNotes:(id)sender;
- (IBAction)changeMagnification:(id)sender;
- (IBAction)scaleVelocities:(id)sender;
- (IBAction)revertNotes:(id)sender;
- (IBAction)saveChanges:(id)sender;
- (IBAction)selectTool:(id)sender;
- (IBAction)playNotes:(id)sender;

- (int)findLastMeasure;
- (int)findFirstMeasure;
- (void)buildVelMeasure:(NSMutableArray *)mList :(int)startM :(int)endM :(float)firstBeat :(ScoreView *)score;
- (VelocityData *)findHitMarker:(NSPoint)cPoint;
- (void)adjustVelsUsing:(NSPoint)checkPoint1 to:(NSPoint)checkPoint2;

- (void)doAddition;
- (void)doSubtraction;
- (void)doExpansion;
- (void)doCompression;
- (void)drawCurve;

- (void)drawMouse:(NSEvent *)theEvent;
- (void)selectionMouse:(NSEvent *)theEvent;
- (void)drawEditRect:(NSEvent *)nextEvent;

- (void)lineMouse:(NSEvent *)theEvent;
- (void)curveMouse:(NSEvent *)theEvent;
- (void)selectImagesInRect:(NSRect)selectionRect;

- (void)checkForPointInCurve;
- (void)stopPlaying;
- (void)scoreLeaving:(ScoreView *)byeScore;
- (void)calculateInitialMag;
- (void)calculateMeasureData:(NSMutableArray *)eList :(int)mNum :(float)beatPos;

@end
