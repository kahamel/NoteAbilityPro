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

#ifndef __guidochecker__
#define __guidochecker__

#include "guido.h"
#include "guidovisitor.h"

#include <map>

struct SguidoelementCompare
{
  bool operator()(const Sguidoelement e1, const Sguidoelement e2) const
			{ return (guidoelement*)e1 < (guidoelement*)e2; }
};

/*!
	\brief guidochecker is intended to ensure a correct ordering a part tags
	
	guidochecker is intended to ensure a correct ordering of the clef, meter
	key and repeatbegin tags at the beginning of a staff.
	It enforces the the visited guidoelements to the following order:
	 - \clef 
	 - \key
	 - \meter
	 - \repeatBegin
	The visitor stops checking at the first note or chord of a part.
*/
class guidochecker : public guidovisitor {

    public:
				 guidochecker();
		virtual ~guidochecker() {}

		virtual void visite ( Sguidoelement& elt );
		virtual void visite ( Sguidonote& elt );
		virtual void visite ( Sguidoseq& elt );
		virtual void visite ( Sguidochord& elt );
		virtual void visite ( Sguidotag& elt );
		virtual void visite ( Sguidoparam& elt );

    private:
		void reset() { fFoundNote=false; fScanIndex=0; fActualPosition.clear(); fExpectedPosition.clear(); }

		enum { kClef=1, kKey, kMeter, kRepeat };
		bool	fFoundNote;
		int		fScanIndex;
		std::map<Sguidoelement,int,SguidoelementCompare>	fActualPosition;
		std::map<int,Sguidoelement>	fExpectedPosition;
};

#endif

