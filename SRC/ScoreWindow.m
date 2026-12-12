/********************************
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
********************************/

#import "ScoreWindow.h"
#import "ScoreView.h"

@implementation ScoreWindow


- (ScoreView *)scoreDocument
{ 
	return scoreDocument;
}
- (void)setScoreDocument:(ScoreView *)doc
{
	scoreDocument = doc;
}

#if __MAC_OS_X_VERSION_MAX_ALLOWED >= 1070

- (BOOL)isRestorable { return YES; }


- (void)restoreStateWithCoder:(NSCoder *)coder
{
    [super restoreStateWithCoder:coder];
}

- (void)encodeRestorableStateWithCoder:(NSCoder *)coder
{
    [super encodeRestorableStateWithCoder:coder];
    if (scoreDocument && ([scoreDocument isKindOfClass:[ScoreView class]])) {
        NSString *path = [scoreDocument scoreName];
        NSUInteger pNum = [scoreDocument cPage];
        NSUInteger mNum = [scoreDocument cMeasure];
        NSUInteger gStaffNum = [scoreDocument gStaffNumber];
        CGFloat beatPos = [scoreDocument beatCounter];
        BOOL multiPage = [scoreDocument multiPageDisplay];
        NSRect frame = [self frame];
        NSString *frameStr = NSStringFromRect(frame);
        [coder encodeObject:path forKey:@"scoreName"];
        [coder encodeObject:frameStr forKey:@"frameStr"];
        [coder encodeInteger:pNum forKey:@"pNum"];
        [coder encodeInteger:mNum forKey:@"mNum"];
        [coder encodeInteger:gStaffNum forKey:@"gStaffNum"];
        [coder encodeFloat:beatPos forKey:@"beatPos"];
        [coder encodeBool:multiPage forKey:@"multiPage"];
   }
}


- (void)tryInvalidateRestorableState {
    if ([self respondsToSelector:@selector(invalidateRestorableState)]) {
        [self invalidateRestorableState];
    }
}

#endif


@end
