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

  Grame Research Laboratory, 9 rue du Garet, 69001 Lyon - France
  research@grame.fr

*/

#include "GuidoChecker.h"

#include <iostream>
using namespace std;
#define debug(msg,elt)		// cout << "guidochecker: " << msg << " - " << elt->getName() << endl

guidochecker::guidochecker()
{ 
	reset(); 
}

void guidochecker::visite ( Sguidoelement& elt ) 
{
	debug("Sguidoelement", elt);
}

void guidochecker::visite ( Sguidonote& elt ) 
{
	debug("Sguidonote", elt);
	fFoundNote = true;
}

void guidochecker::visite ( Sguidoseq& elt ) 
{
	debug("Sguidoseq", elt);
	reset();
	vector<Sguidoelement>& elts = elt->elements();
	vector<Sguidoelement>::iterator it;
 	// first step: collects information about possible tags to be reordered
	for (it= elts.begin(); (it!=elts.end()) && !fFoundNote; it++) {
		(*it)->accept(*this);
	}

 	// next enforce found tags to be reordered
	for (it= elts.begin(); (it!=elts.end()) ; it++) {
		int pos = fActualPosition[*it];
		if (pos) {
			for (int i= kClef; i<= kRepeat; i++) {
				if (fExpectedPosition[i]) {
					it = elts.insert(it, fExpectedPosition[i]);
					it++;
				}
			}
			break;
		}
	}
	
	// and finally delete elements at previous positions
	for (; (it!=elts.end());) {
		if (fActualPosition[*it])
			it = elts.erase(it);
		else it++;
	}
}

void guidochecker::visite ( Sguidochord& elt ) 
{
	debug("Sguidochord", elt);
	fFoundNote = true;
	const vector<Sguidoelement>& elts = elt->elements();
	vector<Sguidoelement>::const_iterator it;
	for (it= elts.begin(); it!=elts.end(); it++) {
		(*it)->accept(*this);
	}
}

void guidochecker::visite ( Sguidotag& elt ) 
{
	debug("Sguidotag", elt);
	if (elt->getName() == "\\repeatBegin") {
		if (!fExpectedPosition[kRepeat]) fExpectedPosition[kRepeat] = elt;
		if (!fActualPosition[elt]) fActualPosition[elt] = ++fScanIndex;
	}
	else if (elt->getName() == "\\meter") {
		if (!fExpectedPosition[kMeter]) fExpectedPosition[kMeter] = elt;
		if (!fActualPosition[elt]) fActualPosition[elt] = ++fScanIndex;
	}
	else if (elt->getName() == "\\clef") {
		if (!fExpectedPosition[kClef]) fExpectedPosition[kClef] = elt;
		if (!fActualPosition[elt]) fActualPosition[elt] = ++fScanIndex;
	}
	else if (elt->getName() == "\\key") {
		if (!fExpectedPosition[kKey]) fExpectedPosition[kKey] = elt;
		if (!fActualPosition[elt]) fActualPosition[elt] = ++fScanIndex;
	}

}

void guidochecker::visite ( Sguidoparam& elt ) 
{
}
