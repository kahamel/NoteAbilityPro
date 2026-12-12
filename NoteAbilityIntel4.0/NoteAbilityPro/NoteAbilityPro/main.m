//
//  main.m
//  NoteAbilityPro
//
//  Created by Keith Hamel on 9/23/12.
//  Copyright (c) 2012 Keith Hamel. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import "NAApp.h"

/*

int main(int argc, char *argv[])
{
    NSArray *topLevel;
    [NAApp sharedApplication];

    if ([[NSBundle mainBundle] loadNibNamed:@"NA" owner:NSApp topLevelObjects:&topLevel]) {
        [topLevel retain];
        [NSApp run];
    }
    [topLevel release];
    [NSApp release];
    exit(0);

}
*/
int main(int argc, const char * argv[]) {
    return NSApplicationMain(argc, argv);
}

int NSApplicationMain(int argc, const char *argv[])
{
    [NAApp sharedApplication];
   if ([[NSBundle mainBundle]  loadNibNamed:@"NA" owner:NSApp topLevelObjects:nil]) {
        [NSApp run];
    }
    exit(0);
}
