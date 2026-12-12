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

@class PageLayoutController;

@interface LayoutView:NSView
{
	NSRect paperRect;
	NSRect pageRect;
    IBOutlet id scaleOutlet;
    IBOutlet id scaleSlider;
    IBOutlet id portraitOutlet;
    IBOutlet id landscapeOutlet;
    IBOutlet id landscapeOutlet2;
    IBOutlet id paperOutlet;
    IBOutlet id textOutlet;

    IBOutlet id tMarginOutlet;
    IBOutlet id lMarginOutlet;
    IBOutlet id oddPagesOutlet;
    IBOutlet id evenPagesOutlet;
}

@property (nonatomic, assign) IBOutlet PageLayoutController *controllerOutlet;

- (id)initWithFrame:(NSRect)frameRect;
- (void)updateWith:pLayout;
- (IBAction)updateView:(id)sender;
- (void)setPaperRectFromScore;
- (void)setPageRectFromScore;
- (void)changeScale:sender;
- (void)setLayoutPaperSize:sender;
- (void)setPaperOrientation:sender;
- (NSPaperOrientation)orientation;
- (void)setSizeAndOrientationWith:(NSPrintInfo *)pInfo;
- (int)paperType;
- (void)setLayoutText:(NSPrintInfo *)pInfo;
- (void)setPaperSizeIn:(NSPrintInfo *)pInfo;
- (IBAction)doOddPages:(NSSlider *)sender;
- (IBAction)doEvenPages:(NSSlider *)sender;
- (IBAction)doLeftMargin:(NSSlider *)sender;
- (IBAction)doTopMargin:(id)sender;

@end
