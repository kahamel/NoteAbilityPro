//
//  LeftSideView.m
//  NoteAbilityPro
//
//  Created by Keith Hamel on 4/3/13.
//  Copyright (c) 2013 Keith Hamel. All rights reserved.
//

#import "LeftSideView.h"

@implementation LeftSideView

- (id)initWithFrame:(NSRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code here.
    }
    
    return self;
}

- (void)drawRect:(NSRect)dirtyRect
{
    NSRect bounds = [self bounds];
    [[NSColor redColor] set];
    NSRectFill(bounds);
}

@end
