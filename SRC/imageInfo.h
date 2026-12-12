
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

#import "RoutineCodes.h"

static char *const imageType[TOTAL_NA_IMAGES] = {
    "Nothing", "Five Line Staff", "Time Signature", "Key Signature", "Beam",
    "Brace", "Brace", "Barline", "Thin Brace", "Piano Brace",
    "Treble Clef", "Bass Clef", "Alto Clef", "Tenor Clef", "Soprano Clef",
    "Tenor Clef","Bass Octavo Clef", "Percussion Clef", "Barline", "Barline",
    "Barline", "Barline", "Barline", "Barline", "Double Barline",
    "Barline", "Repeat Start", "Repeat End","No Barline", "Repeat Both",
    "Tuplet", "Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "ffff", "fff","ff", "f", "mf",
    "mp", "p","pp", "ppp", "pppp",
    
	"fp", "sfz","sf", "sffz", "fz",
    "sfp", "fpp","fppp", "ffp", "ffpp",
    "ffppp", "fffp","fffpp", "fffppp", "D Whole Note",
    "Whole Note", "Half Note","Quarter Note", "Eighth Note", "Sixteenth Note",
    "32nd Note", "64th Note","128th Note", "Chord", "Nothing",
    "Nothing", "Nothing","Nothing", "Nothing", "Nothing",
    "D Whole Rest", "Whole Rest", "Half Rest","Quarter Rest", "Eighth Rest",
    "Sixteenth Rest","32nd Rest", "64th Rest","128th Rest", "Four Beat Rest",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Header Text",
	
    "Lyrics","Text","Measure Text","Max Text","Nothing",
    "Time Signature","Key Signature", "Nothing", "Nothing", "Nothing",
    "Treble Clef","Bass Clef","Alto Clef", "Tenor Clef","Soprano Clef",
    "Tenor Clef","Bass Octave Clef","Percussion Clef", "Cut Time","Common Time",
    "Accent", "Dot","Tenuto", "Hat Accent", "Staccatissimo",
    "Tenuto-Dot", "Accent-Dot","Accent-Tenuto", "Horn Closed", "Horn Open",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Line","Oval","Rectangle","Arpeggio","Nothing",
    "Crescendo","Trill","Measure Rest","Octava","Octava basso",
   
	"Slur","Moveable Beam","Moveable Tuplet","Curve","System Divider",
    "Piano Brace End","Straight Brace End","Measure Rest","Nothing","Nothing",
    "Smart Slur","Extended Slur","Nothing","Nothing","D Whole Gracenote ",
    "Whole Gracenote", "Half Gracenote","Quarter Gracenote", "Eighth Gracenote", "Sixteenth Gracenote",
    "32nd Gracenote", "64th Gracenote","128th Gracenote", "Gracenote Chord", "Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
   
	"Signa","Coda","Comma","Staccato","Fermata Above",
    "Fermata Below","Repeat Measure","Nothing","Nothing","Nothing",
    "Turn","Mordent","Reverse Mordent","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Up Bow","Down Bow","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Pedal","Pedal Off","Simple Trill","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Accent","Dot","Tenuto","Hat Accent","Hat Accent Down",
    "Staccatissimo","Staccatissimo Down","Tenuto-Dot","Dot-Tenuto","Accent-Dot",
    
	"Dot-Accent","Accent-Tenuto","Tenuto-Accent","Horn Closed","Horn Open",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "One Line Staff","Two Line Staff","Three Line Staff","Four Line Staff","Six Line Staff",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Imported Graphic","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Lute Character","Nothing","Nothing","Nothing","Nothing",
    "Patch Change","Nothing","Nothing","Nothing","Nothing",
    "LV above","LV Below","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
   
	"Barline","Dotted Barline","Barline Brace","Double Barline","Thin Double Barline",
    "Repeat Start","Repeat End","Repeat Both","No Barline","Moveable Accidental",
    "Whole Grace Rest","Half Grace Rest","Quarter Grace Rest","Eighth Grace Rest","Sixteenth Grace Rest",
    "32nd Grace Rest","64th Grace Rest","128th Grace Rest","Nothing","Nothing",
    "Treble 15va Clef","Bass 15vb Clef","French Treble Clef","C Baritone Clef","C Alto Clef",
    "C Soprano Clef","F Baritone Clef","F Basso Clef","Perc 2 Clef","Bass 8va Clef",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "No Brace","Nothing","Nothing","Nothing","Nothing",
	"Nothing","Nothing","Nothing","Nothing","Nothing",

	"Nothing","Nothing","Nothing","Nothing","Nothing",
	"Nothing","Nothing","Nothing","Nothing","Nothing",
	"Nothing","Nothing","Nothing","Nothing","Early Double Whole Note",
    "Early Whole Note","Early Half Note","Early Quarter Note","Early Eighth Note","Early Sixteenth Note",
	"Early 32nd Note","Early 64th Note","Early Long Note","Early Chord","Nothing",
	"Nothing","Nothing","Nothing","Nothing","Nothing",
	"Nothing","Nothing","Nothing","Nothing","Early Grace Double Whole Note",
    "Early Grace Whole Note","Early Grace Half Note","Early Grace Quarter Note","Early Grace Eighth Note","Early Grace 16th Note",
	"Early Grace 32nd Note","Early Grace 64th Note","Early Grace Long Note","Early Grace Chord","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
	
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Treble 15va Clef","Bass 15vb Clef","French Treble Clef","C Baritone Clef","C Alto Clef",	
    "C Soprano Clef","F Baritone Clef","F Basso Clef","Perc 2 Clef","Bass 8va Clef",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Fermata Slash","Fermata Normal","Fermata With Text","Small Fermata","Small Fermata with Text",
    "Large Fermata","Large Fermata with Text","Extra Fermata","Nothing","Nothing",

	"Symbol-Turn","Symbol-Mordent","Symbol-Reverse Mordent","Symbol-Comma","Symbol-Downbow",
    "Symbol-Upbow","Symbol-Trill","Symbol-Coda","Symbol-Signa","Symbol-Extra",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Antescofo HOOK","Nothing","Nothing","Nothing","Nothing",
    "Imported Soundfile","Breakpoint Function","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Sound Staff","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
    "Nothing","Nothing","Nothing","Nothing","Nothing",
	
	"Nothing","NW Signa","NW Repeat","NW Text","NW Comma",
    "NW Pedal Off","NW Tremolo Single","NW Tremolo Double","NW Tremolo Triple","NW Number",
    "NW Time Signature","NW Accent","NW Accent 2","NW Marcato","NW Marcato 2",
    "NW Tenuto","NW Dot Tenuto","NW Tenuto Dot","NW Alto Clef","NW Bass Clef",
    "NW Barline","NW Double Barline","NW Cut time","NW Common Time","NW Coda",
    "NW Double Flat","NW Down Bow","NW Double Sharp","NW f","NW ff",
    "NW fff","NW ffff","NW fp","NW Flat","NW Quarter Flat",
    "NW Fermata","NW Fermata Up","NW Grace Flat","NW Grace 8th","NW Grace 16th",
    "NW Grace 32nd","NW Grace Double Flat","NW Grace Double Sharp","NW Grace Natural","NW Grace Sharp",
    "NW Gracenote","NW Guitar Chart","NW lv","NW Ledgers Up","NW mp",
    
	"NW mf","NW Mordent","NW Natural","NW Harmonic","NW p",
    "NW pp","NW ppp","NW pppp","NW Pedal","NW Whole Rest",
    "NW Half Rest","NW Quarter Rest","NW Eighth Rest","NW 16th Rest","NW 32nd Rest",
    "NW Sharp","NW Quarter Sharp","NW Three Quarter Sharp","NW sf","NW sfz",
    "NW Up Bow","NW Wholenote", "NW Repeat Forward","NW Repeat Backward","NW Piano Brace",
    "NW Piano Brace 2","NW Piano Brace 3","NW Treble Clef","NW Tenor Clef","NW Turn",
    "NW Dot","NW Ledgers Down","NW Lute Tab","NW Lute Staff","NW Grace 16th",
    "NW Brace","NW Beam Up","NW Beam Down","NW Apreggio","NW Diamond Note",
    "NW 16th Flag","NW Eighth Note","NW 16th Note","NW 32nd Note","NW Grace Notehead",
    "NW Grace Beam","Grace Beam Down", "NW Half Note","NW 64th Flag","NW Quarter Note",

	"NW Slash","NW Stem","NW 64th Note","NW Solid Diamond Head","NW Single Beam",
    "NW Single Angled Beam","NW Single Angled Beam ","NW 8th Flag","NW Staff","NW 32nd Flag",
    "NW Trill","NW X Erase","NW XY Erase","NW Y Erase","NW Bracket Above",
    "NW Bracket Below","NW Octave Above","NW Octave Below","NW Crescendo","NW Line",
    "NW Dotted Line","NW Line","NW Line","NW Dotted Line","NW Measures Rest",
    "NW Rectangle","NW Oval","NW Line","NW Slur","NW Tie",
    "NW Grace 16th","NW Simple Text","NW Complex Beam","NW Sub Beam","NW Double Wholenote",
    "NW Sm Treble Clef","NW Sm Alto Clef","NW Sm Tenor Clef","NW Sm Bass Clef","NW X Note",
    "NW 64th Rest","NW Gracenote w/Bracket","NW Small Staff","NW Pict","NW Sm Double Flat",
    "NW Sm Flat","NW Sm Natural","NW Sm Sharp","NW Sm Double Sharp","NW Curve",

    "NW Whole Rest","WN Half Rest","NW Grace 32nd","NW Staccatissimo 1","NW Staccatissimo 2",
    "NW Grace Whole Note","NW Grace Half Note","NW Grace Eighth Note","NW Grace 16th Note","NW Grace 32nd Note"

};
