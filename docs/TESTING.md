# v1.0.0 test plan

## CI / packaging
- [ ] Run GitHub Actions on a clean commit.
- [ ] Confirm iPhoneOS9.3 SDK is found.
- [ ] Confirm both `.deb` files are produced.
- [ ] Inspect package metadata with `dpkg-deb -I`.
- [ ] Confirm `BBCNewsLegacy.app` contains executable, Info.plist and icons.
- [ ] Confirm tweak `.dylib` and filter plist install under `/Library/MobileSubstrate/DynamicLibraries`.
- [ ] Confirm repository `Packages.gz` references both `.deb` files and valid relative paths.

## iPhone 4 / iOS 7.1.2
- [ ] Back up the test device.
- [ ] Install `BBC News Legacy`; verify the icon appears and app launches.
- [ ] Open each of six sections; use pull-to-refresh and navigation refresh.
- [ ] Verify fresh feed fetch, cache display on launch and empty/error states.
- [ ] Open a headline; test in-app web view and Safari fallback.
- [ ] Test orientation/rotation and repeated navigation for crashes.
- [ ] Install `BBC News Diagnostic`; launch original `uk.co.bbc.news` app.
- [ ] Confirm the BBC News app data container contains `Library/Logs/BBCNewsFix.log` and that logged URLs have no query string.
- [ ] Confirm unrelated apps do not load the tweak.
- [ ] Remove the diagnostic package and confirm the tweak no longer loads.

## iOS 6 compatibility
- [ ] Repeat app launch, network, table, cache and article tests on an actual iOS 6 device.
- [ ] Verify TLS to `feeds.bbci.co.uk`; current certificate/TLS requirements may exceed iOS 6 capabilities.
- [ ] Verify UIWebView article access and any video behavior. Do not claim video support based on the presence of a web view alone.

## Release gate
A public `1.0.0` binary release must not be called fully tested until every relevant device test above is completed. Feed rights/permission must also be reviewed before public distribution.
