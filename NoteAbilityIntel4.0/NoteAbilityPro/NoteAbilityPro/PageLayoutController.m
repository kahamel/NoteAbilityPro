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


#import "PageLayoutController.h"
#import "LayoutView.h"
#import "NWAll.h"

@interface PageLayoutController ()

@end

@implementation PageLayoutController


@synthesize pagePositionOutlet;
@synthesize scalingFactor;
@synthesize tMarginText;
@synthesize lMarginText;
@synthesize layoutView;
@synthesize evenPagesText;
@synthesize oddPagesText;
@synthesize topMargin, topMarginSlider, leftMargin, leftMarginSlider;
@synthesize oddEven0, oddEven1, oddPagesSlider, evenPagesSlider;

@synthesize pageLayoutView;

extern int measurementUnit;
extern float measureDiv[];

//#define MINI_MUL (measureDiv[measurementUnit] / scale)

- (id)initWithNibName:(NSString *)nibNameOrNil bundle:(NSBundle *)nibBundleOrNil
{
    self = [super initWithNibName:nibNameOrNil bundle:nibBundleOrNil];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

#define SLIDER_MAX 4.0
#define SLIDER_MIN -4.0

- (void)awakeFromNib
{
    [super awakeFromNib];
    
    float mMult = (INCH / measureDiv[measurementUnit]);
    if (measurementUnit != NSInchUnit) {
        if (measurementUnit == NSInchUnit) {
             [oddPagesText setStringValue:@"In."];
             [evenPagesText setStringValue:@"In."];
             [tMarginText setStringValue:@"In."];
             [lMarginText setStringValue:@"In."];
         }
         else if (measurementUnit == NSCentimeterUnit) {
             [oddPagesText setStringValue:@"cm"];
             [evenPagesText setStringValue:@"cm"];
             [tMarginText setStringValue:@"cm"];
             [lMarginText setStringValue:@"cm"];
        }
         else if (measurementUnit == NSPointUnit) {
             [oddPagesText setStringValue:@"Pt."];
             [evenPagesText setStringValue:@"Pt."];
             [tMarginText setStringValue:@"Pt."];
             [lMarginText setStringValue:@"Pt."];
         }
        else if (measurementUnit == NSPicaUnit) {
             [oddPagesText setStringValue:@"Pi."];
             [evenPagesText setStringValue:@"Pi."];
             [tMarginText setStringValue:@"Pi."];
             [lMarginText setStringValue:@"Pi."];
        }
        float val = [topMargin floatValue];
        topMarginSlider.maxValue = SLIDER_MAX * mMult;
        [topMarginSlider setFloatValue:quarterRound(val * mMult)];
        [topMargin setFloatValue:quarterRound(val * mMult)];
        val = [leftMargin floatValue];
        leftMarginSlider.maxValue = SLIDER_MAX * mMult;
        [leftMarginSlider setFloatValue:quarterRound(val * mMult)];
        [leftMargin setFloatValue:quarterRound(val * mMult)];
        val = [oddEven0 floatValue];
        oddPagesSlider.maxValue = SLIDER_MAX * mMult;
        oddPagesSlider.maxValue = -SLIDER_MIN * mMult;
        [oddPagesSlider setFloatValue:quarterRound(val * mMult)];
        [oddEven0 setFloatValue:quarterRound(val * mMult)];
        val = [oddEven1 floatValue];
        evenPagesSlider.maxValue = SLIDER_MAX * mMult;
        evenPagesSlider.maxValue = -SLIDER_MIN * mMult;
        [evenPagesSlider setFloatValue:quarterRound(val * mMult)];
        [oddEven1 setFloatValue:quarterRound(val * mMult)];
    }
}
/*******************************/
@end
