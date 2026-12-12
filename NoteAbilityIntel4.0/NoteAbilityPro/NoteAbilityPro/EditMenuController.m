//
//  EditMenuController.m
//  NoteAbilityPro
//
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

#import "EditMenuController.h"
#import "NWAll.h"

@interface EditMenuController ()

@end

@implementation EditMenuController

@synthesize delegate, arrowDirection, linkButton, lastRect;

#define CARET_OFFSET 30.0
#define MENU_HEIGHT 100.0
#define INSET_MARGIN 5.0

enum {ARROW_BELOW = -1, ARROW_ABOVE = 1 };

- (void)viewDidLoad {
    [super viewDidLoad];
}

- (IBAction)doAction:(NSButton *)sender
{
    if (delegate)
    {
        [delegate doEditOperation:sender];
    }
}

- (void)adjustFrame:(NSRect)location in:(ScoreView *)score
{
    CGFloat width = self.view.bounds.size.width;
    CGFloat height = self.view.bounds.size.height;
    CGFloat pScale = [score pageScale];
    NSRect visible = [score documentUnscaledVisibleRect];
    pScale = 1.0;
    NSPoint pin = NSMakePoint(NSMidX(location), NSMaxY(location));
    lastRect = location;
    if (pin.y * pScale + MENU_HEIGHT + CARET_OFFSET > CGRectGetMaxY(visible)) { // place it below
        pin = CGPointMake(CGRectGetMidX(location), CGRectGetMinY(location));
        self.view.frame = CGRectMake(pin.x * pScale - (width * 0.5), pin.y * pScale - MENU_HEIGHT - CARET_OFFSET, width, height);
        arrowDirection = ARROW_BELOW;
    }
    else {
        self.view.frame = CGRectMake(pin.x * pScale - (width * 0.5), pin.y * pScale + CARET_OFFSET, width, height);
        arrowDirection = ARROW_ABOVE;

    }
    if (self.view.frame.origin.x < visible.origin.x) {
        self.view.frame = CGRectMake(visible.origin.x * pScale + INSET_MARGIN, self.view.frame.origin.y, width, height);
    }
    if (CGRectGetMaxX(visible) < CGRectGetMaxX(self.view.frame)) {
        self.view.frame = CGRectMake(CGRectGetMaxX(visible) - width - INSET_MARGIN, self.view.frame.origin.y, width, height);
    }
}
- (void)scaleLocation:(ScoreView *)score
{
    [self adjustFrame:lastRect in:score];

}

@end
