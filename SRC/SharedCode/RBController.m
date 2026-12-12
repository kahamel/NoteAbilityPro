//
//  MainController.m
//  RollOverButtonTest
//
//  Created by Andreas on Fri Jan 30 2004.
//  Copyright (c) 2004 Andreas Mayer. All rights reserved.
//

#import "RBController.h"
#import "AMRollOverButtonCell.h"



@implementation RBController

- (void)awakeFromNib
{
	if (menu1 && button1) {
		[[button1 cell] setMenu:menu1];
		[[button1 cell] setShowArrow:YES];
		[[button1 superview] setNeedsDisplayInRect:[button1 frame]];
//		[button1 sizeToFit];
		[button1 setNeedsDisplay:YES];
		[[button1 cell] setPopUpMenuDelay:0.1];
	}
	if (menu2 && button2) {
		[[button2 cell] setMenu:menu2];
		[[button2 cell] setShowArrow:YES];
		[[button2 superview] setNeedsDisplayInRect:[button2 frame]];
//		[button2 sizeToFit];
		[button2 setNeedsDisplay:YES];
		[[button2 cell] setPopUpMenuDelay:0.1];
	}
	if (menu3 && button3) {
		[[button3 cell] setMenu:menu3];
		[[button3 cell] setShowArrow:YES];
		[[button3 superview] setNeedsDisplayInRect:[button3 frame]];
//		[button3 sizeToFit];
		[button3 setNeedsDisplay:YES];
		[[button3 cell] setPopUpMenuDelay:0.1];
	}
	if (menu4 && button4) {
		[[button4 cell] setMenu:menu4];
		[[button4 cell] setShowArrow:YES];
		[[button4 superview] setNeedsDisplayInRect:[button4 frame]];
//		[button4 sizeToFit];
		[button4 setNeedsDisplay:YES];
		[[button4 cell] setPopUpMenuDelay:0.1];
	}
	if (menu5 && button5) {
		[[button5 cell] setMenu:menu5];
		[[button5 cell] setShowArrow:YES];
		[[button5 superview] setNeedsDisplayInRect:[button5 frame]];
//		[button5 sizeToFit];
		[button5 setNeedsDisplay:YES];
		[[button5 cell] setPopUpMenuDelay:0.1];
	}
	if (menu6 && button6) {
		[[button6 cell] setMenu:menu6];
		[[button6 cell] setShowArrow:YES];
		[[button6 superview] setNeedsDisplayInRect:[button6 frame]];
//		[button6 sizeToFit];
		[button6 setNeedsDisplay:YES];
		[[button6 cell] setPopUpMenuDelay:0.1];
	}
	if (menu7 && button7) {
		[[button7 cell] setMenu:menu7];
		[[button7 cell] setShowArrow:YES];
		[[button7 superview] setNeedsDisplayInRect:[button7 frame]];
//		[button7 sizeToFit];
		[button7 setNeedsDisplay:YES];
		[[button7 cell] setPopUpMenuDelay:0.1];
	}
}

@end
