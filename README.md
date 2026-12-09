# Train Driver Dials Test — starter project

This is an initial offline Flutter prototype for Android.

## Build an APK on GitHub

1. Upload the contents of this folder to the root of your GitHub repository.
2. Open the repository's **Actions** tab.
3. Select **Build Android APK** and tap **Run workflow** (or push to the main branch).
4. When the run completes, open it and download the `train-driver-dials-apk` artifact.
5. Extract the ZIP and install `app-release.apk` on your Android tablet.

## Current prototype behaviour

- Landscape-only interface.
- Four labelled instruments: A Power, B Heat, C Coolant, D Light.
- Eight-minute test; timer is hidden while answering.
- Select the instruments in priority order.
- Working priority assumption: Black, Light grey, White, Dark grey; within a colour, higher number first.
- Random question generation avoids duplicate colour/number pairs within one question.
- Results show completed questions, correct sequences and accuracy.
- Runs offline once installed.

## Important rules note

The colour ranking and tie-break rule are the working rules previously discussed, not a verified official specification. Dial scale markings, exact colour-zone geometry, the precise meaning of the displayed numbers, and any official pass threshold still need to be checked against your paper test/example. This prototype must not be treated as an exact replica of an employer's assessment until those details are confirmed.
