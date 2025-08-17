# LLM UI Playground (Flutter)

A small mobile playground that lets you update the UI using natural-language prompts. 

Type a command like “make the background green” or “emphasize the save button,” and the 
app compiles that into a structured instruction and updates the screen in real time. It uses 
Gemini (via `google_generative_ai`) with BLoC for state management.

## What this app does
- Dynamically updates a profile-style screen based on user prompts
- Uses an LLM to convert free-form text into structured layout instructions
- Applies the instructions via BLoC, so changes are predictable and testable
- Supports a reset command to return to the initial layout

### Example prompts
- make the background green
- change the title to My Dashboard
- set accent color to black
- emphasize the save button
- set name label to Full Name
- reset

## Instruction format
The LLM returns a JSON object with a small, extensible schema:

```json
{
  "titleText": "My Profile",
  "backgroundColor": "green",
  "accentColor": "black",
  "emphasizeSaveButton": true,
  "profileCard": {
    "nameLabel": "Full Name",
    "emailLabel": "Work Email"
  }
}
```

Only the keys that change need to be present. The BLoC merges the instruction with the current state.

## Project structure
- `lib/main.dart`: App bootstrap, dotenv load, provides the BLoC
- `lib/src/ui/playground_screen.dart`: UI for the playground (title, profile card, prompt bar)
- `lib/src/bloc/playground_bloc.dart`: Events/state; merges layout instructions; handles reset
- `lib/src/services/llm_service.dart`: Gemini wrapper and an offline fallback parser
- `lib/src/models/layout_instruction.dart`: Strongly-typed instruction model

## Prerequisites
- Flutter SDK (matching `environment.sdk` in `pubspec.yaml`)
- An Android emulator or iOS Simulator/device
- A Gemini API key

## Setup
1. Create a `.env` file in the repository root:
   
   ```bash
   GEMINI_API_KEY=YOUR_KEY_HERE
   ```

2. Install dependencies:
   
   ```bash
   flutter pub get
   ```

3. Run the app:
   
   ```bash
   flutter run
   ```

Notes:
- This repo already includes `.env` in `.gitignore` and adds the asset in `pubspec.yaml`.
- If the network call fails or the key is missing, the app falls back to a deterministic parser that supports the example prompts above.

## Build
- Android APK:
  
  ```bash
  flutter build apk
  ```

- Android AppBundle:
  
  ```bash
  flutter build appbundle
  ```

- iOS (requires Xcode signing):
  
  ```bash
  flutter build ios
  ```

## Test and quality checks
- Static analysis:
  
  ```bash
  flutter analyze
  ```

- Unit/widget tests (uses the default Flutter test scaffold):
  
  ```bash
  flutter test
  ```

## How to use the playground
1. Launch the app on a device/emulator.
2. Type a natural-language command in the bottom prompt bar.
3. Press the send icon. The screen updates immediately if the command is understood.
4. Use the refresh icon or type “reset” to restore the initial UI.

## Extending the playground
- Add new fields to `LayoutInstruction`
- Render them in `PlaygroundScreen`
- Update the prompt in `LlmService` to describe the new keys

## Troubleshooting
- If the app can’t read your key, make sure `.env` exists and `pubspec.yaml` lists it under `assets`.
- On iOS, ensure you have a valid signing team and device configured in Xcode if you’re building for a real device.

