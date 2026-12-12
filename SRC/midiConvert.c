typedef struct {
        char keyNum;
        char channel;
        long quanta;
} MidiStore;


#define MAX_POLY 32
#define NO_NOTE -1
#define MIDI_TEMPO 1000.0
#define BASE_TEMPO 120.0
#define NOTE_ON 144
#define MF_PATCHCHANGE 192
#define NO_KEY 1000
static MidiStore midiNoteArray[MAX_POLY];  //
#define VOICES_PER_STAFF 3

/**************************/
static void clearMidiArray()
{
    register int i;
    for (i = 0; i < MAX_POLY; i++) {
        midiNoteArray[i].keyNum = NO_NOTE;
    }
}
/**************************/
static int findFirstNoteOff(long quanta)
{
    register int i;
    int saveIndex = NO_NOTE;
    long saveQuanta = 1000001;
    for (i = 0; i < MAX_POLY; i++) {
        if (midiNoteArray[i].keyNum != NO_NOTE) {
            if (midiNoteArray[i].quanta < quanta && midiNoteArray[i].quanta < saveQuanta) {
                saveIndex = i;
                saveQuanta = midiNoteArray[i].quanta;
            }
        }
    }
    return saveIndex;
}
/**************************/
static void turnOffRemainingNotes(NSMutableData *s)
{
    long quanta = 1000000;
    int index;
    midievent_t event;
    event.metaevent = 0;
    event.ndata = 3;
    index = findFirstNoteOff(quanta);
    while (index != NO_NOTE) {
        event.quanta = midiNoteArray[index].quanta;
        event.data[0] = NOTE_ON + midiNoteArray[index].channel;
        event.data[1] =  midiNoteArray[index].keyNum;
        event.data[2] =  0;
        MIDIFileWriteEvent(s, &event);
        midiNoteArray[index].keyNum = NO_NOTE;
        index = findFirstNoteOff(quanta);
    }
}
/**************************/
static void checkStoredNotes(NSMutableData *s, long quanta)
{
    int index = findFirstNoteOff(quanta);
    midievent_t event;
    event.metaevent = 0;
    event.ndata = 3;
    while (index != NO_NOTE && midiNoteArray[index].quanta < quanta) {
        event.quanta = midiNoteArray[index].quanta;
        event.data[0] = NOTE_ON + midiNoteArray[index].channel;
        event.data[1] =  midiNoteArray[index].keyNum;
        event.data[2] =  0;
        MIDIFileWriteEvent(s, &event);
        midiNoteArray[index].keyNum = NO_NOTE;
        index = findFirstNoteOff(quanta);
    }
}
/**************************/
static void addNoteOff(short pc, short chan, long quanta)
{
    register int i = 0;
    while (midiNoteArray[i].keyNum != NO_NOTE) i++;
    if (i >= MAX_POLY)  i = 0;
    midiNoteArray[i].keyNum = pc;
    midiNoteArray[i].channel = chan;
    midiNoteArray[i].quanta = quanta;
}	
/**************************/
/**************************/
/**************************/
- (void)convertToMidi:(NSMutableData *)s
{
    ScoreView *score = SCORE;
    float tempo = [score scoreTempo];	// later - this could be a tempo map
    id aNote = nil;
    id cNote = nil;
    int mNum = 0;
    register int i;
    register int j;
    NSMutableArray *nList;
    float beatPos = -1.0;
    float saveBeatPos = 0.0;
    float lastDur = 0.0;
    float scoreDur = 0.0;
    int saveMNum = 0;
    short level = 1;
    char scoreName[64];
    char trackName[64];
    if (score) {
    //    [score getTitle:(char *)scoreName];
        sprintf((char *)scoreName, "Test Midi file from NA PRO");
        MIDIFileBeginWriting(s, level, scoreName);
        MIDIFileWriteTempo(s, (long)tempo);
        for (i = 0; i < [[score staffDataList] count]; i++) {
            sprintf((char *)trackName, "Staff %d", i+1);
            MIDIFileBeginWritingTrack(s, (char *)trackName);
            clearMidiArray();
   //       writePatchChange(s, 0, [score patchAt:i], i);
            mNum = saveMNum = 0;
            saveBeatPos = 0.0;
            beatPos = -1.0;
            lastDur = 0.0;
            scoreDur = 0.0;		// always start with 2 beats of silence
            aNote = NULL;				
            while (mNum < [[score mInfoList] count]) {
                aNote = [score nextNoteAfterOnStaff:mNum :beatPos :i :aNote];
                if (aNote) {
                    scoreDur += [EDITOR countDurFrom:saveMNum:saveBeatPos to:aNote inScore:SCORE];
                    saveBeatPos = [aNote beatPos];
                    saveMNum = [aNote measureNum];
                    checkStoredNotes(s, scoreDur * (MIDI_TEMPO * SECONDS / tempo));
                    if (isAChord([aNote routineCode])) {
                        nList = [aNote noteList];
                         for (j = 0; j < [nList count]; j++) {
                            [self writeNoteOn:s :cNote :scoreDur * (MIDI_TEMPO * SECONDS / tempo) :i];	
                            lastDur = scoreDur + [cNote midiDuration];					
                            addNoteOff([cNote keyNote], i, lastDur * (MIDI_TEMPO * SECONDS / tempo));
                         }
                    }
                    else {
                        [self writeNoteOn:s :aNote :scoreDur * (MIDI_TEMPO * SECONDS / tempo) :i];		
                        lastDur = scoreDur + [aNote midiDuration];					
                        addNoteOff([aNote keyNote], i, lastDur * (MIDI_TEMPO * SECONDS / tempo));
                    }
                    beatPos = [aNote beatPos];
                }
                else {
                    mNum++;
                    beatPos = -1.0;
                }
            }
            turnOffRemainingNotes(s);
            MIDIFileEndWritingTrack(s);
        }
        MIDIFileEndWriting(s);
    }
}	
/**************************/
- (void)writeNoteOn:(NSMutableData *)s :(NWNote *)aNote :(long)quanta :(short)channel
{
        midievent_t event;
        event.metaevent = 0;
        event.quanta = quanta;
        event.ndata = 3;
        event.data[0] = NOTE_ON + channel;
        event.data[1] = [aNote keyNote];
        event.data[2] = [aNote velocity];
        MIDIFileWriteEvent(s, &event);
}
/**************************/
- (void)writeNoteOff:(NSMutableData *)s :(NWNote *)aNote :(long)quanta :(short)channel
{
        midievent_t event;
        event.metaevent = 0;
        event.quanta = quanta;
        event.ndata = 3;
        event.data[0] = NOTE_ON + channel;
        event.data[1] = [aNote keyNote];
        event.data[2] = 0;
        MIDIFileWriteEvent(s, &event);
}
/**************************/
- (void)writePatchChange:(NSMutableData *)s :(long)quanta :(short)patch :(short)channel
{
        midievent_t event;
        event.metaevent = 0;
        event.quanta = quanta;
        event.ndata = 2;
        event.data[0] = MF_PATCHCHANGE + channel;
        event.data[1] = patch % 128;
        MIDIFileWriteEvent(s, &event);
}
/**************************/
