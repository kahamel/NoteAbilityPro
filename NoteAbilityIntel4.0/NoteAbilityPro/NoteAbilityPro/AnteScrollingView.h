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
@class NWStaff;
@class AntescofoView;
@class NWSimpleNote;

@interface AnteScrollingView : NSView  <NSWindowDelegate, NSTableViewDataSource, NSTableViewDelegate>
{
    int layout;
    NSMutableArray *noteList;
    NSMutableArray *staffList;
    NSMutableArray *gfwdList;
    NSMutableArray *fatherNames;
    float scale;
    IBOutlet AntescofoView *asView;
    NSDate *startDate;
    BOOL isRunning;
    float divider;
    int gfwdStaves;
    float globalStartX;
    IBOutlet NSTextField *text1Outlet;
    IBOutlet NSTextField *text2Outlet;
    IBOutlet NSTextField *text3Outlet;
    IBOutlet NSTextField *fatherOutlet;
    IBOutlet NSTableView *gfwdTable;
}

- (void)addLabelToList:(NSString *)s;
- (void)addMissedNoteToList:(int)event :(int)pitch :(int)key;
- (void)addNoteToList:(int)pitch :(int)vel :(int)key;
- (void)createSingleStaff;
- (void)createDoubleStaff;
- (void)setLayout:(int)l;
- (void)setScale:(float)s;
- (NWStaff *)staff1;
- (NWStaff *)staff2;
- (void)addNoteOff:(int)pitch;
- (void)closeNoteOffs;
- (void)setIsRunning:(BOOL)yesOrNo;
- (void)doScroll;
- (void)setStartFrame;
- (void)clearNotes;

- (void)addNoteToList:(int)pitch :(int)vel :(int)key withTime:(float)time;
- (void)addNoteOff:(int)pitch withTime:(float)time;
- (void)addMissedNoteToList:(int)event :(int)pitch :(int)key withTime:(float)time;
- (void)addLabelToList:(NSString *)s withTime:(float)time;
- (void)addGFWDToList:(NSString *)s withTime:(float)time;
- (float)divider;
- (void)setDivider:(float)div;
- (void)drawGFWDStaves:(NSRect)drawBounds;
- (void)drawGFWDList;
- (void)increaseGFWDStaves:(int)add;
- (void)selectARow:(int)row;
- (NSString *)getValueUsing:(NWSimpleNote *)data fromTableColumn:(NSTableColumn*)column;
- (int)staffNumberFromFather:fName;
- (void)addNoteToList:(int)pitch :(int)vel :(int)key withDuration:(float)dur;
- (void)addNoteToList:(int)pitch :(int)vel :(int)key withTime:(float)time andDuration:(float)dur;
- (void)addGroupToList:(NSString *)name :(NSString *)fName :(NSString *)data withTime:(float)time;
- (NSString *)fatherNameAt:(int)index;
- (IBAction)loadData:(id)sender;
- (IBAction)saveData:(id)sender;
- (IBAction)printData:(id)sender;
- (void)writeData:(NSArchiver *)aCoder;
- (void)readData:(NSUnarchiver *)aCoder;

@end
