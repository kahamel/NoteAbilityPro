/*

  Copyright (C) 2003  Grame

  This library is free software; you can redistribute it and/or
  modify it under the terms of the GNU Lesser General Public
  License as published by the Free Software Foundation; either
  version 2.1 of the License, or (at your option) any later version.

  This library is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
  Lesser General Public License for more details.

  You should have received a copy of the GNU Lesser General Public
  License along with this library; if not, write to the Free Software
  Foundation, Inc., 59 Temple Place, Suite 330, Boston, MA  02111-1307  USA

  Grame Research Laboratory, 9 rue du Garet, 69001 Lyon - France
  grame@grame.fr

*/


/* NOTES FOR Dominique...
1) the harmonic tag needs a ReplaceParser rather than AddParser
2) Parser error with < or > inside a comment

*/


#define debug	// cout << "visite " << __LINE__ << endl; fflush(stdout);

#include "TXML2GuidoVisitor.h"
#include "LibMusicXML.h"
#include "guido.h"
#include "GuidoChecker.h"

#include <sstream>
#include <iostream>
#include <math.h>

//#include "XMLExterns.h"


#define DEFAULT_MIL 8.466

#define XML2GuidoDebug	0

//#define KHDEBUG 1

#if XML2GuidoDebug
#	include <fstream>
	ofstream xml2guido("xml2gmn-debug.txt",ios_base::trunc);
#	define dbgStream   xml2guido
#else
#	define dbgStream   cout
#endif

class TMeasureBarVisitor : public TRoutedVisitor {
    public:
		bool fHasRepeatBegin;
		int fBarStyle;
		TMeasureBarVisitor() : fHasRepeatBegin(false), fBarStyle(TBarline::regular) {}
		virtual ~TMeasureBarVisitor() {}
		void visite ( SBarline& elt ) {					
#ifdef KHDEBUG
			cout << "MeasureBarVisitor" << endl;
#endif				
			if (elt) fBarStyle = elt->getBarStyle();
			if ((TRepeat*)elt->repeat() && (elt->repeat()->getDirection() == TRepeat::forward)) {
//				fprintf(stderr, "hasRepeatBegin.....................\n");
//				fprintf (stderr, "bar location is %d..................\n", elt->getLocation());
//				fHasRepeatBegin = true;
			}			
			else if ((TRepeat*)elt->repeat() && (elt->repeat()->getDirection() == TRepeat::backward)) {
//				fprintf(stderr, "hasRepeatEnd\n");
			}
			
		}
};


/*!
\todo support of IDs for tags other than slurs
*/

//________________________________________________________________________

enum{ tieUndefined = -1, tieStart = 1, tieCont = 2, tieCouldEnd = 3, tieEnd = 4 };

enum{ NO_BRACKET = -1 } ;

#define MID_TREBLE 35
#define MID_BASS 23
#define MID_ALTO 29
#define MID_TENOR 27
enum { NO_ARTICULATION, MARCATO_ARTICULATION, ACCENT_ARTICULATION, STACC_ARTICULATION, TENUTO_ARTICULATION, STACCMO_ARTICULATION,
	HORNOPEN_ARTICULATION, HORNCLOSED_ARTICULATION
};
enum {NO_SYMBOL, SYMBOL_TURN, SYMBOL_MORDENT, SYMBOL_RMORDENT, SYMBOL_COMMA, SYMBOL_DB, SYMBOL_UB, SYMBOL_TRILL, SYMBOL_CODA,
	SYMBOL_SIGNA, SYMBOL_BARTOK, SYMBOL_DAMP, SYMBOL_DAMPALL, SYMBOL_NAIL, SYMBOL_NAILPIZZ, SYMBOL_FERM, SYMBOL_FERMLARGE, SYMBOL_FERMSLASH, 
	SYMBOL_HARMONIC, SYMBOL_STOPPED, SYMBOL_FERMANGLED};

//________________________________________________________________________
TXML2GuidoVisitor::TXML2GuidoVisitor (bool comments, bool stem, bool bar)
	: fCurTimeSign (0,1), fComments(comments), fCheckStem(stem) {
	fCrescPending = false;
	fHeaderPending = true;
	fInRepeat = false;
	fCurrentDivision = 1;
	fPendingPops = 0;
	fInTieSlur = fInChord = false;
	fStemDirection = TGraphNote::undefined;
	fGenerateBars = bar;
	fInhibitNextBar=false;
	fInPrint = false;
	fInTrill = false;
	fInTremolo = false;
	fActiveTuplet = StartStop::undefined;
	fTupletBracket = false;
	fTupletPosition = TPlacement::undefined;
	fTupletShowNumber = TTuplet::undefined;	
	fTupletTuplet = TTuplet::undefined;
	fTupletInTime = TTuplet::undefined;
	fActiveTuplet2 = StartStop::undefined;
	fTupletBracket2 = false;
	fTupletPosition2 = TPlacement::undefined;
	fTupletShowNumber2 = TTuplet::undefined;	
	fTupletTuplet2 = TTuplet::undefined;
	fTupletInTime2 = TTuplet::undefined;
	fActiveTuplet3 = StartStop::undefined;
	fTupletBracket3 = false;
	fTupletPosition3 = TPlacement::undefined;
	fTupletShowNumber3 = TTuplet::undefined;	
	fTupletTuplet3 = TTuplet::undefined;
	fTupletInTime3 = TTuplet::undefined;
	fTupletBracket4 = false;
	fTupletPosition4 = TPlacement::undefined;
	fTupletShowNumber4 = TTuplet::undefined;	
	fTupletTuplet4 = TTuplet::undefined;
	fTupletInTime4 = TTuplet::undefined;
	fTupletOpen = false;
	fTupletOpen2 = false;
	fTupletOpen3 = false;
	fTupletOpen4 = false;
	fInTie = tieUndefined;	
	fPageText = 1;				// assume that page text is on page 1...
	fHAlign = "left";
	fHasNoteFormat = false;
	fInGrace = false;
	fInCue = false;
	fLastHead = TNoteHead::normal;
	fChordArtic = false;
	fChordSymbol = false;
	for (int i = 0; i < NUM_BRACKETS; ++i) {
		fBrackets[i].type = NO_BRACKET;
		fBrackets[i].lineStart = NO_BRACKET;
		fBrackets[i].lineEnd = NO_BRACKET;
		fBrackets[i].lineType = NO_BRACKET;
		fBrackets[i].offsetStart = 0;
		fBrackets[i].offsetEnd = 0;		
	}
	fDirectionOffset = 0;	
	initBraceStructure();
	fClefBaseline = MID_TREBLE; /// THIS IS THE MIDDLE LINE OF A TREBLE CLEF...
	fIsRepeatEnd = 0;
	fWaitCloseTie = false;
	firstMeasureNum = 0; 
	firstMeasureDenom = 0; 
	scoreDuration = TRational(0,1);
	measureRational = TRational(0,1);
	fTieCounter = 1;
	fFirstNoteOfChord = false;
	fMasterVoiceCounter = 0;
	for (int i = 0; i < MAX_XML_MEASURES; ++i) {
		integrityArray[i] = 1.0;	
		tsArray[i] = TRational(0,1);
	}	
}

TXML2GuidoVisitor::~TXML2GuidoVisitor() {}
//________________________________________________________________________
// ADDITIONS BY KAH vvv
//________________________________________________________________________
//		enum syllabic { undefined = -1, single=1, begin, end, middle, last=middle };


void TXML2GuidoVisitor::visite ( SLyric& elt ) { debug 
	
#ifdef KHDEBUG
	cout << "Lyric" << endl;
#endif				
	int syl = elt->getSyllabic();
//	Sguidoelement tag = new guidotag("lyric");
    Sguidoelement tag = new guidotag("lyric");
	stringstream s; 
	string param = elt->getText();
    
    
    std::replace(param.begin(), param.end(), '\"', '\'');

    

	bool hasExtend = elt->getExtend();
	if (syl == 2 || syl == 4) s << param << "-" ;
	else if (hasExtend) s << param << "_" ;
	else s << param;
    
    
    s >> param;
//	cout << "syl is " << syl << " extend is " << hasExtend << " text is " << param << endln;
    tag->add (new guidoparam(param, true));  // KAH altered
	add (tag);
	
}

//________________________________________________________________________
// ADDITIONS BY KAH ^^^
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SAccidentalMark& elt ) { debug
#ifdef KHDEBUG
	cout << "AccidentalMark" << endl;
#endif				
	Sguidoelement tag;
	stringstream s;
	string param;
	if (fNotePass == before && !fAlterStarted) {
		string thisAcc = elt->getData();
		if (thisAcc == "quarter-flat") {
			tag = new guidotag("alterBegin");
			s << "-0.5";
			s >> param;
			tag->add (new guidoparam(param, true));
			add(tag);
			fAlterStarted = true;
		}
		else if (thisAcc == "quarter-sharp") {
			tag = new guidotag("alterBegin");
			s << "+0.5";
			s >> param;
			tag->add (new guidoparam(param, true));
			add(tag);
			fAlterStarted = true;
		}		
		else if (thisAcc == "threequarter-flat") {
			tag = new guidotag("alterBegin");
			s << "-1.5";
			s >> param;
			tag->add (new guidoparam(param, true));
			add(tag);
			fAlterStarted = true;
		}		
		else if (thisAcc == "threequarter-sharp") {
			tag = new guidotag("alterBegin");
			s << "+1.5";
			s >> param;
			tag->add (new guidoparam(param, true));
			add(tag);
			fAlterStarted = true;
		}
	}
	else if (fAlterStarted) {
		tag = new guidotag("alterEnd");
		add(tag);
		fAlterStarted = false;
	}		
}
//________________________________________________________________________
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SAccidental& elt ) { debug

#ifdef KHDEBUG
	cout << "Accidental" << endl;
#endif				
	Sguidoelement tag;
	stringstream s;
	string param;
	int thisAcc = elt->getAccident();
	if (!fAlterStarted) {
		if (thisAcc == TAccidental::quarter_flat) {
			tag = new guidotag("alterBegin");
			s << "-0.5";
			 s >> param;
			tag->add (new guidoparam(param, true));
			add(tag);
			fAlterStarted = true;
		}
		else if (thisAcc == TAccidental::quarter_sharp) {
			tag = new guidotag("alterBegin");
			s << "+0.5";
			s >> param;
			tag->add (new guidoparam(param, true));
			add(tag);
			fAlterStarted = true;
		}		
		else if (thisAcc == TAccidental::three_quarters_flat) {
			tag = new guidotag("alterBegin");
			s << "-1.5";
			s >> param;
			tag->add (new guidoparam(param, true));
			add(tag);
			fAlterStarted = true;
		}		
		else if (thisAcc == TAccidental::three_quarters_sharp) {
			tag = new guidotag("alterBegin");
			s << "+1.5";
			s >> param;
			tag->add (new guidoparam(param, true));
			add(tag);
			fAlterStarted = true;
		}
	}
	else {
		if (thisAcc == TAccidental::quarter_flat) {
			tag = new guidotag("alterEnd");
			add(tag);
			fAlterStarted = false;
		}
		else if (thisAcc == TAccidental::quarter_sharp) {
			tag = new guidotag("alterEnd");
			add(tag);
			fAlterStarted = false;
		}		
		else if (thisAcc == TAccidental::three_quarters_flat) {
			tag = new guidotag("alterEnd");
			add(tag);
			fAlterStarted = false;
		}		
		else if (thisAcc == TAccidental::three_quarters_sharp) {
			tag = new guidotag("alterEnd");
			add(tag);
			fAlterStarted = false;
		}
	}	
}

/// SO - the problem here is we generate the tag but we don't generate the range -- 
// there is a fStartList and fEndList which contains "(" and ")" if we can find 
// a way to include the following note in a list of values... OR we just set the alter as a tag without a range
//

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SArticulationElement& elt ) { debug
#ifdef KHDEBUG
	cout << "Articulation Element" << endl;
#endif				
	Sguidoelement tag;   
	if (fNotePass == before) {
		if (fInChord) {
			long articType = 0;	
			switch (elt->getArtType()) {
				case TArticulationElement::accent:
					fChordArtic = true;
					articType = 1;
					tag = new guidotag("articulation");
					tag->add(new guidoparam(articType, false));				
					add(tag);
					break;
				case TArticulationElement::strong_accent:
					fChordArtic = true;
					articType = 1;
					tag = new guidotag("articulation");
					tag->add(new guidoparam(articType, false));				
					add(tag);
					break;
				case TArticulationElement::staccato:
					fChordArtic = true;
					articType = 3;
					tag = new guidotag("articulation");
					tag->add(new guidoparam(articType, false));				
					add(tag);
					break;
				case TArticulationElement::tenuto:
				case TArticulationElement::detached_legato:				
					fChordArtic = true;
					articType = 4;
					tag = new guidotag("articulation");
					tag->add(new guidoparam(articType, false));				
					add(tag);
					break;
				case TArticulationElement::staccatissimo:
				case TArticulationElement::spiccato:
					fChordArtic = true;
					articType = 5;
					tag = new guidotag("articulation");
					tag->add(new guidoparam(articType, false));				
					add(tag);
					break;
				default: break;
			}
			return; 	
		}
		else {
    		switch (elt->getArtType()) {
				case TArticulationElement::accent:
					tag = new guidotag("accent");
					break;
				case TArticulationElement::strong_accent:
					tag = new guidotag("marcato");
					break;
				case TArticulationElement::staccato:
					tag = new guidotag("stacc");
					break;
				case TArticulationElement::tenuto:
				case TArticulationElement::detached_legato:				
					tag = new guidotag("ten");
					break;
				case TArticulationElement::staccatissimo:
				case TArticulationElement::spiccato:
					tag = new guidotag("staccmo");
					break;
				case TArticulationElement::breath_mark:
					tag = new guidotag("breathMark");
//					add(tag);
//					tag = 0;
					break;
				
				default:
					;
			}
			if (tag) {
				push(tag);
				fPendingPops++;
			}
		}
	}
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SOtherArticulation& elt ) { debug
#ifdef KHDEBUG
	cout << "OtherArticulation" << endl;
#endif
	long tremType = 16;	
	string value = elt->getData();
	if (value == "Ç") {
		if (!fInTremolo) {	
			Sguidoelement tag = new guidotag("tremBegin");
			tag->add(new guidoparam(tremType, false));
			add(tag);
			fInTremolo = true;
		}
	}
	else if (value == "|") {
		if (!fInTremolo) {	
			tremType = 8;
			Sguidoelement tag = new guidotag("tremBegin");
			tag->add(new guidoparam(tremType, false));
			add(tag);
			fInTremolo = true;
		}
	}
	else if (value == "ó") {
		long articType = 6;
		Sguidoelement tag = new guidotag("articulation");
		tag->add(new guidoparam(articType, false));				
		add(tag);
	}
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SArticulations& elt ) { debug
#ifdef KHDEBUG
	cout << "Articulations" << endl;
#endif				
	elt->articulations().accept(*this);
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SAttributes& elt ) { debug
#ifdef KHDEBUG
	cout << "Attributes" << endl;
#endif				
	if (elt->getDivision() != TAttributes::undefined)
		fCurrentDivision = elt->getDivision();

    if ((TKey *)elt->key()) 			elt->key()->accept(*this);
    if ((TTimeSign*)elt->timeSign()) 	elt->timeSign()->accept(*this);
	
    elt->clefs().accept(*this);
    if ((TTranspose *)elt->transpose()) 	elt->transpose()->accept(*this);
    if ((TDirective *)elt->directive()) 	elt->directive()->accept(*this);
	if ((TStaffDetails *)elt->staffDetails()) elt->staffDetails()->accept(*this);
	
}

	
//______________________________________________________________________________
/*!
    translation of the xml style to guido is incomplete: guido lacks of
    tag to represent the xml typology. When no corresponding element exists
    the function returns a \bar tag.
*/
const string TXML2GuidoVisitor::guidobarstyle(int style) const {
    switch (style) {
        case TBarline::undefined: return "bar";
        case TBarline::none:	return "noBarline";
        case TBarline::regular:		return "bar";
        case TBarline::dotted:		return "dottedBar";
        case TBarline::dashed:		return "dottedBar";
        case TBarline::light_light: return "thinDoubleBar";
        case TBarline::light_heavy: 
			if (fIsRepeatEnd) return "repeatEndBar";
			else return "doubleBar";
		case TBarline::tick: return "tickBarline";
		case TBarline::shortbar: return "shortBarline";			
        case TBarline::heavy_light: return "repeatBeginBar";
        case TBarline::heavy_heavy: 
			if (fIsRepeatEnd) return "repeatEndBar";
			else return "doubleBar";
        case TBarline::heavy: return "bar";
        default: return "bar";
    }
	return "bar";
}

//________________________________________________________________________
/*!
    visit of a barline may add several guido elements: \\bar, \\fermata, \\repeatBegin
    \\repeatEnd ...
*/
void TXML2GuidoVisitor::visite ( SBarline& elt ) { debug
#ifdef KHDEBUG
	cout << "Barline" << endl;
#endif				
    Sguidoelement tag;
    if ((TFermata *)elt->fermata()) {
        tag = new guidotag("fermata");
        add(tag);
    }

	TEnding* ending = elt->ending();
	if (ending) {
		stringstream s;
		switch (ending->getType()) {
			case TEnding::start:
				tag = new guidotag("volta");
				s << elt->ending()->getNum() << '.';
				tag->add(new guidoparam(elt->ending()->getNum(), true));
				tag->add(new guidoparam(s.str(), true));
				push(tag);
				fInRepeat = true;
				break;
			case TEnding::discontinue:
				if (fInRepeat)
                    current()->add(new guidoparam("format=\"|-\"", false));
			case TEnding::stop:
				if (fInRepeat) {
					pop();
					fInRepeat = false;
				}
				break;
		}
	}

	if ((TRepeat*)elt->repeat()) {
		switch (elt->repeat()->getDirection()) {
			case TRepeat::forward:
				tag = new guidotag("graphicRepeatBegin");
				elt->setBarStyle(TBarline::regular);
				add(tag);
				break;
			case TRepeat::backward:
				fIsRepeatEnd = 1;
				break;
		}
	}
	else if (elt->getBarStyle() != TBarline::undefined) {
//		Sguidoelement bar = new guidotag(guidobarstyle(elt->getBarStyle()));	
//		add( bar);
//		fInhibitNextBar = true;
	}
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SBeam& elt ) { debug
#ifdef KHDEBUG
	cout << "Beam" << endl;
#endif				
    Sguidoelement tag;
    switch (elt->getType()) {
        case TBeam::beambegin:
            if ((fNotePass == before) && !fBeamOpened && !fInChord) {
                tag = new guidotag("beamBegin");
                fBeamOpened = true;
				fBeamNumber = elt->getNumber();
            }
            break;
        case TBeam::beamend:
            if ((fNotePass == after) && fBeamOpened 
				&& !fInChord && (fBeamNumber==elt->getNumber())) {
                tag = new guidotag("beamEnd");
                fBeamOpened = false;
            }
            break;
        default:
            ;
    }
    if (tag) add(tag);
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SBracket& elt ) { debug
#ifdef KHDEBUG
	cout << "Bracket" << endl;
#endif	
	if (fStaffPass) return;

	int num = elt->getNumber();  // this is used for overlapping brackets
	int type = elt->getType();
	int	lineType = elt->getLineType();
	int lineEnd = elt->getLineEnd();
	Sguidoelement tag;
	stringstream s;
	if (num < 1) num = 1;
	if (type == StartStop::start && num > 0 && num <= NUM_BRACKETS) {
		fBrackets[num-1].offsetStart = (int)fDirectionOffset;
		fBrackets[num-1].type = type;
		fBrackets[num-1].lineStart = lineEnd;
		fBrackets[num-1].lineType = lineType;
		s << "hLineBegin" << ':' << num;
		tag = new guidotag(s.str());		
		if (lineType != LineType::undefined) {
		 	switch (lineType) {
				case LineType::solid: 
					tag->add(new guidoparam("style=\"solid\"", false)); break;
				case LineType::dashed:
					tag->add(new guidoparam("style=\"dashed\"", false)); break;
				case LineType::dotted:
					tag->add(new guidoparam("style=\"dotted\"", false)); break;
				case LineType::wavy:
					tag->add(new guidoparam("style=\"wavy\"", false)); break;
			}
		}
		if (lineEnd != TBracket::undefined && lineEnd != TBracket::none) {
			switch (lineEnd) {
				case TBracket::up: 
					tag->add(new guidoparam("start=\"up\"", false)); break;
				case TBracket::down: 
					tag->add(new guidoparam("start=\"down\"", false)); break;
				case TBracket::both: 
					tag->add(new guidoparam("start=\"both\"", false)); break;
				case TBracket::arrow: 
					tag->add(new guidoparam("start=\"arrow\"", false)); break;
			}
		}
		this->addPosition(tag, elt->position());
		add(tag);
	}	
	else if (type == StartStop::stop && num > 0 && num <= NUM_BRACKETS) {
		s << "hLineEnd" << ':' << num;
		tag = new guidotag(s.str());		
		fBrackets[num-1].lineEnd = lineEnd;
		fBrackets[num-1].offsetEnd = (int)fDirectionOffset;
		if (lineEnd != TBracket::undefined && lineEnd != TBracket::none) {
			switch (lineEnd) {
				case TBracket::up: 
					tag->add(new guidoparam("end=\"up\"", false)); break;
				case TBracket::down: 
					tag->add(new guidoparam("end=\"down\"", false)); break;
				case TBracket::both: 
					tag->add(new guidoparam("end=\"both\"", false)); break;
				case TBracket::arrow: 
					tag->add(new guidoparam("end=\"arrow\"", false)); break;
			}
		}
		this->addPosition(tag, elt->position());
		add(tag);
		fBrackets[num-1].type = NO_BRACKET;
		fBrackets[num-1].lineStart = NO_BRACKET;
		fBrackets[num-1].lineEnd = NO_BRACKET;
		fBrackets[num-1].lineType = NO_BRACKET;
		fBrackets[num-1].offsetStart = 0;
		fBrackets[num-1].offsetEnd = 0;				
	}
}

//________________________________________________________________________


void TXML2GuidoVisitor::visite ( SChord& elt ) { debug
#ifdef KHDEBUG
	cout << "Chord" << endl;
#endif				
	long staff = elt->getStaff();
	staff = fCurrentPart->getStaffIndex(staff);

//	if (elt->getStyle() == TNote::cue) { 
//		return; // cue notes are ignored for the moment
//        if ((staff != fStaffNum) || fStaffPass) return;
//	}
	if (elt->getVoice() != fCurrentVoice) {
		vvector<SNote>::const_iterator first = elt->notes().begin();		
		if (!(*first)->isGrace()) measureAccum += elt->getDuration(); 
		return;
	}
	
//	checkstaff(staff);  // dont check the staff here...
	
	if (fMeasureEmpty && measureAccum != 0) {
		long thisVoice = elt->getVoice();
		TRational er(measureAccum, fCurrentDivision*4);
		er.rationalise();
		guidonoteduration edur (er.getNumerator(), er.getDenominator());
		Sguidoelement note = new guidonote((unsigned short)thisVoice, "empty", 0, edur, "", "");
		add (note);
		fMeasureEmpty = false;
//KAH
//		fprintf(stderr, "ADD EXTRA SPACE IN CHORD %ld %ld\n", er.getNumerator(), er.getDenominator());
//KAH
		measureRational = measureRational + er;
		measureRational.rationalise();				
	}

	Sguidoelement chord = new guidochord();
	fFirstNoteOfChord = true;
	vvector<SNote>::const_iterator note = elt->notes().begin();
    SGraphNote gn;
	if (note != elt->notes().end()) {
		checkstem(*note);
        gn = (*note)->graphics();
        if (gn) {
            fNotePass = before;			
            gn->beamList().accept(*this);
        }
    }
	push(chord);
	fInChord = true;
	elt->notes().accept(*this);

	pop();
	fInChord = false;
    if (gn) {
        fNotePass = after;
        gn->beamList().accept(*this);
    }
	if (fChordArtic) {
		Sguidoelement tag = new guidotag("noArtic");
		add(tag);
		fChordArtic = false;
	}
	if (fChordSymbol) {
		Sguidoelement tag = new guidotag("noSymbol");
		add(tag);
		fChordSymbol = false;
	}
	if (fInTremolo) {
		Sguidoelement tremoloTag = new guidotag("tremEnd");
		add(tremoloTag);
		fInTremolo = false;			
	}
	vvector<SNote>::const_iterator first = elt->notes().begin();		
	if (!(*first)->isGrace()) {
		measureAccum += elt->getDuration(); 
	}
	fFirstNoteOfChord = false;
}

//________________________________________________________________________
/*!
\todo translation of none and TAB clefs
*/
void TXML2GuidoVisitor::visite ( SClef& elt ) { debug
#ifdef KHDEBUG
	cout << "Clef" << endl;
#endif		

	long staff = fCurrentPart->getStaffIndex(elt->getStaffNum());

	if ((staff != fStaffNum) || fStaffPass) return;
	
	Sguidoelement tag = new guidotag("clef");
    stringstream s; string param;
	switch (elt->getSign()) {
		case TClef::G:				s << "g"; break;
		case TClef::F:				s << "f"; break;
		case TClef::C:				s << "c"; break;
		case TClef::percussion:		s << "perc"; break;
	}
	
    if (elt->getLine() != TClef::undefined) s << elt->getLine();
    long oct = elt->getOctave();
    if (oct) {
        if (oct > 0) s << "+";
        s << oct;
    }
	s >> param;

//	checkstaff (staff);  

// REMOVE THE CLEF ALTERATION.....

	TRational diff = TRational(0,1);
	TRational accum = TRational(measureAccum, fCurrentDivision * 4.0);
	accum.rationalise();
	if (accum > measureRational) diff = accum - measureRational;
	if (diff.getNumerator() != 0 && diff.getDenominator() < 32) {
		guidonoteduration dur (diff.getNumerator(), diff.getDenominator());
		Sguidoelement note = new guidonote(fCurrentVoice, "empty", 0, dur, "", "");
		add (note);
	}

    tag->add (new guidoparam(param, true));
    add(tag);

	if (diff.getNumerator() != 0 && diff.getDenominator() < 32) {
		guidonoteduration dur (diff.getNumerator(), diff.getDenominator());
		Sguidoelement note = new guidonote(fCurrentVoice, "negempty", 0, dur, "", "");
		add (note);
	}

	switch (elt->getSign()) {
		case TClef::G: fClefBaseline = MID_TREBLE; break;
		case TClef::percussion: fClefBaseline = MID_TREBLE; break;
		case TClef::F: fClefBaseline = MID_BASS; break;
		case TClef::C: fClefBaseline = MID_ALTO; break;
	}
	if (oct != 0) fClefBaseline += oct * 7;
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SCoda& elt ) { debug
#ifdef KHDEBUG
	cout << "Coda" << endl;
#endif				
/*
	tag is now suppported vua the sound element for consistency reasons
	
	Sguidoelement tag = new guidotag("coda");
	add (tag);
*/
}

//________________________________________________________________________
/*!
\todo handling the different creator types as defined in MusicXML.
    There is actually no corresponding tag apart the \p composer tag in guido.
*/
void TXML2GuidoVisitor::visite ( SCreator& elt ) { debug
#ifdef KHDEBUG
	cout << "Creator" << endl;
#endif				
	/*
	if ((elt->getType() != "composer") && (elt->getType() != "Composer")) return;
	Sguidoelement tag = new guidotag("composer");
    tag->add (new guidoparam(elt->getName()));
    tag->add (new guidoparam("dy=4hs", false));
	add (tag);
*/
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SDirection& elt ) { debug
#ifdef KHDEBUG
	cout << "Directions" << endl;
#endif
	long staff = elt->getStaff();
	if (staff == TDirection::undefined) staff = 1;
	if (fCurrentPart->countStaves() > 1) {
		long cStaff = fCurrentPart->getStaffIndex(staff);
		if (cStaff == 0) cStaff = 1;
		if ((cStaff != fStaffNum)) {
			return;
		}
	}	
	fDirectionOffset = elt->getOffset();
	elt->types().accept(*this);
	SSound sound = elt->sound();
	if (sound) sound->accept(*this);
	fDirectionOffset = 0;
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SDirectionType& elt ) { debug
#ifdef KHDEBUG
	cout << "DirectionType" << endl;
#endif				
	elt->elements().accept(*this);
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SDirective& elt ) { debug
#ifdef KHDEBUG
	cout << "Directive" << endl;
#endif				
	if (fStaffPass) return;
/*
	Sguidoelement tag = new guidotag("text");
    tag->add (new guidoparam(elt->getValue()));
    add( tag);
*/
}

//________________________________________________________________________ TDynamic

void TXML2GuidoVisitor::visite ( SDynamic& elt ) { debug
#ifdef KHDEBUG
	cout << "Dynamic" << endl;
#endif				
	
	
	// dynamics within a chord are ignored
	// actual guido engine don't handle them correctly
	
	// FINALE PUTS DYNAMICS AS RELATIVE TO BEGINNING OF BAR & TOP LINE  -- BUT THEY COME IN AS DEFAULTX DEFAULTY
	
	if (fInChord) return; 	
	if (fStaffPass) return;
	long offset = 0;
	
	vector<TDynamic::dynamic>::const_iterator dyn;
	for (dyn = elt->dynamics().begin(); dyn != elt->dynamics().end(); dyn++) {
		Sguidoelement tag = new guidotag("intens");
		tag->add (new guidoparam(elt->xmldynamic(*dyn), true));
	
		for (int i=TPosition::defaultx; i<=TPosition::relativey; i++) {
			long pos = elt->position().get(i);
			if (pos != TPosition::undefined) {
				stringstream s;
				switch (i) {
					case TPosition::defaultx: 
						s << "dx=\"" << convertTenthsToHSX(pos) + offset << "hs\"";
						tag->add(new guidoparam(s.str(), false)); break;
					case TPosition::defaulty: 
						s << "dy=\"" << convertTenthsToHSY(pos) << "hs\"";
						tag->add(new guidoparam(s.str(), false)); break;
					case TPosition::relativex: 
						s << "dx=\"" << convertTenthsToHSX(pos) + offset << "hs\"";
						tag->add(new guidoparam(s.str(), false)); break;
					case TPosition::relativey: 
						s << "dy=\"" << convertTenthsToHSY(pos) << "hs\"";
						tag->add(new guidoparam(s.str(), false)); break;
				}
			}
		}
		if (fDirectionOffset != 0) {
			float bDif = (float)fDirectionOffset / (float)fCurrentDivision;
			stringstream s2;
			s2 << "beatOffset=\"" << bDif << "\"";
			tag->add(new guidoparam(s2.str(), false));
		}						
		add (tag);
		offset += 5;
	}
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SEncoding& elt ) { debug
#ifdef KHDEBUG
	cout << "Encodings" << endl;
#endif				
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SEnding& elt ) { debug
#ifdef KHDEBUG
	cout << "Ending" << endl;
#endif				
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SFermata& elt ) { debug
#ifdef KHDEBUG
	cout << "Fermata" << endl;
#endif
	long symbolType = NO_SYMBOL;
	Sguidoelement tag;
	if (fInChord) {
		if (fNotePass == before) {
		TFermata::fermata ferm = elt->getFermata();
			switch (ferm) {
				case TFermata::normal:
					fChordSymbol = true;
					symbolType = SYMBOL_FERM;
					tag = new guidotag("symbol");
					tag->add(new guidoparam(symbolType, false));				
					break;
				case TFermata::angled:
					fChordSymbol = true;
					symbolType = SYMBOL_FERMANGLED;
					tag = new guidotag("symbol");
					tag->add(new guidoparam(symbolType, false));				
					add(tag);
					break;
				case TFermata::square:
					fChordSymbol = true;
					symbolType = SYMBOL_FERMLARGE;
					tag = new guidotag("symbol");
					tag->add(new guidoparam(symbolType, false));				
					add(tag);
					break;
				default:
					fChordSymbol = true;
					symbolType = SYMBOL_FERM;
					tag = new guidotag("symbol");
					tag->add(new guidoparam(symbolType, false));				
					break;
			}
			long type = elt->getType();
			switch (type) {
				case TFermata::undefined: break;
				case TFermata::upright: tag->add (new guidoparam("position=\"above\"", false)); break;
				case TFermata::inverted: tag->add (new guidoparam("position=\"below\"", false)); break;
				default: break;
			}
			if (tag) add(tag);
		}
	}
    else if (fNotePass == before) {
		long type = elt->getType();
		TFermata::fermata ferm = elt->getFermata();
		if (ferm == TFermata::angled) tag = new guidotag("fermataAngled");
		else if (ferm == TFermata::square) tag = new guidotag("fermataLong");
		else tag = new guidotag("fermata");
		switch (type) {
			case TFermata::undefined: break;
			case TFermata::upright: tag->add (new guidoparam("position=\"above\"", false)); break;
			case TFermata::inverted: tag->add (new guidoparam("position=\"below\"", false)); break;
			default: break;		
		}		
    	if (tag) {
       		push(tag);
        	fPendingPops++;
		}
	}
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SForward& elt ) { debug
#ifdef KHDEBUG
	cout << "Forward" << endl;
#endif				
	long voice = elt->getVoice();

//if ((voice != TForward::undefined) && (voice != fCurrentVoice)) return;  // THIS WAS CHANGED....

//	if (voice != TForward::undefined) return;
	
	measureAccum += elt->getDuration(); // ALWAYS ACCUM -- 

	if (voice != fCurrentVoice) {
//		fprintf(stderr, " we are in a forward in the wrong voice -- ACCUM\n");
		return;
	}	
	TRational r(elt->getDuration(), fCurrentDivision*4);
	r.rationalise();
	guidonoteduration dur (r.getNumerator(), r.getDenominator());
	measureRational = measureRational + TRational(r.getNumerator(), r.getDenominator());
	measureRational.rationalise();
	if (voice == fCurrentVoice) {
		Sguidoelement note = new guidonote((unsigned short)voice, "empty", 0, dur, "", "");
		add (note);
		fMeasureEmpty = false;
	}
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SBackup& elt ) { debug
	
	
	
	measureAccum -= elt->getDuration();
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SGraceNote& elt ) { debug
#ifdef KHDEBUG
	cout << "GraceNote" << endl;
#endif				
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SGraphNote& elt ) { debug
#ifdef KHDEBUG
	cout << "GraphNote" << endl;
#endif				
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SIdentification& elt ) { debug
#ifdef KHDEBUG
	cout << "Identification" << endl;
#endif				
    elt->creators().accept(*this);
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SKey& elt ) { debug
#ifdef KHDEBUG
	cout << "Key" << endl;
#endif				
	if (fStaffPass) return;
	Sguidoelement tag = new guidotag("key");
	tag->add (new guidoparam(elt->getFifths(), false));
    add (tag);
}

//________________________________________________________________________
//! \todo complete translation of TMetronome
void TXML2GuidoVisitor::visite ( SMetronome& elt ) { debug
#ifdef KHDEBUG
	cout << "Metronome" << endl;
#endif				
	// don't know how to translate the equal from
	if (fStaffPass) return;
	
	if ((TSymbolicNoteDuration *)elt->equal()) return;
	
	Sguidoelement tag = new guidotag("tempo");
	stringstream s;
	TRational r, rdot(3,2);
	int dots = elt->getDots();
	NoteType::rational(elt->getBeat(), r);
	while (dots>0) {
		r *= rdot;
		dots--;
	}
	r.rationalise();
	s << "[" << (string)r << "] = " << elt->getPerMinute();
	tag->add (new guidoparam("tempo=\""+s.str()+"\"", false));
    add (tag);
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SMidiInstrument& elt ) { debug
#ifdef KHDEBUG
	cout << "MidiInstrument" << endl;
#endif				
	/*
	if (elt->getProgram() != TMidiInstrument::undefined) {
		Sguidoelement tag = new guidotag("instr");
		tag->add (new guidoparam(elt->getName()));
		stringstream s;
		s << "MIDI " << elt->getProgram();
		tag->add (new guidoparam(s.str()));
		add (tag);
	}
*/
}

//________________________________________________________________________
//________________________________________________________________________
//________________________________________________________________________
//________________________________________________________________________
//________________________________________________________________________
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( STechnicals& elt ) { debug
#ifdef KHDEBUG
	cout << "Technicals" << endl;
#endif				
	elt->technicals().accept(*this);
}
//________________________________________________________________________
// WE SHOULD ALSO HAVE POSITION INFO INCLUDE......
void TXML2GuidoVisitor::visite ( STechnical& elt ) { debug
#ifdef KHDEBUG
	cout << "Technical" << endl;
#endif				
	long type = elt->getType();
	Sguidoelement tag; 
	if (fNotePass == before) {
		if (fInChord) {
			long articType = 0;			
			switch (type) {
				case TTechnical::harmonic:
				case TTechnical::open_string:
					fChordSymbol = true;
					articType = SYMBOL_HARMONIC;
					tag = new guidotag("symbol");
					tag->add(new guidoparam(articType, false));				
					add(tag);
					break;
				case TTechnical::stopped:
					fChordSymbol = true;
					articType = SYMBOL_STOPPED;
					tag = new guidotag("symbol");
					tag->add(new guidoparam(articType, false));				
					add(tag);
					break;
				case TTechnical::up_bow:
					fChordSymbol = true;
					articType = SYMBOL_UB;
					tag = new guidotag("symbol");
					tag->add(new guidoparam(articType, false));				
					add(tag);
					break;
				case TTechnical::down_bow:
					fChordSymbol = true;
					articType = SYMBOL_DB;
					tag = new guidotag("symbol");
					tag->add(new guidoparam(articType, false));				
					add(tag);
					break;
				case TTechnical::snap_pizzicato:
					fChordSymbol = true;
					articType = SYMBOL_BARTOK;
					tag = new guidotag("symbol");
					tag->add(new guidoparam(articType, false));				
					add(tag);
					break;
				case TTechnical::fingernails:
					fChordSymbol = true;
					articType = SYMBOL_NAIL;
					tag = new guidotag("symbol");
					tag->add(new guidoparam(articType, false));				
					add(tag);
					break;
				default: break;
			}
			return; 	
		}
		else  {
			switch (type) {
				case TTechnical::up_bow:
					tag = new guidotag("upBow");
					break; 	
				case TTechnical::down_bow:
					tag = new guidotag("downBow");
					break; 
				case TTechnical::harmonic:
				case TTechnical::open_string:
					tag = new guidotag("harmonic");
					break;
				case TTechnical::stopped:
					tag = new guidotag("stopped");
					break;
				case TTechnical::snap_pizzicato:
					tag = new guidotag("snapPizz");
					break;
				case TTechnical::fingernails:
					tag = new guidotag("nail");
					break;
				default:
					break;
			}
			if (tag) {
			 push(tag);
				fPendingPops++;
			}
		}
	}
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SNotation& elt ) { debug
#ifdef KHDEBUG
	cout << "Notation" << endl;
#endif	
	
	elt->list().accept(*this);
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SOrnaments& elt ) { debug
#ifdef KHDEBUG
	cout << "Ornaments" << endl;
#endif				
	elt->ornaments().accept(*this);
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SOrnament& elt ) { debug
#ifdef KHDEBUG
	cout << "Ornament" << endl;
#endif
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SMordentOrnament& elt ) { debug
#ifdef KHDEBUG
	cout << "MordentOrnament" << endl;
#endif				
	long type = elt->getType();
	long symbolType = NO_SYMBOL;
	Sguidoelement tag;  
    if (fNotePass == before) {
		if (fInChord) {
			switch (type) {
				case TOrnament::mordent:
					fChordSymbol = true;
					symbolType = SYMBOL_MORDENT;
					tag = new guidotag("symbol");
					tag->add(new guidoparam(symbolType, false));				
					add(tag);
					break;
				case TOrnament::inverted_mordent:
					fChordSymbol = true;
					symbolType = SYMBOL_RMORDENT;
					tag = new guidotag("symbol");
					tag->add(new guidoparam(symbolType, false));				
					add(tag);
					break;
				default: break;
			}
			return; 			
		}
		else {
			switch (type) {
				case TOrnament::mordent:
					tag = new guidotag("mordent");
					break;
				case TOrnament::inverted_mordent:
					tag = new guidotag("rMordent");
					break;
				default:
					break;
			}
			if (tag) {
				push(tag);
				fPendingPops++;
			}
		}
	}
}	
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( STrillOrnament& elt ) { debug
#ifdef KHDEBUG
	cout << "TrillOrnament" << endl;
#endif				
	long type = elt->getType();
	long symbolType = NO_SYMBOL;
	Sguidoelement tag; 
	stringstream s;						
	vector<SAccidentalMark>::const_iterator acc;
	if (fInChord) {
		if (fNotePass == before) {
			switch (type) {
				case TOrnament::turn:
					fChordSymbol = true;
					symbolType = SYMBOL_TURN;
					tag = new guidotag("symbol");
					tag->add(new guidoparam(symbolType, false));				
					add(tag);
					break;
				case TOrnament::trill_mark:
				/*
					if (!fInTrill) {
						fChordSymbol = true;
						symbolType = SYMBOL_TRILL;
						tag = new guidotag("symbol");
						tag->add(new guidoparam(symbolType, false));				
						for (acc = elt->accidents().begin(); acc != elt->accidents().end(); acc++) {
							string thisAcc = (*acc)->getData();
							if (!thisAcc.empty()) {
								s << "acc=\"" << thisAcc << "\"";
								tag->add(new guidoparam(s.str(), false));
							}
						}	
						add(tag);
					}
				*/
					break;
				default: break;
			}
			return; 
		}
	}
    else if (fNotePass == before) {
        switch (type) {
            case TOrnament::turn:
                tag = new guidotag("turn");
				break;
 			case TOrnament::trill_mark:
			/*
				if (!fInTrill) {
					tag = new guidotag("trill");
					for (acc = elt->accidents().begin(); acc != elt->accidents().end(); acc++) {
						string thisAcc = (*acc)->getData();
						if (!thisAcc.empty()) {
							s << "acc=\"" << thisAcc << "\"";
							tag->add(new guidoparam(s.str(), false));
						}
					}
				}
			*/
				break;
			default:
				break;
		}
    	if (tag) {
			push(tag);
        	fPendingPops++;
    	}
	}
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SArpeggiate& elt ) { debug
#ifdef KHDEBUG
	cout << "SArpeggiate" << endl;
#endif			
	if (fInChord) {
		Sguidoelement tag = new guidotag("arpeggio");
		add(tag);
	}
}
//________________________________________________________________________


void TXML2GuidoVisitor::visite ( SGlissando& elt ) { debug
#ifdef KHDEBUG
	cout << "SGlissando" << endl;
#endif			
	int num = elt->getNumber();
	int type = elt->getType();
//	int lineType = elt->getLineType();
	stringstream s;
	if (type == StartStop::start && fNotePass == before) {
		s << "glissBegin" << ':' << num;
		Sguidoelement tag = new guidotag(s.str());
		add(tag);
	}
	else if (type == StartStop::stop && fNotePass == after) {
		s << "glissEnd" << ':' << num;
		Sguidoelement tag = new guidotag(s.str());
		add(tag);
	}
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SSlide& elt ) { debug
#ifdef KHDEBUG
	cout << "SSlide" << endl;
#endif			
	int num = elt->getNumber();
	int type = elt->getType();
//	int lineType = elt->getLineType();
	stringstream s;
	if (type == StartStop::start && fNotePass == before) {
		s << "glissBegin" << ':' << num;
		Sguidoelement tag = new guidotag(s.str());
		add(tag);
	}
	else if (type == StartStop::stop && fNotePass == after) {
		s << "glissEnd" << ':' << num;
		Sguidoelement tag = new guidotag(s.str());
		add(tag);
	}
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SRehearsal& elt ) { debug
#ifdef KHDEBUG
	cout << "SRehearsal" << endl;
#endif	
	if (fMasterVoiceCounter == 1) {
		Sguidoelement tag = new guidotag("rehearsal");
		string dataString = elt->getData();
		tag->add (new guidoparam(this->checkString(dataString), true));
		this->addPosition(tag, elt->position());
		TFont font = elt->font();
		if (!font.getFamily().empty())
			tag->add (new guidoparam("family=\"" + font.getFamily() + "\"", false));
		if (!font.getStyle().empty())
			tag->add (new guidoparam("style=\"" + font.getStyle() + "\"", false));
		if (!font.getWeight().empty())
			tag->add (new guidoparam("weight=\"" + font.getWeight() + "\"", false));
		if (!font.getSize().empty()) 
			tag->add (new guidoparam("size=" + font.getSize(), false));
		add(tag);
	}
}
string TXML2GuidoVisitor::checkString(string inString)
{
	size_t found = inString.find_first_of("\"<>");
	while (found != string::npos)
	{
		inString[found]=' ';
		found=inString.find_first_of("\"<>",found+1);
	}	
	return inString;
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SWavyLine& elt ) { debug
#ifdef KHDEBUG
	cout << "TWavyLine" << endl;
#endif				
	long type = elt->getType();
	int place = elt->placement().get();
	if ((fInChord && (fNotePass == before)) || !fInChord) {
		if (type == StartStop::start && !fInTrill) {
			Sguidoelement tag = new guidotag("trillBegin");
			if (place == TPlacement::above) tag->add (new guidoparam("position=\"above\"", false));
			else if (place == TPlacement::below) tag->add (new guidoparam("position=\"below\"", false));
			for (int i=TPosition::defaultx; i<=TPosition::relativey; i++) {
				long pos = elt->position().get(i);
				if (pos != TPosition::undefined) {
					stringstream s;
					switch (i) {
						case TPosition::defaultx: 
							s << "dx=\"" << convertTenthsToHSX(pos) << "hs\"";
							tag->add(new guidoparam(s.str(), false)); break;
						case TPosition::defaulty: 
							s << "dy=\"" << convertTenthsToHSY(pos) << "hs\"";
							tag->add(new guidoparam(s.str(), false)); break;
						case TPosition::relativex: 
							s << "dx=\"" << convertTenthsToHSX(pos) << "hs\"";
							tag->add(new guidoparam(s.str(), false)); break;
						case TPosition::relativey: 
							s << "dy=\"" << convertTenthsToHSY(pos) << "hs\"";
							tag->add(new guidoparam(s.str(), false)); break;
					}
				}
			}		
			add(tag);
			fInTrill = true;
		}
		else if (type == StartStop::stop && fInTrill) {
			Sguidoelement tag = new guidotag("trillEnd");
			add(tag);
			fInTrill = false;
		}
	}
}	
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SOtherOrnament& elt ) { debug
#ifdef KHDEBUG
	cout << "OtherOrnament" << endl;
#endif				
//		long type = elt->getType();
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( STremolo& elt ) { debug
#ifdef KHDEBUG
	cout << "Tremolo" << endl;
#endif
	Sguidoelement tag = 0;
	int value = 32;
	int type = elt->getTremType();
	if (type == TTremolo::start && fNotePass == before)  {
		tag = new guidotag("fingeredTremBegin");
		switch (elt->getNumber()) {
			case 1: value = 8; break;
			case 2: value = 16; break;
			case 3: value = 32; break;
			case 4: value = 64; break;
			case 5: value = 128; break;
		}
		tag->add(new guidoparam(value, false));
	}
	else if (type == TTremolo::stop && fNotePass == after)  {
		tag = new guidotag("fingeredTremEnd");
	}
	else if (type == TTremolo::single && fNotePass == before && !fInTremolo) {
		tag = tag = new guidotag("tremBegin");	
		fInTremolo = true;
		switch (elt->getNumber()) {
			case 1: value = 8; break;
			case 2: value = 16; break;
			case 3: value = 32; break;
			case 4: value = 64; break;
			case 5: value = 128; break;
		}
		tag->add(new guidoparam(value, false));
	}
	if (tag) add(tag);
}

//________________________________________________________________________
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SHarmonic& elt ) { debug
#ifdef KHDEBUG
	cout << "Ornament" << endl;
#endif
	fprintf(stderr, "GuidoHarmonic\n");
}

//________________________________________________________________________
//________________________________________________________________________
//________________________________________________________________________
//________________________________________________________________________
//________________________________________________________________________
bool TXML2GuidoVisitor::checkgrace (const SNote& note) {
#ifdef KHDEBUG
	cout << "....checkgrace" << endl;
#endif				
	if (note->getStyle() == TNote::grace) {
		Sguidoelement tag = new guidotag("grace");
		push(tag);
		return true;
	}
    return false;
}

//________________________________________________________________________
bool TXML2GuidoVisitor::checkcue (const SNote& note) {
#ifdef KHDEBUG
	cout << "....checkcue" << endl;
#endif				
	if (note->getStyle() == TNote::cue) {
		Sguidoelement tag = new guidotag("cue");
		push(tag);
		return true;
	}
    return false;
}

//________________________________________________________________________
void TXML2GuidoVisitor::checkstem (const SNote& note) {
#ifdef KHDEBUG
	cout << "...checkstem" << endl;
#endif				
	if (!fCheckStem) return;
	SGraphNote gn = note->graphics();
	if (gn && !note->isRest() && !fInChord) {
		long stem = gn->getStem();
		if (fStemDirection != stem) {
			Sguidoelement tag;
			switch (stem) {
				case TGraphNote::stemdown:
					tag = new guidotag("stemsDown");
					break;
				case TGraphNote::stemup:
					tag = new guidotag("stemsUp");
					break;
				case TGraphNote::stemnone:
					tag = new guidotag("stemsOff");
					break;
				case TGraphNote::undefined:
					tag = new guidotag("stemsAuto");
					break;
			}
			if (tag) {
				add(tag);
				fStemDirection = (int)stem;
			}
		}
		long stemLength = gn->getStemLength();
		if (stemLength != -1) {
			stemLength = (int)convertTenthsToHSY(stemLength);
			Sguidoelement sTag = new guidotag("stemPos");
			sTag->add (new guidoparam(stemLength, false));
			add(sTag);
		}		
	}
}
#define XMLTIEARRAY 32
static SNote gTieXMLArray[XMLTIEARRAY] = { 0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L,0L, 0L, 0L, 0L, 0L,
0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L, 0L};
//static SNote gTieXMLArray[XMLTIEARRAY] = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 };

void TXML2GuidoVisitor::writeStartTie (const SNote& note)
{
	int num = 0;
	stringstream s;
	for (int i = 0; i < XMLTIEARRAY; ++i) {
		if (gTieXMLArray[i] == 0L) {
			num = i;
			gTieXMLArray[i] = note;
			break;
		}
	}
	s << "tieBegin" << ':' << (num % 10) + 1;
	Sguidoelement tag = new guidotag(s.str());
	add(tag);
}
//________________________________________________________________________
void TXML2GuidoVisitor::writeStopTie (const SNote& note)
{
	int num = 0;
	stringstream s;
	int i;
	SNote checkNote;
	SNote previous = note->tiePrevious();
	for (i = 0; i < XMLTIEARRAY; ++i) {
		checkNote = gTieXMLArray[i];
		if (checkNote && previous) {
			if (previous == checkNote) {
				num = i;
				gTieXMLArray[i] = 0L;
				break;
			}
		}
	}
	s << "tieEnd" << ':' << (num % 10) + 1;
	Sguidoelement tag = new guidotag(s.str());
	add(tag);
}
//________________________________________________________________________
void TXML2GuidoVisitor::guidonoteKH (const SNote& note) {
#ifdef KHDEBUG
	cout << "Note" << endl;
#endif				
	Sguidoelement tag;
	stringstream s;
	string param;
	float microtone = 0.0;
	unsigned short voice = 0;
	string name, accident, alter; char oct;
	YesNo::type shouldPrint = YesNo::yes;
	if (note->isRest()) {
		SGraphNote gn = note->graphics();
		if (gn) {
			shouldPrint = gn->printout().getPrintObject();
		}
		if (shouldPrint == YesNo::no) {
			name = "empty";
			accident = "";
			oct = 0;			
		}
		else {
			name = "_";
			accident = "";
			oct = 0;
			if (fInTrill) {
				Sguidoelement ttag = new guidotag("trillEnd");
				add(ttag);
				fInTrill = false;			
			}
			int restStep = note->pitch()->getStep();
			int restOctave = note->pitch()->getOctave();		
			if (restOctave > 0) {
				int rPos = ((restOctave * 7) + restStep) - fClefBaseline;
				Sguidoelement restDisplayTag = new guidotag("restPos"); 
				restDisplayTag->add (new guidoparam(rPos, false));
				add(restDisplayTag);
			}
		}
	}
	else {
	
		if (note->isEndTie()) this->writeStopTie(note);
		if (note->isStartTie()) this->writeStartTie(note);
		
		note->getLyrics().accept(*this);
		SPitch pitch = note->pitch();
		name = pitch->xmlpitch(pitch->getStep());
		if (!name.empty()) name[0]=tolower(name[0]);
		else cout << "erreur: pitch name empty: " << pitch->getStep() << endl;
		oct = pitch->getOctave() - 3; 
		microtone = pitch->getMicrotone();
		stringstream s;
		float alter = pitch->getAlter();		
		if (alter > 0) {
			while (alter > 0) {
				s << "#";
				alter -= 1;
			}
			s >> accident;
		}
		else if (alter < 0) {
			while (alter < 0) {
				s << "&";
				alter += 1;
			}
			s >> accident;
		}
	}
	SGraphNote gn = note->graphics();
	long int tuplet = 1;
	long int inTime = 1;
	NoteType::type noteType = NoteType::undefined; 
	if (gn) {
		noteType = note->graphics()->getType();
		STimeModification mod = gn->timemodification();
		if (mod) {
			tuplet = mod->getActualNotes();
			inTime = mod->getNormalNotes();
		}
	}
		
	guidonoteduration dur(0,0);
	
	if (!note->isGrace()) { 
		TRational r(note->getDuration(), fCurrentDivision*4);
		if (tuplet != 1 && noteType != NoteType::undefined) {
			r.rationaliseUsing(tuplet, inTime, noteType);
			dur.set(r.getNumerator(), r.getDenominator(), gn->getDots());
		}
		else {
			r.rationalise();
			dur.set(r.getNumerator(), r.getDenominator());
		}
	}
	Sguidoelement graceTag;
	if (gn) {  
		if (note->isGrace()) {
			if (!fInGrace) {
				graceTag = new guidotag("graceBegin");
				add(graceTag);
				if (note->graceNote()->getSlash() == YesNo::yes) {
					graceTag->add(new guidoparam("slash=\"yes\"", false));
				}
				else if (note->graceNote()->getSlash() == YesNo::no) {
					graceTag->add(new guidoparam("slash=\"no\"", false));
				}				
				fInGrace = true;
			}
			TRational r;
			NoteType::rational(gn->getType(), r);
			r.rationalise();
			dur.set (r.getNumerator(), r.getDenominator(), gn->getDots());
		}
		else if (fInGrace) {
			graceTag = new guidotag("graceEnd");
			add(graceTag);			
			fInGrace = false;			
		}
		if (gn->getVoice() != TGraphNote::undefined)
			voice = (unsigned short)gn->getVoice();
		checkstem (note);
		fNotePass = before;
		fPendingPops = 0;
		if (gn->getSize() == FullCue::cue) {
			if (!fInCue) {
				Sguidoelement cueTag;
				cueTag = new guidotag("cueBegin"); 
				add(cueTag);
				fInCue = true;
			}
		}
		else if (gn->getSize() == FullCue::full || gn->getSize() == FullCue::undefined) {
			if (fInCue) {
				Sguidoelement cueTag;
				cueTag = new guidotag("cueEnd"); 
				add(cueTag);
				fInCue = false;
			}
		}
		SNoteHead nh = gn->notehead();
		Sguidoelement nhTag;
		if (nh) {
			if (nh->getParentheses() == YesNo::yes) {			
				fInBracket = true;
				Sguidoelement br = new guidotag("bracketBegin");  //"bracketBegin<\"()\">"
				add(br); 
			}
			if (nh->getShape() != TNoteHead::undefined && nh->getShape() != TNoteHead::normal) {
				long cHead = nh->getShape();
				switch (cHead) {
					case TNoteHead::slash: 
						nhTag = new guidotag("slashHead"); 
						fLastHead = TNoteHead::slash;
						break;
					case TNoteHead::triangle: 
						if (nh->getFilled() == YesNo::yes)
							nhTag = new guidotag("filledTriHead");
						else nhTag = new guidotag("openTriHead");
						fLastHead = TNoteHead::triangle;
						break;
					case TNoteHead::diamond: 
						if (nh->getFilled() == YesNo::yes) nhTag = new guidotag("filledDiaHead");
						else nhTag = new guidotag("openDiaHead");
						fLastHead = TNoteHead::diamond;
						break;
					case TNoteHead::square: 
						if (nh->getFilled() == YesNo::yes) nhTag = new guidotag("filledSquareHead");
						else nhTag = new guidotag("openSquareHead");
						fLastHead = TNoteHead::square;
						break;
					case TNoteHead::cross: 
						nhTag = new guidotag("crossHead"); 
						fLastHead = TNoteHead::cross;
						break;
					case TNoteHead::x: 
						nhTag = new guidotag("xHead");
						fLastHead = TNoteHead::x;
						break;
					case TNoteHead::circle_x: 
						nhTag = new guidotag("circleXHead"); 
						fLastHead = TNoteHead::circle_x;
						break;
					case TNoteHead::inverted_triangle:
						if (nh->getFilled() == YesNo::yes)
							nhTag = new guidotag("filledTriHead");
						else nhTag = new guidotag("openTriHead");
						fLastHead = TNoteHead::inverted_triangle;
						break;						
					case TNoteHead::arrow_down:
						nhTag = new guidotag("arrowDownHead"); 
						fLastHead = TNoteHead::arrow_down;
						break;						
					case TNoteHead::arrow_up:
						nhTag = new guidotag("arrowUpHead"); 
						fLastHead = TNoteHead::arrow_up;
						break;						
					case TNoteHead::slashed:
						nhTag = new guidotag("slashHead"); 
						fLastHead = TNoteHead::slashed;
						break;
					case TNoteHead::back_slashed:
						nhTag = new guidotag("slashHead"); 
						fLastHead = TNoteHead::back_slashed;
					case TNoteHead::cluster:
						if (nh->getFilled() == YesNo::yes) nhTag = new guidotag("filledSquareHead");
						else nhTag = new guidotag("openSquareHead");
						fLastHead = TNoteHead::cluster;
						break;						
					case TNoteHead::none: 
						nhTag = new guidotag("noHead");
						fLastHead = TNoteHead::none;
						break;
					default:
						nhTag = new guidotag("normalHead");
						fLastHead = TNoteHead::normal;
				}
				add(nhTag);
			}
		}
		else {
			if (fLastHead != TNoteHead::normal) {
				nhTag = new guidotag("normalHead");
				add(nhTag);
				fLastHead = TNoteHead::normal;
			}
		}
		
		gn->beamList().accept(*this);
				
		gn->notationList().accept(*this);

//			// this should cause the accidental to be send for alter message....
//			if ((TAccidental *)gn->accidental()) gn->accidental()->accept (*this);

		if (fActiveTuplet == StartStop::start) {
		
			if (fTupletOpen) {
				fprintf(stderr, "open tuplet -- CLOSE IT\n");
			}
			Sguidoelement tupletTag;
			tupletTag = new guidotag("tupletBegin:1");
			
			if (fTupletInTime == TTuplet::undefined || fTupletInTime == inTime)
				tupletTag->add (new guidoparam(inTime, false));
			else tupletTag->add (new guidoparam(fTupletInTime, false));
			if (fTupletTuplet == TTuplet::undefined || fTupletTuplet == 1 || fTupletTuplet == tuplet) 
				tupletTag->add (new guidoparam(tuplet, false));
			else tupletTag->add (new guidoparam(fTupletTuplet, false));			
			if (fTupletPosition == TPlacement::above) tupletTag->add (new guidoparam("position=\"above\"", false));
			else if (fTupletPosition == TPlacement::below) tupletTag->add (new guidoparam("position=\"below\"", false));
			if (fTupletBracket) tupletTag->add(new guidoparam("bracket=\"on\"", false));
			if (fTupletShowNumber == TTuplet::both) tupletTag->add(new guidoparam("ratio=\"on\"", false));
			else tupletTag->add(new guidoparam("ratio=\"off\"", false));			
			add(tupletTag);			
			fActiveTuplet = StartStop::cont;
			fTupletOpen = true;
		}
		if (fActiveTuplet2 == StartStop::start) {
			if (fTupletOpen2) {
				fprintf(stderr, "open tuplet 2 -- CLOSE IT\n");
			}
			Sguidoelement tupletTag2;
			tupletTag2 = new guidotag("tupletBegin:2");			
			if (fTupletInTime2 == TTuplet::undefined || fTupletInTime2 == inTime)
				tupletTag2->add (new guidoparam(inTime, false));
			else tupletTag2->add (new guidoparam(fTupletInTime2, false));
			if (fTupletTuplet2 == TTuplet::undefined || fTupletTuplet2 == 1 || fTupletTuplet2 == tuplet) 
				tupletTag2->add (new guidoparam(tuplet, false));
			else tupletTag2->add (new guidoparam(fTupletTuplet2, false));
			if (fTupletPosition2 == TPlacement::above) tupletTag2->add (new guidoparam("position=\"above\"", false));
			else if (fTupletPosition2 == TPlacement::below) tupletTag2->add (new guidoparam("position=\"below\"", false));
			if (fTupletBracket2) tupletTag2->add(new guidoparam("bracket=\"on\"", false));
			if (fTupletShowNumber2 == TTuplet::both) tupletTag2->add(new guidoparam("ratio=\"on\"", false));
			else tupletTag2->add(new guidoparam("ratio=\"off\"", false));			
			add(tupletTag2);			
			fActiveTuplet2 = StartStop::cont;
			fTupletOpen2 = true;
		}
		if (fActiveTuplet3 == StartStop::start) {
			if (fTupletOpen3) {
				fprintf(stderr, "open tuplet 3 -- CLOSE IT\n");
			}
			Sguidoelement tupletTag3;
			tupletTag3 = new guidotag("tupletBegin:3");			
			if (fTupletInTime3 == TTuplet::undefined || fTupletInTime3 == inTime)
				tupletTag3->add (new guidoparam(inTime, false));
			else tupletTag3->add (new guidoparam(fTupletInTime3, false));
			if (fTupletTuplet3 == TTuplet::undefined || fTupletTuplet3 == 1 || fTupletTuplet3 == tuplet) 
				tupletTag3->add (new guidoparam(tuplet, false));
			else tupletTag3->add (new guidoparam(fTupletTuplet3, false));
			if (fTupletPosition3 == TPlacement::above) tupletTag3->add (new guidoparam("position=\"above\"", false));
			else if (fTupletPosition3 == TPlacement::below) tupletTag3->add (new guidoparam("position=\"below\"", false));
			if (fTupletBracket3) tupletTag3->add(new guidoparam("bracket=\"on\"", false));
			if (fTupletShowNumber3 == TTuplet::both) tupletTag3->add(new guidoparam("ratio=\"on\"", false));
			else tupletTag3->add(new guidoparam("ratio=\"off\"", false));			
			add(tupletTag3);			
			fActiveTuplet3 = StartStop::cont;
			fTupletOpen3 = true;
		}
		if (fActiveTuplet4 == StartStop::start) {
			if (fTupletOpen4) {
				fprintf(stderr, "open tuplet 4 -- CLOSE IT\n");
			}
			Sguidoelement tupletTag4;
			tupletTag4 = new guidotag("tupletBegin:4");			
			if (fTupletInTime4 == TTuplet::undefined || fTupletInTime3 == inTime)
				tupletTag4->add (new guidoparam(inTime, false));
			else tupletTag4->add (new guidoparam(fTupletInTime4, false));
			if (fTupletTuplet4 == TTuplet::undefined || fTupletTuplet4 == 1 || fTupletTuplet4 == tuplet) 
				tupletTag4->add (new guidoparam(tuplet, false));
			else tupletTag4->add (new guidoparam(fTupletTuplet4, false));
			if (fTupletPosition4 == TPlacement::above) tupletTag4->add (new guidoparam("position=\"above\"", false));
			else if (fTupletPosition4 == TPlacement::below) tupletTag4->add (new guidoparam("position=\"below\"", false));
			if (fTupletBracket4) tupletTag4->add(new guidoparam("bracket=\"on\"", false));
			if (fTupletShowNumber4 == TTuplet::both) tupletTag4->add(new guidoparam("ratio=\"on\"", false));
			else tupletTag4->add(new guidoparam("ratio=\"off\"", false));			
			add(tupletTag4);			
			fActiveTuplet4 = StartStop::cont;
			fTupletOpen4 = true;
		}

		if (microtone != 0.0) {
			tag = new guidotag("alterBegin");
			s << microtone;
			s >> param;
			tag->add (new guidoparam(param, true));  // KAH CHECK THIS....
			add(tag);
		}			
		
//		if (checkcue (note) || checkgrace (note)) fPendingPops++;

		if (!fInGrace) {
			if (!fInChord || (fInChord && fFirstNoteOfChord)) {
				TRational addOne(dur.getNumerator(), dur.getDenominator());
				measureRational = measureRational + addOne;
				measureRational.rationalise();
				fFirstNoteOfChord = false;
			}
		}
		Sguidoelement elt = new guidonote(voice, name, oct, dur, accident, alter);
		add (elt);
		
		while (fPendingPops--) {
			pop();
		}
		fMeasureEmpty = false;
		fNotePass = after;
		
// THIS IS AFTER THE NOTE -- NONE OF THESE TAGS SHOULD HAVE ARGUMENTS IF WE ARE IN A CHORD....

		if (fInBracket) {
			Sguidoelement bre = new guidotag("bracketEnd"); 
			add(bre); 
			fInBracket = false;
		}
		if (gn) {
			gn->beamList().accept(*this);
			gn->notationList().accept(*this);
			
		}
		if (microtone != 0.0) {
			tag = new guidotag("alterEnd");
			add(tag);
		}
		if (fActiveTuplet == StartStop::stop) {
			Sguidoelement tupletTag;
			tupletTag = new guidotag("tupletEnd:1");
			add(tupletTag);
			fActiveTuplet = StartStop::undefined;			
			fTupletOpen = false;
		}
		if (fActiveTuplet2 == StartStop::stop) {
			Sguidoelement tupletTag2;
			tupletTag2 = new guidotag("tupletEnd:2");
			add(tupletTag2);
			fActiveTuplet2 = StartStop::undefined;			
			fTupletOpen2 = false;
		}
		if (fActiveTuplet3 == StartStop::stop) {
			Sguidoelement tupletTag3;
			tupletTag3 = new guidotag("tupletEnd:3");
			add(tupletTag3);
			fActiveTuplet3 = StartStop::undefined;			
			fTupletOpen3 = false;
		}
		if (fActiveTuplet4 == StartStop::stop) {
			Sguidoelement tupletTag4;
			tupletTag4 = new guidotag("tupletEnd:4");
			add(tupletTag4);
			fActiveTuplet4 = StartStop::undefined;			
			fTupletOpen4 = false;
		}
		if (fInTremolo && !fInChord) {
			Sguidoelement tremoloTag = new guidotag("tremEnd");
			add(tremoloTag);
			fInTremolo = false;			
		}
	}
}

//________________________________________________________________________
void TXML2GuidoVisitor::checkstaff (long staff) {
#ifdef KHDEBUG
	cout << "....checkstaff" << endl;
#endif
    if (staff != fCurrentStaff) {
		if (!fInChord || (fInChord && fFirstNoteOfChord)) {
			Sguidoelement tag = new guidotag("crossStaff");  //use a new tag for this -- to show the note has crossed to another staff..
			tag->add (new guidoparam(staff, false));
			add (tag);
	        fCurrentStaff = staff;  
		}
	}
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SNote& elt ) { debug
#ifdef KHDEBUG
	cout << "Note" << endl;
#endif				
	fInhibitNextBar = false;
	// don't know how to output a note without voice and staff information
	if (!(TGraphNote *)elt->graphics()) return;
    long staff = elt->graphics()->getStaff();
    staff = fCurrentPart->getStaffIndex(staff);
// cue notes are flushed with the first voice
//	YesNo::type shouldPrint = elt->graphics()->printout().getPrintObject();
//	if (shouldPrint == YesNo::no) {
//		fprintf(stderr, "hidden note or rest -- ignore it\n");
//		return;
//	}			
	if (elt->getStyle() == TNote::cue) {
		return; // cue notes ignored for the moment
    }
    if ((staff != fStaffNum) || fStaffPass) return;

	if (elt->graphics()->getVoice() != fCurrentVoice) {
		if (!elt->isGrace() && !fInChord) {
			measureAccum += elt->getDuration(); 
		}
		return;
	}
	if (fMeasureEmpty && measureAccum > 0) {
		if (!fInChord) {
			if (fMeasureEmpty && measureAccum > 0) {
				long thisVoice = elt->graphics()->getVoice();
				TRational er(measureAccum, fCurrentDivision*4);
				er.rationalise();
				guidonoteduration edur (er.getNumerator(), er.getDenominator());
                
				Sguidoelement enote = new guidonote((unsigned short)thisVoice, "empty", 0, edur, "", "");
				add (enote);
				
				fMeasureEmpty = false;
				measureRational = measureRational + er;
				measureRational.rationalise();		
			}
			
		}
	}

	checkstaff (staff); 
	fSlurs.flag = 0;
	elt->accept(fSlurs);
	
	guidonoteKH(elt);
	
	if (!elt->isGrace() && !fInChord) {
		measureAccum += elt->getDuration(); 
	}
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SNoteHead& elt ) { debug
#ifdef KHDEBUG
	cout << "Notehead" << endl;
#endif	
}
//________________________________________________________________________
void TXML2GuidoVisitor::addPosition(Sguidoelement tag, TPosition &elt)
{
	for (int i=TPosition::defaultx; i<=TPosition::relativey; i++) {
		long pos = elt.get(i);
		if (pos != TPosition::undefined) {
			stringstream s;
			switch (i) {
				case TPosition::defaultx: 
					s << "dx=\"" << convertTenthsToHSX(pos) << "hs\"";
					tag->add(new guidoparam(s.str(), false)); break;
				case TPosition::defaulty: 
					s << "dy=\"" << convertTenthsToHSY(pos) << "hs\"";
					tag->add(new guidoparam(s.str(), false)); break;
				case TPosition::relativex: 
					s << "dx=\"" << convertTenthsToHSX(pos) << "hs\"";
					tag->add(new guidoparam(s.str(), false)); break;
				case TPosition::relativey: 
					s << "dy=\"" << convertTenthsToHSY(pos) << "hs\"";
					tag->add(new guidoparam(s.str(), false)); break;
			}
		}
	}
	if (fDirectionOffset != 0) {
		float bDif = (float)fDirectionOffset / (float)fCurrentDivision;
		stringstream s2;
		s2 << "beatOffset=\"" << bDif << "\"";
		tag->add(new guidoparam(s2.str(), false));
	}						
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SOctaveShift& elt ) { debug
#ifdef KHDEBUG
	cout << "OctaveShift" << endl;
#endif
	int num = elt->getNumber(); 
	int type = elt->getType();
	int size = elt->getSize();
	if (num < 1) num = 1;
	if (size == 8) size = 1;
	else if (size == 15) size = 2;
	if (type != TOctaveShift::undefined) {
		Sguidoelement tag;
		stringstream s;
		s << "oct";
		if (type == TOctaveShift::down) {
			s << "Begin" << ':' << num;
			tag = new guidotag(s.str());
			tag->add (new guidoparam(size, false));
			this->addPosition(tag, elt->position());
		}
		else if (type == TOctaveShift::up) {
			s << "Begin" << ':' << num;
			tag = new guidotag(s.str());
			tag->add (new guidoparam(-size, false));
			this->addPosition(tag, elt->position());
		}
		else if (type == TOctaveShift::stop) {
			s << "End" << ':' << num;
			tag = new guidotag(s.str());
		}
		add(tag);
	}	
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SPWMeasure& elt ) { debug
#ifdef KHDEBUG
	cout << "PWMeasure" << endl;
#endif
	long width = elt->getMeasureWidth();
	long num = elt->getNumber();
	if (fMasterVoiceCounter == 1 && width != TMeasure::noWidth) {
		stringstream s, s2;
		Sguidoelement tag = new guidotag("measureFormat");
		s2 << "number=" << num;
		tag->add(new guidoparam(s2.str(), false));		
		s << "width=\"" << convertTenthsToHSX(width) << "hs\"";
		tag->add(new guidoparam(s.str(), false));
		add (tag);
	}
	elt->data().accept(*this);
}

//________________________________________________________________________
void TXML2GuidoVisitor::partheader ( SScoreHeader& elt ) { debug
#ifdef KHDEBUG
	cout << "ScoreHeader - part" << endl;
#endif				
	
	if ((TPartList *)elt->partList()) {
		elt->partList()->accept(*this);
	}
}

//________________________________________________________________________
void TXML2GuidoVisitor::guidoheader ( SScoreHeader& elt ) { debug
#ifdef KHDEBUG
	cout << "ScoreHeader - guido" << endl;
#endif				
	
	string title = elt->getMovementTitle();
	if (!title.empty()) {
//		Sguidoelement tag = new guidotag("title");
//		tag->add (new guidoparam(title));
//		add (tag);
	}
	float mil = elt->getMillimeters();
	Sguidoelement tag = new guidotag("documentScale");
	mil = (float)((int)((DEFAULT_MIL / mil) * 10)) / 10.0;
	stringstream s1;
	s1 << "\"" << mil << "\"";
	tag->add (new guidoparam(s1.str(), false));
	add (tag);
	
	if ((TWork *)elt->work())
		elt->work()->accept(*this);
	if ((TIdentification *)elt->identification())
		elt->identification()->accept(*this);
		
	//KAH	
	elt->creditList().accept(*this);
	if ((TPageLayout *)elt->getPageLayout())
		elt->getPageLayout()->accept(*this);
	if ((TSystemLayout *)elt->getSystemLayout())
		elt->getSystemLayout()->accept(*this);
	if ((TStaffLayout *)elt->getStaffLayout())
		elt->getStaffLayout()->accept(*this);
	//KAH	
	if ((TPartList *)elt->partList()) {
		elt->partList()->accept(*this);
		this->parseBraceStructure();
	}
	
}
//________________________________________________________________________
void TXML2GuidoVisitor::measurend (SPWMeasure meas, int position, SPWMeasure next) {
#ifdef KHDEBUG
	cout << "measure end" << endl;
#endif				
	if (fCurTimeSign.getNumerator() == 0) return;
	unsigned long dur = meas->getDuration(fCurrentVoice ? fCurrentVoice : TPWMeasure::allVoices);
    unsigned long mlength = fCurTimeSign.getNumerator() * fCurrentDivision 
                                * 4 / fCurTimeSign.getDenominator();
	TRational tr = fCurTimeSign;
    
//	fprintf(stderr, "Measure %ld VOICE %ld currentTS %ld %ld\n", fMeasNum, fCurrentVoice, tr.getNumerator(), tr.getDenominator());
//	fprintf(stderr, "Measure RATIONAL %ld  %ld \n", measureRational.getNumerator(), measureRational.getDenominator());
//	fprintf(stderr, "MASTER %ld Measure duration %ld OF %ld\n", fMasterVoiceCounter, dur, mlength);
    
    
	if (fMasterVoiceCounter == 1) {
		tr.rationalise();
		tsArray[fMeasNum - 1] = tr;
		fIntegrityCounter = fIntegrityCounter + tr;
		fIntegrityCounter.rationalise();
		integrityArray[fMeasNum - 1] = ((float)(fIntegrityCounter.getNumerator()) * 4.0) / (float)(fIntegrityCounter.getDenominator());
	}	
	if (fInCue) {
		Sguidoelement cueTag = new guidotag("cueEnd");
		add(cueTag);			
		fInCue = false;			
	}
	
	if (fInGrace) {
		Sguidoelement graceTag = new guidotag("graceEnd");
		add(graceTag);			
		fInGrace = false;			
	}
	if (fMeasNum == 1) {
		TRational r(dur, 4*fCurrentDivision);
		r.rationalise();
		firstMeasureNum = r.getNumerator();
		firstMeasureDenom = r.getDenominator();
	}
    if (!fMeasureEmpty) {
		if (dur < mlength) {
			if (fMasterVoiceCounter > 1) {
				TRational ts = tsArray[fMeasNum - 1];
				TRational diff = tsArray[fMeasNum - 1] - measureRational;
				if (diff.getNumerator() < 0) {
					guidonoteduration gdur (-diff.getNumerator(), diff.getDenominator());
					Sguidoelement empty = new guidonote((unsigned short)fCurrentVoice, "negempty", 0, gdur, "", "");
					add (empty);					
				}
				else if (diff.getNumerator() > 0) {
					guidonoteduration gdur (diff.getNumerator(), diff.getDenominator());
					Sguidoelement empty = new guidonote((unsigned short)fCurrentVoice, "empty", 0, gdur, "", "");
					add (empty);
				}
			}
			else {
				TRational r(mlength - dur, 4*fCurrentDivision);
				r.rationalise();
				guidonoteduration gdur (r.getNumerator(), r.getDenominator());
				Sguidoelement empty = new guidonote((unsigned short)fCurrentVoice, "empty", 0, gdur, "", "");
				add (empty);
			}
		}
		else if (dur > mlength) {
			if (dur-mlength > fCurrentDivision * .125) {
				if (fMasterVoiceCounter > 1) {
					TRational ts = tsArray[fMeasNum- 1];
					TRational diff = measureRational - ts;
					guidonoteduration gdur (diff.getNumerator(), diff.getDenominator());
					Sguidoelement correction = new guidonote((unsigned short)fCurrentVoice, "negempty", 0, gdur, "", "");
					add (correction);
				}
				else {
					TRational r(dur-mlength, 4*fCurrentDivision);
					r.rationalise();
					guidonoteduration gdur (r.getNumerator(), r.getDenominator());
					Sguidoelement correction = new guidonote((unsigned short)fCurrentVoice, "negempty", 0, gdur, "", "");
					add (correction);
				}
			}
		}
    }
	else {
		if (mlength == 0) {  	// this would mean there is is current time signature...
			guidonoteduration gdur (firstMeasureNum, firstMeasureDenom);
			Sguidoelement empty = new guidonote((unsigned short)fCurrentVoice, "empty", 0, gdur, "", "");
			add (empty);
		}
		else if (dur < mlength) { 
			 TRational r(mlength - dur, 4*fCurrentDivision);
			 r.rationalise();
			 guidonoteduration gdur (r.getNumerator(), r.getDenominator());
			 Sguidoelement empty = new guidonote((unsigned short)fCurrentVoice, "empty", 0, gdur, "", "");
			 add (empty);
		 }
	}
	TMeasureBarVisitor thisMeasureBar;
	meas->accept(thisMeasureBar);
	Sguidoelement bar = new guidotag(guidobarstyle(thisMeasureBar.fBarStyle));
    long value;
	if (integrityArray[fMeasNum - 1] != -1.0) {
		
		stringstream s; 
		value = s.precision(8);
//		value = value++;  // this does nothing but removes the compile warning...
        
        s << "beatPos=\"" << (float)integrityArray[fMeasNum - 1] << "\"";
		bar->add (new guidoparam(s.str(), false));
	}
	add( bar );
	fIsRepeatEnd = 0;
}

//________________________________________________________________________
void TXML2GuidoVisitor::startmeasure () {
#ifdef KHDEBUG
	cout << "measure start" << endl;
#endif				
	fMeasNum++;
	fMeasureEmpty = true;
	if (fComments) {
		stringstream s; string comment;
		s << "   (* meas. ";
		s << fMeasNum;
		s << " *) ";
		comment="\n"+s.str();
		Sguidoelement elt = new guidoelement (comment);
		add (elt);
	}
	measureRational = TRational(0,1);
	measureAccum = 0;
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SPWPart& elt ) { debug
#ifdef KHDEBUG
	cout << "PWPart" << endl;
#endif				
	
	fCurrentPart = fScan.getPartSummary(elt->getID());
    if (!(TPartSummary*)fCurrentPart) {
        cerr << "Warning: part id " << elt->getID() << " without summary" << endl;
        return;
    }

	guidonotestatus::resetall();
	
	
	
	
    long voices = fCurrentPart->countVoices();
	
    if (!voices) voices = 1;
	fStaffNum = 0xfff;	// initialized to a value we'll unlikely encounter
	for (long i = 0; i< voices; i++) {	
		fAlterStarted = false;
        fBeamOpened = false;
		fWaitCloseTie = false;
		fMasterVoiceCounter++;
		
		fIntegrityCounter = TRational(0,1);		// for each voice, increment the integrityCounter from 0 to last measure...
		
        fCurrentVoice = fCurrentPart->getVoice(i);
        long mainstaff = fCurrentPart->getStaffIndex(fCurrentPart->getMainStaff(fCurrentVoice));
        if (fStaffNum == mainstaff) {
            fStaffPass++;    
        }
        else {
            fStaffPass = 0;
            fCurrentStaff = fStaffNum = mainstaff;
        }

        Sguidoelement seq = new guidoseq();
        push (seq);
	
        Sguidoelement tag = new guidotag("staff");
        tag->add (new guidoparam(fStaffNum, false));
        add(tag);

        if (fHeaderPending) {
            if ((TScoreHeader *)fScore->scoreHeader())
                guidoheader (fScore->scoreHeader());
            fHeaderPending = false;
        }
        if (!fStaffPass) partheader(fScore->scoreHeader());
			
		fStemDirection = TGraphNote::undefined;
        fMeasNum = 0;
		if (fInCue) {
			fprintf(stderr, "WE ARE IN AN UNRESOLVED CUE NOTE LIST\n");
			fInCue = false;
		}
		if (fInGrace) {
			fprintf(stderr, "WE ARE IN AN UNRESOLVED GRACE NOTE LIST\n");
			fInGrace = false;
		}
        vvector<SPWMeasure>::const_iterator next, meas = elt->measures().begin();
		int position = kFirst;
		if (meas!=elt->measures().end()) {
			if (++meas == elt->measures().end()) position = kLast;
		}
//		int position = (++meas == elt->measures().end()) ? kLast : kFirst;
        for ( meas = elt->measures().begin(); meas!=elt->measures().end(); meas++) {
           startmeasure();
			
            (*meas)->accept(*this);
			next = meas;
			next++;
            measurend(*meas, position, next == elt->measures().end() ? 0 : *next );
			position = (++next == elt->measures().end()) ? kLast : kMiddle;
		}
		checkVoiceEnding();
        pop();
    }
}
//________________________________________________________________________
void TXML2GuidoVisitor::checkVoiceEnding () { debug
// CHECK FOR ANYTHING THAT NEEDS TO BE CLOSED AT THE END OF A VOICE -- 
	if (fTupletOpen) {
		Sguidoelement tupletTag;
		tupletTag = new guidotag("tupletEnd:1");
		add(tupletTag);
		fActiveTuplet = StartStop::undefined;			
		fTupletOpen = false;
	}
	if (fTupletOpen2) {
		Sguidoelement tupletTag2;
		tupletTag2 = new guidotag("tupletEnd:2");
		add(tupletTag2);
		fActiveTuplet2 = StartStop::undefined;			
		fTupletOpen2 = false;
	}
	if (fTupletOpen3) {
		Sguidoelement tupletTag3;
		tupletTag3 = new guidotag("tupletEnd:3");
		add(tupletTag3);
		fActiveTuplet3 = StartStop::undefined;			
		fTupletOpen3 = false;
	}
	if (fTupletOpen4) {
		Sguidoelement tupletTag4;
		tupletTag4 = new guidotag("tupletEnd:4");
		add(tupletTag4);
		fActiveTuplet4 = StartStop::undefined;			
		fTupletOpen4 = false;
	}
	

}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SPartGroup& elt ) { debug
#ifdef KHDEBUG
	cout << "Part Group" << endl;
#endif
	long type = elt->getType();
	int num = elt->getNumber();
	string barline = elt->getGroupBarline();
	int symbol = elt->getSymbol();
	bool hasBarline = (barline == "yes" ? 1 : 0);
	if (fHeaderPending) {
		this->buildBraceStructure((int)type, -1, symbol, hasBarline, num);
//		fprintf(stderr, "HEADER part group.......type %ld %d %s\n", type, num, barline.c_str());
	}
}
//________________________________________________________________________

int currentGroup = INIT_GROUP;
int currentGroup2 = INIT_GROUP;
int currentGroup3 = INIT_GROUP;
int currentStaff = INIT_STAFF;
bool startedGroup = false;
bool startedGroup2 = false;
bool startedGroup3 = false;
BraceStruct braceArray[MAX_BRACES];
BraceStruct braceArray2[MAX_BRACES];
BraceStruct braceArray3[MAX_BRACES];
enum { STARTBRACE = 1, STOPBRACE, ADDSTAFF};

//________________________________________________________________________
void TXML2GuidoVisitor::initBraceStructure()
{
	for (int i = 0; i < MAX_BRACES; ++i) {
		braceArray[i].depth = NO_DEPTH;
		braceArray[i].braceType = TPartGroup::undefined;
		braceArray[i].startStaff = INIT_STAFF;
		braceArray[i].endStaff = INIT_STAFF;		
		braceArray[i].groupBarline = false;	
		braceArray2[i].depth = NO_DEPTH;
		braceArray2[i].braceType = TPartGroup::undefined;
		braceArray2[i].startStaff = INIT_STAFF;
		braceArray2[i].endStaff = INIT_STAFF;		
		braceArray2[i].groupBarline = false;	
		braceArray3[i].depth = NO_DEPTH;
		braceArray3[i].braceType = TPartGroup::undefined;
		braceArray3[i].startStaff = INIT_STAFF;
		braceArray3[i].endStaff = INIT_STAFF;		
		braceArray3[i].groupBarline = false;	
	}
	currentGroup = INIT_GROUP;
	currentGroup2 = INIT_GROUP;
	currentGroup3 = INIT_GROUP;
	currentStaff = INIT_STAFF;
}

//________________________________________________________________________
void TXML2GuidoVisitor::buildBraceStructure(int type, int addStaves, int symbol, bool groupBL, int num)
{

	switch (type) {
		case STARTBRACE: 
			if (num >= 3) {
				startedGroup3 = true;
				currentGroup3++;
				braceArray3[currentGroup3].depth = num;
				braceArray3[currentGroup3].braceType = symbol;
				braceArray3[currentGroup3].startStaff = currentStaff+1;
				braceArray3[currentGroup3].endStaff = -1;
				braceArray3[currentGroup3].groupBarline = groupBL;
			}
			else if (num == 2) {
				startedGroup2 = true;
				currentGroup2++;
				braceArray2[currentGroup2].depth = num;
				braceArray2[currentGroup2].braceType = symbol;
				braceArray2[currentGroup2].startStaff = currentStaff+1;
				braceArray2[currentGroup2].endStaff = -1;
				braceArray2[currentGroup2].groupBarline = groupBL;
			}
			else {
				startedGroup = true;
				currentGroup++;
				braceArray[currentGroup].depth = num;
				braceArray[currentGroup].braceType = symbol;
				braceArray[currentGroup].startStaff = currentStaff+1;
				braceArray[currentGroup].endStaff = -1;
				braceArray[currentGroup].groupBarline = groupBL;
			}
			break;
		case STOPBRACE: 
			if (num >= 3) {
				braceArray3[currentGroup3].endStaff = currentStaff;
				startedGroup3 = false;
			}
			else if (num == 2) {
				braceArray2[currentGroup2].endStaff = currentStaff;
				startedGroup2 = false;
			}
			else {
				braceArray[currentGroup].endStaff = currentStaff;
				startedGroup = false;
			}
			break;
		case ADDSTAFF: 
			if (!startedGroup) {
				if (addStaves == 2) {
					currentGroup++;
					braceArray[currentGroup].depth = num;
					braceArray[currentGroup].braceType = TPartGroup::brace;
					braceArray[currentGroup].groupBarline = true;
					braceArray[currentGroup].startStaff = currentStaff+1;
					braceArray[currentGroup].endStaff = currentStaff+addStaves;
				}
				else if (addStaves > 2) {
					currentGroup++;
					braceArray[currentGroup].braceType = TPartGroup::bracket;
					braceArray[currentGroup].groupBarline = true;
					braceArray[currentGroup].startStaff = currentStaff+1;
					braceArray[currentGroup].endStaff = currentStaff+addStaves;
				}
				else {
					currentGroup++;
					braceArray[currentGroup].braceType = TPartGroup::none;
					braceArray[currentGroup].groupBarline = true;
					braceArray[currentGroup].startStaff = currentStaff+1;
					braceArray[currentGroup].endStaff = currentStaff+addStaves;
				}
			}
			currentStaff += addStaves;  // this is the only place that staves are added....
			
			break;
	}		
}
//________________________________________________________________________//
void TXML2GuidoVisitor::braceFormat(BraceStruct *bs, int level)
{
	Sguidoelement tag;
	stringstream s1, s2;
	tag = new guidotag("braceFormat");
	switch (bs->braceType) {
		case TPartGroup::none: tag->add (new guidoparam("style=\"none\"", false)); break;
		case TPartGroup::brace: tag->add (new guidoparam("style=\"pianoBrace\"", false)); break;
		case TPartGroup::line: tag->add (new guidoparam("style=\"thinBrace\"", false)); break;
		case TPartGroup::bracket: tag->add (new guidoparam("style=\"straightBrace\"", false)); break;
		default: tag->add (new guidoparam("style=\"straightBrace\"", false)); break;
	}
	s1 << "start=" << bs->startStaff;
	tag->add (new guidoparam(s1.str(), false));
	s2 << "end=" << bs->endStaff;
	tag->add (new guidoparam(s2.str(), false));
	if (bs->groupBarline) {
		tag->add (new guidoparam("barline=\"yes\"", false));
	}
	add (tag);	
}
//________________________________________________________________________//
void TXML2GuidoVisitor::parseBraceStructure()
{
	int counter = 0;
	while (braceArray[counter].braceType != TPartGroup::undefined) {
//		fprintf(stderr, "LAYER 1:type %d start %d end %d bl %d\n", braceArray[counter].braceType, braceArray[counter].startStaff, braceArray[counter].endStaff,
//			braceArray[counter].groupBarline);
		this->braceFormat(&(braceArray[counter]), 1);
		counter++;
	}
	counter = 0;
	while (braceArray2[counter].braceType != TPartGroup::undefined) {
//		fprintf(stderr, "LAYER 2:type %d start %d end %d bl %d\n", braceArray2[counter].braceType, braceArray2[counter].startStaff, braceArray2[counter].endStaff,
//				braceArray2[counter].groupBarline);
		this->braceFormat(&(braceArray2[counter]), 2);
		counter++;
	}
	counter = 0;
	while (braceArray3[counter].braceType != TPartGroup::undefined) {
//		fprintf(stderr, "LAYER 3:type %d start %d end %d bl %d\n", braceArray3[counter].braceType, braceArray3[counter].startStaff, braceArray3[counter].endStaff,
//				braceArray3[counter].groupBarline);
		this->braceFormat(&(braceArray3[counter]), 3);
		counter++;
	}	
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SPartList& elt ) { debug
#ifdef KHDEBUG
	cout << "PartList" << endl;
#endif				
	elt->parts().accept(*this);
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SPitch& elt ) { debug
#ifdef KHDEBUG
	cout << "Pitch" << endl;
#endif				
	
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SRepeat& elt ) { debug
#ifdef KHDEBUG
	cout << "Repeat" << endl;
#endif				
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SRest& elt ) { debug
#ifdef KHDEBUG
	cout << "Rest" << endl;
#endif				
}

//________________________________________________________________________
//! \todo support of the MIDI prog change
void TXML2GuidoVisitor::visite ( SScoreInstrument& elt ) { debug
#ifdef KHDEBUG
	cout << "ScoreInstrument" << endl;
#endif				
	
/*	Sguidoelement tag = new guidotag("instr");
    tag->add (new guidoparam(elt->getName()));
	add (tag);
*/
}

//________________________________________________________________________
void TXML2GuidoVisitor::addInstr (string instr) {
#ifdef KHDEBUG
	cout << "addInstr" << endl;
#endif				
	
	Sguidoelement tag = new guidotag("instr");
	stringstream s1, s2; 
	long offset = instr.size() * 2;

	s1 << "dx=-" << offset << "hs";
	tag->add (new guidoparam(instr, true));
	tag->add (new guidoparam(s1.str(), false));
	tag->add (new guidoparam("dy=-5hs", false));
	add (tag);

//	tag = new guidotag("systemFormat");
//	s2 << "dx=" << offset << "hs";
//	tag->add (new guidoparam(s2.str(), false));
//	add (tag);	

}
//________________________________________________________________________
void TXML2GuidoVisitor::addAbbrev (string instr) {
#ifdef KHDEBUG
	cout << "addAbbrev" << endl;
#endif				
	
	Sguidoelement tag = new guidotag("abbrev");
	tag->add (new guidoparam(instr, true));
	add (tag);
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SScorePart& elt ) { debug
#ifdef KHDEBUG
	cout << "ScorePart" << endl;
#endif	
	YesNo::type shouldPrint = YesNo::yes;
	YesNo::type shouldPrintAbbrev = YesNo::yes;
	if (fHeaderPending) {
//		fprintf(stderr, "HEADER score part: %s\n", elt->getID().c_str());
		SPartSummary thisPart = fScan.getPartSummary(elt->getID());
		int stavesInPart = (int)thisPart->countStaves();
		if (stavesInPart < 1) stavesInPart = 1;
		this->buildBraceStructure(3, stavesInPart, -1, false, 0);
	} 
	else {			
		if (elt->getID() != fCurrentPart->getID()) return;

		if (!elt->getPartName().empty()) {
			shouldPrint = elt->printoutName().getPrintObject();
			if (shouldPrint != YesNo::no) addInstr(elt->getPartName());
		}
		if (!elt->getPartAbbrev().empty()) {
			shouldPrintAbbrev = elt->printoutAbbrev().getPrintObject();
			if (shouldPrintAbbrev != YesNo::no) addAbbrev(elt->getPartAbbrev());
		}
		if ((TIdentification *)elt->identification())
			elt->identification()->accept(*this);
		elt->scoreInstruments().accept(*this);
		elt->midiInstruments().accept(*this);
	}

}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SScorePartwise& elt ) { debug
#ifdef KHDEBUG
	cout << "ScorePartwise" << endl;
#endif				
	fScore = elt;
	elt->accept(fScan);
    Sguidoelement chord = new guidochord ();
    fStack.push(chord);
	
   elt->partList().accept(*this);  // KAH I REMOVED THIS SINCE WE ONLY WANT TO DO IT ONCE...
	
	guidonotestatus::freeall();
	
	guidochecker gc;
	if (current()) current()->accept(gc);
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SSegno& elt ) { debug
#ifdef KHDEBUG
	cout << "Segno" << endl;
#endif				
	/*
	tag is now suppported via the sound element for consistency reasons
	
	Sguidoelement tag = new guidotag("segno");
	add (tag);
*/
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SSound& elt ) { debug
#ifdef KHDEBUG
	cout << "Sound" << endl;
#endif				
	stringstream s;
	Sguidoelement tag = 0;

	if (elt->getDacapo() != YesNo::undefined) {
		tag = new guidotag("daCapo");
	}
	else if (elt->getDalsegno() != TSound::undefined) {
		tag = new guidotag("dalSegno");
		s << "id=" << elt->getDalsegno();
		tag->add(new guidoparam(s.str(), false));
	}
	else if (elt->getTocoda() != TSound::undefined) {
		tag = new guidotag("daCoda");
		s << "id=" << elt->getTocoda();
		tag->add(new guidoparam(s.str(), false));
	}
	else if (elt->getFine() != TSound::undefined) {
		tag = new guidotag("fine");
		s << "id=" << elt->getFine();
		tag->add(new guidoparam(s.str(), false));
	}
	else if (elt->getSegno() != TSound::undefined) {
		tag = new guidotag("segno");
		s << "id=" << elt->getSegno();
		tag->add(new guidoparam(s.str(), false));
	}
	else if (elt->getCoda() != TSound::undefined) {
		tag = new guidotag("coda");
		s << "id=" << elt->getCoda();
		tag->add(new guidoparam(s.str(), false));
	}
	if (tag) add (tag);
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SStrongAccent& elt ) { debug
#ifdef KHDEBUG
	cout << "StrongAccent" << endl;
#endif				
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SSlur& elt ) { debug
#ifdef KHDEBUG
	cout << "Slur" << endl;
#endif				
    int place = elt->placement().get();
    int num = elt->getNumber();

	static int slurnum=TTieSlur::undefined;
	static bool ignore=false;

	stringstream s;
	s << "slur";
	if ((elt->getType() == StartStop::start) && (fNotePass == before)) {
		s << "Begin";
        if (num != TTieSlur::undefined) {
			s << ':' << num;
            if ((fSlurs.flag & StartStop::start) && (fSlurs.flag & StartStop::stop)) {
//				s << '0';
				slurnum = num;
				ignore = true;
			}
		}
		Sguidoelement tag = new guidotag(s.str());
        if (place == TPlacement::below)
            tag->add (new guidoparam("curve=\"down\"", false));
		else if (place == TPlacement::above)
			tag->add (new guidoparam("curve=\"up\"", false));
			
		// ADDED POSITION DATA HERE 	
		this->addPosition(tag, elt->position());
		// ADDED POSITION DATA HERE 	
			
			
			
		add(tag);
	}
	if ((elt->getType() == StartStop::stop) && (fNotePass == after)) {
		s << "End";
        if (num != TTieSlur::undefined) {
			s << ':' << num;
			if (ignore) ignore = false;
			else if (num == slurnum) {
//				s << '0';
				slurnum = TTieSlur::undefined;
			} 
		}
		Sguidoelement tag = new guidotag(s.str());

		// ADDED POSITION DATA HERE 
		if (!fInChord) {
			this->addPosition(tag, elt->position());  // KAH --- THIS CREATES A PROBLEM IN CHORDS...
		}
		// ADDED POSITION DATA HERE
		add(tag);

	}
}
//________________________________________________________________________



void TXML2GuidoVisitor::visite ( STie& elt ) { debug
#ifdef KHDEBUG
	cout << "Tie" << endl;
#endif				
/*
    int place = elt->placement().get();
    int num = elt->getNumber();
	stringstream s;
	if ((elt->getType() == StartStop::stop)) {
		if (fNotePass == before) {
			s << "tieEnd";
			if (num != TTieSlur::undefined) s << ':' << num;
			Sguidoelement tag = new guidotag(s.str());
			add(tag);
		}
	}
	if (elt->getType() == StartStop::start) {
		if (fNotePass == before) {
			s << "tieBegin";
			if (num != TTieSlur::undefined) s << ':' << num;
			Sguidoelement tag = new guidotag(s.str());
			if (place == TPlacement::below)
				tag->add (new guidoparam("curve=\"down\"", false));
			else if (place == TPlacement::above)
				tag->add (new guidoparam("curve=\"up\"", false));
			add(tag);
		}
	}
*/
}

//________________________________________________________________________
/* THE OLD TIE METHOD....
void TXML2GuidoVisitor::visite ( STie& elt ) { debug
#ifdef KHDEBUG
	cout << "Tie" << endl;
#endif				
    int place = elt->placement().get();
    int num = elt->getNumber();
	stringstream s;
	
	
	if ((elt->getType() == StartStop::stop)) {
		if (fNotePass == before) {
			if (fInTie == tieStart || fInTie == tieCont) fInTie = tieCouldEnd;
		}
		else if (fNotePass == after) {
			if (fInTie == tieCont) fInTie = tieCont;
			else if (fInTie == tieEnd) {
			}
			else if (fInTie == tieStart || fInTie == tieCouldEnd) {
				if (fInChord) {
					fWaitCloseTie = true;				
				}
				else {
					s << "tieEnd";
					if (num != TTieSlur::undefined) s << ':' << num;
					Sguidoelement tag = new guidotag(s.str());
					
//					Sguidoelement tag = new guidotag("tieEnd");
//					if (num != TTieSlur::undefined)
//						tag->add (new guidoparam(num, false));

					add(tag);
					fInTie = tieEnd;
				}
			}
		}
	}
	if (elt->getType() == StartStop::start) {
		if (fNotePass == before) {
			if (fInTie == tieEnd || fInTie == tieUndefined) {
				s << "tieBegin";
				if (num != TTieSlur::undefined) s << ':' << num;
				Sguidoelement tag = new guidotag(s.str());
				
//				Sguidoelement tag = new guidotag("tieBegin");
//				if (num != TTieSlur::undefined)
//					tag->add (new guidoparam(num, false));
				if (place == TPlacement::below)
					tag->add (new guidoparam("curve=\"down\"", false));
				else if (place == TPlacement::above)
					tag->add (new guidoparam("curve=\"up\"", false));
				add(tag);
				fInTie = tieStart;
			}
			else if (fInTie == tieStart) {
			}
			else fInTie = tieCont;
		}
		else if (fNotePass == after) {
		
		}
	}
}
*/
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( STimeModification& elt ) { debug
#ifdef KHDEBUG
	cout << "TimeModification" << endl;
#endif				
}

//______________________________________________________________________________
//! time representation is translated literaly ie "3/4" or "3+2/4" or "3/4+2/4"
//! \todo check that the guido handles composite measures (and how)
void TXML2GuidoVisitor::guidotime(STimeSign& elt)
{
#ifdef KHDEBUG
	cout << "guidotime" << endl;
#endif				
//	if (fStaffPass) {
//		return;
//	}
    stringstream s; string time; string sep ="";
    vector<long>::const_iterator beat = elt->getBeats().begin();
    vector<long>::const_iterator type = elt->getBeatTypes().begin();
    while (beat != elt->getBeats().end()) {
        if (*type == TTimeSign::groupbeats) {
            s << sep << *beat << "+";
            sep = "";
        }
        else { 
            s << sep << *beat << "/" << *type;
            sep = "+";
        }
        beat++; type++;
    }
    s >> time;
    
//    fprintf(stderr, "time is %s\n", time.c_str());
    current()->add (new guidoparam(time, true));
}

//________________________________________________________________________
//! \todo check the way unmeasured time is handled
//! \todo check the symbol translation and handle the single number symbol

void TXML2GuidoVisitor::visite ( STimeSign& elt ) { debug
#ifdef KHDEBUG
	cout << "TimeSign" << endl;
#endif				
//	if (fStaffPass) {
//		fprintf(stderr, "STimeSign pass");
//		return;
//	}	
	Sguidoelement tag = new guidotag("meter");

    push (tag);
    if (!elt->measured()) {
        tag->add (new guidoparam("", true));
    }
    else {
    	switch (elt->getSymbol()) {
            case TTimeSign::common:		tag->add (new guidoparam("C", true)); break;
            case TTimeSign::cut:		tag->add (new guidoparam("C/", true)); break;
            default:					guidotime(elt); 
        }
        if (fGenerateBars) 
 	      	tag->add (new guidoparam("autoBarlines=\"off\"", false));
        fCurTimeSign = elt->rational();
 //       fprintf(stderr, "currentTime is %ld %ld\n", fCurTimeSign.getNumerator(), fCurTimeSign.getDenominator());
		
    }
    pop();
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( STranspose& elt ) { debug
#ifdef KHDEBUG
	cout << "Transpose" << endl;
#endif				
}

//________________________________________________________________________
// the show-type refers to showing the small number....
void TXML2GuidoVisitor::visite ( STuplet& elt ) { debug
#ifdef KHDEBUG
	cout << "Tuplet" << endl;
#endif	
	int num = elt->getNumber();
	int type = elt->getType();
	bool brack = (elt->getBracket() == YesNo::yes ? true : false);
	int	showNum = elt->getShowNum();
	int actualType = -1;
	int normalType = -1;
//	int	showType = 	elt->getShowType();  // this is used for the small tuplet symbol
	int place = elt->placement().get();
	int tuplet = -1;
	int inTime = -1;
	TTupletDesc *tup = elt->actualDesc();
	TTupletDesc *it = elt->normalDesc();
	if (tup && tup->getName() == "actual")  {
		tuplet = tup->getNumber();
		actualType = tup->getType();
	}
	if (it && it->getName() == "normal")  {
		inTime = it->getNumber();
		normalType = it->getType();
	}
	if (actualType != normalType && actualType != -1 && normalType != -1) {
		if (normalType == actualType * 2) inTime *= 2;
		else if (normalType == actualType * 4) inTime *= 4;
		else if (normalType == actualType * 8) inTime *= 8;
		else if (normalType == actualType * 4) inTime *= 4;
		else if (normalType * 2 == actualType ) tuplet *= 2;
		else if (normalType * 4 == actualType ) tuplet *= 4;
		else if (normalType * 8 == actualType ) tuplet *= 8;
	}
	if (num >= 4) {
		if (type == StartStop::start && fActiveTuplet4 == StartStop::undefined && inTime > 1 && fNotePass == before) {
			fActiveTuplet4 = StartStop::start;
			fTupletBracket4 = brack;
			fTupletShowNumber4 = showNum;
			fTupletPosition4 = place;
			fTupletTuplet4 = tuplet;
			fTupletInTime4 = inTime;
		}
		else if (type == StartStop::stop && fActiveTuplet4 == StartStop::cont && inTime > 1 && fNotePass == after) {
			fActiveTuplet4 = StartStop::stop;
			fTupletBracket4 = false;
			fTupletPosition4 = TPlacement::undefined;
			fTupletShowNumber4 = TTuplet::undefined;	
			fTupletTuplet4 = TTuplet::undefined;
			fTupletInTime4 = TTuplet::undefined;			
		}
	}
	else if (num == 3) {
		if (type == StartStop::start && fActiveTuplet3 == StartStop::undefined && inTime > 1 && fNotePass == before) {
			fActiveTuplet3 = StartStop::start;
			fTupletBracket3 = brack;
			fTupletShowNumber3 = showNum;
			fTupletPosition3 = place;
			fTupletTuplet3 = tuplet;
			fTupletInTime3 = inTime;
		}
		else if (type == StartStop::stop && fActiveTuplet2 == StartStop::cont && inTime > 1 && fNotePass == after) {
			fActiveTuplet2 = StartStop::stop;
			fTupletBracket2 = false;
			fTupletPosition2 = TPlacement::undefined;
			fTupletShowNumber2 = TTuplet::undefined;	
			fTupletTuplet2 = TTuplet::undefined;
			fTupletInTime2 = TTuplet::undefined;			
		}
	}
	else if (num == 2) {
		if (type == StartStop::start && fActiveTuplet2 == StartStop::undefined && inTime > 1 && fNotePass == before) {
			fActiveTuplet2 = StartStop::start;
			fTupletBracket2 = brack;
			fTupletShowNumber2 = showNum;
			fTupletPosition2 = place;
			fTupletTuplet2 = tuplet;
			fTupletInTime2 = inTime;
		}
		else if (type == StartStop::stop && fActiveTuplet2 == StartStop::cont && inTime > 1 && fNotePass == after) {
			fActiveTuplet2 = StartStop::stop;
			fTupletBracket2 = false;
			fTupletPosition2 = TPlacement::undefined;
			fTupletShowNumber2 = TTuplet::undefined;	
			fTupletTuplet2 = TTuplet::undefined;
			fTupletInTime2 = TTuplet::undefined;			
		}
	}
	else {
		if (type == StartStop::start && fTupletOpen && fNotePass == before) {
			Sguidoelement tupletTag;
			tupletTag = new guidotag("tupletEnd:1");
			add(tupletTag);
			fActiveTuplet = StartStop::undefined;			
			fTupletOpen = false;
			
		}
		if (type == StartStop::start && fActiveTuplet == StartStop::undefined && fNotePass == before) {
			fActiveTuplet = StartStop::start;
			fTupletBracket = brack;
			fTupletShowNumber = showNum;
			fTupletPosition = place;
			fTupletTuplet = tuplet;
			fTupletInTime = inTime;
		}
		else if (type == StartStop::stop && fActiveTuplet == StartStop::cont && fNotePass == after) {
			fActiveTuplet = StartStop::stop;
			fTupletBracket = false;
			fTupletPosition = TPlacement::undefined;
			fTupletShowNumber = TTuplet::undefined;	
			fTupletTuplet = TTuplet::undefined;
			fTupletInTime = TTuplet::undefined;			
		}
	}
}


//________________________________________________________________________
void TXML2GuidoVisitor::visite ( STupletDesc& elt ) { debug
#ifdef KHDEBUG
	cout << "TupletDesc" << endl;
#endif	
	fprintf(stderr,"NOT DONE YET -- there is a tuplet description...\n");
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SUnpitched& elt ) { debug
#ifdef KHDEBUG
	cout << "Unpitched" << endl;
#endif				
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SWedge& elt ) { debug
#ifdef KHDEBUG
	cout << "Wedge" << endl;
#endif				
	if (fStaffPass) return;

	Sguidoelement tag;
	long spread = elt->getSpread();
	switch (elt->getType()) {
		case TWedge::crescendo:
			tag = new guidotag("crescBegin");
			fCrescPending = true;
			this->addPosition(tag, elt->position());
			add (tag);
			break;
		case TWedge::diminuendo:
			tag = new guidotag("dimBegin");
			fCrescPending = false;
			if (spread > 0) {
				stringstream sp;
				sp << "height=\"" << convertTenthsToHSX(spread) << "hs\"";
				tag->add(new guidoparam(sp.str(), false));
			}		
			
			this->addPosition(tag, elt->position());
			add (tag);
			break;
		case TWedge::stop:
			tag = new guidotag(fCrescPending ? "crescEnd" : "dimEnd");
			if (fCrescPending) {
				if (spread > 0) {
					stringstream sp;
					sp << "height=\"" << convertTenthsToHSX(spread) << "hs\"";
					tag->add(new guidoparam(sp.str(), false));
				}
			}
			this->addPosition(tag, elt->position());
			add (tag);
			break;
	}
}

long TXML2GuidoVisitor::convertTenthsToHSX (long pos) { debug
	float hs = ((pos * 8.0) / 40.0);
	return lroundl(hs);
}

long TXML2GuidoVisitor::convertTenthsToHSY (long pos) { debug
	float hs = ((pos * 8.0) / 40.0);
	return lroundl(hs) + 8;  //adjust offset from the top staff line to the bottom line
}

long TXML2GuidoVisitor::convertTenthsToPT (long pos) { debug
	float pt = ((pos * 24.0) / 40.0);
	return lroundl(pt);  
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SPageWords& elt ) { debug
#ifdef KHDEBUG
	cout << "PageWords" << endl;
#endif				
	Sguidoelement tag = new guidotag("pageText");
	string words = this->checkString(elt->getValue());
	tag->add (new guidoparam(words, true));
	int justify = elt->getJustify();
    if (justify != TWords::undefined) {
		tag->add(new guidoparam("justify=\"" + elt->xmljustify(justify) + "\"", false));
		switch (justify) {
			case TWords::left: fHAlign = "left"; break;
			case TWords::center: fHAlign = "center"; break;
			case TWords::right: fHAlign = "right"; break;
		}
	}
	else {
		tag->add(new guidoparam("justify=\"" + fHAlign + "\"", false));
	}
	stringstream p;
	p << "pagenum=" << fPageText;
	tag->add(new guidoparam(p.str(), false));

	for (int i=TPosition::defaultx; i<=TPosition::relativey; i++) {
        long pos = elt->position().get(i);
		stringstream s;
		if (pos != TPosition::undefined) {
			switch (i) {
				case TPosition::defaultx:
					s << "xpos=\"" << convertTenthsToHSX(pos) << "hs\"";
					tag->add(new guidoparam(s.str(), false)); break;
				case TPosition::defaulty: 
					s << "ypos=\"" << convertTenthsToHSY(pos) << "hs\"";
					tag->add(new guidoparam(s.str(), false)); break;
				case TPosition::relativex: 
					s << "dx=\"" << convertTenthsToHSX(pos) << "hs\"";
					tag->add(new guidoparam(s.str(), false)); break;
				case TPosition::relativey: 
					s << "dy=\"" << convertTenthsToHSY(pos) << "hs\"";
					tag->add(new guidoparam(s.str(), false)); break;
			}
		}
    }
	if (fDirectionOffset != 0) {
		float bDif = (float)fDirectionOffset / (float)fCurrentDivision;
		stringstream s2;
		s2 << "beatOffset=\"" << bDif << "\"";
		tag->add(new guidoparam(s2.str(), false));
	}						
	TFont font = elt->font();
	if (!font.getFamily().empty())
		tag->add (new guidoparam("family=\"" + font.getFamily() + "\"", false));
    if (!font.getStyle().empty())
 		tag->add (new guidoparam("style=\"" + font.getStyle() + "\"", false));
	if (!font.getWeight().empty())
		tag->add (new guidoparam("weight=\"" + font.getWeight() + "\"", false));
    if (!font.getSize().empty()) {
		tag->add (new guidoparam("size=" + font.getSize(), false));
	}
    add( tag);
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SWords& elt ) { debug
#ifdef KHDEBUG
	cout << "Words" << endl;
#endif				

	if (fStaffPass) return;  
	string value = this->checkString(elt->getValue());
	if (value == "=") {
		if (!fInTremolo) {	
			Sguidoelement tag = new guidotag("tremBegin");
			add(tag);
			fInTremolo = true;
		}
	}
	else {
		Sguidoelement tag = new guidotag("text");
		tag->add (new guidoparam(elt->getValue(), true));
		int justify = elt->getJustify();
		if (justify != TWords::undefined) {
			tag->add(new guidoparam("justify=\"" + elt->xmljustify(justify) + "\"", false));
		}
		for (int i=TPosition::defaultx; i<=TPosition::relativey; i++) {
			long pos = elt->position().get(i);
			if (pos != TPosition::undefined) {
				stringstream s;
				switch (i) {
					case TPosition::defaultx: 
						s << "dx=\"" << convertTenthsToHSX(pos) << "hs\"";
						tag->add(new guidoparam(s.str(), false)); break;
					case TPosition::defaulty: 
						s << "dy=\"" << convertTenthsToHSY(pos) << "hs\"";
						tag->add(new guidoparam(s.str(), false)); break;
					case TPosition::relativex: 
						s << "dx=\"" << convertTenthsToHSX(pos) << "hs\"";
						tag->add(new guidoparam(s.str(), false)); break;
					case TPosition::relativey: 
						s << "dy=\"" << convertTenthsToHSY(pos) << "hs\"";
						tag->add(new guidoparam(s.str(), false)); break;
				}
			}
		}
		if (fDirectionOffset != 0) {
			float bDif = (float)fDirectionOffset / (float)fCurrentDivision;
			stringstream s2;
			s2 << "beatOffset=\"" << bDif << "\"";
			tag->add(new guidoparam(s2.str(), false));
		}						
		TFont font = elt->font();
		if (!font.getFamily().empty())
			tag->add (new guidoparam("family=\"" + font.getFamily() + "\"", false));
		if (!font.getStyle().empty())
			tag->add (new guidoparam("style=\"" + font.getStyle() + "\"", false));
		if (!font.getWeight().empty())
			   tag->add (new guidoparam("weight=\"" + font.getWeight() + "\"", false));
		if (!font.getSize().empty()) {
			tag->add (new guidoparam("size=" + font.getSize(), false));
		}
		add(tag);
	}
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SCredit& elt ) { debug
#ifdef KHDEBUG
	cout << "Credit" << endl;
#endif				
	if (!elt->getCreditPage().empty()) {
		fPageText = atoi(elt->getCreditPage().c_str());
	}
	else fPageText = 1;
	
	fHAlign = "left";  // by default set the alignment to left here...
	vvector<SCreditWords>::const_iterator cWords = elt->creditWords().begin();
	if (cWords != elt->creditWords().end()) (*cWords)->accept(*this);

	for (cWords++; cWords!=elt->creditWords().end(); cWords++) {
		(*cWords)->accept(*this);
	}
}

//________________________________________________________________________

void TXML2GuidoVisitor::visite ( SCreditWords& elt ) { debug
#ifdef KHDEBUG
	cout << "CreditWords" << endl;
#endif				
	SPageWords 	words = elt->getCreditText();
	string align = elt->getCreditHAlign();
	

	if (align == "center") fHAlign = "center";
	else if (align == "right") fHAlign = "right";
	else if (align == "left") fHAlign = "left";
	if (words) words->accept(*this);
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SPageLayout& elt ) { debug
#ifdef KHDEBUG
	cout << "PageLayout" << endl;
#endif				
	
    long width = elt->getWidth();
    long height = elt->getHeight();
    long lm = elt->getLeftMargin();
    long rm = elt->getRightMargin();
    long tm = elt->getTopMargin();
    long bm = elt->getBottomMargin();
	
	Sguidoelement tag = new guidotag("pageFormat");
	if (width != TPageLayout::undefined) {
		stringstream s;
		s << "w=\"" << convertTenthsToPT(width) << "pt\"";
		tag->add (new guidoparam(s.str(), false));
	}
	if (height != TPageLayout::undefined) {
		stringstream s;
		s << "h=\"" << convertTenthsToPT(height) << "pt\"";
		tag->add (new guidoparam(s.str(), false));
	}
	if (lm != TPageLayout::undefined) {
		stringstream s;
		s << "lm=\"" << convertTenthsToPT(lm) << "pt\"";
		tag->add (new guidoparam(s.str(), false));
	}
	if (tm != TPageLayout::undefined) {
		stringstream s;
		s << "tm=\"" << convertTenthsToPT(tm) << "pt\"";
		tag->add (new guidoparam(s.str(), false));
	}
	if (rm != TPageLayout::undefined) {
		stringstream s;
		s << "rm=\"" << convertTenthsToPT(rm) << "pt\"";
		tag->add (new guidoparam(s.str(), false));
	}
	if (bm != TPageLayout::undefined) {
		stringstream s;
		s << "bm=\"" << convertTenthsToPT(bm) << "pt\"";
		tag->add (new guidoparam(s.str(), false));
	}
	add(tag);	
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SStaffLayout& elt ) { debug
#ifdef KHDEBUG
	cout << "StaffLayout" << endl;
#endif				
	long std = elt->getStaffDistance();
	int num =  elt->getStaffNum();
	if (fInPrint) {
		Sguidoelement tag = new guidotag("staffLayout");
		if (std != TSystemLayout::undefined) {
			stringstream s;
			if (num != TSystemLayout::undefined) 
				s << "number=\"" << num << "\", staffDist=\"" << convertTenthsToPT(std) << "pt\"";
			else 
				s << "staffDist=\"" << convertTenthsToPT(std) << "pt\"";
			tag->add (new guidoparam(s.str(), false));
		}
//		fInPrint = false;
		add(tag);
	}
	else {
		Sguidoelement tag = new guidotag("defaultStaffLayout");
		if (std != TSystemLayout::undefined) {
			stringstream s;
			if (num != TSystemLayout::undefined) 
				s << "number=\"" << num << "\", staffDist=\"" << convertTenthsToPT(std) << "pt\"";
			else 
				s << "staffDist=\"" << convertTenthsToPT(std) << "pt\"";
			tag->add (new guidoparam(s.str(), false));
		}
		add(tag);
	}	
}

//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SSystemLayout& elt ) { debug
#ifdef KHDEBUG
	cout << "SystemLayout" << endl;
#endif				
	
	long lm, rm, sd, tsd;
	lm = rm = sd = tsd = TSystemLayout::undefined;
	lm = elt->getLeftMargin();
	rm = elt->getRightMargin();
	sd = elt->getSystemDistance();
	tsd = elt->getTopSystemDistance();
	if (fInPrint) {		
		Sguidoelement tag = new guidotag("systemMargins");
		if (lm != TSystemLayout::undefined) {
			stringstream s;
			s << "lm=\"" << convertTenthsToPT(lm) << "pt\"";
			tag->add (new guidoparam(s.str(), false));
		}
		if (rm != TSystemLayout::undefined) {
			stringstream s;
			s << "rm=\"" << convertTenthsToPT(rm) << "pt\"";
			tag->add (new guidoparam(s.str(), false));
		}
		if (sd != TSystemLayout::undefined) {
			stringstream s;
			s << "sysDist=\"" << convertTenthsToPT(sd) << "pt\"";
			tag->add (new guidoparam(s.str(), false));
		}
		if (tsd != TSystemLayout::undefined) {
			stringstream s;
			s << "sysDist=\"" << convertTenthsToPT(tsd) << "pt\"";
			tag->add (new guidoparam(s.str(), false));
		}
		add(tag);
//		fInPrint = false;
	}
	else {
		Sguidoelement tag = new guidotag("defaultSystemMargins");
		if (lm != TSystemLayout::undefined) {
			stringstream s;
			s << "lm=\"" << convertTenthsToPT(lm) << "pt\"";
			tag->add (new guidoparam(s.str(), false));
		}
		if (rm != TSystemLayout::undefined) {
			stringstream s;
			s << "rm=\"" << convertTenthsToPT(rm) << "pt\"";
			tag->add (new guidoparam(s.str(), false));
		}
		if (sd != TSystemLayout::undefined) {
			stringstream s;
			s << "sysDist=\"" << convertTenthsToPT(sd) << "pt\"";
			tag->add (new guidoparam(s.str(), false));
		}
		if (tsd != TSystemLayout::undefined) {
			stringstream s;
			s << "topSysDist=\"" << convertTenthsToPT(tsd) << "pt\"";
			tag->add (new guidoparam(s.str(), false));
		}
		add(tag);
	}
}
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SPrint& elt ) { debug
#ifdef KHDEBUG
	cout << "Print" << endl;
#endif				
	long staffSpacing = TPrint::undefined;
	int pageNum;
	bool newSystem = false;
	bool newPage = false;
	if (elt->getStaffSpacing() != TPrint::undefined) {
		staffSpacing = elt->getStaffSpacing();
	}
	if (elt->getPageNumber() != 0) {
		pageNum = elt->getPageNumber();
	}
	if (elt->getNewPage() != YesNo::undefined) {
		newPage = elt->getNewPage();
		if (newPage == YesNo::yes) {
			Sguidoelement tag = new guidotag("newPage");
			add (tag);
			tag = new guidotag("newSystem");
			add (tag);
		}
	}
	if (elt->getNewSystem() != YesNo::undefined) {
		newSystem = elt->getNewSystem();
		if (newSystem == YesNo::yes) {
			Sguidoelement tag = new guidotag("newSystem");
			add (tag);			
		}
	}
	if (elt->getPageLayout()) {
		SPageLayout pl = elt->getPageLayout();
		fInPrint = true;
		if (pl) pl->accept(*this);
		fInPrint = false;
	}	
	if (elt->getSystemLayout()) {
		SSystemLayout sl = elt->getSystemLayout();
		fInPrint = true;
		if (sl) sl->accept(*this);
		fInPrint = false;
	}
	if (elt->getStaffLayout()) {
		SStaffLayout sl = elt->getStaffLayout();
		fInPrint = true;
		if (sl) sl->accept(*this);
		fInPrint = false;
	}	
}
//________________________________________________________________________
//________________________________________________________________________
void TXML2GuidoVisitor::visite ( SStaffDetails& elt ) { debug
#ifdef KHDEBUG
	cout << "SStaffDetails" << endl;
#endif		
	Sguidoelement tag;
	long num = elt->getNumber();
	YesNo::type shouldPrint = elt->getPrintObject();
	long staffLines = elt->getLines();
	if (staffLines != TStaffDetails::undefined) {
	}
	if (num < 1) num = 1;
	if (shouldPrint == YesNo::yes) {
		tag = new guidotag("staffOn");
		tag->add(new guidoparam(num, false));				
		add(tag);
	}
	else if (shouldPrint == YesNo::no) {
		tag = new guidotag("staffOff");
		tag->add(new guidoparam(num, false));				
		add(tag);
	}
}
