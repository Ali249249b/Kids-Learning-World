# Makes two short files with the same Urdu words, to compare the voices.
import os

from gtts import gTTS

from make_audio import fasih, spoken

WORDS = ['ا', 'ب', 'سیب', 'آم', 'بکری', 'دروازہ', 'مچھلی', 'برف کا گھر', 'ہاتھی']

os.makedirs('samples', exist_ok=True)
text = ' '.join(spoken('ur', w) for w in WORDS)
fasih(text, 'samples/fasih.wav')
gTTS(text, lang='ur').save('samples/google.mp3')
