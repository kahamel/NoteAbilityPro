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
#import "AnteScrollingView.h"

@interface AntescofoView : NSView <NSWindowDelegate>
{
    int layout;
    float scale;
    NSMutableArray *noteList;
    NSMutableArray *staffList;
    NSTimer *scroller;
    IBOutlet AnteScrollingView *musicView;
    IBOutlet NSScrollView *scrollView;
//    NSDate *lastEventTime;
    IBOutlet NSButton *animationButton;
    IBOutlet NSSlider *keySlider;
//    IBOutlet NSDrawer *dataDrawer;
    int asKey;
    double startingTime;
    BOOL isRunning;
}

- (void)drawKeySig:(float)leftStaff;
- (void)drawTime;
- (IBAction)changeLayout:(id)sender;
- (void)addLabelToList:(NSString *)str;
- (void)addNoteToList:(int)pitch :(int)vel;
- (void)addNoteOff:(int)pitch :(int)vel;
- (void)addMissedNoteToList:(NSArray *)array;
- (void)update:(NSTimer *)timer;
- (void)startAnimation;
- (IBAction)changeScale:(id)sender;
- (int)asKey;
- (void)endBang;
- (IBAction)stopScroll:(id)sender;
- (IBAction)nextLabel:(id)sender;
- (IBAction)prevLabel:(id)sender;
- (IBAction)nextEvent:(id)sender;
- (IBAction)prevEvent:(id)sender;
- (IBAction)suiviOnOff:(id)sender;
- (IBAction)naProLink:(id)sender;
- (IBAction)restoreTempo:(id)sender;
- (void)setKeyTo:(int)value;
- (void)addNoteToList:(int)pitch :(int)vel withTime:(float)time;
- (void)addMissedNoteToListWithTime:(NSArray *)array;
- (void)addNoteOff:(int)pitch :(int)vel withTime:(float)time;
- (void)addLabelToList:(NSString *)s withTime:(float)time;
- (IBAction)increaseStaves:(id)sender;
- (IBAction)showDrawer:(id)sender;
- (void)addGFWDToList:(NSString *)s withTime:(float)time;
- (void)addGroupToList:(NSString *)name :(NSString *)fName :(NSString *)data withTime:(float)time;
- (void)addNoteOnOff:(int)pitch :(int)vel withTime:(float)time;
- (void)addActionToList:(NSMutableArray *)dataList;
- (void)addActionDirectToList:(NSMutableArray *)dataList;
- (void)addEventToList:(NSMutableArray *)dataList;
- (void)startMonitor;
@end
