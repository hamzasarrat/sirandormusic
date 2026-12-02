# Esito: success

- commit: 114b71325cd9adecd50dcc2837265c129891adc2
- run: 26 (https://github.com/hamzasarrat/sirandormusic/actions/runs/46954535363)
- data: 2026-12-02T20:10:06Z

## Test
```
14 test, 0 falliti
PASS ScheduleTests.testDaysText
PASS ScheduleTests.testOneShotTomorrow
PASS ScheduleTests.testCountdown
PASS ScheduleTests.testWeekdaysSkipWeekend
PASS ScheduleTests.testSameDayLater
PASS ShuffleBagTests.testEverySongOncePerRound
PASS ShuffleBagTests.testPlaylistChanges
PASS ShuffleBagTests.testSingleSongAndEmpty
PASS ShuffleBagTests.testNoImmediateRepeatAcrossRounds
PASS SpotifyParsingTests.testPlaylistLink
PASS SpotifyParsingTests.testPlaylistItemsNewAndOldFormat
PASS SpotifyParsingTests.testApiError
PASS SpotifyParsingTests.testPlaylists
PASS VersionTests.testCompare
```

## Errori nel log
```
```

## Fine del log
```
                     ^
/Users/runner/work/sirandormusic/sirandormusic/SirAndorMusic/NightView.swift:75:26: warning: 'main' was deprecated in iOS 26.0: Use a UIScreen instance found through context instead (i.e, view.window.windowScene.screen), or for properties like UIScreen.scale with trait equivalents, use a traitCollection found through context.
                UIScreen.main.brightness = max(savedBrightness, 0.6)
                         ^
/Users/runner/work/sirandormusic/sirandormusic/SirAndorMusic/Updater.swift:47:73: warning: passing non-Sendable parameter 'done' to function expecting a '@Sendable' closure
        UIApplication.shared.open(url, options: [:], completionHandler: done)
                                                                        ^
/Users/runner/work/sirandormusic/sirandormusic/SirAndorMusic/Updater.swift:45:43: note: parameter 'done' is implicitly non-Sendable
    private static func open(_ s: String, done: @escaping (Bool) -> Void = { _ in }) {
                                          ^
                                                @Sendable 

SwiftDriverJobDiscovery normal arm64 Compiling AlarmEditView.swift, AlarmScheduler.swift, AppState.swift, ContentView.swift, NightView.swift, PlaySpotifyIntent.swift, PlaylistPickerView.swift, SetupView.swift, SirAndorMusicApp.swift, SpotifyAPI.swift, SpotifyAuth.swift, SpotifyPlayer.swift, Updater.swift, GeneratedAssetSymbols.swift (in target 'SirAndorMusic' from project 'SirAndorMusic')

SwiftDriver\ Compilation\ Requirements SirAndorMusic normal arm64 com.apple.xcode.tools.swift.compiler (in target 'SirAndorMusic' from project 'SirAndorMusic')
    cd /Users/runner/work/sirandormusic/sirandormusic
    builtin-Swift-Compilation-Requirements -- /Applications/Xcode_26.6.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/swiftc -module-name SirAndorMusic -O -whole-module-optimization @/Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic.SwiftFileList -enable-bare-slash-regex -enable-experimental-feature DebugDescriptionMacro -sdk /Applications/Xcode_26.6.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS26.5.sdk -target arm64-apple-ios26.0 -g -module-cache-path /Users/runner/work/sirandormusic/sirandormusic/build/ModuleCache.noindex -Xfrontend -serialize-debugging-options -swift-version 5 -I /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos -F /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/PackageFrameworks -F /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos -c -num-threads 3 -Xcc -ivfsstatcache -Xcc /Users/runner/work/sirandormusic/sirandormusic/build/SDKStatCaches.noindex/iphoneos26.5-23F81a-688ef53f1462e2c8f657fdc38a81448fee66e23052a0157c865c76b268046726.sdkstatcache -output-file-map /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic-OutputFileMap.json -use-frontend-parseable-output -save-temps -no-color-diagnostics -explicit-module-build -module-cache-path /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SwiftExplicitPrecompiledModules -clang-scanner-module-cache-path /Users/runner/work/sirandormusic/sirandormusic/build/ModuleCache.noindex -sdk-module-cache-path /Users/runner/work/sirandormusic/sirandormusic/build/ModuleCache.noindex -serialize-diagnostics -emit-dependencies -emit-module -emit-module-path /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic.swiftmodule -validate-clang-modules-once -clang-build-session-file /Users/runner/work/sirandormusic/sirandormusic/build/ModuleCache.noindex/Session.modulevalidation -Xcc -I/Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/swift-overrides.hmap -emit-const-values -Xfrontend -const-gather-protocols-file -Xfrontend /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic_const_extract_protocols.json -Xcc -iquote -Xcc /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/SirAndorMusic-generated-files.hmap -Xcc -I/Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/SirAndorMusic-own-target-headers.hmap -Xcc -I/Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/SirAndorMusic-all-non-framework-target-headers.hmap -Xcc -ivfsoverlay -Xcc /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic-7b8d6506d2a6f3dde9831031617c4ecd-VFS-iphoneos/all-product-headers.yaml -Xcc -iquote -Xcc /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/SirAndorMusic-project-headers.hmap -Xcc -I/Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/include -Xcc -I/Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/DerivedSources-normal/arm64 -Xcc -I/Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/DerivedSources/arm64 -Xcc -I/Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/DerivedSources -emit-objc-header -emit-objc-header-path /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic-Swift.h -working-directory /Users/runner/work/sirandormusic/sirandormusic -no-emit-module-separately-wmo

SwiftMergeGeneratedHeaders /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/DerivedSources/SirAndorMusic-Swift.h /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic-Swift.h (in target 'SirAndorMusic' from project 'SirAndorMusic')
    cd /Users/runner/work/sirandormusic/sirandormusic
    builtin-swiftHeaderTool -arch arm64 /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic-Swift.h -o /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/DerivedSources/SirAndorMusic-Swift.h

Copy /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.swiftmodule/arm64-apple-ios.swiftmodule /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic.swiftmodule (in target 'SirAndorMusic' from project 'SirAndorMusic')
    cd /Users/runner/work/sirandormusic/sirandormusic
    builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -resolve-src-symlinks -rename /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic.swiftmodule /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.swiftmodule/arm64-apple-ios.swiftmodule

Copy /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.swiftmodule/arm64-apple-ios.swiftdoc /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic.swiftdoc (in target 'SirAndorMusic' from project 'SirAndorMusic')
    cd /Users/runner/work/sirandormusic/sirandormusic
    builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -resolve-src-symlinks -rename /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic.swiftdoc /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.swiftmodule/arm64-apple-ios.swiftdoc

Copy /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.swiftmodule/arm64-apple-ios.abi.json /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic.abi.json (in target 'SirAndorMusic' from project 'SirAndorMusic')
    cd /Users/runner/work/sirandormusic/sirandormusic
    builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -resolve-src-symlinks -rename /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic.abi.json /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.swiftmodule/arm64-apple-ios.abi.json

Copy /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.swiftmodule/Project/arm64-apple-ios.swiftsourceinfo /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic.swiftsourceinfo (in target 'SirAndorMusic' from project 'SirAndorMusic')
    cd /Users/runner/work/sirandormusic/sirandormusic
    builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -resolve-src-symlinks -rename /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic.swiftsourceinfo /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.swiftmodule/Project/arm64-apple-ios.swiftsourceinfo

Ld /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/SirAndorMusic normal (in target 'SirAndorMusic' from project 'SirAndorMusic')
    cd /Users/runner/work/sirandormusic/sirandormusic
    /Applications/Xcode_26.6.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang -Xlinker -reproducible -target arm64-apple-ios26.0 -isysroot /Applications/Xcode_26.6.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS26.5.sdk -Os -L/Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/EagerLinkingTBDs/Release-iphoneos -L/Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos -F/Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/EagerLinkingTBDs/Release-iphoneos -F/Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/PackageFrameworks -F/Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos -filelist /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic.LinkFileList -Xlinker -rpath -Xlinker @executable_path/Frameworks -Xlinker -dead_strip -Xlinker -object_path_lto -Xlinker /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic_lto.o -Xlinker -dependency_info -Xlinker /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic_dependency_info.dat -fobjc-link-runtime -L/Applications/Xcode_26.6.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/lib/swift/iphoneos -L/usr/lib/swift -Xlinker -add_ast_path -Xlinker /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic.swiftmodule @/Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic-linker-args.resp -Wl,-no_warn_duplicate_libraries -framework SpotifyiOS -o /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/SirAndorMusic -Xlinker -add_ast_path -Xlinker /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/WakeCore.build/Release-iphoneos/WakeCore.build/Objects-normal/arm64/WakeCore.swiftmodule @/Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/WakeCore.build/Release-iphoneos/WakeCore.build/Objects-normal/arm64/WakeCore-linker-args.resp

ExtractAppIntentsMetadata (in target 'SirAndorMusic' from project 'SirAndorMusic')
    cd /Users/runner/work/sirandormusic/sirandormusic
    /Applications/Xcode_26.6.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/appintentsmetadataprocessor --toolchain-dir /var/run/com.apple.security.cryptexd/mnt/com.apple.MobileAsset.MetalToolchain-v17.6.109.0.hWSqBG/Metal.xctoolchain --module-name SirAndorMusic --sdk-root /Applications/Xcode_26.6.app/Contents/Developer/Platforms/iPhoneOS.platform/Developer/SDKs/iPhoneOS26.5.sdk --xcode-version 17F113 --platform-family iOS --deployment-target 26.0 --bundle-identifier io.github.hamzasarrat.sirandormusic --output /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app --target-triple arm64-apple-ios26.0 --binary-file /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/SirAndorMusic --dependency-file /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic_dependency_info.dat --stringsdata-file /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/ExtractedAppShortcutsMetadata.stringsdata --source-file-list /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic.SwiftFileList --metadata-file-list /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/SirAndorMusic.DependencyMetadataFileList --static-metadata-file-list /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/SirAndorMusic.DependencyStaticMetadataFileList --swift-const-vals-list /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/Objects-normal/arm64/SirAndorMusic.SwiftConstValuesFileList --compile-time-extraction --deployment-aware-processing --validate-assistant-intents --no-app-shortcuts-localization
2026-12-02 20:10:05.373 appintentsmetadataprocessor[3617:15318] Starting appintentsmetadataprocessor export
2026-12-02 20:10:05.463 appintentsmetadataprocessor[3617:15318] Writing Metadata.appintents
2026-12-02 20:10:05.463 appintentsmetadataprocessor[3617:15318] Metadata root: /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/Metadata.appintents

GenerateDSYMFile /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app.dSYM /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/SirAndorMusic (in target 'SirAndorMusic' from project 'SirAndorMusic')
    cd /Users/runner/work/sirandormusic/sirandormusic
    /Applications/Xcode_26.6.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/dsymutil /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/SirAndorMusic -o /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app.dSYM

CopySwiftLibs /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app (in target 'SirAndorMusic' from project 'SirAndorMusic')
    cd /Users/runner/work/sirandormusic/sirandormusic
    builtin-swiftStdLibTool --copy --verbose --scan-executable /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/SirAndorMusic --scan-folder /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/Frameworks --scan-folder /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/PlugIns --scan-folder /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/SystemExtensions --scan-folder /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/Extensions --platform iphoneos --toolchain /var/run/com.apple.security.cryptexd/mnt/com.apple.MobileAsset.MetalToolchain-v17.6.109.0.hWSqBG/Metal.xctoolchain --toolchain /Applications/Xcode_26.6.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain --destination /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/Frameworks --strip-bitcode --strip-bitcode-tool /Applications/Xcode_26.6.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/bitcode_strip --emit-dependency-info /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/SwiftStdLibToolInputDependencies.dep --filter-for-swift-os
Ignoring --strip-bitcode because --sign was not passed

AppIntentsSSUTraining (in target 'SirAndorMusic' from project 'SirAndorMusic')
    cd /Users/runner/work/sirandormusic/sirandormusic
    /Applications/Xcode_26.6.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/appintentsnltrainingprocessor --infoplist-path /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/Info.plist --temp-dir-path /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/ssu --bundle-id io.github.hamzasarrat.sirandormusic --product-path /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app --extracted-metadata-path /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/Metadata.appintents --metadata-file-list /Users/runner/work/sirandormusic/sirandormusic/build/Build/Intermediates.noindex/SirAndorMusic.build/Release-iphoneos/SirAndorMusic.build/SirAndorMusic.DependencyMetadataFileList --source-file /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app/Info.plist --archive-ssu-assets
2026-12-02 20:10:05.565 appintentsnltrainingprocessor[3619:15324] Parsing options for appintentsnltrainingprocessor
2026-12-02 20:10:05.566 appintentsnltrainingprocessor[3619:15324] Starting AppIntents SSU YAML Generation
2026-12-02 20:10:05.615 appintentsnltrainingprocessor[3619:15324] No AppShortcuts found - Skipping.

RegisterExecutionPolicyException /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app (in target 'SirAndorMusic' from project 'SirAndorMusic')
    cd /Users/runner/work/sirandormusic/sirandormusic
    builtin-RegisterExecutionPolicyException /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app

Validate /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app (in target 'SirAndorMusic' from project 'SirAndorMusic')
    cd /Users/runner/work/sirandormusic/sirandormusic
    builtin-validationUtility /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app -shallow-bundle -infoplist-subpath Info.plist

Touch /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app (in target 'SirAndorMusic' from project 'SirAndorMusic')
    cd /Users/runner/work/sirandormusic/sirandormusic
    /usr/bin/touch -c /Users/runner/work/sirandormusic/sirandormusic/build/Build/Products/Release-iphoneos/SirAndorMusic.app

** BUILD SUCCEEDED **

== IPA: 436K  framework: SpotifyiOS.framework 
```
