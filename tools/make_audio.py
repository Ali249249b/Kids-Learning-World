# Runs during the GitHub build: makes an MP3 for every entry in the
# audioFiles map of lib/data/audio_files.dart and saves it in assets/audio.
import asyncio
import os
import re
import sys

# English uses an edge-tts voice. Urdu uses the Google Translate voice
# (gTTS), chosen by listening to samples.
ENGLISH_VOICE = 'en-US-JennyNeural'

# Single Urdu letters are read by their names.
LETTERS = dict(zip(
    'ا ب پ ت ٹ ث ج چ ح خ د ڈ ذ ر ڑ ز ژ س ش ص ض ط ظ ع غ ف ق ک گ ل م ن و ہ ھ ء ی ے'.split(),
    'الف,بے,پے,تے,ٹے,ثے,جیم,چے,حے,خے,دال,ڈال,ذال,رے,ڑے,زے,ژے,سین,شین,صاد,ضاد,'
    'طوئے,ظوئے,عین,غین,فے,قاف,کاف,گاف,لام,میم,نون,واؤ,ہے,دو چشمی ہے,ہمزہ,یے,بڑی یے'.split(','),
))


LETTERS['آ'] = 'الف مد آ'


def spoken(lang, word):
    if lang != 'ur':
        return word + '.'
    return ' '.join(LETTERS.get(p, p) for p in word.split()) + '۔'


def entries():
    source = open('lib/data/audio_files.dart', encoding='utf-8').read()
    block = source.split('const audioFiles = <String, String>{')[1].split('};')[0]
    return re.findall(r"'(en|ur):([^']+)': '(\w+)',", block)


async def speak(lang, word, path):
    if lang == 'ur':
        from gtts import gTTS

        gTTS(spoken(lang, word), lang='ur').save(path)
        # Short pause so Google does not block the build.
        await asyncio.sleep(0.5)
    else:
        import edge_tts

        voice = edge_tts.Communicate(spoken(lang, word), ENGLISH_VOICE, rate='-35%')
        await voice.save(path)


async def make(lang, word, name):
    path = f'assets/audio/{name}.mp3'
    # A recording you uploaded yourself is kept.
    if any(os.path.exists(f'assets/audio/{name}.{e}') for e in ('mp3', 'm4a', 'wav')):
        return
    for attempt in range(1, 7):
        try:
            await speak(lang, word, path)
            if os.path.getsize(path) > 0:
                return
        except Exception as error:
            print(f'{name}: attempt {attempt} failed: {error}')
        if os.path.exists(path):
            os.remove(path)
        await asyncio.sleep(10 * attempt)
    sys.exit(f'Could not create audio for {name}')


async def main():
    items = entries()
    if not items:
        sys.exit('audioFiles map not found in lib/data/audio_files.dart')
    os.makedirs('assets/audio', exist_ok=True)
    for item in items:
        await make(*item)
    print(f'{len(items)} audio files ready')


if __name__ == '__main__':
    asyncio.run(main())
