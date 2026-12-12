//
//  EditButton.m
//  NoteAbilityPro
//
//  Created by Keith Hamel on 7/4/20.
//  Copyright © 2020 Keith Hamel. All rights reserved.
//

#import "EditButton.h"

@implementation EditButton

- (void)drawRect:(NSRect)dirtyRect {
    [super drawRect:dirtyRect];
    
    // Drawing code here.
}

- (void)awakeFromNib
{
    [super awakeFromNib];
    NSImage *buttonImage = [NSImage imageNamed:@"greenButton.png"];
    self.buttonType = NSButtonTypeMomentaryLight;
    buttonImage = [buttonImage stretchableImageWithLeftCapWidth:(int)(buttonImage.size.width+1)>>1 topCapHeight:0];
    NSImage *buttonPressedImage = [[NSImage imageNamed:@"ltGreenButton.png"] stretchableImageWithLeftCapWidth:(int)(buttonImage.size.width+1)>>1 topCapHeight:0.0];
    
    [self setBackgroundImage:buttonImage forState:UIControlStateNormal];
    [self setBackgroundImage:buttonPressedImage forState:UIControlStateHighlighted];
    [self setBackgroundImage:buttonPressedImage forState:UIControlStateSelected];
    self.adjustsImageWhenHighlighted = NO;
    
}

@end
