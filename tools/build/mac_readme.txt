ESCAPE FROM TAIWAN - READ ME FIRST (Mac)
=========================================

This is a pre-release build for testing. It runs on macOS 10.15 (Catalina) or later, on Apple silicon and
Intel Macs (one universal app).

1. INSTALL
   Unzip this file and drag "Escape from Taiwan.app" into your Applications folder (or anywhere you like).

2. THE FIRST OPEN (Gatekeeper)
   The app is signed ad hoc, not by an Apple Developer ID, and it is not notarised, so macOS refuses it the
   first time with "Apple could not verify..." or "cannot be opened because the developer cannot be verified".
   You only need to do this once:

   macOS 15 (Sequoia) and later:
     a. Double-click the app. When macOS refuses it, click Done (not Move to Trash).
     b. Open System Settings > Privacy & Security and scroll down to Security.
     c. Next to "Escape from Taiwan was blocked...", click Open Anyway, and confirm with your password.
     d. Click Open in the dialog that follows.

   macOS 14 (Sonoma) and earlier:
     Control-click (or right-click) the app, choose Open, then click Open in the dialog.
     If that dialog has no Open button, use Open Anyway in System Settings > Privacy & Security as above.

   If macOS says the app "is damaged and can't be opened":
     The download was quarantined. Open Terminal and run (with the path to where you put the app):
       xattr -dr com.apple.quarantine "/Applications/Escape from Taiwan.app"
     Then open it normally.

3. A QUICK CHECK (optional, before your first play session)
   In Terminal:
     "/Applications/Escape from Taiwan.app/Contents/MacOS/Escape from Taiwan" --headless -- --smoke-test
   It loads the game's data and starts a new game without a window, then prints one SMOKE line per step and
   "SMOKE OK" at the end (a few seconds). Lines from the engine about BoneAttachment3D are known and harmless.
   If it prints SMOKE FAILED, please send the output.

4. CONTROLS ON A MAC
   - Move with W A S D, look with the mouse or trackpad. Control or C crouches, Option is free look,
     Cmd+Q quits. The F keys are developer keys (hold fn on a laptop).
   - Trackpad: a two-finger scroll up or down zooms the camera like a mouse wheel; pinch to zoom too.
     Lists and the credits scroll with two fingers.
   - A gamepad works as well. All controls can be changed in Options > Controls.
   - THE TEST MENU: the key left of 1 (` or ~, on European keyboards § or ±), or Cmd+T, or "Test menu" in the
     pause menu and on the title. Begin at any mission of the story, go to any place, switch hunger, damage,
     the infected and the display on and off, set the time and the weather. No F key is needed.
   - SOMETHING'S WRONG: press B (or Cmd+B) where you see it, write a few words, click "Save the report". A
     file called EFT-report-... appears on your desktop: attach it to your message. The first time macOS may
     ask whether the game may use the Desktop folder: click Allow. (If you do not, "Show the file" finds it.)

5. PERFORMANCE
   On a Retina screen the game renders at the screen's point size by default, so text stays sharp and the frame
   rate stays reasonable. Options > Graphics has the presets and the render scale if you want more or less.

6. SAVES AND SETTINGS
   Saved games and options are kept in:
     ~/Library/Application Support/Godot/app_userdata/Escape from Taiwan/
   (In Finder: Go > Go to Folder..., then paste the path.) Deleting the app does not delete them.

7. CREDITS AND LICENCES
   CREDITS.md and LICENSE are in this zip beside the app; the game's own Credits screen lists the same.
