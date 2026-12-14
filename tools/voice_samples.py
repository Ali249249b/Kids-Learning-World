# Makes the same Urdu lines in several voices so one can be chosen.
import asyncio

import edge_tts
from gtts import gTTS

TEXT = ('الف سے انار۔ بے سے بکری۔ پے سے پتنگ۔ تے سے تتلی۔ '
        'ٹے سے ٹماٹر۔ جیم سے جہاز۔ خے سے خرگوش۔ شین سے شیر۔ شاباش!')
VOICES = {
    '1_uzma': 'ur-PK-UzmaNeural',
    '2_asad': 'ur-PK-AsadNeural',
    '3_gul': 'ur-IN-GulNeural',
    '4_salman': 'ur-IN-SalmanNeural',
}


async def main():
    for name, voice in VOICES.items():
        await edge_tts.Communicate(TEXT, voice, rate='-20%').save(f'voice-samples/{name}.mp3')
    gTTS(TEXT, lang='ur', slow=False).save('voice-samples/5_google.mp3')


asyncio.run(main())
