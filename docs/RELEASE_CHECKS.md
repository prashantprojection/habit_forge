# Release checks

`release` branch mein merge karne se pehle ye sab pass hona chahiye. Merge hote hi GitHub Actions AAB banake Play Store pe bhej deta hai, aur neeche ka koi bhi check fail hua to run ruk jaata hai.

## 0. Pehle user se poochho

Release ka kaam shuru karte hi, kuch bhi badalne se pehle, user se ye poochho:

1. **Release type kya hai?**
   - **Major:** bada change, breaking change ya app ka naya daur.
   - **Minor:** naya feature ya normal change.
   - **Patch:** sirf bug fixes ya chhote sudhaar.
2. **"What's new" text:** pichhli release ke baad ke changes se ek draft banake dikhao aur user se confirm karo.

Jawaab ke hisaab se section 2 aur 3 karo.

## 1. Code gates

Teeno bina error ke chalne chahiye:

```powershell
flutter analyze
flutter test
flutter build appbundle --release
```

- `flutter analyze` mein ek bhi issue (info bhi) ho to CI fail hota hai.
- `test/` mein koi `*_test.dart` nahi hai to CI test skip kar deta hai. Tests hain to sab pass hone chahiye.
- Agar repo mein `scripts/verify_project.ps1` hai, to CI upar ke teeno ki jagah wahi chalata hai. Tab `./scripts/verify_project.ps1` chalao.

## 2. Release notes

File: `distribution/whatsnew/whatsnew-en-US` (Play pe "What's new").

- Isi PR mein badli honi chahiye. `release` ke last push se same rahi to run ruk jaata hai.
- Khaali na ho, `TODO` na ho, 500 characters se zyada na ho.
- Users ke liye likho ki kya naya hai, commit messages nahi.

## 3. Version

`pubspec.yaml` ka `version: MAJOR.MINOR.PATCH+N` hai. Section 0 ke release type ke hisaab se version name badlo (Semantic Versioning). Jo hissa badhe, usse neeche wale `0` ho jaate hain:

| Release type | Kya badhega | `1.4.2` se |
|---|---|---|
| Major | Pehla number, baaki `0` | `2.0.0` |
| Minor | Beech wala number, patch `0` | `1.5.0` |
| Patch | Aakhri number | `1.4.3` |

- `+N` (build number) mat chhedo. CI Play se sabse bada versionCode padhke +1 khud lagata hai.
- Version change isi release PR mein jaata hai, release notes ke saath.

## Run fail ho to

```powershell
gh run view --log-failed
```

| Log mein ye ho | Ye karo |
|---|---|
| `Release notes still contain TODO` / `are empty` | Notes mein asli text likho |
| `did not change since the last push` | Notes update karo. Bina change dobara chalana ho: `gh workflow run "Flutter Play Release" --ref release` |
| `characters; Play allows 500` | Notes chhote karo |
| `flutter analyze` / `flutter test` fail | Code theek karke dobara merge karo |
| `Gradle version ... is lower than Flutter's minimum` | Android Gradle setup (Gradle, AGP, Kotlin) Flutter version ke hisaab se upgrade karo |
| `No versionCode found on Play` | App ka pehla release Play Console pe haath se upload nahi hua |
| `Version code ... has already been used` | Usi waqt kisi ne haath se upload kiya. Run dobara chalao |

Run fail hone pe Play Store pe kuch nahi jaata.
