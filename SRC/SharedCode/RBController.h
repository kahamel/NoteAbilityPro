//
//  MainController.h
//  RollOverButtonTest
//
//  Created by Andreas on Fri Jan 30 2004.
//  Copyright (c) 2004 Andreas Mayer. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "AMRollOverButton.h"


@interface RBController : NSObject {
	IBOutlet NSWindow *theWindow;
	IBOutlet AMRollOverButton *button1;
	IBOutlet AMRollOverButton *button2;
	IBOutlet AMRollOverButton *button3;
	IBOutlet AMRollOverButton *button4;
	IBOutlet AMRollOverButton *button5;
	IBOutlet AMRollOverButton *button6;
	IBOutlet AMRollOverButton *button7;
	IBOutlet NSMenu *menu1;
	IBOutlet NSMenu *menu2;
	IBOutlet NSMenu *menu3;
	IBOutlet NSMenu *menu4;
	IBOutlet NSMenu *menu5;
	IBOutlet NSMenu *menu6;
	IBOutlet NSMenu *menu7;
}

@end
