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

@interface ScoreView(XML)

- (void)writeXMLData:(NSMutableString *)stream;
- (void)writeHeader:(NSMutableString *)stream;
- (void)writeTrailer:(NSMutableString *)stream;
- (void)writeDivider:(NSMutableString *)stream;
- (void)writeIdentification:(NSMutableString *)stream;
- (void)append:(NSString *)string to:(NSMutableString *)stream;
- (void)writePageLayout:(NSMutableString *)stream;
- (void)writeDefaults:(NSMutableString *)stream;
- (void)writeAppearance:(NSMutableString *)stream;
- (void)writeFonts:(NSMutableString *)stream;
- (void)writeCredits:(NSMutableString *)stream;
- (void)writeTextOnPage:(int)pNum to:(NSMutableString *)stream;
- (void)writePartList:(NSMutableString *)stream;
- (void)writeParts:(NSMutableString *)stream;
- (void)writePart:(int)pNum measure:(int)mNum :(int [])clef :(int [])key :(int)sStaff :(int)eStaff :(int [])staffType to:(NSMutableString *)stream;
- (void)writeClef:(int)clef :(int)num to:(NSMutableString *)stream;
- (void)writeTimeSig:(NWTimeSig *)ts to:(NSMutableString *)stream;
- (void)checkPrintData:(int)sNum :(int)eNum :(int)mNum to:(NSMutableString *)stream;
- (int)systemDistanceAbove:(int)mNum;
- (void)buildBraceStructure;
- (void)displayBraceStructure;
- (void)writeStartsGroup:(int)sNum to:(NSMutableString *)stream;
- (void)writeEndsGroup:(int)sNum to:(NSMutableString *)stream;
- (int)getStartBrace:(int)sNum atLevel:(int)level;
- (int)getEndBrace:(int)sNum atLevel:(int)level;
- (int)calcLevel:(int)max :(int)start :(int)end;
- (BOOL)checkGroupBarline:(int)start :(int)level;
- (void)writeNotesMultiStaff:(MeasureInfo *)mInfo :(int)sNum :(int)eNum :(int)mNum :(int [])clef :(int [])key to:(NSMutableString *)stream;
- (void)writeBarline:(int)type :(int)pNum :(int)mNum :(MSpine *)spine to:(NSMutableString *)stream;
- (void)findDecresEndingIn:(int)mNum :(int)vNum;
- (void)buildPartStructure;
- (BOOL)crossesToNext:(int)whichStaff;
- (void)staffIsVisible:(int)gNum :(int)mNum :(BOOL *)wasVisible to:(NSMutableString *)stream;
- (void)writePartData:(int)partNumber :(int)startStaff :(int)endStaff to:(NSMutableString *)stream;
- (void)multiStaffIsVisible:(int)gNum :(int)num :(int)mNum :(BOOL *)wasVisible to:(NSMutableString *)stream;
- (void)generateCrossStaffArray:(int)sNum :(int)eNum :(int)mNum :(NSMutableArray *)array;
- (float)transferExtraVoice:(int)mNum :(int)sNum :(int)voiceInPart :(NSMutableArray *)crossArray :(MeasureInfo *)mInfo :(int [])clef :(int [])key to:(NSMutableString *)stream;
- (void)checkForClefs:(int)mNum :(int)sNum :(float)bPos :(int [])clef to:(NSMutableString *)stream;
- (void)buildCData:(int)mNum :(int)sNum :(int)eNum :(MeasureInfo *)mInfo;
- (int)fillGap:(int)mNum :(int)sNum :(int)eNum :(float)start :(float)end :(float)bMult :(NSMutableArray *)array :(int)counter;
- (void)buildStaffTypeStructure:(int)sStaff :(int)eStaff;
- (void)addStaffType:(int)index :(int)sType :(int)mNum :(float)bPos;
- (int)staffLinesFromCode:(int)code;
@end
