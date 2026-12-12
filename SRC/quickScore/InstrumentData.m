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


#import "InstrumentData.h"
#import "NWAll.h"


static NSArray *allInstruments = nil;
static NSArray *allInstruments2 = nil;
static NSArray *allInstruments3 = nil;


@implementation InstrumentData


/*********************/
- (id)init
{
    self = [super init];
    if (self) {
        if (!allInstruments) {
            allInstruments = [[NSArray alloc] initWithObjects:
                    @"Grand Piano",@"Grand Piano 2", @"Grand Piano 3", @"Honkytonk Piano", @"Electric Piano",
                    @"Electric Piano 2", @"Harpsichord", @"Clavinet", @"Celeste", @"Glockenspiel",
                    @"Music Box", @"Vibraphone", @"Marimba", @"Xylophone", @"Tubular Bells",
                    @"Dulcimer", @"Hammond Organ", @"Percussive Organ", @"Rock Organ", @"Church Organ",
                    @"Reed Organ", @"Accordion", @"Harmonica", @"Accordion 2", @"Nylon Guitar",
                    @"Guitar", @"Jazz Guitar", @"Clean Guitar", @"Guitar with mute", @"Overdrive Guitar",
                    @"Distortion Guitar", @"Guitar Harmonics", @"Acoustic Bass", @"Elec. Bass (fingers)", @"Elec. Bass (pick)",
                    @"Fretless Bass", @"Slap Bass", @"Not Defined",  @"Not Defined", @"Not Defined",
                    @"Violin", @"Viola", @"Cello", @"Doublebass", @"Strings Tremolo",
                    @"Strings Pizz.", @"Harp", @"Timpani", @"Strings", @"Slow Strings",
                    @"Not Defined", @"Not Defined", @"Choir", @"Not Defined", @"Not Defined",
                    @"Trombone (muted)", @"Trumpet", @"Trombone", @"Tuba", @"Trumpet (muted)",
                    @"French Horn", @"Brass Section", @"Not Defined", @"Not Defined", @"Soprano Sax",
                    @"Alto Sax", @"Tenor Sax", @"Baritone Sax", @"Oboe", @"English Horn",
                    @"Bassoon", @"Clarinet", @"Piccolo", @"Flute", @"Recorder", nil];
        }
        if (!allInstruments2) {
            allInstruments2 = [[NSArray alloc] initWithObjects: @"Piano 1", @"Piano 2", @"Piano 3", @"Honty-tonk", @"E.Piano 1",
                @"E.Piano 2", @"Harpsichord", @"Clav.", @"Celesta", @"Glockenspiel",
                @"Music Box", @"Vibraphone", @"Marimba", @"Xylophone", @"Tubular-bell",
                @"Santur", @"Organ 1", @"Organ 2", @"Organ 3", @"Church Org.1",
                @"Reed Organ", @"Accordion Fr", @"Harmonica", @"Bandoneon", @"Nylon-str.Gt",
                @"Steel-str.Gt", @"Jazz Gt.", @"Clean Gt.", @"Muted Gt.", @"Overdrive Gt",
                @"DistortionGt", @"Gt.Harmonics", @"Acoustic Bs.", @"Fingered Bs.", @"Picked Bs.",
                @"Fretless Bs.", @"Slap Bass 1", @"Slap Bass 2", @"Synth Bass 1", @"Synth Bass 2",
                @"Violin", @"Viola", @"Cello", @"Contrabass", @"Tremolo Str",
                @"PizzicatoStr", @"Harp", @"Timpani", @"Strings", @"Slow Strings",
                @"Syn.Strings1", @"Syn.Strings2", @"Choir Aahs", @"Voice Oohs", @"SynVox",
                @"OrchestraHit", @"Trumpet", @"Trombone", @"Tuba", @"MutedTrumpet",
                @"French Horns", @"Brass 1", @"Synth Brass1", @"Synth Brass2", @"Soprano Sax",
                @"Alto Sax", @"Tenor Sax", @"Baritone Sax", @"Oboe", @"English Horn",
                @"Bassoon", @"Clarinet", @"Piccolo", @"Flute", @"Recorder",
                @"Pan Flute", @"Bottle Blow", @"Shakuhachi", @"Whistle", @"Ocarina",
                @"Square Wave", @"Saw Wave", @"Syn.Calliope", @"Chiffer Lead", @"Charang",
                @"Solo Vox", @"5th SawWave", @"Bass & Lead", @"Fantasia", @"Warm Pad",
                @"Polysynth", @"Space Voice", @"Bowed Glass", @"Metal Pad", @"Halo Pad",
                @"Sweep Pad", @"Ice Rain", @"Soundtrack", @"Crystal", @"Atmosphere",
                @"Brightness", @"Goblin", @"Echo Drops", @"Star Theme", @"Sitar",
                @"Banjo", @"Shamisen", @"Koto", @"Kalimba", @"Bagpipe",
                @"Fiddle", @"Shanai", @"Tinkle Bell", @"Agogo", @"Steel Drums",
                @"Woodblock", @"Taiko", @"Melo. Tom 1", @"Synth Drum", @"Reverse Cym.",
                @"Gt.FretNoise", @"Breath Noise", @"Seashore", @"Bird", @"Telephone",
                @"Helicopter", @"Applause", @"Gun Shot", nil];
        }
        if (!allInstruments3) {
             allInstruments3 = [[NSArray alloc] initWithObjects: @"Drum Set", @"Mixed Percussion", @"Snare Drum", @"Bass Drum", @"Cymbals", @"Tam-tam",
                                @"Tambourine", @"Brass Chimes", @"Vibraslap", @"Bell Tree", @"Shaker", @"Finger Cymbals", nil];
        }
        key = 0;
        transposition = 0;
        abbreviation = @"";
        label = @"";
        clef1 = TREBLECLEF;
        clef2 = BASSCLEF;
        clef3 = BASSCLEF;
        patch = 0;
        numStaves = 1;
        category = 0;
        device = DLS1_OUT;
        staffType = STAFF;
    }
    return self;
}

- (void)getAttributesFrom:(int)cat :(int)inst
{
    if (cat == 0) [self category0:inst];
    else if (cat == 1)  [self category1:inst];
    else if (cat == 2)  [self category2:inst];
    else if (cat == 3)  [self category3:inst];
    else if (cat == 4)  [self category4:inst];
    else if (cat == 5)  [self category5:inst];
    else if (cat == 6)  [self category6:inst];
    else if (cat == 7)  [self category7:inst];
    else if (cat == 8)  [self category8:inst];
    else {
        patch = 74;
        label = @"Flute";
        abbreviation = @"Fl.";
        clef1 = TREBLECLEF;
        numStaves = 1;
        key = 0;
		staffType = STAFF;
    }
}
/*********************/
- (void)category0:(int)whichInst
{
	staffType = STAFF;
    category = 0;
    clef1 = TREBLECLEF;
    numStaves = 1;
    patch = 1;
    label = @"";
    abbreviation = @"";
    switch (whichInst) {
        case 0:
            break;
        case 1:
            clef1 = BASSCLEF;
            break;
        case 2:
            clef1 = ALTOCLEF;
            break;
        case 3:
            clef1 = TENORCLEF;
            break;
        case 4:
            numStaves = 2;
            clef1 = TREBLECLEF;
            clef2 = BASSCLEF;
            break;
        case 5:
            numStaves = 2;
            clef1 = TREBLECLEF;
            clef2 = TREBLECLEF;
            break;
        case 6:
            numStaves = 2;
            clef1 = BASSCLEF;
            clef2 = BASSCLEF;
            break;
        case 7:
            numStaves = 3;
            clef1 = TREBLECLEF;
            clef2 = TREBLECLEF;
            clef3 = BASSCLEF;
            break;
        case 8:
            numStaves = 3;
            clef1 = BASSCLEF;
            clef2 = TREBLECLEF;
            clef3 = BASSCLEF;
            break;
        case 9:
            numStaves = 1;
            clef1 = NULLIMAGE;
			staffType = CYPHER_STAFF;
             break;
        case 10:
            numStaves = 1;
            clef1 = PERCCLEF;
			staffType = FOUR_LINE_STAFF;
			break;
        case 11:
            numStaves = 1;
            clef1 = PERCCLEF;
			staffType = THREE_LINE_STAFF;
			break;
        case 12:
            numStaves = 1;
            clef1 = PERCCLEF;
			staffType = TWO_LINE_STAFF;
			break;
        case 13:
            numStaves = 1;
            clef1 = PERCCLEF;
			staffType = ONE_LINE_STAFF;
			break;
        case 14:
            numStaves = 1;
            clef1 = NULLIMAGE;
			staffType = NO_LINE_STAFF;
			break;
		case 15:
            numStaves = 1;
            clef1 = NULLIMAGE;
			staffType = SIX_LINE_STAFF;
			break;

    }
}

/*********************/
enum { PICC, FLUTE, AFLUTE, BFLUTE, OBOE, EHORN, CORA, EFLATCLAR, BFLATCLAR, ACLAR, ALTOCLAR, BCLAR, CBCLAR, BASSOON, CBASSOON,
SSAX, ASAX, TSAX, BSAX, REC };
/*********************************/
- (void)category1:(int)whichInst
{
    category = 1;
    clef1 = TREBLECLEF;
    numStaves = 1;
	staffType = STAFF;
    switch (whichInst) {
        case PICC:
            patch = 73;
            label = @"Piccolo";
            abbreviation = @"Picc.";
            transposition = 12;
            break;
        case FLUTE:
            patch = 74;
            label = @"Flute";
            abbreviation = @"Fl.";
            break;
		case AFLUTE:
            patch = 78;
            label = @"Alto Flute";
            abbreviation = @"AFl.";
            transposition = -5;
            key = 1;
          	break;
		case BFLUTE:
            patch = 78;
            label = @"Bass Flute";
            abbreviation = @"BFl.";
            transposition = -12;
            break;
       case OBOE:
            patch = 69;
            label = @"Oboe";
            abbreviation = @"Ob.";
            break;
        case EHORN:
            patch = 70;
            label = @"English Horn";
            abbreviation = @"EHn.";
            transposition = -7;
            key = -1;
            break;
         case CORA:
            patch = 70;
            label = @"Cor Anglais";
            abbreviation = @"Cor.";
            transposition = -7;
            key = -1;
            break;
        case EFLATCLAR:
            patch = 72;
            label = @"Clarinet (Eb)";
            abbreviation = @"EbCl.";
            transposition = 3;
            key = -3;
           break;
        case BFLATCLAR:
            patch = 72;
            label = @"Clarinet (Bb)";
            abbreviation = @"Cl.";
            transposition = -2;
            key = -2;
           break;
        case ACLAR:
            patch = 72;
            label = @"Clarinet (A)";
            abbreviation = @"Cl.";
            transposition = -3;
            key = 3;
            break;
        case ALTOCLAR:
            patch = 72;
            label = @"Alto Clarinet";
            abbreviation = @"ACl.";
            transposition = -9;
            key = -3;
            break;
        case BCLAR:
            patch = 77;
            label = @"Bass Clarinet";
            abbreviation = @"BCl.";
            transposition = -14;
            key = -2;
            break;
         case CBCLAR:
            patch = 77;
            label = @"Contrabass Clarinet";
            abbreviation = @"CBCl.";
            transposition = -26;
            key = -2;
            break;
       case BASSOON:
            patch = 71;
            label = @"Bassoon";
            abbreviation = @"Bsn.";
            clef1 = BASSCLEF;
            break;
        case CBASSOON:
            patch = 76;
            label = @"Contrabassoon";
            abbreviation = @"Cbsn.";
            clef1 = BASSCLEF;
            transposition = -12;
           break;
        case SSAX:
            patch = 65;
            label = @"Soprano Sax";
            abbreviation = @"S.Sax.";
             transposition = -2;
            break;
        case ASAX:
            patch = 66;
            label = @"Alto Sax";
            abbreviation = @"A.Sax.";
            transposition = -9;
            key = -3;
            break;
        case TSAX:
            patch = 67;
            label = @"Tenor Sax";
            abbreviation = @"T.Sax.";
            transposition = -14;
            key = -2;
           break;
        case BSAX:
            patch = 68;
            label = @"Baritone Sax";
            abbreviation = @"B.Sax.";
            transposition = -21;
            key = -3;
           break;
        case REC:
            patch = 75;
            label = @"Recorder";
            abbreviation = @"Rec.";
            break;
    }

}
/*********************/
- (void)category2:(int)whichInst
{
    category = 2;
    clef1 = TREBLECLEF;
    numStaves = 1;
	staffType = STAFF;
    switch (whichInst) {
        case 0:
            patch = 61;
            label = @"Horn (F)";
            abbreviation = @"Hn";
            transposition = -7;
            key = -1;
            break;
        case 1:
            patch = 61;
            label = @"Horn (F)";
            abbreviation = @"Hn";
            transposition = -7;
    		numStaves = 2;
            key = -1;
            clef2 = TREBLECLEF;
            break;
        case 2:
            patch = 57;
            label = @"Piccolo Tpt (Bb)";
            abbreviation = @"P.Tpt.";
            transposition = 10;
            key = -2;
           break;
        case 3:
            patch = 57;
            label = @"Trumpet (D)";
            abbreviation = @"D Tpt.";
            transposition = 2;
            key = 2;
           break;
         case 4:
            patch = 57;
            label = @"Trumpet (Bb)";
            abbreviation = @"Tpt.";
            transposition = -2;
            key = -2;
           break;
         case 5:
            patch = 57;
            label = @"Trumpet (C)";
            abbreviation = @"Tpt.";
            break;
         case 6:
            patch = 57;
            label = @"Flugelhorn";
            abbreviation = @"Flhn.";
            transposition = -2;
            key = -2;
          	break;
         case 7:
            patch = 57;
            label = @"Cornet";
            abbreviation = @"Crt.";
            transposition = -2;
            key = -2;
           break;
        case 8:
            patch = 58;
            label = @"Trombone";
            abbreviation = @"Tbn.";
            clef1 = BASSCLEF;
            break;
        case 9:
            patch = 58;
            label = @"B.Trombone";
            abbreviation = @"BTbn.";
            clef1 = BASSCLEF;
            break;
        case 10:
            patch = 59;
            label = @"Euphonium";
            abbreviation = @"Euph.";
            clef1 = BASSCLEF;
            break;
        case 11:
            patch = 59;
            label = @"Tuba";
            abbreviation = @"Tba.";
            clef1 = BASSCLEF;
            break;
    }
}
/*********************/
- (void)category3:(int)whichInst
{
    category = 3;
    clef1 = TREBLECLEF;
    clef2 = BASSCLEF;
    numStaves = 2;
	staffType = STAFF;
    switch (whichInst) {
        case 0:
            patch = 1;
            label = @"Piano";
            abbreviation = @"Pno.";
             break;
        case 1:
            patch = 5;
            label = @"Electric Piano";
            abbreviation = @"EPno.";
            break;
        case 2:
            patch = 47;
            label = @"Harp";
            abbreviation = @"Hrp.";
            break;
        case 3:
            patch = 22;
            label = @"Accordion";
            abbreviation = @"Acc.";
            break;
        case 4:
            patch = 91;
            device = DLS2_OUT;
            label = @"Synthesizer";
            abbreviation = @"Synth.";
			break;
        case 5:
            patch = 20;
            label = @"Organ";
            abbreviation = @"Org.";
            break;
        case 6:
			numStaves = 3;
            patch = 20;
            label = @"Organ";
            abbreviation = @"Org.";
			clef3 = BASSCLEF;
            break;
    }
}
/*********************/
- (void)category4:(int)whichInst
{
    category = 4;
    clef1 = TREBLECLEF;
    numStaves = 1;
	staffType = STAFF;
    switch (whichInst) {
        case 0:
            patch = 10;
            label = @"GlockenSpiel";
            abbreviation = @"Glk.";
            transposition = 24;
            break;
        case 1:
            patch = 11;
            label = @"Crotales";
            abbreviation = @"Crot.";
            transposition = 24;
            break;
        case 2:
            patch = 14;
            label = @"Xylophone";
            abbreviation = @"Xyl.";
            transposition = 12;
            break;
        case 3:
            patch = 13;
            label = @"Marimba";
            abbreviation = @"Mar.";
            numStaves = 2;
            clef2 = BASSCLEF;
            break;
        case 4:
            patch = 12;
            label = @"Vibraphone";
            abbreviation = @"Vib.";
            break;
        case 5:
            patch = 9;
            label = @"Celesta";
            abbreviation = @"Cel.";
            numStaves = 2;
            clef2 = BASSCLEF;
            transposition = 12;
            break;
        case 6:
            patch = 48;
            label = @"Timpani";
            abbreviation = @"Timp.";
            clef1 = BASSCLEF;
            break;
        case 7:
            patch = 15;
            label = @"Tubular Bells";
            abbreviation = @"TB.";
            break;
        case 8:
            patch = 1;
            device = DLS3_OUT;
           label = @"Drum Set";
            abbreviation = @"Dr.";
            clef1 = PERCCLEF;
            break;
        case 9:
            patch = 4;
            device = DLS3_OUT;
            label = @"Bass Drum";
            abbreviation = @"BD.";
            clef1 = PERCCLEF;
            staffType = ONE_LINE_STAFF;
            break;
        case 10:
            patch = 5;
            device = DLS3_OUT;
            label = @"Cymbal";
            abbreviation = @"Cym.";
            clef1 = PERCCLEF;
            staffType = ONE_LINE_STAFF;
            break;
        case 11:
            device = DLS3_OUT;
            patch = 2;
            label = @"Percussion 1";
            abbreviation = @"Per.1";
            clef1 = PERCCLEF;
            break;
        case 12:
            device = DLS3_OUT;
           patch = 2;
            label = @"Percussion 2";
            abbreviation = @"Per.2";
            clef1 = PERCCLEF;
            break;
        case 13:
            device = DLS3_OUT;
            patch = 2;
            label = @"Percussion 3";
            abbreviation = @"Per.3";
            clef1 = PERCCLEF;
            break;
        case 14:
            device = DLS3_OUT;
            patch = 2;
            label = @"Percussion 4";
            abbreviation = @"Per.4";
            clef1 = PERCCLEF;
            break;
        case 15:
            device = DLS3_OUT;
            patch = 2;
            label = @"Percussion";
            abbreviation = @"Per.";
            clef1 = PERCCLEF;
            staffType = ONE_LINE_STAFF;
            break;
        case 16:
            device = DLS3_OUT;
            patch = 2;
            label = @"Percussion";
            abbreviation = @"Per.";
            clef1 = PERCCLEF;
            staffType = TWO_LINE_STAFF;
            break;
        case 17:
            device = DLS3_OUT;
            patch = 2;
            label = @"Percussion";
            abbreviation = @"Per.";
            clef1 = PERCCLEF;
            staffType = THREE_LINE_STAFF;
            break;
        case 18:
            device = DLS3_OUT;
            patch = 2;
            label = @"Percussion";
            abbreviation = @"Per.";
            clef1 = PERCCLEF;
            staffType = FOUR_LINE_STAFF;
        case 19:
            patch = 3;
            device = DLS3_OUT;
            label = @"Snare Drum";
            abbreviation = @"SD.";
            clef1 = PERCCLEF;
            staffType = ONE_LINE_STAFF;
            break;
        case 20:
            patch = 6;
            device = DLS3_OUT;
            label = @"Tam-tam";
            abbreviation = @"TT.";
            clef1 = PERCCLEF;
            staffType = ONE_LINE_STAFF;
            break;
        case 21:
            patch = 7;
            device = DLS3_OUT;
            label = @"Brass Chimes";
            abbreviation = @"Ch.";
            clef1 = PERCCLEF;
            staffType = ONE_LINE_STAFF;
            break;
        case 22:
             patch = 8;
             device = DLS3_OUT;
             label = @"Tambourine";
             abbreviation = @"Tamb.";
             clef1 = PERCCLEF;
             staffType = ONE_LINE_STAFF;
             break;
         case 23:
             patch = 9;
             device = DLS3_OUT;
             label = @"Vibraslap";
             abbreviation = @"VS.";
             clef1 = PERCCLEF;
             staffType = ONE_LINE_STAFF;
            break;
        case 24:
             patch = 10;
             device = DLS3_OUT;
             label = @"Bell Tree";
             abbreviation = @"BT";
             clef1 = PERCCLEF;
             staffType = ONE_LINE_STAFF;
             break;
         case 25:
             patch = 11;
             device = DLS3_OUT;
             label = @"Shaker";
             abbreviation = @"Sh.";
             clef1 = PERCCLEF;
             staffType = ONE_LINE_STAFF;
            break;
        case 26:
            patch = 12;
            device = DLS3_OUT;
            label = @"Finger Cymbal";
            abbreviation = @"FC.";
            clef1 = PERCCLEF;
            staffType = ONE_LINE_STAFF;
            break;
   }
}
/*********************/
- (void)category5:(int)whichInst
{
    category = 5;
    clef1 = TREBLECLEF;
    numStaves = 1;
	staffType = STAFF;
    switch (whichInst) {
        case 0:
            patch = 41;
            label = @"Violin";
            abbreviation = @"Vn.";
            break;
        case 1:
            patch = 41;
            label = @"Violin 1";
            abbreviation = @"Vn.1";
            break;
        case 2:
            patch = 41;
            label = @"Violin 2";
            abbreviation = @"Vn.2.";
            break;
        case 3:
            patch = 42;
            label = @"Viola";
            abbreviation = @"Vla.";
            clef1 = ALTOCLEF;
            break;
        case 4:
            patch = 43;
            label = @"Cello";
            abbreviation = @"Vc.";
            clef1 = BASSCLEF;
           break;
        case 5:
            patch = 44;
            label = @"Double Bass";
            abbreviation = @"DB.";
            clef1 = BASSCLEF;
            transposition = -12;
            break;
        case 6:
            patch = 25;
            label = @"Acoustic Guitar";
            abbreviation = @"Gtr.";
            break;
        case 7:
            patch = 27;
            label = @"Electric Guitar";
            abbreviation = @"Gtr.";
            break;
        case 8:
            patch = 26;
            label = @"Mandolin";
            abbreviation = @"Mand.";
            device = DLS2_OUT;
            break;
        case 9:
            patch = 106;
            device = DLS2_OUT;
            label = @"Banjo";
            abbreviation = @"Bjo.";
            break;
        case 10:
            patch = 25;
            device = DLS2_OUT;
            label = @"Ukulele";
            abbreviation = @"Uk.";
            break;
       case 11:
            patch = 34;
            label = @"Electric Bass";
            abbreviation = @"E.Bass";
            clef1 = BASSCLEF;
            break;
    }
}
/*********************************/
- (void)category6:(int)whichInst
{
    category = 6;
    clef1 = TREBLECLEF;
    numStaves = 1;
	staffType = STAFF;
    switch (whichInst) {
        case 0:
            patch = 53;
            label = @"Voice";
            abbreviation = @"Vce.";
            break;
        case 1:
            patch = 53;
            label = @"Soprano";
            abbreviation = @"Sop.";
            break;
        case 2:
            patch = 53;
            label = @"Alto";
            abbreviation = @"Al.";
            break;
        case 3:
            patch = 53;
            label = @"Tenor";
            abbreviation = @"Ten.";
            clef1 = TREBLECLEF;
			transposition = -12;
            break;
         case 4:
            patch = 53;
            label = @"Tenor";
            abbreviation = @"Ten.";
            clef1 = BASSCLEF;
            break;
       case 5:
            patch = 53;
            label = @"Bass";
            abbreviation = @"Bs.";
            clef1 = BASSCLEF;
            break;
        case 6:
            patch = 53;
            label = @"Female Voices";
            abbreviation = @"Fem.";
            break;
        case 7:
            patch = 53;
            label = @"Male Voices";
            abbreviation = @"Male";
            clef1 = BASSCLEF;
            break;
    }
}
/*********************************/
- (void)category8:(int)whichInst
{
    category = 8;
    clef1 = TREBLECLEF;
    numStaves = 1;
    switch (whichInst) {
        case 0:
            patch = 90;
            label = @"Pad";
            abbreviation = @"Pd.";
            device = DLS2_OUT;
            break;
        case 1:
            patch = 126;
            label = @"SoundFX";
            abbreviation = @"FX.";
            device = DLS2_OUT;
           break;
        case 2:
            patch = 1;
            label = @"MaxMSP";
            abbreviation = @"Max.";
			staffType = ONE_FIVE_STAFF;
     		clef1 = NULLIMAGE;
            break;
        case 3:
            patch = 1;
            label = @"Electronics";
            abbreviation = @"Elec.";
			staffType = ONE_FIVE_STAFF;
    		clef1 = NULLIMAGE;
             break;
        case 4:
   			clef1 = NULLIMAGE;
            patch = 1;
            label = @"Audio";
            abbreviation = @"Aud.";
			staffType = SOUND_STAFF;
            break;
    }
}
/*********************************/
- (void)category7:(int)whichInst
{
    category = 7;
    clef1 = NULLIMAGE;
    numStaves = 1;
	staffType = CYPHER_STAFF;

    switch (whichInst) {
        case 0:
            patch = 51;
            label = @"Erhu";
            abbreviation = @"Er.";
            device = DLS2_OUT;
            break;
        case 1:
            patch = 100;
            label = @"Pipa";
            abbreviation = @"Pi.";
            device = DLS2_OUT;
            break;
        case 2:
            patch = 26;
            label = @"Ruan";
            abbreviation = @"Rn.";
            device = DLS2_OUT;
            break;
        case 3:
            patch = 26;
            label = @"Yueqin";
            abbreviation = @"Yu.";
            device = DLS2_OUT;
            break;
        case 4:
            patch = 105;
            label = @"Guqin";
            abbreviation = @"Gu.";
            device = DLS2_OUT;
            break;
        case 5:
            patch = 105;
            label = @"Zheng";
            abbreviation = @"Zh.";
            device = DLS1_OUT;
            break;
        case 6:
            patch = 105;
            label = @"Yanqin";
            abbreviation = @"Yan.";
            device = DLS1_OUT;
            break;
        case 7:
            patch = 1;
            label = @"";
            abbreviation = @"";
            device = DLS1_OUT;
            break;
        case 8:
            patch = 1;
            label = @"";
            abbreviation = @"";
            staffType = ANCIENT_STAFF;
            device = DLS1_OUT;
          break;
   }
}
/*********************/
- (int)firstClef:(BOOL)isTransposed
{
    if (!isTransposed) {
        if (transposition == -14) return BASSCLEF;
		if (transposition == -26) return BASSOCTCLEF;
        if (transposition == 12 && clef1 == BASSCLEF) return BASSOCTUPCLEF;
        if (transposition == 12 && clef1 == TREBLECLEF) return SOPRANOCLEF;
        if (transposition == -12 && clef1 == BASSCLEF) return BASSOCTCLEF;
        if (transposition == -12 && clef1 == TREBLECLEF) return TTREBLECLEF;
        if (transposition == -21) return BASSCLEF;
        if (transposition == 24) return TREBLEDOUBLECLEF;
    }
    return clef1;
}
/*********************/
- (int)secondClef:(BOOL)isTransposed
{
    if (!isTransposed) {
        if (transposition == -14) return BASSCLEF;
		if (transposition == -26) return BASSOCTCLEF;
        if (transposition == 12 && clef2 == BASSCLEF) return BASSOCTUPCLEF;
        if (transposition == 12 && clef2 == TREBLECLEF) return SOPRANOCLEF;
        if (transposition == -12 && clef2 == BASSCLEF) return BASSOCTCLEF;
        if (transposition == -12 && clef2 == TREBLECLEF) return TTREBLECLEF;
        if (transposition == -21) return BASSCLEF;
        if (transposition == 24) return TREBLEDOUBLECLEF;
    }
    return clef2;
}
/*********************/
- (int)thirdClef:(BOOL)isTransposed
{
    if (!isTransposed) {
        if (transposition == -14) return BASSCLEF;
		if (transposition == -26) return BASSOCTCLEF;
        if (transposition == 12 && clef2 == BASSCLEF) return BASSOCTUPCLEF;
        if (transposition == 12 && clef2 == TREBLECLEF) return SOPRANOCLEF;
        if (transposition == -12 && clef2 == BASSCLEF) return BASSOCTCLEF;
        if (transposition == -12 && clef2 == TREBLECLEF) return TTREBLECLEF;
        if (transposition == -21) return BASSCLEF;
        if (transposition == 24) return TREBLEDOUBLECLEF;
    }
    return clef3;
}

/*********************/
- (int)key { return key; }
- (int)transposition { return transposition; }
- (NSString *)label { return label; }
- (NSString *)abbreviation { return abbreviation; }
- (int)patch { return patch; }
- (int)device { return device; }
- (int)category { return category; }
- (int)clef1 { return clef1; }
- (int)clef2 { return clef2; }
- (int)clef3 { return clef3; }

- (NSString *)instrumentName 
{
	if (device == DLS1_OUT) {
		if (patch > 0 && patch <= 75) {
			return [allInstruments objectAtIndex:patch - 1];
		}
	}
	else if (device == DLS2_OUT) {
		if (patch > 0 && patch <= 128) {
			return [allInstruments2 objectAtIndex:patch - 1];
		}
	}
	return @"";
}
- (int)numStaves { return numStaves; }
- (int)staffType {return staffType; }
- (void)setLabel:(NSString *)s { label = [s copy]; }
- (void)setAbbrev:(NSString *)s { abbreviation = [s copy]; }

/*******************************/
- (void)encodeWithCoder:(NSCoder *)aCoder
{
	if ([CONTROLLER activity] == EXPORTING_IPAD) {
	    [aCoder encodeInt:patch forKey:@"patch"];
	    [aCoder encodeInt:category forKey:@"category"];
	    [aCoder encodeInt:transposition forKey:@"transposition"];
	    [aCoder encodeInt:clef1 forKey:@"clef1"];
	    [aCoder encodeInt:clef2 forKey:@"clef2"];
	    [aCoder encodeInt:clef3 forKey:@"clef3"];
	    [aCoder encodeInt:device forKey:@"device"];
	    [aCoder encodeInt:key forKey:@"key"];
	    [aCoder encodeInt:staffType forKey:@"staffType"];
		[aCoder encodeObject:label forKey:@"label"];
		[aCoder encodeObject:abbreviation forKey:@"abbreviation"];
	}
	else {
        [aCoder encodeValuesOfObjCTypes:"iiiiiiiiii",&patch, &category, &numStaves, &transposition, &clef1, &clef2, &clef3, &device, &key, &staffType];
		[aCoder encodeObject:label];
		[aCoder encodeObject:abbreviation];
	}
}
/*******************************/
- (id)initWithCoder:(NSCoder *)aDecoder
{
	if ([CONTROLLER importFromIPad] == YES) {
     	patch = [aDecoder decodeIntForKey:@"patch"];
      	category = [aDecoder decodeIntForKey:@"category"];
      	numStaves = [aDecoder decodeIntForKey:@"numStaves"];
     	transposition = [aDecoder decodeIntForKey:@"transposition"];
     	clef1 = [aDecoder decodeIntForKey:@"clef1"];
     	clef2 = [aDecoder decodeIntForKey:@"clef2"];
     	clef3 = [aDecoder decodeIntForKey:@"clef3"];
     	device = [aDecoder decodeIntForKey:@"device"];
     	key = [aDecoder decodeIntForKey:@"key"];
     	staffType = [aDecoder decodeIntForKey:@"staffType"];
		label = [aDecoder decodeObjectForKey:@"label"];
		abbreviation = [aDecoder decodeObjectForKey:@"abbreviation"] ;
	}
	else {
        [aDecoder decodeValuesOfObjCTypes:"iiiiiiiiii",&patch, &category, &numStaves, &transposition, &clef1, &clef2, &clef3, &device, &key, &staffType];
		label = [aDecoder decodeObject];
		abbreviation = [aDecoder decodeObject];
	}
	return self;
}
- (id)copyWithZone:(NSZone *)zone
{
    InstrumentData *newObj = [[InstrumentData allocWithZone:zone] init];
    [newObj setPatch:patch];
	[newObj setCategory:category];
	[newObj setNumStaves:numStaves];
	[newObj setTransposition:transposition];
	[newObj setClef1:clef1];
	[newObj setClef2:clef2];
	[newObj setClef3:clef3];
	[newObj setDevice:device];
    [newObj setStaffType:staffType];
	[newObj setKey:key];
	[newObj setLabel:label];
	[newObj setAbbrev:abbreviation];
    return newObj;
}

- (void)setNumStaves:(int)n { numStaves = n; }
- (void)setPatch:(int)p { patch = p; }
- (void)setCategory:(int)c { category = c; }
- (void)setTransposition:(int)t { transposition = t; }
- (void)setClef1:(int)c { clef1 = c; }
- (void)setClef2:(int)c { clef2 = c; }
- (void)setClef3:(int)c { clef3 = c; }
- (void)setDevice:(int)d { device = d; }
- (void)setKey:(int)k { key = k; }
- (void)setStaffType:(int)s { staffType = s; }
@end
