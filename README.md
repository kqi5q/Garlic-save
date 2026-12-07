# Garlic SaveMgr iOS companion (unofficial)
Requires iOS 16+ and a PS5 already running Garlic SaveMgr (https://github.com/earthonion/garlic-savemgr). The app loads the original web interface from the PS5 on port 8082; no PS5 payload is bundled. Keep both devices on the same trusted local network. Do not expose the HTTP server to the internet.

## Build without a Mac using GitHub Actions
Create a private GitHub repository, extract this ZIP, upload its contents including the hidden .github directory (git push is recommended), open Actions > Build unsigned IPA > Run workflow. Download Garlic-IPA from the successful run and unzip it to obtain Garlic.ipa. Import into LiveContainer; signing and runtime compatibility depend on your installation. The workflow has not been executed here.

## Mac
Install Xcode and xcodegen, run xcodegen generate, then open Garlic.xcodeproj or follow the build commands in .github/workflows/build.yml.

Enter your PS5 IPv4 address (without port) and tap اتصال. The original server UI supplies save management features. File uploads use WebKit's native picker; supported download responses open the iOS share sheet. Actual uploads, downloads, and LiveContainer compatibility require device testing. Cloud OAuth may require an external browser and is not guaranteed.
