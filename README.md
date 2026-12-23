# jfox

A lighter Firefox for macOS. It takes the upstream Firefox release and adds a small patch set, baked-in prefs and policies. This is the same model LibreWolf uses, aimed at lower overhead and less clutter rather than maximum privacy.

Current base: Firefox 162.0.

## Modifications

### Build (`mozconfig`)

| Change | Effect |
| --- | --- |
| `--disable-crashreporter` | No crash reporter or minidump uploads |
| `--disable-updater` | No built-in updater; you rebuild to update |
| `--disable-tests`, `--disable-debug` | Smaller, faster build |
| `--enable-optimize`, `--enable-release`, `--enable-rust-simd`, `--enable-hardening` | Release-grade optimised build |
| `MOZ_TELEMETRY_REPORTING=`, `MOZ_DATA_REPORTING=0`, `MOZ_SERVICES_HEALTHREPORT=0` | Telemetry and data reporting compiled out |
| `--with-app-name=jfox`, `--with-branding=browser/branding/jfox` | Builds `jfox.app`, not a Firefox-branded app |
| `--disable-eme` (commented out) | Would drop Widevine/DRM; off so Netflix and Spotify web keep working |

### Source patches (`patches/`)

| Patch | Effect |
| --- | --- |
| `profile-dir.patch` | Sets `MOZ_APP_PROFILE=jfox`, so profiles live in `~/Library/Application Support/jfox`, not Firefox's. Without it, jfox would share profiles with an installed Firefox. |
| `unsigned-addons.patch` | Hard-codes `AppConstants.MOZ_REQUIRE_SIGNING` to false, so `xpinstall.signatures.required=false` works and unsigned extensions load, as in Dev Edition. It patches JS rather than setting `MOZ_REQUIRE_SIGNING=` in mozconfig, because that define is in `mozilla-config.h` and changing it triggers a near-full rebuild. |

### Tree changes (`scripts/prepare.sh`)

- **Branding:** copies Firefox's unofficial branding to `browser/branding/jfox` and renames "Nightly" to "jfox". Official Firefox branding is trademarked and isn't used.
- **Prefs:** appends `settings/prefs.js` to `browser/app/profile/firefox.js`. The values become built-in defaults and stay editable in `about:config`.
- **Policies:** ships `settings/policies.json` in the app's `distribution/` folder.

### Prefs (`settings/prefs.js`)

- **Telemetry and studies:** turns off all telemetry pings, health reports, usage reporting, Normandy, Shield studies, crash report sending and activity-stream telemetry.
- **Background network:** turns off link prefetch, DNS prefetch, the network predictor, speculative connections (urlbar and places), the captive portal check and the connectivity check.
  - With the captive portal check off, hotel and airport wifi login pages won't open on their own.
- **Memory and CPU:**
  - 4 content processes instead of 8.
  - No pre-launched content process and no preloaded new tab.
  - Tabs unload on low memory.
  - Session saves every 60s instead of every 15s.
  - `fission.autostart=false` is in the file but commented out. It's the biggest memory win but weakens site isolation.
- **Clutter:** turns off Pocket, stories, sponsored tiles, weather, extension and feature recommendations, Firefox Suggest (sponsored and non-sponsored), trending searches, the add-ons discovery pane, "More from Mozilla" and VPN promos.
- **AI:** turns off ML features, the chatbot sidebar, link previews and smart tab groups.
- **Startup nags:** turns off the default-browser check, the what's-new page, the welcome flow and the `about:config` warning.
- **UI:**
  - Compact density.
  - `userChrome.css` support enabled.
  - Disabling Firefox Account/Sync is in the file but commented out.

### Policies (`settings/policies.json`, custom build only)

- **Telemetry, studies, feedback and default-browser check:** turned off.
- **Default bookmarks and first-run/post-update pages:** none.
- **New tab:** no sponsored tiles, stories or highlights.
- **Firefox Suggest:** no sponsored suggestions and no "improve suggest".
- **User messaging:** no recommendations, onboarding, Firefox Labs or "More from Mozilla".
- **`AIControls`:** everything blocked except Translations. Blocking also deletes downloaded on-device models.

None of the policies are locked, so the user can still change them.

### UI (`settings/userChrome.css`)

- Hides the Firefox View, "List all tabs", Firefox Account and Import Bookmarks buttons.
- Tightens tab-strip button padding.

These selectors track Firefox's internal markup and may break between releases.

### Unchanged

- Safe Browsing
- Tracking protection defaults
- Site isolation
- Translations
- Sync
- DRM
- The extension ecosystem

## Usage

### Stock Firefox (no build)

```sh
scripts/install-profile.sh ~/Library/Application\ Support/Firefox/Profiles/<profile>
```

This writes the prefs to `user.js` and backs up any existing one to `user.js.bak`. It also copies `chrome/userChrome.css`. Restart Firefox afterwards.

Policies aren't applied this way. Writing them into a signed `.app` breaks its code signature, and macOS then refuses to open the app.

### Custom build

Needs about 40 GB free disk, the Xcode command-line tools and Python 3.10 or newer.

```sh
make fetch      # download + GPG-verify the Firefox source tarball (key in keys/mozilla.asc)
make dir        # extract, apply patches, add branding/prefs/policies/mozconfig
make bootstrap  # one-time toolchain download into ~/.mozbuild
make build
make run        # or: make package
make clean      # remove build/
```

## Updating

Firefox ships a release every 4 weeks, with security point releases in between. jfox has no auto-update, so for each one:

1. Bump `VERSION` in the Makefile.
2. Run `make dir`.
3. Fix any patch that no longer applies.
4. Rebuild.

A jfox that falls behind upstream is missing security fixes.
