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


#import <Cocoa/Cocoa.h>

@class LayoutView;


@interface PageLayoutController : NSViewController {
    LayoutView *__weak pageLayoutView;
    NSBox *__weak layoutView;
    NSTextField *__weak tMarginText;
    NSTextField *__weak lMarginText;
    NSMatrix *__weak pagePositionOutlet;
    NSTextField *__weak scalingFactor;
    
}

@property (weak) IBOutlet NSBox *layoutView;
@property (weak) IBOutlet LayoutView *pageLayoutView;
@property (weak) IBOutlet NSMatrix *pagePositionOutlet;
@property (weak) IBOutlet NSTextField *scalingFactor;
@property (weak) IBOutlet NSTextField *tMarginText;
@property (weak) IBOutlet NSTextField *lMarginText;
@property (weak) IBOutlet NSTextField *oddPagesText;
@property (weak) IBOutlet NSTextField *evenPagesText;
@property (weak) IBOutlet NSTextField *oddEven0;
@property (weak) IBOutlet NSTextField *oddEven1;
@property (weak) IBOutlet NSTextField *topMargin;
@property (weak) IBOutlet NSTextField *leftMargin;
@property (weak) IBOutlet NSSlider *topMarginSlider;
@property (weak) IBOutlet NSSlider *leftMarginSlider;
@property (weak) IBOutlet NSSlider *oddPagesSlider;
@property (weak) IBOutlet NSSlider *evenPagesSlider;



@end
