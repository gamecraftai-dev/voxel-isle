# Team decisions (brief). Placement is NOT here: it is CR-08, PENDING the owner.

## T-01 Real-device evidence route (2026-12-06)
Situation: 2 TestMu sessions remain (used for the M4 correction). Rules: free only, no cards, no trials that need card details.
Route, in order:
1. TestMu sessions 4 and 5: M4 correction evidence only.
2. Samsung Remote Test Lab (https://developer.samsung.com/remote-test-lab): real Galaxy devices, Samsung developer account, free. Sign up with the pre-approved free-account email; stop if any step asks for a card.
3. Firebase Test Lab on the Spark plan (https://firebase.google.com/docs/test-lab/usage-quotas-pricing): no payment method needed per Firebase pricing page; real devices, video and logcat artifacts. Stop if any step asks for a card.
4. Emulator is NOT available here (no /dev/kvm on the build box). If one is ever used it is labeled EMULATOR in every report and never counted as device evidence.
5. The final APK on the owner's own phone is the last real-device check.
Every pack states which route each piece of evidence came from.

## Bug fix 2026-12-06: collision missing on columns first built far away
Since the LOD change (commit 77b374a) a column built outside NEAR_RADIUS got no collision and never got it later, so the player could fall through terrain after walking toward a far-built column. tests/test_m3_walk.gd caught it (it failed from that commit on; I had not flagged the failure). Fix: columns within NEAR_RADIUS without collision are rebuilt with it (terrain_world.gd). Verified by the walk test on Linux only; not device-tested.
