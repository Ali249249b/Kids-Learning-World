# Urdu female Piper voices — integration notes

This document records the verified model choices for the Urdu voice work.

## Voice choices

1. **Aegis (Pakistan Urdu, female)**
   - Piper model: `ur_PK-aegis_female-medium.onnx`
   - Config: `ur_PK-aegis_female-medium.onnx.json`
   - Sample rate: 22,050 Hz
   - Model size reported by the model card: 63,515,589 bytes
   - License: MIT; retain the model author's copyright and license notice.
   - Model source: https://huggingface.co/mahwizzzz/piper-voice-ur-aegis-female

2. **Urdu Female (ArmanMunir)**
   - Piper voice repository: https://huggingface.co/ArmanMunir/fetchly-urdu-tts-piper
   - Listed as Urdu, female, medium, 22,050 Hz.
   - The catalog listing says its license is not specified. Do not bundle or redistribute this model until its license is confirmed. If used, download it from its original host and preserve its source attribution.

## Runtime investigation

The app currently uses `flutter_tts` and recorded audio assets. It does not yet have a Piper inference runtime.

A Flutter package named `flutter_piper_tts` advertises Android support, Piper ONNX inference, and a neural IPA phonemizer. Its Urdu phonemization and compatibility with these exact models must be tested before replacing the current speech path.

Package reference: https://pub.dev/packages/flutter_piper_tts

## Device and installation requirements

- Download voice model and JSON config on demand after the user chooses a voice, rather than embedding both models in the APK.
- Show download progress, allow retry, verify both files exist before enabling a voice, and keep the existing Android TTS fallback.
- Test first on the target Huawei Y9 Prime (Android 10, 6 GB RAM). Aegis alone is about 64 MB; actual runtime memory and speech speed must be measured on-device.
- Do not claim the voice is installed or working until an on-device synthesis test succeeds.

## Next implementation steps

1. Confirm the exact model filenames and license for the ArmanMunir voice.
2. Add the Piper runtime dependency and build a small isolated synthesis test.
3. Verify Urdu text-to-phoneme conversion for both voices.
4. Add voice selection and first-use downloads.
5. Run Flutter analysis and Android release build, then test on the target phone.

