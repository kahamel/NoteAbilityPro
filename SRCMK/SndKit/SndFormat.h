////////////////////////////////////////////////////////////////////////////////
//
//  $Id: SndFormat.h,v 1.3 2005/05/09 13:33:37 leighsmith Exp $
//
//  Description:
//    Defines a structure for holding sound describing parameters.
//    This is the replacement for SndSoundStruct which is now deprecated.
//    Since there is a lot of code using SndSoundStruct, the change is gradual.
//    SndFormat differs from SndSoundStruct such that it becomes a struct just holding
//    sample format data, removing the unused info, magic and troublesome dataLocation
//    (and the crufty arrangement of data following the struct itself) fields. This will
//    still make it easier to pass around formats of sound data than having to pass each
//    parameter.
//
//  Original Author: Leigh Smith, <leigh@leighsmith.com>
//
//  Copyright (c) 2003, The MusicKit Project.  All rights reserved.
//
//  Permission is granted to use and modify this code for commercial and
//  non-commercial purposes so long as the author attribution and copyright
//  messages remain intact and accompany all relevant code.
//
////////////////////////////////////////////////////////////////////////////////

#ifndef __SNDFORMAT_H__
#define __SNDFORMAT_H__

//#import "../MKPerformSndMIDI/PerformSound.h"

/*!
  @typedef SndFormat
  @brief Defines a structure for holding sound describing parameters, but no sample data itself.
  
  This is the replacement for SndSoundStruct which is now deprecated.
  @field dataFormat The data format code of enumerated type SndSampleFormat.
  @field frameCount The number of multichannel samples in the sound. Total data size = frameCount * channelCount * SndSampleWidth(dataFormat).
  @field channelCount The number of channels.
  @field samplingRate The sampling rate in Hertz. Fractional sampling rates are supported.
 */

typedef enum {
    SND_FORMAT_UNSPECIFIED           = 0,
    SND_FORMAT_MULAW_8               = 1, /* u-law encoding */
    SND_FORMAT_LINEAR_8              = 2, /* Linear 8 bits */
    SND_FORMAT_LINEAR_16             = 3, /* Linear 16 bits */
    SND_FORMAT_LINEAR_24             = 4, /* Linear 24 bits */
    SND_FORMAT_LINEAR_32             = 5, /* Linear 32 bits */
    SND_FORMAT_FLOAT                 = 6, /* IEEE Floating Point 32 bits */
    SND_FORMAT_DOUBLE                = 7, /* Floating Point 64 bits, could even be IEEE 80 bit Floating Point */
    SND_FORMAT_INDIRECT              = 8, /* Fragmented */
    SND_FORMAT_NESTED                = 9,
    SND_FORMAT_DSP_CORE              = 10,
    SND_FORMAT_DSP_DATA_8            = 11,
    SND_FORMAT_DSP_DATA_16           = 12,
    SND_FORMAT_DSP_DATA_24           = 13,
    SND_FORMAT_DSP_DATA_32           = 14,
    SND_FORMAT_DISPLAY               = 16,
    SND_FORMAT_MULAW_SQUELCH         = 17,
    SND_FORMAT_EMPHASIZED            = 18,
    SND_FORMAT_COMPRESSED            = 19, /* Julius O. Smith III's SoundKit compressed format */
    SND_FORMAT_COMPRESSED_EMPHASIZED = 20, /* Julius O. Smith III's SoundKit compressed format */
    SND_FORMAT_DSP_COMMANDS          = 21, /* MC56001 DSP instruction opcodes */
    SND_FORMAT_DSP_COMMANDS_SAMPLES  = 22, /* audio data in a format suitable for MC56001 DSP use? */
    SND_FORMAT_ADPCM_G721            = 23, /* GSM compressed format */
    SND_FORMAT_ADPCM_G722            = 24, /* GSM compressed format */
    SND_FORMAT_ADPCM_G723_3          = 25, /* GSM compressed format */
    SND_FORMAT_ADPCM_G723_5          = 26, /* GSM compressed format */
    SND_FORMAT_ALAW_8                = 27, /* a-law encoding */
    SND_FORMAT_AES                   = 28, /* a format specified by the Audio Engineering Society? */
    SND_FORMAT_DELTA_MULAW_8	     = 29,
    SND_FORMAT_MP3                   = 30, /* MPEG-1 Layer 3 audio format */
    SND_FORMAT_AAC                   = 31, /* MPEG-4 Advanced Audio Coder */
    SND_FORMAT_AC3                   = 32, /* Dolby AC3 A/52 encoding */
    SND_FORMAT_VORBIS                = 33, /* Ogg/Vorbis compressed format */
} SndSampleFormat;

typedef struct {
    SndSampleFormat dataFormat;
    long frameCount;
    int channelCount;
    double sampleRate;
} SndFormat;

#endif
