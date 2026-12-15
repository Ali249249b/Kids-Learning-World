# Runs during the GitHub build: makes an MP3 for every entry in the
# audioFiles map of lib/audio_map.dart and saves it in assets/audio.
import asyncio
import os
import re
import sys
import wave
from array import array

# English uses an edge-tts voice. Urdu uses the Fasih voice (Piper model,
# run with sherpa-onnx); FASIH_DIR points to the unpacked model.
ENGLISH_VOICE = 'en-US-JennyNeural'
FASIH_SPEED = 0.7  # slow and clear, for children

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


_fasih = None


def fasih(text, path):
    global _fasih
    import sherpa_onnx

    if _fasih is None:
        folder = os.environ['FASIH_DIR']
        _fasih = sherpa_onnx.OfflineTts(sherpa_onnx.OfflineTtsConfig(
            model=sherpa_onnx.OfflineTtsModelConfig(
                vits=sherpa_onnx.OfflineTtsVitsModelConfig(
                    model=f'{folder}/ur_PK-fasih-medium.onnx',
                    tokens=f'{folder}/tokens.txt',
                    data_dir=f'{folder}/espeak-ng-data',
                ),
                num_threads=2,
            ),
        ))
    audio = _fasih.generate(text, sid=0, speed=FASIH_SPEED)
    if len(audio.samples) == 0:
        raise RuntimeError('empty audio')
    sherpa_onnx.write_wave(path, audio.samples, audio.sample_rate)


def entries():
    source = open('lib/audio_map.dart', encoding='utf-8').read()
    block = source.split('const audioFiles = <String, String>{')[1].split('};')[0]
    return re.findall(r"'(en|ur):([^']+)': '(\w+)',", block)


async def speak(lang, word, path):
    if lang == 'ur':
        fasih(spoken(lang, word), path)
    else:
        import edge_tts

        voice = edge_tts.Communicate(spoken(lang, word), ENGLISH_VOICE, rate='-35%')
        await voice.save(path)


def has_sound(path):
    """False when a wav file is too short or silent to be heard."""
    if not path.endswith('.wav'):
        return True
    with wave.open(path, 'rb') as wav:
        seconds = wav.getnframes() / wav.getframerate()
        samples = array('h', wav.readframes(wav.getnframes()))
    peak = max((abs(x) for x in samples), default=0)
    return seconds >= 0.3 and peak >= 1000


async def make(lang, word, name):
    path = f"assets/audio/{name}.{'wav' if lang == 'ur' else 'mp3'}"
    # A recording you uploaded yourself is kept.
    if any(os.path.exists(f'assets/audio/{name}.{e}') for e in ('mp3', 'm4a', 'wav')):
        return
    for attempt in range(1, 7):
        try:
            await speak(lang, word, path)
            if os.path.getsize(path) > 0:
                if not has_sound(path):
                    # The app then uses the phone's own voice for this text.
                    print(f'{name}: WARNING silent or too short, file removed')
                    os.remove(path)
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
        sys.exit('audioFiles map not found in lib/audio_map.dart')
    os.makedirs('assets/audio', exist_ok=True)
    for item in items:
        await make(*item)
    print(f'{len(items)} audio files ready')


if __name__ == '__main__':
    asyncio.run(main())
