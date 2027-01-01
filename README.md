# SECRET SOLUTIONS LEARNING (v0.1)
Offline Sinhala/English learning app. Includes 3 starter courses, lessons, exams, progress (SQLite), search.

## Build
    flutter create . --platforms=android,windows,linux,macos
    flutter pub get
    flutter test
    flutter build apk --release
Linux desktop also needs libsqlite3-dev. Web is not supported.

## APK without a PC
Upload these files (including .github) to a GitHub repo, open Actions > APK, then download the "apk" artifact.

## Not included yet
Coding lab, cyber labs, PDF certificates, remaining courses, notes, bookmarks, backup, settings, onboarding.
