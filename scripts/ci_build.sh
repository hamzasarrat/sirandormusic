#!/usr/bin/env bash
# Build di SirAndorMusic su un Mac di GitHub Actions: test di WakeCore, progetto con XcodeGen, IPA non firmato
# (lo firma SideStore sul telefono). Scrive l'esito in `outcome` e i log in build.log.
set -uo pipefail
N=${GITHUB_RUN_NUMBER:-0}
: > build.log
echo failure > outcome

log() { echo "== $*" | tee -a build.log; }

log "Xcode: $(xcodebuild -version | tr '\n' ' ')"
command -v xcodegen >/dev/null || brew install xcodegen >>build.log 2>&1

log "Test WakeCore"
rm -rf test-results && mkdir -p test-results
if ! (cd WakeCore && swift test --parallel --xunit-output ../test-results/wakecore.xml) >>build.log 2>&1; then
  log "TEST FALLITI"
  exit 0
fi

log "Genero icona e progetto"
python3 scripts/make_icon.py SirAndorMusic/Assets.xcassets/AppIcon.appiconset/icon-1024.png >>build.log 2>&1
xcodegen generate >>build.log 2>&1 || { log "xcodegen FAILED"; exit 0; }

log "Compilo 1.0.$N"
if ! xcodebuild -project SirAndorMusic.xcodeproj -scheme SirAndorMusic -configuration Release \
    -sdk iphoneos -destination 'generic/platform=iOS' -derivedDataPath build \
    MARKETING_VERSION="1.0.$N" CURRENT_PROJECT_VERSION="$N" \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" \
    build >>build.log 2>&1; then
  log "BUILD FAILED"
  exit 0
fi

APP=build/Build/Products/Release-iphoneos/SirAndorMusic.app
[ -d "$APP" ] || { log "SirAndorMusic.app non trovata"; exit 0; }
rm -rf Payload SirAndorMusic.ipa
mkdir Payload && cp -R "$APP" Payload/
zip -qry SirAndorMusic.ipa Payload
log "IPA: $(du -h SirAndorMusic.ipa | cut -f1)  framework: $(ls "$APP/Frameworks" 2>/dev/null | tr '\n' ' ')"
echo success > outcome
