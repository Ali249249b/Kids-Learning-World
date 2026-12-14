# Temporary: makes short samples so a voice can be chosen.
import asyncio
import edge_tts

URDU = ('الف سے انار۔ بے سے بلی۔ تے سے تتلی۔ الف مد آ سے آم۔ '
        'کاف سے کتا۔ گاف سے گھوڑا۔ ایک، دو، تین، چار، پانچ۔ شاباش!')
ENGLISH = 'A for Apple. B for Ball. C for Cat. D for Dog. One, two, three.'
SAMPLES = {
    'urdu_1_Uzma': ('ur-PK-UzmaNeural', URDU),
    'urdu_2_Asad': ('ur-PK-AsadNeural', URDU),
    'urdu_3_Gul': ('ur-IN-GulNeural', URDU),
    'urdu_4_Salman': ('ur-IN-SalmanNeural', URDU),
    'english_1_Jenny': ('en-US-JennyNeural', ENGLISH),
    'english_2_Sonia': ('en-GB-SoniaNeural', ENGLISH),
}

async def main():
    for name, (voice, text) in SAMPLES.items():
        try:
            await edge_tts.Communicate(text, voice, rate='-25%').save(f'voice_samples/{name}.mp3')
        except Exception as error:
            print(name, error)

asyncio.run(main())
