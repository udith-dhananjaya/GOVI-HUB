# GoviHub development conventions

- Extend the existing Flutter app in lib/screen and keep existing routes, visual design, and English, Sinhala, and Tamil localization.
- Save user profiles in Firestore users/{uid}. Accept legacy profile fields when reading. Never store passwords.
- Keep Firebase configuration, signing files, and local settings private. Do not deploy rules, enable billing, or push remotely without the user's approval.
- Test on the wireless Android phone. Use one Flutter command at a time and avoid emulators and unnecessary background processes on this PC.
- Format changed Dart files, run Flutter analysis and tests after each major phase, and record the verified results in PROJECT_PROGRESS.md.
- Preserve user work and ask before destructive operations. Never fabricate or backdate Git history.
