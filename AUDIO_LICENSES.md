# Audio sources and release status

**Private development build. Public commercial speech clearance is pending.** The current packages contain generated performances, dialogue and sound effects. They contain no speech model weights, paid service credentials, personal voice samples or official railway recordings. The [audio credit file](resources/audio_credits.txt) accompanies the build.

## Sources used

| Component | Provenance and terms |
| --- | --- |
| Marathi | Sulabh Katiyar, [Indic Tiny TTS Marathi](https://huggingface.co/sulabhkatiyar/indic-tiny-tts-marathi), revision 350f922d. [Model licence and training sources](https://huggingface.co/sulabhkatiyar/indic-tiny-tts-marathi/blob/main/LICENSE.md). Acoustic model under CC BY 4.0. |
| Hindi | Sulabh Katiyar, [Indic Tiny TTS Hindi](https://huggingface.co/sulabhkatiyar/indic-tiny-tts-hindi), revision 0ec94473. [Model licence](https://huggingface.co/sulabhkatiyar/indic-tiny-tts-hindi/blob/main/LICENSE.md). Acoustic model under CC BY 4.0. |
| Indic training data | Praveen Srinivasa Varadhan, Ashwin Sankar, Giri Raju and Mitesh M. Khapra, AI4Bharat [Rasa](https://huggingface.co/datasets/ai4bharat/Rasa), INTERSPEECH 2024. Marathi female and Hindi speakers. CC BY 4.0. |
| Marathi male source | LIMMITS 2024 challenge, SYSPIN project, © Indian Institute of Science, Bangalore, SPIRE Lab. The model card reports CC BY 4.0 through the [SYSPIN terms](https://ee.iisc.ac.in/limmitsdataset/SYSPIN-Dataset-Terms.pdf) and flags undocumented speaker consent for voice-model release. |
| Vocoder | [Vocos](https://huggingface.co/charactr/vocos-mel-24khz) from charactr, MIT as documented by the Indic model publisher. |
| English | Michael Hansen, [Piper LibriTTS-R medium](https://huggingface.co/rhasspy/piper-voices/blob/main/en/en_US/libritts_r/medium/MODEL_CARD). The card lists [LibriTTS-R](https://www.openslr.org/141/) under CC BY 4.0 and fine-tuning from Lessac medium. The generator uses [CMUdict](https://github.com/cmusphinx/cmudict) pronunciations and custom Indian names. No dictionary or weights are bundled. |
| Game effects | Original synthesis in [sound.py](tools/asset_pipeline/sound.py) and [layers.py](tools/voice_generation/layers.py). Fonts and Godot notices remain in [asset credits](ASSET_LICENSES.md). |

[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) allows commercial use of the licensed material with credit, a licence link and change notices. The deed also flags rights outside copyright. Model licensing does not establish every performer's consent or grant blanket clearance for every use of a generated voice. The project uses stock model speakers without fitting a model to any supplied or identifiable individual. It applies rate and pitch changes, silence trimming, level adjustment and OGG compression.

Before publishing commercially, verify the downstream rights for generated speech, especially the documented Marathi male consent gap and the English model's upstream material. Obtain confirmation or substitute commissioned recordings with signed distribution rights. Keep credit notices with releases. No public upload or distribution was performed.

## Alternatives evaluated

[AI4Bharat Indic Parler-TTS](https://huggingface.co/ai4bharat/indic-parler-tts) advertises Marathi and expressive prompts. Its model repository required gated access. It was not used or auditioned. The [Edge TTS client](https://github.com/rany2/edge-tts) uses an online consumer service. [Microsoft's speech catalogue](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/language-support?tabs=tts) documents Marathi for Azure. That catalogue alone does not verify Edge availability or grant redistribution rights for Edge output. No Edge or commercial service was called. English trials with Kokoro were discarded and all final English files were generated with Piper.
