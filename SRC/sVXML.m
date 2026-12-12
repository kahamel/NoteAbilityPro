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

#import "NWAll.h"

/*********************************/

@implementation ScoreView(XML)


/*
	 NOTE - if the part involves two staves - we have to build an XML Part object where the data is reformed into voices based on beams and slurs
	 In this case all images have a staff associated with them - pass -1 if no staff info is required OR the staff number of the image
	 All images including dynamics etc -- should have a staff associate written
*/
#define NO_CLEF -1
#define NO_STAFF -1
int tabCount = 0;

static int topSystemMargin = 0;
static int lastSystemDistance = 0;
static int systemDistance = 0;
static int lMargin = 0;
static int prevBL = 0;
static int staffTypeCounter = 0;
static NSMutableArray *crescArray, *dimArray;
static NSMutableArray *masterStaffTypeArray;
#define CLEFS_PER_PART 4

static BOOL staffIsVisibleArray[40] = { YES, YES, YES, YES, YES, YES, YES, YES, YES, YES, 
										YES, YES, YES, YES, YES, YES, YES, YES, YES, YES, 
										YES, YES, YES, YES, YES, YES, YES, YES, YES, YES, 
										YES, YES, YES, YES, YES, YES, YES, YES, YES, YES };
static NSMutableArray *cData; // this is an array of 4 voices (1 for each multistaff part);
static int cDataCounter1, cDataCounter2, cDataCounter3, cDataCounter4;

/*********************************/
- (void)writeXMLData:(NSMutableString *)stream
{
	tabCount = 0;
	int i;
	NSMutableArray *sArray;
	crescArray = [[NSMutableArray alloc] initWithCapacity:4];
	dimArray = [[NSMutableArray alloc] initWithCapacity:4];
	cData = [[NSMutableArray alloc] initWithCapacity:4];
	masterStaffTypeArray = [[NSMutableArray alloc] initWithCapacity:CLEFS_PER_PART];
	for (i = 0; i < CLEFS_PER_PART; ++i) {
		sArray = [[NSMutableArray alloc] initWithCapacity:4];
		[masterStaffTypeArray addObject:sArray];
	}
//	for (i = 0; i < 4; ++i) {
//		[cData addObject:[[NSMutableArray alloc] initWithCapacity:2]];
//	}
	[self buildPartStructure];
	[self writeHeader:stream];
	[self writeIdentification:stream];
	[self writeDefaults:stream];
	[self writeCredits:stream];
	[self writePartList:stream];
	[self writeParts:stream];
	for (i = 0; i < CLEFS_PER_PART; ++i) [[masterStaffTypeArray objectAtIndex:i] removeAllObjects];
	masterStaffTypeArray = nil;
	crescArray = nil;
	dimArray = nil;
	[self writeTrailer:stream];
}
typedef struct PartStructure {
	int	partNumber;
	int	startStaff;
	int	endStaff;
} PartStructure;
int partCounter = 0;
int maxParts = 0;
PartStructure parts[MAX_STAVES];
#define NO_PART -1
/********************************/
- (BOOL)crossesToNext:(int)whichStaff
{
	NSEnumerator *enum1, *enum2, *enum3;
	Measure *measure;
	id note, bNote;
	int i;
	for (i = whichStaff * voicesPerStaff; i < whichStaff * voicesPerStaff + voicesPerStaff; ++i) {
		enum1 = [[voices objectAtIndex:i] objectEnumerator];
		while ((measure = [enum1 nextObject])) {
			enum2 = [[measure noteList] objectEnumerator]; 
			while ((note = [enum2 nextObject])) {
				if (isAnyNoteOrRest([note routineCode])) {
					if ([note beam]) {
						enum3 = [[[note beam] noteList] objectEnumerator];
						while ((bNote = [enum3 nextObject])) {
							if ([[bNote staffAssoc] gStaffNum] > whichStaff) {
								return YES;
							}
						}
					}
					if (isAnyNote([note routineCode])) {
						if ([note hasSlur] && [note slurObject]) {
							enum3 = [[[note slurObject] noteList] objectEnumerator];
							while ((bNote = [enum3 nextObject])) {
								if ([[bNote staffAssoc] gStaffNum] > whichStaff) {
									return YES;
								}
							}
						}
					}
				}
			}
		}				
	}
	return NO;
}
/********************************/
- (void)buildPartStructure
{
	int i;
	int maxStaves = (int)[voices count] / voicesPerStaff;
	partCounter = 0;
	parts[partCounter].partNumber = NO_PART;
	for (i = 0 ; i < maxStaves; ++i) {
		if ([self crossesToNext:i]) {
			parts[partCounter].partNumber = partCounter+1;
			parts[partCounter].startStaff = i;
			parts[partCounter].endStaff = i + 1;
//			NSLog(@"PART %d from %d to %d", parts[partCounter].partNumber,  parts[partCounter].startStaff, parts[partCounter].endStaff);
			partCounter++;
			++i;
		}
		else {
			parts[partCounter].partNumber = partCounter+1;
			parts[partCounter].startStaff = i;
			parts[partCounter].endStaff = i;
//			NSLog(@"PART %d from %d to %d", parts[i].partNumber,  parts[partCounter].startStaff, parts[partCounter].endStaff);
			partCounter++;
		}
	}
	parts[partCounter].partNumber = NO_PART;
	maxParts = partCounter;
}
/*********************************/
- (void)append:(NSString *)string to:(NSMutableString *)stream
{
	int i;
	for (i = 0; i < tabCount; ++i) [stream appendString:@"\t"];
	[stream appendString:string];
}
/*********************************/
/* write all the parts -- this has to be done staff by staff and measure by measure
1) write divisions -- use 1024 OR 
2) write attributes located in mInfo 
3) for measure -- look at voices 1 2 and 3...
4) if there are multiple voices use backup to move to the beginning of the measure
*/
/*********************************/
// allow up to 4 clefs and keysignatures for each part..
- (void)writeParts:(NSMutableString *)stream
{
//	int maxStaves = [voices count] / voicesPerStaff;
	int currentClef[CLEFS_PER_PART];
	int currentKey[CLEFS_PER_PART];
	int staffTypes[CLEFS_PER_PART] = {STAFF, STAFF, STAFF, STAFF};
	int maxMeasures = (int)[[voices objectAtIndex:0] count];
	int sStaff, eStaff;
//	NWStaff *staff;
	for (int i = 0; i < maxParts; ++i) {		// THIS WAS maxStaves....
		sStaff = parts[i].startStaff;
		eStaff = parts[i].endStaff;
		[self append:[NSString stringWithFormat:@"<part id=\"P%d\">\n", i+1] to:stream];
		tabCount++;
		for (int k = 0; k < CLEFS_PER_PART; ++k) {
			currentClef[k] = NO_CLEF;
			currentKey[k] = 0;
		}	
		for (int j = 0; j < [voices count] / voicesPerStaff; ++j) staffIsVisibleArray[j] = YES;
		
        if (eStaff >= sStaff) {
            for (int k = sStaff; k <= eStaff; ++k) {
                 staffTypes[k-sStaff] = STAFF;  // assume there are 5 line staves....
            }
        }
		[self buildStaffTypeStructure:sStaff :eStaff];
		staffTypeCounter = 0;
		for (int j = 0; j < maxMeasures; ++j) {
			[self writePart:i measure:j :currentClef :currentKey :sStaff :eStaff :staffTypes to:stream];
		}
		tabCount--;
		[self append:@"</part>\n" to:stream];
	}
}
/*********************************/
#define MIN_DIST 42.0
- (void)checkPrintData:(int)sNum :(int)eNum :(int)mNum to:(NSMutableString *)stream
{
	int topStaff, sDist, leftEdge, i;
	float staffDist;
	NWStaff *tStaff;
	System *system;
	int pageNum = [self measureStartsPage:mNum];
	if (pageNum != NO_PAGE) {  // ONLY DO THIS FOR THE FIRST PART....
		tStaff = [self topStaffOnPage:pageNum];
		topStaff = iRound([tStaff topLine] * TENTHS);
		leftEdge = iRound([tStaff x1] * TENTHS);
		if (pageNum == 0) 
			[self append:[NSString stringWithFormat:@"<print page-number=\"%d\">\n", pageNum + 1] to:stream];
		else 
			[self append:[NSString stringWithFormat:@"<print new-page=\"yes\" page-number=\"%d\">\n", pageNum + 1] to:stream];
		tabCount++;
		if (sNum == 0) {
			[self append:@"<system-layout>\n" to:stream];
			tabCount++;
			if (leftEdge != lMargin) {
				[self append:@"<system-margins>\n" to:stream];
				tabCount++;
				[self append:[NSString stringWithFormat:@"<left-margin>%d</left-margin>\n", (leftEdge - lMargin)] to:stream];	
				[self append:@"<right-margin>0</right-margin>\n" to:stream];
				tabCount--;
				[self append:@"</system-margins>\n" to:stream];
			}
			[self append:[NSString stringWithFormat:@"<top-system-distance>%d</top-system-distance>\n", (topSystemMargin - topStaff) + systemDistance] to:stream];	
			tabCount--;
			[self append:@"</system-layout>\n" to:stream];
		}
		else {
			system = [self findSystemFromMeasure:mNum];
			for (i = sNum; i <= eNum; ++i) {
				[self append:[NSString stringWithFormat:@"<staff-layout number=\"%d\">\n", i-sNum+1] to:stream];
				staffDist = [system getDistanceAboveStaff:i];
				if (staffDist == 0.0) staffDist = MIN_DIST;
				[self append:[NSString stringWithFormat:@"\t<staff-distance>%d</staff-distance>\n",iRound(staffDist * TENTHS)] to:stream];	
				[self append:@"</staff-layout>\n" to:stream];
			}
		}
		tabCount--;
		[self append:@"</print>\n" to:stream];
	}	
	else if ([self measureStartsSystem:mNum]) {
		[self append:@"<print new-system=\"yes\">\n" to:stream];
		tabCount++;
		if (mNum > 0) {
			system = [self findSystemFromMeasure:mNum];
			sDist = [self systemDistanceAbove:mNum];
			leftEdge = iRound([system leftEdge] * TENTHS);
			if (sNum == 0) {
				[self append:@"<system-layout>\n" to:stream];
				tabCount++;
				if (leftEdge != lMargin) {
					[self append:@"<system-margins>\n" to:stream];
					tabCount++;
					[self append:[NSString stringWithFormat:@"<left-margin>%d</left-margin>\n", (leftEdge - lMargin)] to:stream];	
					[self append:@"<right-margin>0</right-margin>\n" to:stream];
					tabCount--;
					[self append:@"</system-margins>\n" to:stream];
				}
				[self append:[NSString stringWithFormat:@"<system-distance>%d</system-distance>\n", sDist] to:stream];
				tabCount--;
				[self append:@"</system-layout>\n" to:stream];
			}
			else {
				for (i = sNum; i <= eNum; ++i) {
					[self append:[NSString stringWithFormat:@"<staff-layout number=\"%d\">\n", i-sNum+1] to:stream];
					staffDist = [system getDistanceAboveStaff:i];
					if (staffDist == 0.0) staffDist = MIN_DIST;
					[self append:[NSString stringWithFormat:@"\t<staff-distance>%d</staff-distance>\n",iRound(staffDist * TENTHS)] to:stream];	
					[self append:@"</staff-layout>\n" to:stream];
				}
			}
		}
		tabCount--;
		[self append:@"</print>\n" to:stream];
	}
}
/*********************************/
- (int)systemDistanceAbove:(int)mNum
{
	System *thisSystem = [self findSystemFromMeasure:mNum];
	System *prevSystem = [self findSystemFromMeasure:mNum - 1];
	float topY, bottomY;
	if (thisSystem && prevSystem) {
		topY = [[prevSystem bottomStaff] y1];
		bottomY = [[thisSystem topStaff] topLine];
		return iRound((topY - bottomY) * TENTHS);
	}
	return systemDistance;
}
/*********************************/
- (void)staffIsVisible:(int)gNum :(int)mNum :(BOOL *)wasVisible to:(NSMutableString *)stream
{
	int sType = NO_STAFF;
	StaffSwitch *next;
	System *sys = [self findSystemFromMeasure:mNum];
	if ([sys firstMeasure] != mNum) return;
	if ([[masterStaffTypeArray objectAtIndex:0] count]) {
		if (staffTypeCounter < [[masterStaffTypeArray objectAtIndex:0] count]) {
			next = [[masterStaffTypeArray objectAtIndex:0] objectAtIndex:staffTypeCounter];
			if (mNum > [next switchMNum] || (mNum == [next switchMNum] && [next switchBPos] == 0.0)) {
				staffTypeCounter++;
				sType = [next switchType];
			}
		}
	}	
	if ([sys thisStaffIsHidden:gNum]) {
		if (*wasVisible == YES) {
     	 	[self append:@"<staff-details print-object=\"no\" print-spacing=\"no\"/>\n" to:stream];
			*wasVisible = NO;
		}
	}
	else {
		if (*wasVisible == NO) {
			if (sType != NO_STAFF){
				[self append:@"<staff-details print-object=\"yes\" print-spacing=\"yes\"/>\n" to:stream];
				tabCount++;
				[self append:[NSString stringWithFormat:@"<staff-lines>%d</staff-lines>\n", [self staffLinesFromCode:sType]] to:stream];
				tabCount--;
				[self append:@"</staff-details>\n" to:stream];				
			}			else {
     	 		[self append:@"<staff-details print-object=\"yes\" print-spacing=\"yes\"/>\n" to:stream];
			}
			*wasVisible = YES;
		}
		else if (sType != NO_STAFF) {
			[self append:@"<staff-details>\n" to:stream];
			tabCount++;
     	 	[self append:[NSString stringWithFormat:@"<staff-lines>%d</staff-lines>\n", [self staffLinesFromCode:sType]] to:stream];
			tabCount--;
			[self append:@"</staff-details>\n" to:stream];
		}
	}
}
/*********************************/
- (void)multiStaffIsVisible:(int)gNum :(int)num :(int)mNum :(BOOL *)wasVisible to:(NSMutableString *)stream
{
	int sType = NO_STAFF;
	StaffSwitch *next;
	System *sys = [self findSystemFromMeasure:mNum];
	if ([sys firstMeasure] != mNum) return;	
	if ([[masterStaffTypeArray objectAtIndex:num-1] count]) {
		if (staffTypeCounter < [[masterStaffTypeArray objectAtIndex:num-1] count]) {
			next = [[masterStaffTypeArray objectAtIndex:num-1] objectAtIndex:staffTypeCounter];
			if (mNum > [next switchMNum] || (mNum == [next switchMNum] && [next switchBPos] == 0.0)) {
				staffTypeCounter++;
				sType = [next switchType];
			}
		}
	}	
	if ([sys thisStaffIsHidden:gNum]) {
		if (*wasVisible == YES) {
     	 	[self append:[NSString stringWithFormat:@"<staff-details number=\"%d\" print-object=\"no\" print-spacing=\"no\"/>\n", num] to:stream];
			*wasVisible = NO;
		}
	}
	else {
		if (*wasVisible == NO) {
			if (sType != NO_STAFF){
				[self append:[NSString stringWithFormat:@"<staff-details number=\"%d\" print-object=\"yes\" print-spacing=\"yes\"/>\n", num] to:stream];
				tabCount++;
				[self append:[NSString stringWithFormat:@"<staff-lines>%d</staff-lines>\n", [self staffLinesFromCode:sType]] to:stream];
				tabCount--;
				[self append:@"</staff-details>\n" to:stream];				
			}
			*wasVisible = YES;
		}
		else if (sType != NO_STAFF) {
			[self append:@"<staff-details>\n" to:stream];
			tabCount++;
     	 	[self append:[NSString stringWithFormat:@"<staff-lines>%d</staff-lines>\n", [self staffLinesFromCode:sType]] to:stream];
			tabCount--;
			[self append:@"</staff-details>\n" to:stream];
		}		
	}
}
/*********************************/
- (void)addStaffType:(int)index :(int)sType :(int)mNum :(float)bPos
{
	StaffSwitch *s = [[StaffSwitch alloc] init];
	[s setSwitch:sType :mNum :bPos :0.0]; // don't need the xposition...
	[[masterStaffTypeArray objectAtIndex:index] addObject:s];
}
/*********************************/
- (void)buildStaffTypeStructure:(int)sStaff :(int)eStaff 
{
	int i;
	NSMutableArray *switchList;
	NWStaff *staff;
	int mNum, sType;
	float bPos = 0.0;
	StaffSwitch *sSwitch;
	NSEnumerator *enum1;
	float bMult;
	int staffType[CLEFS_PER_PART] = {STAFF, STAFF, STAFF, STAFF};  // store last staff Type..
	System *system = [self findSystemFromMeasure:0];
	for (i = 0; i < CLEFS_PER_PART; ++i) [[masterStaffTypeArray objectAtIndex:i] removeAllObjects];
	 for (i = sStaff; i <= eStaff; ++i) {
	 	while (system) {
			mNum = [system measureNum];
	 		staff = [system findStaffObjWithGNum:i];
		 	if (staff) {
				switchList = [staff switchList];
				if (switchList) {
					sType = [staff firstStaffType];
					bPos = 0.0;
					if (sType != staffType[i-sStaff]) { 
						staffType[i-sStaff] = sType;
						[self addStaffType:i-sStaff :sType :mNum :bPos];
					}					
					enum1 = [switchList objectEnumerator];
					while ((sSwitch = [enum1 nextObject])) {
						sType = [sSwitch switchType];
						mNum = [sSwitch switchMNum];
						bPos = [sSwitch switchBPos];
						bMult = [[mInfoList objectAtIndex:mNum] beatMultiplier];
						bPos *= bMult;
						if (sType != staffType[i-sStaff]) { 
							staffType[i-sStaff] = sType;
							[self addStaffType:i-sStaff :sType :mNum :bPos];
						}
					}
				}
				else {
					sType = [staff firstStaffType];
					bPos = 0.0;
					if (sType != staffType[i-sStaff]) { 
						staffType[i-sStaff] = sType;
						[self addStaffType:i-sStaff :sType :mNum :bPos];
					}
				}
			 }
			 system = [self nextSystem:system];
		 }
	 }
 }
 
/*********************************/

// Write all the measures in the part...
- (void)writePart:(int)pNum measure:(int)mNum :(int [])clef :(int [])key :(int)sStaff :(int)eStaff :(int [])staffType to:(NSMutableString *)stream
{
	MeasureInfo *mInfo;	
	int kSig, newClef;
	SystemTimeSig *timeSig;
	SystemKeySig *keySig;
	NWTimeSig *ts;
	int i;
//	NWStaff *staff;
	MSpine *spine = [self spineFromMeasure:mNum];
	int width = iRound(([spine endMeasure] - [spine leftMeasure]) * TENTHS);
	NWSystemBarline *bl = [spine barline];
	
	int type = [bl barlineTypeAt:sStaff];
	
	[self append:[NSString stringWithFormat:@"<measure number=\"%d\" width=\"%d\">\n", mNum+1, width] to:stream];
	tabCount++;
	[self checkPrintData:sStaff :eStaff :mNum to:stream];
	
	mInfo = [mInfoList objectAtIndex:mNum];
	[self append:@"<attributes>\n" to:stream];
	tabCount++;
	if (mNum == 0) [self append:[NSString stringWithFormat:@"<divisions>%d</divisions>\n", QUARTER_DIVISION] to:stream];
	
	kSig = [mInfo keySigOn:sStaff];
	keySig = [mInfo keySigObj];
	
	if ([mInfo displayKeySig] && keySig) {
		if (sStaff < [[mInfo keySigTypeList] count]) {
			kSig = [[[mInfo keySigTypeList] objectAtIndex:sStaff] kType];
			if (key[0] != kSig) {
				[self append:@"<key>\n" to:stream];
				tabCount++;
				[self append:[NSString stringWithFormat:@"<fifths>%d</fifths>\n", kSig] to:stream];
				[self append:@"<mode>major</mode>\n" to:stream];
				tabCount--;
				[self append:@"</key>\n" to:stream];
				key[0] = kSig;
			}
		}
	}
	timeSig = [mInfo timeSig];
	if ([mInfo displayTimeSig] && timeSig) {
		if (sStaff < [[timeSig timeSigList] count])
			ts = [[timeSig timeSigList] objectAtIndex:sStaff];
		else ts = [[timeSig timeSigList] lastObject];
		[self writeTimeSig:ts to:stream];
	}
	if (mNum == 0 && sStaff != eStaff) {
		[self append:[NSString stringWithFormat:@"<staves>%d</staves>\n", eStaff - sStaff + 1] to:stream];
		for (i = sStaff; i <= eStaff; ++i) {
			newClef = [mInfo clefOn:i at:0.0];
			clef[i-sStaff] = newClef;
			[self writeClef:newClef :i-sStaff+1 to:stream];
		}
	}
	if (sStaff == eStaff) [self staffIsVisible:sStaff :mNum :&(staffIsVisibleArray[sStaff]) to:stream];
	else if (eStaff - sStaff == 1) {
		[self multiStaffIsVisible:sStaff :1 :mNum :&(staffIsVisibleArray[sStaff]) to:stream];
		[self multiStaffIsVisible:eStaff :2 :mNum :&(staffIsVisibleArray[eStaff]) to:stream];
	}
	else if (eStaff - sStaff == 2) {
		[self multiStaffIsVisible:sStaff :1 :mNum :&(staffIsVisibleArray[sStaff]) to:stream];
		[self multiStaffIsVisible:sStaff+1 :2 :mNum :&(staffIsVisibleArray[sStaff+1]) to:stream];
		[self multiStaffIsVisible:eStaff :3 :mNum :&(staffIsVisibleArray[eStaff]) to:stream];
	}
	tabCount--;
	[self append:@"</attributes>\n" to:stream];
	if (prevBL == REPEATSTART || [bl hasBeginRepeat]) {
		[self writeBarline:REPEATSTART :sStaff :mNum :spine to:stream];	
		prevBL = 0;
	}
	
	[self writeNotesMultiStaff:mInfo :sStaff :eStaff :mNum :clef :key to:stream];

	if (type == REPEATSTART) {
		type = BARLINE;
		prevBL = REPEATSTART;
	}
	else if (type == REPEATBOTH) {
		type = REPEATEND;
		prevBL = REPEATSTART;
	}
	[self writeBarline:type :sStaff :mNum :spine to:stream];
	tabCount--;
	[self append:@"</measure>\n" to:stream];
	[self writeDivider:stream];	

}
/*********************************/

- (void)writeBarline:(int)type :(int)pNum :(int)mNum :(MSpine *)spine to:(NSMutableString *)stream
{
	switch (type) {
		case BARLINE: return;  // the expected barline...
		case DOTTEDBARLINE: 
			[self append:@"<barline location=\"right\">\n" to:stream];
			[self append:@"<bar-style>dotted</bar-style>\n" to:stream];
			[self append:@"</barline>\n" to:stream];
			break;
		case DOUBLEBARLINE:
			[self append:@"<barline location=\"right\">\n" to:stream];
			[self append:@"<bar-style>light-heavy</bar-style>\n" to:stream];
			[self append:@"</barline>\n" to:stream];
			break;
		case THINDOUBLEBARLINE:
			[self append:@"<barline location=\"right\">\n" to:stream];
			[self append:@"<bar-style>light-light</bar-style>\n" to:stream];
			[self append:@"</barline>\n" to:stream];
			break;
		case REPEATSTART:
			[self append:@"<barline location=\"left\">\n" to:stream];
			[self append:@"<bar-style>heavy-light</bar-style>\n" to:stream];
			[self append:@"<repeat direction=\"forward\"/>\n" to:stream];
			[self append:@"</barline>\n" to:stream];
			break;
		case REPEATEND:
			[self append:@"<barline location=\"right\">\n" to:stream];
			[self append:@"<bar-style>light-heavy</bar-style>\n" to:stream];
			[self append:@"<repeat direction=\"backward\"/>\n" to:stream];
			[self append:@"</barline>\n" to:stream];
			break;
		case NOBARLINE:
			[self append:@"<barline location=\"right\">\n" to:stream];
			[self append:@"<bar-style>none</bar-style>\n" to:stream];
			[self append:@"</barline>\n" to:stream];
			break;			
		case REPEATBOTH:
			[self append:@"<barline location=\"right\">\n" to:stream];
			[self append:@"<bar-style>heavy-heavy</bar-style>\n" to:stream];
			[self append:@"<repeat direction=\"backward\"/>\n" to:stream];
			[self append:@"</barline>\n" to:stream];
			break;			
		case TICKBARLINE:
			[self append:@"<barline location=\"right\">\n" to:stream];
			[self append:@"<bar-style>light-light</bar-style>\n" to:stream];
			[self append:@"</barline>\n" to:stream];
			break;
	
	}
}
/*********************************/
/*  
we need to store the cresc that end in start in this measure and the decresc that end in this measure
- use two different arrays -- and when we receive a cresc end in another measure OR a descrendo beginning then we write it...
*/
- (void)findDecresEndingIn:(int)mNum :(int)vNum
{
	int maxMeasure = (int)[[voices objectAtIndex:0] count];
	int i;
	NSMutableArray *nList;
	NSEnumerator *enum1;
	id image;
	[dimArray removeAllObjects];
	for (i = mNum + 1; i < mNum + 4; ++i) {
		if (i < maxMeasure) {
			nList = [[[voices objectAtIndex:vNum] objectAtIndex:i] noteList];
			enum1 = [nList objectEnumerator];
			while ((image = [enum1 nextObject])) {
				if ([image routineCode] == CRESC) {
					if ([image measureNum2] == mNum) {
						[dimArray addObject:image];
					}
				}
			}
		}
	}
}
/*********************************/
/******************************/
- (void)generateCrossStaffArray:(int)sNum :(int)eNum :(int)mNum :(NSMutableArray *)array
{
	int i, whichStaff;
	NSEnumerator *enum1, *enum2, *enum3;
	id note, bNote;
	Measure *meas;
	float endPos = 0.0;
	float startPos = 0.0;
	float bMult =1.0;
	BOOL crossesBeam, crossesSlur;
	if (sNum == eNum) return;	
	for (i = sNum * voicesPerStaff; i < (eNum + 1) * voicesPerStaff; ++i) {
		whichStaff = (i / voicesPerStaff );
		meas = [[voices objectAtIndex:i] objectAtIndex:mNum];
		if (![meas hidden]) {
			enum1 = [[meas noteList] objectEnumerator];
			while((note = [enum1 nextObject])) {
				crossesBeam = NO;
				crossesSlur = NO;
				if (isANoteOrRest([note routineCode])) {
					if ([note beam]) {
						enum3 = [[[note beam] noteList] objectEnumerator];
						while ((bNote = [enum3 nextObject])) {
							if ([[bNote staffAssoc] gStaffNum] != whichStaff) {
								crossesBeam = YES;
								break;
							}
						}
						if (crossesBeam) {
							enum2 = [[[note beam] noteList] objectEnumerator];
							while ((bNote = [enum2 nextObject])) {
								if ([bNote measureNum] == mNum) {
									if ([array indexOfObject:bNote] == NSNotFound) [array addObject:bNote];
								}
							}
						}
					}
				}
				if (isANote([note routineCode])) {
					if ([note hasSlur] && [note slurObject]) {
						enum3 = [[[note slurObject] noteList] objectEnumerator];
						while ((bNote = [enum3 nextObject])) {
							if ([[bNote staffAssoc] gStaffNum] != whichStaff) {
								crossesSlur = YES;
								break;
							}
						}
						if (crossesSlur) {
							enum2 = [[[note slurObject] noteList] objectEnumerator];
							while ((bNote = [enum2 nextObject])) {
								if ([bNote measureNum] == mNum) {
									if ([array indexOfObject:bNote] == NSNotFound) [array addObject:bNote];
								}
							}
						}
					}
				}
				enum2 = [array objectEnumerator];
				while ((note = [enum2 nextObject])) {
					if ([note tupletImage]) {
						enum3 = [[[note tupletImage] noteList] objectEnumerator];
						while ((bNote = [enum3 nextObject])) {
							if ([bNote measureNum] == mNum) {
								if ([array indexOfObject:bNote] == NSNotFound) {
									[array addObject:bNote];
								}
							}
						}
					}
				}				
			}
		}
	}
	[array sortUsingSelector:@selector(compareByBeatPos:)];  // this could be a gener
	if ([array count]) {
		endPos = 0.0;
		bMult = [[mInfoList objectAtIndex:mNum] beatMultiplier];
		for (i = 0; i < [array count]; ++i) {
			note = [array objectAtIndex:i];
			if (isANoteOrRest([note routineCode])) {
				startPos = [note beatPos];
				if ((durRound(startPos - endPos)) > 0.0) {
					i = [self fillGap:mNum :sNum :eNum :endPos :startPos :bMult :array :i];
					note = [array objectAtIndex:i];
				}
				endPos = durRound([note beatPos] + ([note noteDuration] / bMult));
			}
		}
	}
}
/*********************************/
- (int)fillGap:(int)mNum :(int)sNum :(int)eNum :(float)start :(float)end :(float)bMult :(NSMutableArray *)array :(int)counter
{
	Measure *meas;
	NSEnumerator *enum1;
	id note;
	int i;
	float bPos;
	float ePos = 0.0;
	for (i = sNum * voicesPerStaff; i < (eNum + 1) * voicesPerStaff; ++i) {
		meas = [[voices objectAtIndex:i] objectAtIndex:mNum];
		enum1 = [[meas noteList] objectEnumerator];
		while ((note = [enum1 nextObject])) {
			if (isANoteOrRest([note routineCode])) {
				bPos = [note beatPos];
				ePos = bPos + ([note noteDuration] / bMult);
				if ((bPos == start) && (ePos <= end) && [array indexOfObject:note] == NSNotFound) {
					[array insertObject:note atIndex:counter++];
					start = ePos;  // set the new startPos;
				}
			}
			if (end <= start) return counter;
		}
	}
	return counter;
}
/*********************************/
- (int)staffLinesFromCode:(int)code
{
	return 1;
}
/*********************************/
- (float)transferExtraVoice:(int)mNum :(int)sNum :(int)voiceInPart :(NSMutableArray *)crossArray :(MeasureInfo *)mInfo :(int [])clef :(int [])key to:(NSMutableString *)stream
{
	NSEnumerator *enum1 = [crossArray objectEnumerator];
	float bMult = [mInfo beatMultiplier];
	id image;
	float cPos = 0.0;
	float bPos = 0.0;
	float prevLocation = 0.0;
	float noteEndBeat = 0.0;
	float measureStart = [[self spineFromMeasure:mNum] startMeasure];
	StaffSwitch *next;
	int staffIndex;
	int sType = NO_STAFF;
	
	while ((image = [enum1 nextObject])) {
		if (isAGraceImage([image routineCode])) {
//			NSLog(@"special case for grace notes....");
		}
		else if (isAnyNoteOrRest([image routineCode])) {
			[self checkForClefs:mNum :sNum :noteEndBeat :clef to:stream];
			bPos = [image beatPos] * bMult;
			if (bPos > cPos && iRound((bPos - cPos) * QUARTER_DIVISION) > 2) {
				[self append:@"<forward>\n" to:stream];
				[self append:[NSString stringWithFormat:@"<duration>%d</duration>\n", iRound((bPos - cPos) * QUARTER_DIVISION)] to:stream];
				[self append:[NSString stringWithFormat:@"<voice>%d</voice>\n", voiceInPart] to:stream];					
				[self append:@"</forward>\n" to:stream];
			}
			else if (bPos < cPos && iRound((cPos - bPos) * QUARTER_DIVISION) > 2) {
				[self append:@"<backup>\n" to:stream];
				[self append:[NSString stringWithFormat:@"<duration>%d</duration>\n", iRound((cPos - bPos) * QUARTER_DIVISION)] to:stream];
				[self append:@"</backup>\n" to:stream];
				voiceInPart++;
			}
			for (staffIndex = 0; staffIndex < 2; ++staffIndex) {  // assume 2 staves...
				sType = NO_STAFF;
				if ([[masterStaffTypeArray objectAtIndex:staffIndex] count]) {
					if (staffTypeCounter < [[masterStaffTypeArray objectAtIndex:staffIndex] count]) {
						next = [[masterStaffTypeArray objectAtIndex:staffIndex] objectAtIndex:staffTypeCounter];
						if (mNum >= [next switchMNum] && bPos <= [next switchBPos] ) {
							staffTypeCounter++;
							sType = [next switchType];
						}
					}
					if (sType != NO_STAFF) {
						[self append:@"<attributes>\n" to:stream];
						tabCount++;
						[self append:[NSString stringWithFormat:@"<staff-details number=\"%d\">\n", staffIndex+1] to:stream];
						tabCount++;
						[self append:[NSString stringWithFormat:@"<staff-lines>%d</staff-lines>\n", [self staffLinesFromCode:sType]] to:stream];
						tabCount--;
						[self append:@"</staff-details>\n" to:stream];
						tabCount--;
						[self append:@"</attributes>\n" to:stream];
					}
				}
			}
			[image writeXML:measureStart :voiceInPart :sNum to:stream];
			cPos = ([image beatPos] * bMult) + [image getXMLNoteDuration]; 
			prevLocation = [image x1];
			noteEndBeat = [image beatPos] + ([image getXMLNoteDuration] / bMult);
		}
	}
	[self checkForClefs:mNum :sNum :[mInfo numBeats] :clef to:stream]; // do the final check -- all clefs should be transferred now..  need to do forwards as well...
	return cPos;
}
/*********************************/
- (void)checkForClefs:(int)mNum :(int)sNum :(float)bPos :(int [])clef to:(NSMutableString *)stream
{
	// just check first staff;
	int cType;
	float cPos;
	int maxCount = (int)[[[cData objectAtIndex:0] clefPointList] count];
	if (cDataCounter1 != -1 && [cData count] >= 1 && cDataCounter1 < maxCount) {
		cType = [[[[cData objectAtIndex:0] clefPointList] objectAtIndex:cDataCounter1] cType];
		cPos = [[[[cData objectAtIndex:0] clefPointList] objectAtIndex:cDataCounter1] beatPos];
		while (cDataCounter1 < [[[cData objectAtIndex:0] clefPointList] count] && cPos <= bPos) {
			if (clef[0] == cType) {
				cDataCounter1++;
			}
			else {
				[self append:@"<attributes>\n" to:stream];
				[self writeClef:cType :1 to:stream];
				[self append:@"</attributes>\n" to:stream];
				clef[0] = cType;
				cDataCounter1++;
			}
			if (cDataCounter1 < maxCount) {
				cType = [[[[cData objectAtIndex:0] clefPointList] objectAtIndex:cDataCounter1] cType];
				cPos = [[[[cData objectAtIndex:0] clefPointList] objectAtIndex:cDataCounter1] beatPos];
			}
		}
	}
	if (cDataCounter2 != -1 && [cData count] >= 2 && cDataCounter2 < [[[cData objectAtIndex:1] clefPointList] count]) {
		cType = [[[[cData objectAtIndex:1] clefPointList] objectAtIndex:cDataCounter2] cType];
		cPos = [[[[cData objectAtIndex:1] clefPointList] objectAtIndex:cDataCounter2] beatPos];
		while (cDataCounter2 < [[[cData objectAtIndex:1] clefPointList] count] && cPos <= bPos) {
			if (clef[1] == cType) {
				cDataCounter2++;
			}
			else {
				[self append:@"<attributes>\n" to:stream];
				[self writeClef:cType :2 to:stream];
				[self append:@"</attributes>\n" to:stream];
				clef[1] = cType;
				cDataCounter2++;
			}
			if (cDataCounter2 < [[[cData objectAtIndex:1] clefPointList] count]) {
				cType = [[[[cData objectAtIndex:1] clefPointList] objectAtIndex:cDataCounter2] cType];
				cPos = [[[[cData objectAtIndex:1] clefPointList] objectAtIndex:cDataCounter2] beatPos];
			}
		}
	}
	if (cDataCounter3 != -1 && [cData count] >= 3 && cDataCounter3 < [[[cData objectAtIndex:2] clefPointList] count]) {
		cType = [[[[cData objectAtIndex:2] clefPointList] objectAtIndex:cDataCounter3] cType];
		cPos = [[[[cData objectAtIndex:2] clefPointList] objectAtIndex:cDataCounter3] beatPos];
		while (cDataCounter3 < [[[cData objectAtIndex:2] clefPointList] count] && cPos <= bPos) {
			if (clef[2] == cType) {
				cDataCounter3++;
			}
			else {
				[self append:@"<attributes>\n" to:stream];
				[self writeClef:cType :3 to:stream];
				[self append:@"</attributes>\n" to:stream];
				clef[2] = cType;
				cDataCounter3++;
			}
			if (cDataCounter3 < [[[cData objectAtIndex:2] clefPointList] count]) {
				cType = [[[[cData objectAtIndex:2] clefPointList] objectAtIndex:cDataCounter3] cType];
				cPos = [[[[cData objectAtIndex:2] clefPointList] objectAtIndex:cDataCounter3] beatPos];
			}
		}
	}
	if (cDataCounter4 != -1 && [cData count] >= 4 && cDataCounter4 < [[[cData objectAtIndex:3] clefPointList] count]) {
		cType = [[[[cData objectAtIndex:3] clefPointList] objectAtIndex:cDataCounter4] cType];
		cPos = [[[[cData objectAtIndex:3] clefPointList] objectAtIndex:cDataCounter4] beatPos];
		while (cDataCounter4 < [[[cData objectAtIndex:3] clefPointList] count] && cPos <= bPos) {
			if (clef[3] == cType) {
				cDataCounter4++;
			}
			else {
				[self append:@"<attributes>\n" to:stream];
				[self writeClef:cType :4 to:stream];
				[self append:@"</attributes>\n" to:stream];
				clef[3] = cType;
				cDataCounter4++;
			}
			if (cDataCounter4 < [[[cData objectAtIndex:3] clefPointList] count]) {
				cType = [[[[cData objectAtIndex:3] clefPointList] objectAtIndex:cDataCounter4] cType];
				cPos = [[[[cData objectAtIndex:3] clefPointList] objectAtIndex:cDataCounter4] beatPos];
			}
		}
	}
}
/*********************************/
- (void)buildCData:(int)mNum :(int)sNum :(int)eNum :(MeasureInfo *)mInfo
{
	int i;
	ClefData *cd;
	cDataCounter1 = cDataCounter2 = cDataCounter3 = cDataCounter4 = -1; 
	[cData removeAllObjects];
	for (i = sNum; i <= eNum; ++i) {
		cd = [mInfo getClefDataOn:i];
		[cData addObject:cd];	
	}
	switch ([cData count]) {
		case 4: cDataCounter4 = 0;
		case 3: cDataCounter3 = 0;
		case 2: cDataCounter2 = 0;
		case 1: cDataCounter1 = 0;
	}
}
/*********************************/
- (void)writeNotesMultiStaff:(MeasureInfo *)mInfo :(int)sNum :(int)eNum :(int)mNum :(int [])clef :(int [])key to:(NSMutableString *)stream
{
	//	float fullDuration = [mInfo fullMeasureDur];
	int i, j;
	int backDur, voiceInPart, staffNum;
	float cPos = 0.0;
	float bPos;
	float prevLocation = 0.0;
	float endXLoc = 0.0;
	float noteEndBeat = 0.0;
	int sType = NO_STAFF;
	StaffSwitch *next;
	Measure *meas;
	NSMutableArray *crossArray = [[NSMutableArray alloc] initWithCapacity:4];
	id image;
	id dimImage = nil;
	id crescImage = nil;
	NSEnumerator *enum1, *enum2;
	float bMult = [mInfo beatMultiplier];
	float measureStart = [[self spineFromMeasure:mNum] startMeasure];
	prevLocation = measureStart;
	voiceInPart = 1;
	staffNum = sNum;  //this is the starting staff number of the part...
	int staffIndex;
	[self buildCData:mNum :sNum :eNum :mInfo];
	[self generateCrossStaffArray:sNum :eNum :mNum :crossArray];
	if ([crossArray count]) {
		cPos = [self transferExtraVoice:mNum :sNum :voiceInPart :crossArray :mInfo :clef :key to:stream];
		//  staff type needs to be checked here as well...
	}
	for (i = sNum * voicesPerStaff; i < (eNum + 1) * voicesPerStaff; ++i) {
		staffIndex = (i / voicesPerStaff) - sNum;
		[self findDecresEndingIn:mNum :i];
		if (i >= (sNum + 1) * voicesPerStaff && voiceInPart < 3) voiceInPart = 3;
		if (i >= (sNum + 2) * voicesPerStaff && voiceInPart < 5) voiceInPart = 5;
		meas = [[voices objectAtIndex:i] objectAtIndex:mNum];
		if (![meas hidden]  && [[meas noteList] count]) {
			enum1 = [[meas noteList] objectEnumerator];
			if (i != sNum * voicesPerStaff && [[meas noteList] count]) {
				backDur = iRound(cPos * QUARTER_DIVISION);
				if (backDur > 0) {
					[self append:@"<backup>\n" to:stream];
					[self append:[NSString stringWithFormat:@"<duration>%d</duration>\n", iRound(cPos * QUARTER_DIVISION)] to:stream];
					[self append:@"</backup>\n" to:stream];
					voiceInPart++;
					cPos = 0.0;
					noteEndBeat = 0.0;
				}
			}
			enum2 = [dimArray objectEnumerator];
			if ([dimArray count]) {
				dimImage = [enum2 nextObject];
			}
			else dimImage = nil;
			while ((image = [enum1 nextObject])) {
				if ([crossArray indexOfObject:image] == NSNotFound) {
					if (isAGraceImage([image routineCode])) {
//						NSLog(@"special case for grace notes....");
					}
					else if (isAnyNoteOrRest([image routineCode])) {
						if (i % voicesPerStaff == 0) [self checkForClefs:mNum :i / voicesPerStaff :noteEndBeat :clef to:stream];					
						bPos = [image beatPos] * bMult;
						if (bPos > cPos && iRound((bPos - cPos) * QUARTER_DIVISION) > 2) {
							[self append:@"<forward>\n" to:stream];
							[self append:[NSString stringWithFormat:@"<duration>%d</duration>\n", iRound((bPos - cPos) * QUARTER_DIVISION)] to:stream];
							[self append:[NSString stringWithFormat:@"<voice>%d</voice>\n", voiceInPart] to:stream];					
							[self append:@"</forward>\n" to:stream];
						}
						else if (bPos < cPos && iRound((cPos - bPos) * QUARTER_DIVISION) > 2) {
							[self append:@"<backup>\n" to:stream];
							[self append:[NSString stringWithFormat:@"<duration>%d</duration>\n", iRound((cPos - bPos) * QUARTER_DIVISION)] to:stream];
							[self append:@"</backup>\n" to:stream];
							voiceInPart++;
						}
						if ([[masterStaffTypeArray objectAtIndex:staffIndex] count]) {
							if (staffTypeCounter < [[masterStaffTypeArray objectAtIndex:staffIndex] count]) {
								next = [[masterStaffTypeArray objectAtIndex:staffIndex] objectAtIndex:staffTypeCounter];
								if (mNum >= [next switchMNum] && bPos <= [next switchBPos] ) {
									staffTypeCounter++;
									sType = [next switchType];
								}
							}
							if (sType != NO_STAFF) {
								[self append:@"<attributes>\n" to:stream];
								tabCount++;
								[self append:@"<staff-details>\n" to:stream];
								tabCount++;
								[self append:[NSString stringWithFormat:@"<staff-lines>%d</staff-lines>\n", [self staffLinesFromCode:sType]] to:stream];
								tabCount--;
								[self append:@"</staff-details>\n" to:stream];
								tabCount--;
								[self append:@"</attributes>\n" to:stream];
							}
						}	
						
						[image writeXML:measureStart :voiceInPart :staffNum to:stream];	
						cPos = ([image beatPos] * bMult) + [image getXMLNoteDuration];				
						prevLocation = [image x1];
						noteEndBeat = [image beatPos] + ([image getXMLNoteDuration] / bMult);
					}
					else if (isATextImage([image routineCode]) && [image routineCode] != TEXT) {
						endXLoc = [self getXPosFromBeatPos:noteEndBeat inMeasure:mNum];
						[image writeXML:noteEndBeat :voiceInPart :staffNum to:stream];
					}
					else if (isADynamic([image routineCode]))[image writeXML:noteEndBeat :voiceInPart :staffNum to:stream];
					else if ([image routineCode] == CRESC) {
						if ([image measureNum] == [image measureNum2]) [image writeXMLCrescDim:noteEndBeat :voiceInPart :staffNum to:stream];
						else if ([image measureNum2] > [image measureNum]) {
							[crescArray addObject:image];
							[image writeCrescStart:noteEndBeat :voiceInPart :staffNum to:stream];
						}
						else [image writeDimEnd:noteEndBeat :voiceInPart :staffNum to:stream];
					}
					for (j = 0; j < [crescArray count]; ++j) {
						crescImage = [crescArray objectAtIndex:j];
						if ([crescImage measureNum2] == mNum && noteEndBeat >= [dimImage beatPos2] * bMult) {
							[crescImage writeCrescEnd:noteEndBeat :voiceInPart :staffNum to:stream];
							[crescArray removeObject:crescImage];
							j--;
						}
					}
					if (dimImage && noteEndBeat >= [dimImage beatPos2] * bMult) {
						[dimImage writeDimStart:noteEndBeat :voiceInPart :staffNum to:stream];
						dimImage = [enum2 nextObject];
						
					}
				}
				for (j = 0; j < [crescArray count]; ++j) {
					crescImage = [crescArray objectAtIndex:j];
					if ([crescImage measureNum2] == mNum) {
						[crescImage writeCrescEnd:noteEndBeat :voiceInPart :staffNum to:stream];
						[crescArray removeObject:crescImage];
						j--;  // I THINK THESE SHOULD DECREMENT NOTE INCREMENT
					}
				}		
				if (dimImage) {
					while ((dimImage = [enum2 nextObject])) {
						[dimImage writeDimStart:noteEndBeat :voiceInPart :staffNum to:stream];
					}
				}
			}
		}
		if (i == ((eNum + 1) * voicesPerStaff) - 1) {
			[self checkForClefs:mNum :i / voicesPerStaff :[mInfo numBeats] :clef to:stream];
		}

	}
	[crossArray removeAllObjects];
}

/*********************************/
enum { G_SIGN = 0, F_SIGN, C_SIGN, P_SIGN, TAB_SIGN };

- (void)writeClef:(int)clef :(int)num to:(NSMutableString *)stream
{
	int sign = G_SIGN;
	int line = 2;
	int octave = 0;
	switch (clef) {
		case TREBLECLEF: sign = G_SIGN; line = 2; break;
		case BASSCLEF: sign = F_SIGN; line = 4; break;
		case ALTOCLEF: sign = C_SIGN; line = 3; break;
		case TENORCLEF: sign = C_SIGN; line = 4; break;
		case SOPRANOCLEF: sign = G_SIGN; line = 2; octave = 1; break;
		case TTREBLECLEF: sign = G_SIGN; line = 2; octave = -1; break;
		case BASSOCTCLEF: sign = F_SIGN; line = 4; octave = -1; break;
		case PERCCLEF: sign = P_SIGN; line = 3; break;
		case TREBLEDOUBLECLEF: sign = G_SIGN; line = 2; octave = 2; break;
		case BASSDOUBLECLEF: sign = F_SIGN; line = 4; octave = -2; break;
		case FRENCHCLEF: sign = G_SIGN; line = 1; break;
		case CBARITONECLEF: sign = C_SIGN; line = 5; break;
		case CALTOCLEF: sign = C_SIGN; line = 2; break;
		case CSOPRANOCLEF: sign = C_SIGN; line = 1; break;
		case BARITONECLEF: sign = F_SIGN; line = 3; break;
		case BASSOCLEF: sign = F_SIGN; line = 5; break;
		case PERC2CLEF: sign = P_SIGN; line = 3; break;
		case BASSOCTUPCLEF: sign = F_SIGN; line = 4; octave = 1; break;
	}
	[self append:[NSString stringWithFormat:@"<clef number=\"%d\">\n", num] to:stream];
	tabCount++;
	switch (sign) {
		case G_SIGN: [self append:@"<sign>G</sign>\n" to:stream]; break;
		case F_SIGN: [self append:@"<sign>F</sign>\n" to:stream]; break;
		case C_SIGN: [self append:@"<sign>C</sign>\n" to:stream]; break;
		case P_SIGN: [self append:@"<sign>percussion</sign>\n" to:stream]; break;
		case TAB_SIGN: [self append:@"<sign>TAB</sign>\n" to:stream]; break;
		default: [self append:@"<sign>G</sign>\n" to:stream]; break;
	}
	[self append:[NSString stringWithFormat:@"<line>%d</line>\n", line] to:stream];
	if (octave)  [self append:[NSString stringWithFormat:@"<clef-octave-change>%d</clef-octave-change>\n", octave] to:stream];
	tabCount--;
	[self append:@"</clef>\n" to:stream];
}
/*********************************/
- (void)writeTimeSig:(NWTimeSig *)ts to:(NSMutableString *)stream
{
	[self append:@"<time>\n" to:stream];
	tabCount++;
	[self append:[NSString stringWithFormat:@"<beats>%d</beats>\n", [ts num]] to:stream];
	[self append:[NSString stringWithFormat:@"<beat-type>%d</beat-type>\n", [ts timeSigType]]  to:stream];
	tabCount--;
	[self append:@"</time>\n" to:stream];
	
}
#define END_OF_BRACES -1
#define END_OF_BARLINES -1
#define XML_BARLINE 0
#define XML_DOTTEDBARLINE 1
/*********************************/
typedef struct xmlBrace {
	int		type;
	int		start;
	int		end;
	int		level;
} xmlBrace;
/*********************************/
typedef struct xmlBarline {
	int		type;
	int		start;
	int		end;
} xmlBarline;
// these should have a level to deal with overlaps -- 
/*********************************/
static xmlBrace xmlBraceList[20];
static xmlBarline xmlBarlineList[20];
static int groupNumber;
/*********************************/
- (void)displayBraceStructure
{
	int counter = 0;
	while (xmlBraceList[counter].type != END_OF_BRACES && counter < MAX_BRACES) {	
		NSLog(@"BRACE AT %d is %d from %d to %d LEVEL %d", counter, xmlBraceList[counter].type, xmlBraceList[counter].start, xmlBraceList[counter].end, xmlBraceList[counter].level);
		counter++;
	}
	counter = 0;
	while (xmlBarlineList[counter].type != END_OF_BARLINES && counter < MAX_BRACES) {	
		NSLog(@"BARLINE AT %d is %d from %d to %d", counter, xmlBarlineList[counter].type, xmlBarlineList[counter].start, xmlBarlineList[counter].end);
		counter++;
	}
}
/*********************************/
- (BOOL)checkGroupBarline:(int)start :(int)level
{
	int counter = 0;
	int end = -1;
	while (xmlBraceList[counter].type != END_OF_BRACES && counter < MAX_BRACES) {
		if (xmlBraceList[counter].start == start && xmlBraceList[counter].level == level) {
			end = xmlBraceList[counter].end;
			break;
		}
		counter++;
	}
	counter = 0;
	while (xmlBarlineList[counter].type != END_OF_BARLINES && counter < MAX_BRACES) {
		if (xmlBarlineList[counter].start == start && xmlBarlineList[counter].end == end) return YES;
		counter++;
	}
	return NO;
}
/*********************************/
- (void)buildBraceStructure
{
	int i, j;
	switch (cBlock.braceType) {
		case STRAIGHT_BRACE:
			xmlBraceList[0].type = STRAIGHT_BRACE;
			xmlBraceList[0].start = 1;
			xmlBraceList[0].end = cBlock.stavesPerSystem;
			xmlBraceList[0].level = 1;
			xmlBraceList[1].type = END_OF_BRACES;
			xmlBarlineList[0].type = XML_BARLINE;
			xmlBarlineList[0].start = 1;
			xmlBarlineList[0].end = cBlock.stavesPerSystem;
			xmlBarlineList[1].type = END_OF_BARLINES;
			break;			
		case PIANO_BRACE:
			xmlBraceList[0].type =  PIANO_BRACE;
			xmlBraceList[0].start = 1;
			xmlBraceList[0].end = cBlock.stavesPerSystem;
			xmlBraceList[0].level = 1;
			xmlBraceList[1].type = END_OF_BRACES;
			xmlBarlineList[0].type = XML_BARLINE;
			xmlBarlineList[0].start = 1;
			xmlBarlineList[0].end = cBlock.stavesPerSystem;
			xmlBarlineList[1].type = END_OF_BARLINES;
			break;
		case VOCALPIANO_BRACE:
			xmlBraceList[0].type = PIANO_BRACE;
			xmlBraceList[0].start = cBlock.stavesPerSystem-1;
			xmlBraceList[0].end = cBlock.stavesPerSystem;
			xmlBraceList[0].level = 1;
			xmlBraceList[1].type = END_OF_BRACES;
			for (j = 0; j < cBlock.stavesPerSystem-1; ++j) {
				xmlBarlineList[j].type = XML_BARLINE;
				xmlBarlineList[j].start = j;
				xmlBarlineList[j].end = j;
			}
			xmlBarlineList[cBlock.stavesPerSystem-2].type = XML_BARLINE;
			xmlBarlineList[cBlock.stavesPerSystem-2].start = cBlock.stavesPerSystem-1;
			xmlBarlineList[cBlock.stavesPerSystem-2].end = cBlock.stavesPerSystem;
			xmlBarlineList[cBlock.stavesPerSystem-1].type = END_OF_BARLINES;
			break;
		case BL_BRACE:
		case NO_BRACE:
			xmlBraceList[0].type = END_OF_BRACES; 
			xmlBarlineList[0].type = XML_BARLINE;
			xmlBarlineList[0].start = 1;
			xmlBarlineList[0].end = cBlock.stavesPerSystem;
			xmlBarlineList[1].type = END_OF_BARLINES;
			break;
		case CUSTOM_BRACE:
			for (i = 0; i < MAX_BRACES; ++i) {
				if (cCustomBlock.braceData[i*2] == 0) {
					xmlBraceList[i].type = END_OF_BRACES;
					break;
				}
				xmlBraceList[i].type = cCustomBlock.braceType[i];
				xmlBraceList[i].start = cCustomBlock.braceData[i*2];
				xmlBraceList[i].end = cCustomBlock.braceData[i*2+1];
				xmlBraceList[i].level = [self calcLevel:i :xmlBraceList[i].start :xmlBraceList[i].end];
			}
			for (i = 0; i < MAX_BARLINES; ++i) {
				if (cCustomBlock.barlineData[i*2] == 0) {
					xmlBarlineList[i].type = END_OF_BARLINES;
					break;
				}
				xmlBarlineList[i].type = cCustomBlock.barlineType[i];
				xmlBarlineList[i].start= cCustomBlock.barlineData[i*2];
				xmlBarlineList[i].end= cCustomBlock.barlineData[i*2+1];				
			}
			break;
	}
}
/*********************************/
- (int)calcLevel:(int)max :(int)start :(int)end
{
	int i;
	int level = 1;
	if (max == 0) return level;
	for (i = 0; i < max; ++i) {
		if (start <= xmlBraceList[i].end && end >= xmlBraceList[i].start) level++;	
	}
	return level;
}
/*********************************/
- (int)getStartBrace:(int)sNum atLevel:(int)level
{
	int counter = 0;
	while (xmlBraceList[counter].type != END_OF_BRACES && counter < MAX_BRACES) {
		if (xmlBraceList[counter].start == sNum && xmlBraceList[counter].level == level) return xmlBraceList[counter].type;
		counter++;
	}
	return END_OF_BRACES;
}
/*********************************/
- (int)getEndBrace:(int)sNum atLevel:(int)level
{
	int counter = 0;
	while (xmlBraceList[counter].type != END_OF_BRACES && counter < MAX_BRACES) {
		if (xmlBraceList[counter].end == sNum && xmlBraceList[counter].level == level) return xmlBraceList[counter].type;
		counter++;
	}
	return END_OF_BRACES;
}
/*********************************/
#define INSET_MULT -7
- (void)writeStartsGroup:(int)sNum to:(NSMutableString *)stream
{
	int i;
	int bType;
	for (i = 0; i < 3; ++i) {
		bType = [self getStartBrace:sNum atLevel:i];
		if (bType != END_OF_BRACES) {
			[self append:[NSString stringWithFormat:@"<part-group number=\"%d\" type=\"start\">\n", i] to:stream];
			tabCount++;
			switch (bType) {
				case 0:
					[self append:[NSString stringWithFormat:@"<group-symbol default-x=\"%d\">brace</group-symbol>\n", i * INSET_MULT] to:stream]; break;
				case 1:
					[self append:[NSString stringWithFormat:@"<group-symbol default-x=\"%d\">bracket</group-symbol>\n", i * INSET_MULT] to:stream]; break;
				case 2:
					[self append:[NSString stringWithFormat:@"<group-symbol default-x=\"%d\">line</group-symbol>\n", i * INSET_MULT] to:stream]; break;
			}
			if ([self checkGroupBarline:sNum :i]) [self append:@"<group-barline>yes</group-barline>\n" to:stream];
			else [self append:@"<group-barline>no</group-barline>\n" to:stream];
			tabCount--;
			[self append:@"</part-group>\n" to:stream];
		}
	}	
}
/*********************************/
- (void)writeEndsGroup:(int)sNum to:(NSMutableString *)stream
{
	int i;
	int bType;
	for (i = 0; i < 3; ++i) {
		bType = [self getEndBrace:sNum atLevel:i];
		if (bType != END_OF_BRACES) {
			[self append:[NSString stringWithFormat:@"<part-group number=\"%d\" type=\"stop\"/>\n", i] to:stream];
		}
	}	
}
// first, determine if there the part structure is also a brace group and if so we don't need to have a group
/*********************************/
- (void)writePartData:(int)partNumber :(int)startStaff :(int)endStaff to:(NSMutableString *)stream
{
	NSString *prevString = @""; 
	int prevNum = -2;
	NSString *prevAbbrevString = @""; 
	int prevAbbrevNum = -2;
	NSString *iName;
	NSString *aName;
	BOOL useAbbrev = NO;
	BOOL useName = NO;
	int mChannel, mVel, patch;
	[self writeStartsGroup:startStaff+1 to:stream];					
	iName = [self getMainStringAt:startStaff];
	useName = YES;
	if (![iName length]) {
		if ((prevNum = startStaff - 1) && [prevString length]) {
			iName = [NSString stringWithString:prevString];
			prevString = @"";
			prevNum = -2;
		}
		else {
			iName = [self getSecondStringAt:startStaff]; 
			if ([iName length]) {
				prevString = [NSString stringWithString:iName];
				prevNum = startStaff;
			}
			else prevString = @"";
		}
	}
	if (![iName length]) {
		iName = [NSString stringWithFormat:@"Staff %d", startStaff+1];
		useName = NO;
	}		
	aName = [self getAbbreviatedMainStringAt:startStaff];
	useAbbrev = YES;
	if (![aName length]) {
		if ((prevAbbrevNum = startStaff - 1) && [prevAbbrevString length]) {
			aName = [NSString stringWithString:prevAbbrevString];
			prevAbbrevString = @"";
			prevAbbrevNum = -2;
			useAbbrev = YES;
		}
		else {
			aName = [self getAbbreviatedSecondStringAt:startStaff]; 
			if ([aName length]) {
				prevAbbrevString = [NSString stringWithString:aName];
				prevAbbrevNum = startStaff;
				useAbbrev = YES;
			}
			else prevAbbrevString = @"";
		}
	}
	if (![aName length]) {
		aName = [NSString stringWithFormat:@"St %d", startStaff+1];
		useAbbrev = NO;
	}
	[self append:[NSString stringWithFormat:@"<score-part id=\"P%d\">\n", partNumber] to:stream];
	tabCount++;
	if (useName) [self append:[NSString stringWithFormat:@"<part-name print-object=\"yes\">%@</part-name>\n", iName] to:stream];
	else [self append:[NSString stringWithFormat:@"<part-name print-object=\"no\">%@</part-name>\n", iName] to:stream];
	if (useAbbrev) [self append:[NSString stringWithFormat:@"<part-abbreviation print-object=\"yes\">%@</part-abbreviation>\n", aName] to:stream];
	else [self append:[NSString stringWithFormat:@"<part-abbreviation print-object=\"no\">%@</part-abbreviation>\n", aName] to:stream];
	[self append:[NSString stringWithFormat:@"<score-instrument id=\"P%d-I%d\">\n", partNumber, partNumber] to:stream];
	tabCount++;
	[self append:[NSString stringWithFormat:@"<instrument-name>%@</instrument-name>\n", iName] to:stream];
	tabCount--;
	[self append:@"</score-instrument>\n" to:stream];
	[self append:[NSString stringWithFormat:@"<midi-instrument id=\"P%d-I%d\">\n", partNumber, partNumber] to:stream];
	patch = [self patchAt:startStaff];
	mChannel = [self getChannelOfGStaff:startStaff];
	mVel = [self volumeValueAt:startStaff];
	tabCount++;
	[self append:[NSString stringWithFormat:@"<midi-channel>%d</midi-channel>\n", mChannel] to:stream];
	[self append:[NSString stringWithFormat:@"<midi-program>%d</midi-program>\n", patch] to:stream];
	[self append:[NSString stringWithFormat:@"<volume>%d</volume>\n", mVel] to:stream];
	tabCount--;
	[self append:@"</midi-instrument>\n" to:stream];		
	tabCount--;
	[self append:@"</score-part>\n" to:stream];
	[self writeEndsGroup:endStaff+1 to:stream];
}
/*********************************/
- (void)writePartList:(NSMutableString *)stream
{
	int i;
	int startStaff, endStaff, partNumber;
	[self buildBraceStructure];
	[self append:@"<part-list>\n" to:stream];
	groupNumber = 1;
	tabCount++;
	for (i = 0; i < maxParts; ++i) { // this was maxStaves
		partNumber =  parts[i].partNumber;
		startStaff = parts[i].startStaff;
		endStaff = parts[i].endStaff;
		if (partNumber != NO_PART) {
			[self writePartData:partNumber :startStaff :endStaff to:stream];
		}	
	}
	tabCount--;		
	[self append:@"</part-list>\n" to:stream];

}
/*********************************/
- (void)writeCredits:(NSMutableString *)stream
{
	NSEnumerator *pEnum = [pageList objectEnumerator];
	Page *page;
	PageNumber *pNum;
	int num;
	int xPos, yPos;
	int pCounter = 1;
	while ((page = [pEnum nextObject])) {
		pNum = [page pNumber];
		num = [page pageNumber];
		if (pNum) {
			xPos = iRound([pNum getXPos] * TENTHS);
			yPos = iRound([pNum getYPos] * TENTHS);
			if (xPos != 0.0 && yPos != 0.0) {
				[self append:[NSString stringWithFormat:@"<credit page=\"%d\">\n", pCounter] to:stream];
				tabCount++;
				[self append:[NSString stringWithFormat:@"<credit-words default-x=\"%d\" default-y=\"%d\" font-family=\"%@\" font-size=\"%f\" valign=\"bottom\" justify=\"left\">%d</credit-words>\n", 
					xPos, yPos, [pageNumberFont familyName], [pageNumberFont pointSize], num + 1] to:stream];
				tabCount--;
				[self append:@"</credit>\n" to:stream];		
			}
		}
		[self writeTextOnPage:pCounter to:stream];
		pCounter++;
	}
}
//NSTextView  attribute:atIndex:effectiveRange:
/*********************************/
- (void)writeTextOnPage:(int)pNum to:(NSMutableString *)stream
{
    id tImage;
	int xPos, yPos;
	NSFont *font;
    NSEnumerator *tEnum = [headerList objectEnumerator];
	NSRange range;
    while ((tImage = [tEnum nextObject])) {
		xPos = iRound([tImage x1] * TENTHS);
		yPos = iRound([tImage y1] * TENTHS);
//		font = [tImage lastFont];
        if ([[[(NWText *)tImage text] string] length]  > 0) {
            range = NSMakeRange(0,0);
            font = [[[(NWText *)tImage text] textStorage] attribute:NSFontAttributeName atIndex:0 effectiveRange:&range];
             [self append:[NSString stringWithFormat:@"<credit page=\"%d\">\n", pNum] to:stream];
            tabCount++;
            [self append:[NSString stringWithFormat:@"<credit-words default-x=\"%d\" default-y=\"%d\" font-family=\"%@\" font-size=\"%f\" valign=\"bottom\" justify=\"left\">%@</credit-words>\n",
                          xPos, yPos, [font familyName], [font pointSize], [[(NWText *)tImage text] string]] to:stream];
            tabCount--;
            [self append:@"</credit>\n" to:stream];
        }
    }
	tEnum = [textList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
		if ([tImage isMemberOfClass:[NWText class]]) {
			if ([tImage onPage] == pNum - 1) {
				xPos = iRound([tImage x1] * TENTHS);
				yPos = iRound([tImage y1] * TENTHS);
				range = NSMakeRange(0,0);
                if ([[[(NWText *)tImage text] string] length]  > 0) {
                    font = [[[(NWText *)tImage text] textStorage] attribute:NSFontAttributeName atIndex:0 effectiveRange:&range];
                    [self append:[NSString stringWithFormat:@"<credit page=\"%d\">\n", pNum] to:stream];
                    tabCount++;
                    [self append:[NSString stringWithFormat:@"<credit-words default-x=\"%d\" default-y=\"%d\" font-family=\"%@\" font-size=\"%f\" valign=\"bottom\" justify=\"left\">%@</credit-words>\n",
                                  xPos, yPos, [font familyName], [font pointSize], [[(NWText *)tImage text] string]] to:stream];
                    tabCount--;
                    [self append:@"</credit>\n" to:stream];
                }
			}
		}
	}
	tEnum = [titleList objectEnumerator];
    while ((tImage = [tEnum nextObject])) {
		if ([tImage isMemberOfClass:[NWText class]]) {
			if ([tImage onPage] == pNum - 1) {
				xPos = iRound([tImage x1] * TENTHS);
				yPos = iRound([tImage y1] * TENTHS);
				range = NSMakeRange(0,0);
                if ([[[(NWText *)tImage text] string] length]  > 0) {

                     font = [[[(NWText *)tImage text] textStorage] attribute:NSFontAttributeName atIndex:0 effectiveRange:&range];
                    [self append:[NSString stringWithFormat:@"<credit page=\"%d\">\n", pNum] to:stream];
                    tabCount++;
                    [self append:[NSString stringWithFormat:@"<credit-words default-x=\"%d\" default-y=\"%d\" font-family=\"%@\" font-size=\"%f\" valign=\"bottom\" justify=\"left\">%@</credit-words>\n",
                                  xPos, yPos, [font familyName], [font pointSize], [[(NWText *)tImage text] string]] to:stream];
                    tabCount--;
                    [self append:@"</credit>\n" to:stream];
                }
			}
		}
	}
}	
/*********************************/
- (void)writeHeader:(NSMutableString *)stream
{
	[self append:@"<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE score-partwise PUBLIC \"-//Recordare//DTD MusicXML 2.0 Partwise//EN\"\n\t\"http://www.musicxml.org/dtds/partwise.dtd\">\n" to:stream];
	[self append:@"<score-partwise version=\"2.0\">\n" to:stream];
	tabCount++;
}
/*********************************/
- (void)writeTrailer:(NSMutableString *)stream
{
	tabCount--;
	[self append:@"</score-partwise>\n" to:stream];
}
/*********************************/
- (void)writeDivider:(NSMutableString *)stream
{
	[stream appendString:@"<!--=========================================================-->\n"];
}
#define ONE_INCH_TENTHS 120
/*********************************/
- (void)writePageLayout:(NSMutableString *)stream
{
	int ss = iRound(cBlock.systemSpacing * TENTHS); 
	int sd = iRound(cBlock.staffSpacing * TENTHS); 
	int pH = iRound(docRect.size.height * TENTHS);
	int pW = iRound(docRect.size.width * TENTHS);
	int tM = iRound((docRect.size.height - cBlock.tMargin) * TENTHS) - ss;
	int bM = iRound(cBlock.bMargin * TENTHS) - ONE_INCH_TENTHS;
	int lM = iRound(cBlock.lMargin * TENTHS);
	int rM = iRound((docRect.size.width - cBlock.rMargin) * TENTHS);
	int ts = iRound((docRect.size.height - cBlock.tMargin) * TENTHS);
	systemDistance = ss;
	lastSystemDistance = 0;
	topSystemMargin = pH - (tM + ss);
	lMargin = lM;
	[self append:@"<page-layout>\n" to:stream];
	tabCount++;
	[self append:[NSString stringWithFormat:@"<page-height>%d</page-height>\n", pH] to:stream];	
	[self append:[NSString stringWithFormat:@"<page-width>%d</page-width>\n", pW] to:stream];
	[self append:@"<page-margins type=\"both\">\n" to:stream];
	tabCount++;
	[self append:[NSString stringWithFormat:@"<left-margin>%d</left-margin>\n", lM] to:stream];	
	[self append:[NSString stringWithFormat:@"<right-margin>%d</right-margin>\n", rM] to:stream];	
	[self append:[NSString stringWithFormat:@"<top-margin>%d</top-margin>\n", tM] to:stream];	
	[self append:[NSString stringWithFormat:@"<bottom-margin>%d</bottom-margin>\n", bM] to:stream];	
	tabCount--;
	[self append:@"</page-margins>\n" to:stream];
	tabCount--;
	[self append:@"</page-layout>\n" to:stream];
	[self append:@"<system-layout>\n" to:stream];
	tabCount++;
	[self append:@"<system-margins>\n" to:stream];
	tabCount++;
	[self append:@"<left-margin>0</left-margin>\n" to:stream];
	[self append:@"<right-margin>0</right-margin>\n" to:stream];
	tabCount--;
	[self append:@"</system-margins>\n" to:stream];
	[self append:[NSString stringWithFormat:@"<system-distance>%d</system-distance>\n", ss] to:stream];
	[self append:[NSString stringWithFormat:@"<top-system-distance>%d</top-system-distance>\n", ts] to:stream];
	tabCount--;
	[self append:@"</system-layout>\n" to:stream];
	[self append:@"<staff-layout>\n" to:stream];
	tabCount++;
	[self append:[NSString stringWithFormat:@"<staff-distance>%d</staff-distance>\n", sd] to:stream];
	tabCount--;
	[self append:@"</staff-layout>\n" to:stream];	
}
/*********************************/
- (void)writeAppearance:(NSMutableString *)stream
{
	float stemWidth = 0.02 * DEF_TENTHS;
	float beamWidth = [NSApp beamThickness] * DEF_TENTHS;
	float staffLine = [NSApp staffThickness] * DEF_TENTHS;
	float barlineWidth = 0.5 * TENTHS;
	float thickBLWidth = 2.0 * TENTHS;
	float ledgerWidth = .03125 * DEF_TENTHS;
	float endingWidth = 0.75 * TENTHS;
	float crescWidth = DEF_PTSIZE / [[controller getPreferences] crescLineThickness] * TENTHS;
	float tupletWidth = 0.75 * TENTHS;
	float encWidth = 0.75 * TENTHS;
	[self append:@"<appearance>\n" to:stream];
	tabCount++;
	[self append:[NSString stringWithFormat:@"<line-width type=\"stem\">%f</line-width>\n", stemWidth] to:stream];
	[self append:[NSString stringWithFormat:@"<line-width type=\"beam\">%f</line-width>\n", beamWidth] to:stream];
	[self append:[NSString stringWithFormat:@"<line-width type=\"staff\">%f</line-width>\n", staffLine] to:stream];
	[self append:[NSString stringWithFormat:@"<line-width type=\"light-barline\">%f</line-width>\n", barlineWidth] to:stream];
	[self append:[NSString stringWithFormat:@"<line-width type=\"heavy-barline\">%f</line-width>\n", thickBLWidth] to:stream];
	[self append:[NSString stringWithFormat:@"<line-width type=\"ledger\">%f</line-width>\n", ledgerWidth] to:stream];
	[self append:[NSString stringWithFormat:@"<line-width type=\"ending\">%f</line-width>\n", endingWidth] to:stream];
	[self append:[NSString stringWithFormat:@"<line-width type=\"wedge\">%f</line-width>\n", crescWidth] to:stream];
	[self append:[NSString stringWithFormat:@"<line-width type=\"enclosure\">%f</line-width>\n", encWidth] to:stream];
	[self append:[NSString stringWithFormat:@"<line-width type=\"tuplet-bracket\">%f</line-width>\n", tupletWidth] to:stream];
	[self append:@"<note-size type=\"grace\">70</note-size>\n" to:stream];
	[self append:@"<note-size type=\"cue\">70</note-size>\n" to:stream];
	tabCount--;
	[self append:@"</appearance>\n" to:stream];
	[self writeFonts:stream];
}
/*********************************/
- (void)writeFonts:(NSMutableString *)stream
{
	NSFont *tFont = [CONTROLLER textFont];
	NSFont *lFont = [CONTROLLER lyricFont];
	NSFont *mFont = [DRAWER passMusicFont];
	if (mFont) [self append:[NSString stringWithFormat:@"<music-font font-family=\"%@\" font-size=\"%f\"/>\n", [mFont familyName], [mFont pointSize]] to:stream];
	if (tFont) [self append:[NSString stringWithFormat:@"<word-font font-family=\"%@\" font-size=\"%f\"/>\n", [tFont familyName], [tFont pointSize]] to:stream];
	if (lFont) [self append:[NSString stringWithFormat:@"<lyric-font font-family=\"%@\" font-size=\"%f\" name=\"verse\"/>\n", [lFont familyName], [lFont pointSize]] to:stream];
}
/*********************************/
- (void)writeDefaults:(NSMutableString *)stream
{
	float mm = DEF_PTSIZE * PT2MM;
	[self append:@"<defaults>\n" to:stream];
	tabCount++;
	[self append:@"<scaling>\n" to:stream];
	tabCount++;
	[self append:[NSString stringWithFormat:@"<millimeters>%f</millimeters>\n", mm] to:stream];
	[self append:@"<tenths>40</tenths>\n" to:stream];
	tabCount--;
	[self append:@"</scaling>\n" to:stream];
	[self writePageLayout:stream];
	[self writeAppearance:stream];
	tabCount--;
	[self append:@"</defaults>\n" to:stream];				  
}
/*********************************/
- (void)writeIdentification:(NSMutableString *)stream
{
	[self append:@"<identification>\n" to:stream];	
	tabCount++;
	[self append:@"<encoding>\n" to:stream];
	tabCount++;
	[self append:@"<software>NoteAbilityPro for Macintosh</software>\n" to:stream];
	NSDate *now = [NSDate date];	
	NSString *strDate = [[NSString alloc] initWithFormat:@"%@",now];
	NSArray *arr = [strDate componentsSeparatedByString:@" "];
	[self append:[NSString stringWithFormat:@"<encoding-date>%@</encoding-date>\n", [arr objectAtIndex:0]] to:stream];
	[self append:@"<supports attribute=\"new-system\" element=\"print\" type=\"yes\" value=\"yes\"/>\n" to:stream];
	[self append:@"<supports attribute=\"new-page\" element=\"print\" type=\"yes\" value=\"yes\"/>\n" to:stream];
	tabCount--;
	[self append:@"</encoding>\n" to:stream];
	tabCount--;
	[self append:@"</identification>\n" to:stream];
}
/*********************************/

@end
