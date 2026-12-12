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

#ifndef __TXML2GuidoVisitor__
#define __TXML2GuidoVisitor__

#include "exports.h"
#include "TNotation.h"
#include "TScorePartwise.h"
#include "TScoreVisitor.h"
#include "TScanVisitor.h"
#include "TRational.h"
#include "guido.h"
#include "TSystemLayout.h"

#include <stack>

using namespace std;
using namespace MusicXML;

/*!
\ingroup visitors guido
@{
*/

/*!
\brief A score visitor to produce a generic Guido representation.
 */
#define NUM_BRACKETS 4

typedef struct _KHBracket {
	 int type;
	 int lineStart;
	 int lineEnd;
	 int lineType;
	 int offsetStart;
	 int offsetEnd;
 } KHBracket;

#define MAX_BRACES 40
#define INIT_STAFF -1
#define INIT_GROUP -1
#define NO_DEPTH -1
#define MAX_XML_MEASURES 4096

typedef struct _BraceStruct {
	int depth;
	int braceType;
	int startStaff;
	int endStaff;
	bool groupBarline;
} BraceStruct;


class VEXP TXML2GuidoVisitor : public TScoreVisitor {


    public:
		TXML2GuidoVisitor(bool comments=true, bool checkStem=true, bool bar=false);
		virtual ~TXML2GuidoVisitor();

// KAH
		void visite ( SLyric& elt );
// KAH
		
		void visite ( SAccidental& elt );
		void visite ( SArticulationElement& elt );
		void visite ( SArticulations& elt );
		void visite ( SAttributes& elt );
		void visite ( SBackup& elt );
		void visite ( SBarline& elt );
		void visite ( SBeam& elt );
		void visite ( SBracket& elt );
		void visite ( SChord& elt );
		void visite ( SClef& elt );
		void visite ( SCoda& elt );
		void visite ( SCreator& elt );
		void visite ( SDirection& elt );
		void visite ( SDirectionType& elt );
		void visite ( SDirective& elt );
		void visite ( SDynamic& elt );
		void visite ( SEncoding& elt );
		void visite ( SEnding& elt );
		void visite ( SFermata& elt );
		void visite ( SForward& elt );
		void visite ( SGraceNote& elt );
		void visite ( SGraphNote& elt );
		void visite ( SIdentification& elt );
		void visite ( SKey& elt );
		void visite ( SMetronome& elt );
		void visite ( SMidiInstrument& elt );
		void visite ( SNotation& elt );
		void visite ( SNote& elt );
		void visite ( SNoteHead& elt );
		void visite ( SOctaveShift& elt );
		void visite ( SPWMeasure& elt );
		void visite ( SPWPart& elt );
		void visite ( SPartGroup& elt );
		void visite ( SPartList& elt );
		void visite ( SPitch& elt );
		void visite ( SRepeat& elt );
		void visite ( SRest& elt );
		void visite ( SScoreInstrument& elt );
		void visite ( SScorePart& elt );
		void visite ( SScorePartwise& elt );
		void visite ( SSegno& elt );
		void visite ( SSlur& elt );
		void visite ( SSound& elt );
		void visite ( SStrongAccent& elt );
		void visite ( STie& elt );
		void visite ( STimeModification& elt );
		void visite ( STimeSign& elt );
		void visite ( STranspose& elt );
		void visite ( STuplet& elt );
		void visite ( STupletDesc& elt );
		void visite ( SUnpitched& elt );
		void visite ( SWavyLine& elt );
		void visite ( SWedge& elt );
		void visite ( SWords& elt );
		void visite ( SCredit& elt );
		void visite ( SCreditWords& elt );
		void visite ( SPageWords& elt );
		void visite ( SPageLayout& elt );
		void visite ( SSystemLayout& elt );
		void visite ( SPrint& elt );
		void visite ( SStaffLayout& elt );
		void visite ( SOrnaments& elt );
		void visite ( SOrnament& elt );
		void visite ( SMordentOrnament& elt );
		void visite ( STrillOrnament& elt );
		void visite ( SOtherOrnament& elt );
		void visite ( STremolo& elt );
		void visite ( STechnical& elt );
		void visite ( STechnicals& elt );
	 	void visite ( SOtherArticulation& elt );
		void visite ( SArpeggiate& elt );
		void visite ( SRehearsal& elt );
		void visite ( SSlide& elt );
		void visite ( SGlissando& elt );
		void visite ( SAccidentalMark& elt );
		void visite ( SHarmonic& elt );
		void visite ( SStaffDetails& elt );
	
		Sguidoelement& current ()			{ return fStack.top(); }

	protected:
		void add (Sguidoelement& elt)		{ fStack.top()->add(elt); }
		void push (Sguidoelement& elt)		{ add(elt); fStack.push(elt); }
		void pop ()							{ fStack.pop(); }
		long	fCurrentVoice;
		long	fCurrentDivision;
		
		bool	fMeasureEmpty;

	private:
		enum { kFirst, kMiddle, kLast };
		void startmeasure ();
		void measurend (SPWMeasure meas, int position, SPWMeasure next);
		bool checkgrace (const SNote& note);
		bool checkcue 	(const SNote& note);
		void checkstem 	(const SNote& note);
		void checkstaff (long staff);
		void guidonoteKH (const SNote& note);

		void partheader ( SScoreHeader& elt );
        void guidoheader(SScoreHeader& elt);
        void guidotime(STimeSign& elt);
        const string guidobarstyle(int style) const;

		void addInstr (string instr);
		void addAbbrev (string instr);
		long convertTenthsToHSX (long pos);
		long convertTenthsToHSY (long pos);
		long convertTenthsToPT (long pos);
		void addPosition(Sguidoelement tag, TPosition &elt);
		void buildBraceStructure(int type, int addStaves, int symbol, bool groupBL, int num);
		void initBraceStructure();
		void parseBraceStructure();
		void braceFormat(BraceStruct *bs, int level);
		string checkString(string inString);
		void writeStartTie (const SNote& note);
		void writeStopTie (const SNote& note);
		void checkVoiceEnding ();		
		// the guido elements stack
		stack<Sguidoelement>	fStack;
		// the root element: may be used to search for linked elements
		SScorePartwise		fScore;
		// header is inserted at the beginning of the first sequence and not at its regular place
		bool	fHeaderPending;
		// this is for wedge element with stop attribute handling
		bool	fCrescPending;
		// this is used to scan a part as it may contain several staves and / or voices
		TScanVisitor fScan;
		// a visitor used to scan the slurs and rewrite guido nested slurs (unnested in MusicXML)
		class SlursVisitor: public TRoutedVisitor {
			public:				
				int flag; int num;
				void visite ( SSlur& elt )	{ num++; flag |= elt->getType(); }
		} fSlurs;

        enum location { before, after };
        location fNotePass;
		long	fStaffPass;
		long	fStaffNum;
		long	fMeasNum;
		long	fCurrentStaff;
		int		fStemDirection;
		
		long	fPendingPops;
		TRational fCurTimeSign;
        
        SPartSummary fCurrentPart;

		bool	fInGrace;
		bool	fInChord;
		bool	fInCue;
		bool	fInRepeat;
		bool	fInTieSlur;
		bool	fBeamOpened;
		int		fBeamNumber;
		
		bool	fComments;
		bool	fCheckStem;
		bool	fGenerateBars;
		bool	fInhibitNextBar;
		bool	fInPrint;
		bool	fAlterStarted;
		
		int		fActiveTuplet;
		bool	fTupletBracket;
		int		fTupletPosition;
		int		fTupletShowNumber;
		int 	fTupletTuplet;
		int 	fTupletInTime;
		bool	fTupletOpen;
		int		fActiveTuplet2;
		bool	fTupletBracket2;
		int		fTupletPosition2;
		int		fTupletShowNumber2;
		int 	fTupletTuplet2;
		int 	fTupletInTime2;
		bool	fTupletOpen2;
		int		fActiveTuplet3;
		bool	fTupletBracket3;
		int		fTupletPosition3;
		int		fTupletShowNumber3;
		int 	fTupletTuplet3;
		int 	fTupletInTime3;
		bool	fTupletOpen3;
		int		fActiveTuplet4;
		bool	fTupletBracket4;
		int		fTupletPosition4;
		int		fTupletShowNumber4;
		int 	fTupletTuplet4;
		int 	fTupletInTime4;
		bool	fTupletOpen4;
		int 	fInTie;
		long	fPageText;
		string  fHAlign;
		bool	fInTrill;
		bool	fInTremolo;
		bool 	fHasNoteFormat;
		long 	fLastHead;
		bool	fChordArtic;
		bool	fChordSymbol;
		KHBracket fBrackets[NUM_BRACKETS];
		long 	fDirectionOffset;
		int		fClefBaseline;
		bool	fIsRepeatEnd;
		bool	fWaitCloseTie;
		bool	fInBracket;
		long	fTieCounter;
		long firstMeasureNum;
		long firstMeasureDenom; 
		TRational scoreDuration;
		TRational measureRational;
		long	measureAccum;
		TRational tsArray[MAX_XML_MEASURES];
		bool fFirstNoteOfChord;
		long	fMasterVoiceCounter;
		TRational fIntegrityCounter;
		float	integrityArray[MAX_XML_MEASURES];
	
};

#endif
