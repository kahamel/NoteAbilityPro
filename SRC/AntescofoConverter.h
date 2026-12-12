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
#import "AntescofoType.h"
@interface AntescofoConverter:NSObject
{
	Controller *controller;
	NSMutableArray *asArray;
	NSMutableArray *finalArray;
}
/*********************************************************************/
- (void)parseScore:(ScoreView *)score :(NSMutableString *)gString;
- (void)setMessage:(NSString *)mess :(NSMutableString *)gString;

- (void)setHeader:(NSMutableString *)gString;
- (void)identify:(NSString *)scoreName :(NSMutableString *)gString;
- (int)countNoteTo:(id)imageMatch inScore:(ScoreView *)score;
- (void)setController:(Controller *)theController;
- (void)generateTempoList;
- (void)generateASFile:(NSMutableString *)gString;
- (BOOL)isNoteRest:(AntescofoType *)data;
- (BOOL)shouldIncludeVoice:(int)whichVoice;
- (float)roundCheck:(float)dur :(float)beatPos;
- (void)parseFWDMessage:(AntescofoType *)data :(int)verbose :(float)pinPosition :(float)lastGFWD :(NSMutableString *)gString;
- (BOOL)isFwdType:(AntescofoType *)data;
- (void)fixFWDOverlap:(AntescofoType *)fwdData :(AntescofoType *)noteData :(int)index;
- (NSString *)extractDurationFrom:(NSString *)line adding:(float)add;
- (NSString *)stripGFWDName:(NSString *)inString :(float *)dur;
- (void)insertFWDData:(AntescofoType *)data;
- (void)loadMacros:(int)verbose :(NSMutableString *)gString;
- (NSString *)stripLFWDName:(NSString *)inString :(float *)loop;
- (void)findGFWDNotes:(NSString *)name at:(float)beatPos inList:(NSMutableArray *)noteList :(NSMutableString *)gString;
- (void)addMeasureMarkers:(int *)mCounter :(float)nextBeatLocation :(int *)tCounter :(int)tempoMax :(NSMutableString *)gString;
- (void)addTempoMarkers:(int *)tCounter :(float)nextBeatLocation :(int)mCounter :(int)tempoMax :(NSMutableString *)gString;
- (void)newInsertASData:(int)type :(int)value :(float)beatPos :(float)duration :(BOOL)hasFerm :(NSString *)asMessage :(int)trill :(float)yPos :(BOOL)mt :(int)tuplet :(int)inTimeOf;
- (void)buildFinalArray;
- (float)findNextMarkerAfter:(float)sPos;
- (void)collectAllNotesBetween:(float)start :(float)end;

- (void)addModifiedTempoFrom:(int)sMeasure :(int)eMeasure withDelay:(float)delay :(perfList *)perfArray inScore:(ScoreView *)score;
- (void)checkTempoSameMeasure:(int)mNum :(int)mCounter :(float)bMult :(float)time inScore:(ScoreView *)score;
- (void)createInterpolation:(int)interpStart :(int)mNum at:(float)time with:(float)bMult startingBeat:(float)sBeat inScore:(ScoreView *)score;
- (void)checkNextTempo:(int)mCounter :(float)startTime :(int)mNum :(float)bMult inScore:(ScoreView *)score;
- (void)sendTempoChangesIn:(int)mNum :(int)pNum at:(float)time with:(float)bMult inScore:(ScoreView *)score;

- (void)calculateRational:(AntescofoType *)data :(int *)num :(int *)denom;
- (void)calculateRestRational:(float)end :(float)start :(int *)num :(int *)denom;
@end

