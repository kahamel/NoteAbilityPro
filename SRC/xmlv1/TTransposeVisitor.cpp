/*

  Copyright (C) 2007  Grame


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

    Grame Research Laboratory, 9, rue du Garet 69001 Lyon - France
    research@grame.fr

*/

#include "TTransposeVisitor.h"
#include "LibMusicXML.h"

#include <iostream>

#include "XMLExterns.h"


using namespace std;

namespace MusicXML 
{

#if 0
# define trace(a)	cerr << a << endl
#else
# define trace(a)
#endif

//________________________________________________________________________
// check if a measure has an attribute element before the first note element
// and computes the possible transpose element corresponding key
class TMeasureAttributesVisitor : public TRoutedVisitor {
    public:
		bool fHasAttribute;
		bool fNote;
		int	 fTransposeKey;

		TMeasureAttributesVisitor() : fHasAttribute(false), fNote(false), fTransposeKey(0) {}
		virtual ~TMeasureAttributesVisitor() {}

		void visite ( SAttributes& elt )	{ if (!fNote) fHasAttribute = true; check(elt->transpose()); } 
		void check ( STranspose& elt );
		void visite ( SNote& elt )			{ fNote = true; }
};

void TMeasureAttributesVisitor::check ( STranspose& elt )
{
	if (elt) {
		Chromatic chrom = (Chromatic)elt->getChromatic();
		if (chrom)
			fTransposeKey = TTransposeVisitor::getKey (chrom < 0 ? -chrom : 12 - chrom);
	}
}

//________________________________________________________________________
TTransposeVisitor::TTransposeVisitor (int steps, bool generateTransposeElement)
	: fGenerateTransposeElement(generateTransposeElement)
{
	fChromaticSteps = steps;
	fCurrentSteps = getOctaveStep(fChromaticSteps);
	fOctaveChange = fCurrentOctaveChange = getOctave(fChromaticSteps);

	fKeySign = fCurrentKeySign = getKey(fChromaticSteps);
	fTransposeKey = 0;
	fDiatonicSteps = fCurrentDiatonics = getDiatonics(fCurrentSteps, fKeySign);
	
	fMeasureNum = 0;
	fTransposeVisited = 0;
}

TTransposeVisitor::~TTransposeVisitor() {}

//________________________________________________________________________
int TTransposeVisitor::incPitch ( Diatonic& pitch, int& octave ) 
{
	pitch++;
	if (pitch == TPitch::F)
		return 1;
	if (pitch > TPitch::B) {
		pitch = TPitch::C;
		octave++;
		return 1;
	}
	return 2;
}

//________________________________________________________________________
int TTransposeVisitor::decPitch ( Diatonic& pitch, int& octave ) 
{
	pitch--;
	if (pitch == TPitch::E)
		return -1;
	if (pitch < TPitch::C) {
		pitch = TPitch::B;
		octave--;
		return -1;
	}
	return -2;
}

//________________________________________________________________________
int TTransposeVisitor::transposePitch ( Diatonic& pitch, float& alter, int& octave, Chromatic steps ) 
{
	alter += steps;
	int diat = 0;
	while (alter >= 2) {
		alter -= incPitch(pitch, octave);
		diat++;
	}
	while (alter <= -2) {
		alter -= decPitch(pitch, octave);
		diat--;
	}

	if (alter >= 1) {
		if (pitch==TPitch::E) {
			alter -= 1;
			pitch = TPitch::F;
			diat++;
		}
		else if (pitch==TPitch::B) {
			alter -= 1;
			pitch = TPitch::C;
			octave++;
			diat++;
		}
	}
	else if (alter <= -1) {
		if (pitch==TPitch::C) {
			alter += 1;
			pitch = TPitch::B;
			octave--;
			diat--;
		}
		else if (pitch==TPitch::F) {
			alter += 1;
			pitch = TPitch::E;
			diat--;
		}
	}
	return diat;
}

//________________________________________________________________________
void TTransposeVisitor::changePitch ( SPitch& elt ) 
{
	int step = elt->getStep();
	float alter = elt->getAlter();
	int oct = elt->getOctave() + fCurrentOctaveChange;
	int diat = transposePitch(step, alter, oct, fCurrentSteps);

	diat -= fCurrentDiatonics;
	while (diat > 0) {
		alter -= decPitch (step, oct);
		diat--;
	}
	while (diat < 0) {
		alter -= incPitch (step, oct);
		diat++;
	}

	elt->setStep (step);
	elt->setOctave (oct);
	elt->setAlter (alter);
}

//________________________________________________________________________
int TTransposeVisitor::getAccidental ( Diatonic pitch, int key ) 
{
	int curpitch = TPitch::F;
	while (key > 0) {
		if (pitch == curpitch)
			return 1;
		curpitch += 4;	// add a fifth
		if (curpitch > TPitch::diatonicSteps)
			curpitch -= TPitch::diatonicSteps;
		key--;
	}
	curpitch = TPitch::B;
	while (key < 0) {
		if (pitch == curpitch)
			return -1;
		curpitch += 3;	// add a fourth
		if (curpitch > TPitch::diatonicSteps)
			curpitch -= TPitch::diatonicSteps;		
		key++;
	}
	return 0;
}

//________________________________________________________________________
void TTransposeVisitor::setAccident ( SAccidental& accident, float alter ) 
{
	if (alter >= 2)
		accident->setAccident (TAccidental::double_sharp);
	else if (alter >= 1) 
		accident->setAccident (TAccidental::sharp);
	else if (alter == 0) 
		accident->setAccident (TAccidental::natural);
	else if (alter <= -1) 
		accident->setAccident (TAccidental::flat);
	else if (alter <= -2) 
		accident->setAccident (TAccidental::flat_flat);
	else fprintf(stderr, "ACCIDENTAL VALUE IS %f", alter);
}

//________________________________________________________________________
void TTransposeVisitor::setTranspose ( STranspose& dst )
{
	fCurrentSteps += dst->getChromatic();
	fCurrentOctaveChange += getOctave(fCurrentSteps);
	fCurrentSteps = getOctaveStep(fCurrentSteps);

	if ( dst->getOctaveChge() != TTranspose::undefined)
		fCurrentOctaveChange += dst->getOctaveChge();

	int diatonics = (int)dst->getDiatonic();
	// this is intended only for scores where diatonic interval is incorrect or not specified
	if ((diatonics == TTranspose::undefined) || !diatonics) {
		int steps = (int)dst->getChromatic();
		if ((steps >1) || (steps < -1)) {
			int key = getKey (steps);				// recompute the theoritical key
			diatonics = getDiatonics(steps, key);	// recompute a correct diatonic interval
		}
		else diatonics = 0;
	}	
	fCurrentDiatonics += diatonics;

	if (fCurrentDiatonics >= 7)
		fCurrentDiatonics -= 7;
	else if (fCurrentDiatonics <= -7)
		fCurrentDiatonics += 7;
		
     dst->setDiatonic( 0 - fDiatonicSteps );
     dst->setChromatic( 0 - getOctaveStep(fChromaticSteps) );
     dst->setOctaveChge( 0 - getOctave(fChromaticSteps) );
}

//________________________________________________________________________
Diatonic TTransposeVisitor::getDiatonics ( Chromatic steps, int key ) {
	Diatonic diatonicSteps = steps/2;
	if (key < 0)					diatonicSteps += 1;		// correction for flat key sign
	else if (steps > 6)				diatonicSteps += 1;		// correction for the E-F semi-tone
	if ((steps < -6) && (key < 0))	diatonicSteps -= 2;
	else if (steps < 0)				diatonicSteps -= 1;
	return diatonicSteps;
}

//________________________________________________________________________
int TTransposeVisitor::getKey (  Chromatic steps ) {
	// the method looks for the key signature corresponding to a chromatic degree
	// the key signature is the simplest between flats and sharps alternatives
	// sharps are positive values and flats are negative
	steps = getOctaveStep(steps);		// first converts into a value modulo 12
	if (steps < 0) steps = 12 + steps;	// works only on positive values

	int sharps = 0;
	int curstep = 0;
	while (curstep != steps) {
		curstep += 7;		 	// add a fifth
		curstep %= 12;			// modulus an octavia
		sharps++;
	}
	return (sharps >= 6 ? sharps - 12 : sharps);	// simplest key is chosen here
}

//________________________________________________________________________
// The visit methods
//________________________________________________________________________
void TTransposeVisitor::visiteEnter ( SNote& elt ) {
trace ("SNote");
	if (!elt->isPitched()) return;
	SPitch pitch = elt->pitch();
	changePitch (pitch);
	SGraphNote gn = elt->graphics();
	if (gn) {
		SAccidental accident = gn->accidental();
		float alter = pitch->getAlter();
		if (alter) {
			if (!accident) accident = new TAccidental();
			if (accident) {
				setAccident (accident, alter);
				gn->accidental() = accident;
			}
		}
		else {
			int keyalter = getAccidental (pitch->getStep(), fCurrentKeySign);
			if (!keyalter ) {
				if (accident) gn->accidental() = 0;
			}
			else {
				if (!accident) accident = new TAccidental();
				if (accident) {
					setAccident (accident, 0);
					gn->accidental() = accident;
				}
			} 
		}
	}
//	fCurrentNote = elt;
}

//________________________________________________________________________
void TTransposeVisitor::visiteEnter ( SWavyLine& elt ) { SOrnament orn = elt; visiteEnter (orn); }
void TTransposeVisitor::visiteEnter ( SMordentOrnament& elt ) { SOrnament orn = elt; visiteEnter (orn); }
void TTransposeVisitor::visiteEnter ( STrillOrnament& elt ) { SOrnament orn = elt; visiteEnter (orn); }
void TTransposeVisitor::visiteEnter ( SOtherOrnament& elt ) { SOrnament orn = elt; visiteEnter (orn); }

//________________________________________________________________________
void TTransposeVisitor::visiteEnter ( SOrnament& elt ) {
trace ("SOrnament");
}

//________________________________________________________________________
void TTransposeVisitor::visiteEnter ( SKey& elt ) 
{
trace ("SKey");
	long cancel = elt->getCancel();
	if (cancel) {
		cancel += fCurrentKeySign;
		elt->setCancel(cancel);
	}
	
	int keyAdj = fGenerateTransposeElement ? fTransposeKey : 0;
	int keySign =  (int)elt->getFifths() + fKeySign - keyAdj;
	int diat = 0;
	
	if (keySign >= 6) {
		keySign -= 12;
		diat++;
	}
	else if (keySign < -6) {
		keySign += 12;
		diat--;
	}
	elt->setFifths(keySign);

	if (keySign != fCurrentKeySign) {
cerr << "key sign - change from " << fCurrentKeySign << " -> " << keySign << endl;
		fCurrentKeySign = keySign;
		fCurrentDiatonics += diat;
	}
}

//________________________________________________________________________
void TTransposeVisitor::visiteEnter ( SPWMeasure& elt ) {
trace ("SPWMeasure");
	if (!fMeasureNum) {
		TMeasureAttributesVisitor v;
		elt->accept(v);
		fTransposeKey = v.fTransposeKey;
		if (!v.fHasAttribute && fGenerateTransposeElement) {
			SAttributes attributes = new TAttributes();
			elt->add (attributes);
		}
	}
	fMeasureNum++;
}

//________________________________________________________________________
void TTransposeVisitor::visiteEnter ( SPWPart& elt ) {
trace ("SPart");
	fMeasureNum = 0;
	fTransposeVisited = 0;
	fTransposeKey = 0;
	fCurrentKeySign = fKeySign;
	fCurrentSteps = getOctaveStep(fChromaticSteps);
	fCurrentDiatonics = fDiatonicSteps;
	fCurrentOctaveChange = fOctaveChange;
}

//________________________________________________________________________
void TTransposeVisitor::visiteEnter ( STranspose& elt ) {
trace ("STranspose");
	fTransposeVisited++;
	if (fGenerateTransposeElement) {
		setTranspose (elt);
	}
}

//________________________________________________________________________
void TTransposeVisitor::visiteLeave ( SAttributes& elt ) {
trace ("SAttributes");
	if (!fTransposeVisited && fGenerateTransposeElement && fChromaticSteps) {
		STranspose trsp = new TTranspose();
		if (trsp) {
			setTranspose (trsp);
			elt->transpose() = trsp;
		}
	}
}

}
