/*********************************************************************/
/***** Copyright 1993-2008  Keith A. Hamel - All Rights Reserved *****/
/*****               ALL MATERIAL IN THIS FILE IS                *****/
/*****     THE EXCLUSIVE PROPERTY OF KEITH A. HAMEL AND MAY      *****/
/*****      NOT BE COPIED OR REPRODUCED IN ANY WAY OR FORM       *****/
/*********************************************************************/
/*********************************************************************/

@interface ScoreView(XML)

- (void)writeXMLData:(NSMutableString *)stream;
- (void)writeHeader:(NSMutableString *)stream;
- (void)writeTrailer:(NSMutableString *)stream;
- (void)writeDivider:(NSMutableString *)stream;
- (void)writeIdentification:(NSMutableString *)stream;
- (void)append:(NSMutableString *)string to:(NSMutableString *)stream;
- (void)writePageLayout:(NSMutableString *)stream;
- (void)writeDefaults:(NSMutableString *)stream;
- (void)writeAppearance:(NSMutableString *)stream;
- (void)writeFonts:(NSMutableString *)stream;
- (void)writeCredits:(NSMutableString *)stream;
- (void)writeTextOnPage:(int)pNum to:(NSMutableString *)stream;
- (void)writePartList:(NSMutableString *)stream;
- (void)writeParts:(NSMutableString *)stream;
- (void)writePart:(int)pNum measure:(int)mNum :(int *)clef :(int *)key to:(NSMutableString *)stream;
- (void)writeClef:(int)clef to:(NSMutableString *)stream;
- (void)writeTimeSig:(NWTimeSig *)ts to:(NSMutableString *)stream;
- (void)checkPrintData:(int)pNum :(int)mNum to:(NSMutableString *)stream;
- (int)systemDistanceAbove:(int)mNum;
- (void)buildBraceStructure;
- (void)displayBraceStructure;
- (void)writeStartsGroup:(int)sNum to:(NSMutableString *)stream;
- (void)writeEndsGroup:(int)sNum to:(NSMutableString *)stream;
- (int)getStartBrace:(int)sNum atLevel:(int)level;
- (int)getEndBrace:(int)sNum atLevel:(int)level;
- (int)calcLevel:(int)max :(int)start :(int)end;
- (BOOL)checkGroupBarline:(int)start :(int)level;
- (void)writeNotes:(MeasureInfo *)mInfo :(int)pNum :(int)mNum to:(NSMutableString *)stream;
- (void)writeBarline:(int)type :(int)pNum :(int)mNum :(MSpine *)spine to:(NSMutableString *)stream;
- (void)findDecresEndingIn:(int)mNum :(int)vNum;
- (void)buildPartStructure;
- (BOOL)crossesToNext:(int)whichStaff;
- (void)staffIsVisible:(int)gNum :(int)mNum :(BOOL *)wasVisible to:(NSMutableString *)stream;
@end
