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

#import "NWAll.h"
#import "XMLConverter.h"
#import "doXML.h"
/**************************************/

@implementation XMLConverter


/**************************************/
- init
{
    self = [super init];
    return self;    
}
/**************************************/
- (BOOL) readXMLFile:(NSString *)fileName
{
	int res = processXML([fileName UTF8String]);
	if (res) {
		[[controller guidoConverter] readGuidoFile:"/tmp/xml2guido.gmn"];
	}
	return YES;
}
/**************************************/
- (void)writeXMLUsingScore:(ScoreView *)score into:(NSMutableString *)stream
{
	NSLog(@"Building XML...");
	[score writeXMLData:stream];
}
/****************************************/
- (void)setController:(Controller *)theController
{
    controller = theController;
}
/****************************************/
- (void)dealloc
{
#ifdef DEBUG_NA
	NSLog(@"DEALLOC NoteWriterConverter\n");
#endif	

}
/****************************************/

@end
