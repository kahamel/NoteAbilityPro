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

#import "NWAll.h"


@implementation FontView
/*********************************************************************/
- (id)initWithFrame:(NSRect)frameRect
{
    self = [super initWithFrame:frameRect];
    if (self) newFont = TEXT_FONT;
    return self;
}
/*********************************************************************/
- (IBAction)chooseFont:(id)sender
{
    newFont = (int)[(NSButton *)sender tag];
    [[self window] makeFirstResponder:self];
     switch (newFont) {
        case TEXT_FONT: 
            [[NSFontManager sharedFontManager] setSelectedFont:[preferencesOutlet textFont] isMultiple:NO];
            [[NSFontManager sharedFontManager] orderFrontFontPanel:self];
            break;
        case LYRIC_FONT: 
            [[NSFontManager sharedFontManager] setSelectedFont:[preferencesOutlet lyricFont] isMultiple:NO];
            [[NSFontManager sharedFontManager] orderFrontFontPanel:self];
            break;
        case PAGENUM_FONT: 
            [[NSFontManager sharedFontManager] setSelectedFont:[preferencesOutlet pageNumberFont] isMultiple:NO];
            [[NSFontManager sharedFontManager] orderFrontFontPanel:self];
            break;
        case MEASURENUM_FONT: 
            [[NSFontManager sharedFontManager] setSelectedFont:[preferencesOutlet measureNumberFont] isMultiple:NO];
            [[NSFontManager sharedFontManager] orderFrontFontPanel:self];
            break;
        case STAFF_FONT: 
            [[NSFontManager sharedFontManager] setSelectedFont:[preferencesOutlet staffFont] isMultiple:NO];
            [[NSFontManager sharedFontManager] orderFrontFontPanel:self];
            break;
        case TAB_FONT: 
            [[NSFontManager sharedFontManager] setSelectedFont:[preferencesOutlet tablatureFont] isMultiple:NO];
            [[NSFontManager sharedFontManager] orderFrontFontPanel:self];
            break;
    }
    [self display];
}
/***************************/
- (BOOL)acceptsFirstResponder
{
    return YES;
}
/*******************************/
- (void)changeFont:(id)sender
{
    switch (newFont) {
        case TEXT_FONT: [preferencesOutlet changeTextFont:sender]; break;
        case LYRIC_FONT: [preferencesOutlet changeTheLyric:sender]; break;
        case STAFF_FONT: [preferencesOutlet changeTheStaffFont:sender]; break;
        case MEASURENUM_FONT: [preferencesOutlet changeMNumFont:sender]; break;
        case PAGENUM_FONT: [preferencesOutlet changePNumFont:sender]; break;
        case TAB_FONT: [preferencesOutlet changeTabFont:sender]; break;
    }
    [self display];
}
/*********************************************************************/
- (void)drawRect:(NSRect)rects
{
    float xStart = 10.0;
    float yStart = 10.0;
    [[NSColor whiteColor] set];
    NSRectFill([self bounds]);
    [[NSColor blackColor] set];
    NSFrameRectWithWidth([self bounds], 1.0);
    switch(newFont) {
        case TEXT_FONT:
            if ([preferencesOutlet textFont]) [DRAWER placeCharAt:"Text Font" : xStart : yStart : [preferencesOutlet textFont]];
            break;
        case LYRIC_FONT:
            if ([preferencesOutlet lyricFont]) [DRAWER placeCharAt:"Lyric - Font" : xStart : yStart : [preferencesOutlet lyricFont]];
            break;
        case STAFF_FONT:
            if ([preferencesOutlet staffFont]) [DRAWER placeCharAt:"Flute 1" : xStart : yStart : [preferencesOutlet staffFont]];
            break;
        case MEASURENUM_FONT:
           if ([preferencesOutlet measureNumberFont]) 
                [DRAWER placeCharAt:"125" : xStart : yStart : [preferencesOutlet measureNumberFont]];
            break;
        case PAGENUM_FONT: 
            if ([preferencesOutlet pageNumberFont]) 
                [DRAWER placeCharAt:"28" : xStart : yStart : [preferencesOutlet pageNumberFont]];
            break;
        case TAB_FONT: 
            if ([preferencesOutlet tablatureFont]) 
                [DRAWER placeCharAt:"3" : xStart : yStart : [preferencesOutlet tablatureFont]];
            break;
    }
}
/*********************************************************************/
@end
