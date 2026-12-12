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



#import "EnsembleView.h"
#import "InstrumentController.h"
#import "QuickScoreController.h"

#import "NWAll.h"

@implementation EnsembleView

- (id)initWithFrame:(NSRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code here.
//		[[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(deleteInstrument:) name:@"DeleteInstrument" object:nil];
//		ensemble = [[NSMutableArray alloc] initWithCapacity:4];
    }
    return self;
}
- (BOOL)isFlipped { return YES; }
//- (NSMutableArray *)ensemble { return ensemble; }
/************/
- (void)drawRect:(NSRect)dirtyRect 
{
	
}


/************/
- (void)dealloc
{
}

/************/
@end
