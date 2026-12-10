# Platform matrix

Legend: **NI** not started, **DEV** in development, **IMP** implemented,
**CMP** compiled, **TST** tested (automated), **VAL** validated (hardware/clean
environment), **PAR** partial, **BLK** blocked, **NS** not supported.

Evidence is recorded per row in `docs/quality/TEST_REPORT.md` and CI run logs.
A platform is not VAL because source code exists.

| Target | Arch | Code | Compile | Package | Tests | Signature | Distribution | State | Evidence / blocker |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Linux desktop | x86_64 | Inherited + rebrand | Headless ReleaseFast built locally; desktop CI compiling on Ubuntu runner | AppImage/DEB/RPM scripts | 5,300+ Zig tests pass locally; deploy validation 9/9 | Unsigned local | CI in progress | **DEV/CMP** | `zig build test`, headless smoke, `validate-headless-deploy.py` |
| Linux desktop | arm64 | Inherited | Not executed | Packaging TBD | Not executed | — | — | **DEV** | No ARM runner verified |
| Windows | x86_64 | Inherited + rebrand | Not executed locally | MSI/portable scripts | Inherited CI | Owner cert pending | CI pending | **DEV** | `smoke-windows`, `release.yml` |
| macOS | Apple Silicon | Inherited + rebrand | Not executed locally | DMG/app script | Inherited CI | Apple cert pending | CI pending | **DEV** | No macOS host |
| macOS | Intel | Source build | Not executed | — | — | — | — | **PAR** | Source build documented |
| Android phone/tablet | arm64-v8a | Inherited preview | CI build | APK | Not executed | Debug key in CI | Preview | **DEV** | `android-apk.yml`; release key pending |
| Android | armeabi-v7a, x86_64 | Inherited config | Not executed | APK variants | Not executed | — | — | **DEV** | ABI matrix unverified |
| Android TV / Google TV | arm64 | Inherited | Not executed | APK | D-pad not validated | — | — | **DEV** | TV focus validation pending |
| Fire TV | arm64/armv7 | Inherited | Not executed | APK | Not executed | Amazon rules | — | **DEV** | Fire OS behaviour unverified |
| iOS / iPadOS | arm64 | Inherited preview | Not executed | IPA project | Not executed | Apple cert pending | — | **BLK** | Signing credentials + device |
| tvOS | arm64 | Not implemented | — | — | — | — | — | **NI** | Separate client required |
| Tizen | — | Not implemented | — | — | — | — | — | **NI** | Samsung SDK/cert |
| webOS | — | Not implemented | — | — | — | — | — | **NI** | LG SDK/account |
| Roku | — | Not implemented | — | — | — | — | — | **NI** | BrightScript client required |
| Raspberry Pi | arm64 | Inherited source | Not executed | Manual | Not executed | — | — | **PAR** | Hardware/SDL deps unverified |

## Web companion

| Surface | State | Evidence |
| --- | --- | --- |
| Desktop-served web UI | Inherited + rebranded strings | `web/`, `src/services/remote_static.zig` |
| PWA install | Inherited | `web/manifest.webmanifest` |
| LAN remote | Inherited, opt-in | `access_pure.zig` bind modes |
| BananaFlix branding | Implemented | title, manifest, icon route |

## Not claimed

No BananaFlix release is published. The matrix does not claim simultaneous
multiplatform availability. Signing, stores and physical-device validation remain
owner-controlled blockers.
