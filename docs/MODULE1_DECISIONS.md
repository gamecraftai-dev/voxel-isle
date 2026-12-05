# Module 1 decisions (for owner confirmation)

## Engine
- Godot 4.7.2-stable (official build ed1daf0bf), the latest stable 4.x on 2026-12-05 (checked on the godotengine/godot releases page; 4.7.2 published 2026-08-18). Export templates 4.7.2.stable, SHA-512 verified against the release SHA512-SUMS.txt.
- GDScript 2.0 only, Mobile renderer. Do not change the version or export settings without written approval (GDD 19.2).

## Android settings (GDD 17.6)
- Package: com.gamecraftai.voxelisle. Version 0.1.0, code 1.
- Architectures: arm64-v8a and armeabi-v7a only (x86 and x86_64 off).
- Min SDK 24 (Android 7.0), target SDK 36. These are the Godot 4.7.2 export template values (no Gradle build, so they are fixed by the template). Min SDK 24 supports both architectures and Vulkan-capable phones.
- Permissions: none. No INTERNET permission, so the APK cannot reach the network (GDD 1.5, 17.6).
- Signed with a release key (RSA 4096, APK signature scheme v2 + v3). The keystore stays private and is not in the repo. The same key must sign every later release, otherwise phones refuse to update over an older install.

## Asset size policy
- Hard limits: any single release file under 2 GB (GitHub Releases limit). Keep the APK under 1.5 GB, so there is room under 2 GB and the file installs quickly.
- Engine baseline: about 52 MB (both architectures).
- Budgets (guide for later modules, final APK): textures 300 MB (one 1024x1024 atlas, ETC2/ASTC), models 250 MB, audio 450 MB (OGG Vorbis only, music 128 kbps stereo, effects 64 kbps mono), world and data 100 MB, fonts and UI 30 MB, engine 52 MB. Total budget about 1.2 GB.
- Each module reports current asset size and estimated final size.
- No uncompressed WAV, no PSD, no unused source files in the export (exclude filters).

## Distribution decision
- Target size: the document says about 2 GB. The 2 GB target is at the GitHub per-file limit, so the plan is: base APK held under 1.5 GB. If content grows past that, split into the APK plus content packs (.pck files, each under 2 GB) shipped as separate release files.
- Content packs are read only from the app's own storage, never from outside it (GDD 17.8). The owner would copy them into the app's own folder once, with a file manager, or a first-run step would be added later with owner approval.
- Google Play expansion (OBB) files are not used: they depend on Google Play licensing, and this game is not on Google Play.
- The 10 GB figure in 23.2 does not fit one GitHub file, MediaFire's single-file limits, or a mid-range phone's storage. Recommendation: stay at about 2 GB or less for Part 1.
- Channels: GitHub Releases (versioned APK plus SHA-256 file) and MediaFire (direct link). Each release carries `voxel-isle-<version>.apk` and `voxel-isle-<version>.apk.sha256`.

## Section 23 open questions: defaults applied (owner to confirm)
23.1 Title: VOXEL ISLE: The Silent Tribe.
23.2 Size target: about 2 GB, delivery as above.
23.3 Island name: Morrow Vell.
23.4 Part 1 length: 20 to 30 days casual, about 5 days continuous.
23.5 Taming difficulty: default for now, adjustable in Settings is the proposal for Module 13 (needs owner choice).
23.6 Lowest device: mid-range, 4 to 6 GB RAM, Vulkan capable, Android 7.0 or newer.
23.7 Credits screen listing CC-BY authors: accepted.
