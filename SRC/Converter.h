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

/************ 
CONTENTS OF FILE:
	interface for Converter (subClass of Object)
*************/
/*********************************************************************/

#import <Foundation/NSObject.h>
#import <AppKit/NSText.h>
@class Controller;
/*********************************************************************/
@interface Converter:NSObject
/*********************************************************************/
{
	id	controller;
}
/*********************************************************************/
- (id)init;
-(int) nWYCoord:(int)nAYCoord;
- (void)convertToNoteWriter:(NSMutableData *)outStream;
- (void)writeNWImagesOnPage:(NSMutableData *)outStream :(int)pNum;
- (void)setController:(Controller *)theController;
- (void)fillStaffArray:(int)pNum;
- (void)fillClefData:(int)pNum;
- (void)fillBraceData:(int)pNum;
- (void)fillBraceType:(int)pNum;
- (void)setMargins:(int)pNum;
- (void)setKeySig;
- (void)createNoteWriter:(NSMutableData *)outStream;
- (int)getNWFont:fontObj;
- (int)getNWFace:fontObj;
- (NSTextAlignment) getNWJust:textObj;
- (void)setQListInclude;
- (void)convertToQList:(NSMutableString *)stream;
- (void)writeDeltaTime:(float)dTime to:(NSMutableString *)stream;
- (void)pasteQList:imageList to:(NSMutableString *)stream;
- (void)pasteExplode:imageList to:(NSMutableString *)stream;
- (void)convertToExplode:(NSMutableString *)stream;
- (void)qlistHeader:(NSMutableString *)stream;
- (void)qlistTrailer:(NSMutableString *)stream;
- (void)explodeHeader:(NSMutableString *)stream;
- (void)explodeTrailer:(NSMutableString *)stream;
- (void)doConvertToNathan:(NSMutableArray *)imageList;
- (void)doConvertFromNathan:(NSMutableArray *)imageList;
- (int)nathanFromNormal:(int)rCode;
- (void)switchImages:newImage :oldImage inScore:score;
- (void)convertNotesToTablature:(NSMutableArray *)imageList;
- (void)convertLute:(NWNote *)oldImage;
- (void)shiftLuteNotesDown:(NSMutableArray *)imageList;
- (void)shiftLuteNotesUp:(NSMutableArray *)imageList;
//GUIDO
- (int)checkKeyChange:(NSMutableString *)stream :(int)mNum :(int)vNum :(int)oldKey
        :(BOOL)force;
-(void) convertToGuido:(NSMutableString *)gStream;
- (void)reorderList:(NSMutableArray *)theList;
- (void)guidoSpacer:(NSMutableString *)stream :(id)image;
- (void)writeGraphicVoice:(NSMutableString *)gStream :(NSMutableArray *)gList :(int)sNum;
- (void)checkOverlaps:(NSMutableArray *)gList;
- (void)newSorter:(NSMutableArray *)gList;
- (void)pasteGuido:(NSMutableArray *)imageList to:(NSMutableString *)stream;
- (void)convertToGuidoUsing:(NSMutableArray *)imageList into:(NSMutableString *)gStream;
- (void)convertAndSendSuiviScore:(ScoreView *)score;
- (void)convertToOM:(NSMutableString *)stream withScore:(ScoreView *)score;
- (void)convertAndSendBPFs:(ScoreView *)score;
@end
