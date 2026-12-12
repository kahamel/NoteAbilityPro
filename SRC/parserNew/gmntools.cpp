/*
	GUIDO Library
	Copyright (C) 2002  Holger Hoos, Juergen Kilian, Kai Renz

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

*/

#include <cstdlib>
#include <cstring>

#include "gmntools.h"

const double kGuidoDpi = 72.27;

/* conversion between units (advanced guido) */
/* note: hs and rl are relative units dependent on
         the context; consequently, they cannot be converted
         using this function - see Advanced GUIDO Spec */
T_REAL gd_convertUnits(T_REAL fromValue,
                       CONST_T_STRING fromUnit, CONST_T_STRING toUnit) {

  /* conversion required? */
  if(strcmp(fromUnit,toUnit)==0)
    return(fromValue);

  /* normalise to mm ('cause we are metric!) */
  if(strcmp(fromUnit,"cm")==0)
    fromValue *= 10.0;
  else if(strcmp(fromUnit,"m")==0)
    fromValue *= 1000.0;
  else if(strcmp(fromUnit,"in")==0)
    fromValue *= 25.4;
  else if(strcmp(fromUnit,"pt")==0)
    fromValue *= 25.4 / kGuidoDpi;
  else if(strcmp(fromUnit,"pc")==0)
    fromValue *= 25.4 / kGuidoDpi * 12.0;

  /* convert from mm to toUnit */
  if(strcmp(toUnit,"mm")==0)
    return(fromValue);
  if(strcmp(toUnit,"cm")==0)
    return(fromValue / 10.0);
  else if(strcmp(toUnit,"m")==0)
    return(fromValue / 1000.0);
  else if(strcmp(toUnit,"in")==0)
    return(fromValue / 25.4);
  else if(strcmp(toUnit,"pt")==0)
    return(fromValue / 25.4 * kGuidoDpi);
  else if(strcmp(toUnit,"pc")==0)
    return(fromValue / 25.4 * kGuidoDpi /12.0);
  else
    return(REAL_INVALID);
  }



/* test code - for testing purposes only */
/*

#include<stdio.h>

int main() {
  printf("%lf %lf \n", 1.23, gd_convertUnits(1.23, "m", "mm"));
  return(0);
  }

*/

