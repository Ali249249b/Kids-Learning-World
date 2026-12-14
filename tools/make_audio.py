# Runs during the GitHub build: makes an MP3 for every entry in the
# audioFiles map of lib/main.dart and saves it in assets/audio.
import asyncio
import os
import re
import sys

VOICES = {'en': 'en-US-JennyNeural', 'ur': 'ur-PK-UzmaNeural'}

# Single Urdu letters are read by their names.
LETTERS = dict(zip(
    'ا ب پ ت ٹ ث ج چ ح خ د ڈ ذ ر ڑ ز ژ س ش ص ض ط ظ ع غ ف ق ک گ ل م ن و ہ ھ ء ی ے'.split(),
    'الف,بے,پے,تے,ٹے,ثے,جیم,چے,حے,خے,دال,ڈال,ذال,رے,ڑے,زے,ژے,سین,شین,صاد,ضاد,'
    'طوئے,ظوئے,عین,غین,فے,قاف,کاف,گاف,لام,میم,نون,واؤ,ہے,دو چشمی ہے,ہمزہ,یے,بڑی یے'.split(','),
))


LETTERS['آ'] = 'الف مد آ'


# Short vowels help the Urdu voice read these words correctly.
VOWELS = dict(pair.split('=') for pair in '''کتا=کُتّا بلی=بِلّی الو=اُلُّو اونٹ=اُونٹ چڑیا=چِڑیا خوبانی=خُوبانی عطر=عِطر عقاب=عُقاب ثمر=ثَمَر ثور=ثَور ثعلب=ثَعلَب ظرف=ظَرف ظروف=ظُروف ضعیف=ضَعِیف ضعیفہ=ضَعِیفہ ذرہ=ذَرّہ ذہین=ذَہِین حوض=حَوض شہد=شَہَد صبح=صُبح ورق=وَرَق ہرن=ہِرَن مرغی=مُرغی گھڑی=گھَڑی تتلی=تِتلی ٹماٹر=ٹَماٹَر پتنگ=پَتَنگ کدو=کَدُّو مولی=مُولی لومڑی=لومَڑی ملکہ=مَلِکہ سبز=سَبز'''.split())


def spoken(lang, word):
    if lang != 'ur':
        return word + '.'
    return ' '.join(LETTERS.get(p, VOWELS.get(p, p)) for p in word.split()) + '۔'


def entries():
    source = open('lib/main.dart', encoding='utf-8').read()
    block = source.split('const audioFiles = <String, String>{')[1].split('};')[0]
    return re.findall(r"'(en|ur):([^']+)': '(\w+)',", block)


async def make(lang, word, name):
    import edge_tts

    path = f'assets/audio/{name}.mp3'
    # A recording you uploaded yourself is kept.
    if any(os.path.exists(f'assets/audio/{name}.{e}') for e in ('mp3', 'm4a', 'wav')):
        return
    for attempt in range(1, 5):
        try:
            voice = edge_tts.Communicate(spoken(lang, word), VOICES[lang], rate='-35%')
            await voice.save(path)
            if os.path.getsize(path) > 0:
                return
        except Exception as error:
            print(f'{name}: attempt {attempt} failed: {error}')
        if os.path.exists(path):
            os.remove(path)
        await asyncio.sleep(3 * attempt)
    sys.exit(f'Could not create audio for {name}')


async def main():
    items = entries()
    if not items:
        sys.exit('audioFiles map not found in lib/main.dart')
    os.makedirs('assets/audio', exist_ok=True)
    for item in items:
        await make(*item)
    print(f'{len(items)} audio files ready')


if __name__ == '__main__':
    asyncio.run(main())
