# Performance Report — Phase 6

> 2026-11-27. Measured with `flutter test tool/perf/measure_test.dart` (30 runs after 5 warm-ups, medians). These timings come from the **JIT test VM** on this Windows PC; a release (AOT) build on a phone will differ, typically faster for CPU work. On-device profiling was **not possible**: no phone or emulator image is available.

## 1. Content and startup

| Metric | Result |
|---|---|
| Bundled content JSON (4 files + illustrations manifest) | 126,674 characters |
| Parse the content pack (`ContentRepository.fromJson`) | **6.4 ms** |
| Validate the content (`ContentValidator.validate`, done only for downloaded packs) | **1.1 ms** |
| Filter steps for all 5 categories (one gender) | **0.15 ms** |
| Full startup content load (`ContentLoader.load`: store check + bundled load) | **16.1 ms** |
| Network requests at startup | **0** |
| Splash duration | about 1.4 s, a deliberate design animation (900 ms entrance + 500 ms hold), shown while nothing else blocks |

**Conclusion:** content loading adds only milliseconds to startup, so no database or caching layer is needed. There was nothing to optimise here.

## 2. Assets

| Asset group | Size |
|---|---|
| All bundled assets (`assets/`) | 169,979 bytes (166 KB) |
| 22 SVG illustrations | 31,901 bytes (largest 3 KB) |
| App icons (Android mipmaps) | about 10 KB total (generated) |

The illustrations are vector files, so they stay sharp at any size and need no further compression.

## 3. Build artifacts
See `ANDROID_RELEASE_GUIDE.md` §5 for the actual APK and AAB sizes from the release build.

## 4. Optimizations made in Phase 6

| Change | Effect |
|---|---|
| Removed `cupertino_icons` | One fewer dependency (its font was already tree-shaken, so the size effect is negligible) |
| Release builds tree-shake icon fonts | Material Icons shrink from 1.6 MB to about 11 KB (observed in earlier web builds) |
| Kept content as JSON in memory | No database I/O; filtering is a 0.15 ms list operation |

## 5. Reviewed and left as is
- **Widget rebuilds:** `AppScope` rebuilds when settings change (language, theme, text size). That is rare and intended. The step pages are lazy (`PageView.builder`), lists are scrollable, and illustrations are small SVGs.
- **Memory:** content is parsed once. An automatic update is applied on the next launch, so two copies are never held in memory. No long-lived streams or timers exist besides the splash animation controller, which is disposed.
- **Network:** at most one automatic check per 24 h, and only when enabled and configured. Unchanged files are never re-downloaded.

## 6. Not measured (environment unavailable)
- Cold start on a real Android or iOS device.
- Frame timings and jank while scrolling (`flutter run --profile` with DevTools on a device).
- Memory profile on a device.

Recommended: run these on a low-end Android phone (2 GB RAM) before release.
