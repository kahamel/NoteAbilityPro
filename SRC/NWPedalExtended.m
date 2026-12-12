//
//  NWPedalExtended.m
//  NoteAbilityIntel
//
//  Created by Keith Hamel on 5/7/13.
//  Copyright 2013 __MyCompanyName__. All rights reserved.
//

#import "NWPedalExtended.h"


@implementation NWPedalExtended


/*******************************/
- (id)init
{
    [super init];
    routineCode = EXTEND_PEDAL;
    numCP = 3;  // start with 2 and increase as needed...
    return self;
}


- (void)drawImage
{
    if (NSIntersectsRect(imageBounds,updateRect)) {
        
        [self setLineColor];
	}
}

@end
