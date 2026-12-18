# Play Store auto-release: setup

Ye setup ek baar karna hai. Uske baad `release` branch mein merge karte hi GitHub app ka AAB banake Play Store ke closed testing mein bhej dega. Production pe aap Play Console se khud promote karoge.

## Shuru karne se pehle

- App Play Console mein bani ho aur **ek release haath se upload ho chuki ho**. GitHub naya app nahi bana sakta, na pehla upload kar sakta hai.
- GitHub CLI install ho aur login ho: https://cli.github.com, phir `gh auth login`.

Saari commands repo folder mein PowerShell se chalani hain. Keys, passwords aur JSON kisi ko chat ya email pe mat bhejna.

## Step 1: Service account (Google Cloud)

Service account ek robot user hai jiske naam se GitHub Play pe upload karega. Pehle se hai (kisi aur app ke liye banaya tha) to wahi email aur JSON use karo aur Step 2 pe jao.

1. https://console.cloud.google.com kholo, Play Console owner wale Google account se.
2. Upar ke dropdown se project chuno. Koi project nahi hai to **New Project** se ek bana lo.
3. **APIs & Services > Library** mein `Google Play Android Developer API` kholo aur **Enable** dabao. **Manage** dikhe to pehle se enabled hai.
4. **IAM & Admin > Service Accounts > Create service account**. Naam do (jaise `github-play-upload`), role chhod do, **Done**.
5. Naye account ka email copy karo (`...@<project>.iam.gserviceaccount.com`).
6. Account kholo, **Keys > Add key > Create new key > JSON > Create**. JSON file download hogi. Ise repo folder mein mat rakhna.

## Step 2: Play Console mein permission

1. https://play.google.com/console ke home (saari apps wali list) pe left menu mein **Users and permissions** kholo.
2. Service account pehle se list mein hai to us pe click karo. Nahi hai to **Invite new users** dabao aur Step 1 wala email daalo.
3. **App permissions > Add app** mein ye app chuno aur do permission do: **Release apps to testing tracks** aur **View app information**.
4. **Invite user** (ya **Save changes**) dabao.

Permission lagne mein kabhi kabhi kuch ghante lagte hain.

## Step 3: Workflow repo mein daalo

1. `main` pe ye do files honi chahiye:
   - `.github/workflows/flutter-play-release.yml`
   - `distribution/whatsnew/whatsnew-en-US`, jisme is release ka "What's new" text ho (500 characters tak), jaise `Bug fixes and improvements.`
2. Inhe commit karke `main` pe push karo (ya PR se merge karo).
3. `main` se `release` branch banao:
   ```powershell
   git fetch origin
   git push origin origin/main:refs/heads/release
   ```

Abhi koi release nahi chalegi, kyunki `RELEASE_BRANCH` set nahi hai.

## Step 4: Upload keystore

Wahi `.jks` file chahiye jisse pehli release sign hui thi, saath mein store password, key alias (aksar `upload`) aur key password.

Sahi keystore hai ya nahi, check karo:
```powershell
keytool -list -v -keystore "C:\path\upload-keystore.jks" -alias upload
```
Isme aaya SHA-1, Play Console mein app ke **Test and release > App integrity > App signing** pe **Upload key certificate** wale SHA-1 se same hona chahiye. Alag hai to galat keystore hai.

## Step 5: GitHub secrets

Path apni files ke do. Jin commands mein value nahi di, wahan `gh` value poochega (type karte waqt dikhegi nahi).

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\path\upload-keystore.jks")) | gh secret set ANDROID_KEYSTORE_BASE64
gh secret set ANDROID_KEYSTORE_PASSWORD
gh secret set ANDROID_KEY_ALIAS
gh secret set ANDROID_KEY_PASSWORD
Get-Content -Raw "C:\path\service-account.json" | gh secret set PLAY_SERVICE_ACCOUNT_JSON
gh secret list
```
List mein ye 5 naam dikhne chahiye. versionCode workflow Play se khud padhta hai, uske liye kuch set nahi karna.

| Secret | Kya hai |
|---|---|
| `ANDROID_KEYSTORE_BASE64` | Upload keystore (`.jks`) file, base64 mein |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore ka store password |
| `ANDROID_KEY_ALIAS` | Keystore ke andar key ka naam |
| `ANDROID_KEY_PASSWORD` | Key password |
| `PLAY_SERVICE_ACCOUNT_JSON` | Step 1 wali service account JSON file ka poora content |

Local `android/key.properties` mein ye values pehle se hon to wahin se le sakte ho.

## Step 6: Test run (draft, kisi user tak nahi jaayega)

Variables batate hain ki release kab aur kahan jaaye:

| Variable | Kya karta hai | Test ke liye | Asli |
|---|---|---|---|
| `RELEASE_BRANCH` | Is branch pe push/merge hone pe hi release chalti hai. Set na ho to kabhi nahi chalti | `release` | `release` |
| `PLAY_TRACK` | Play ka kaunsa track: `internal`, `alpha` (closed testing), `beta` (open testing), `production` | `internal` | `alpha` |
| `PLAY_RELEASE_STATUS` | `draft` = Console mein ruki rahegi, aap dekh ke bhejoge. `completed` = seedha track pe live | `draft` | `completed` |

1. Test settings daalo:
   ```powershell
   gh variable set PLAY_TRACK --body internal
   gh variable set PLAY_RELEASE_STATUS --body draft
   gh variable set RELEASE_BRANCH --body release
   ```
2. Run chalao aur dekho (pehli baar 15 se 25 minute):
   ```powershell
   gh workflow run "Flutter Play Release" --ref release
   gh run watch
   ```
3. Play Console mein **Test and release > Testing > Internal testing** kholo. Wahan ek draft release dikhni chahiye. Dekh ke draft delete kar do.

## Step 7: Asli setup

```powershell
gh variable set PLAY_TRACK --body alpha
gh variable set PLAY_RELEASE_STATUS --body completed
```

Setup poora. Ab `release` mein har merge closed testing mein nayi release bhejega.

## Check: sab set hai ya nahi

```powershell
gh secret list
gh variable list
git ls-remote --heads origin release
```

- `gh secret list` mein Step 5 ke 5 secrets hone chahiye. Koi missing ho to Step 5 ki wahi line chalao.
- `gh variable list` mein `RELEASE_BRANCH`, `PLAY_TRACK`, `PLAY_RELEASE_STATUS` hone chahiye. Missing ho to Step 6/7 wali `gh variable set` line chalao.
- Teesri command `release` branch dikhaye. Kuch na dikhe to Step 3.3 chalao.
- GitHub secrets ki value wapas nahi dikhti. Galat daali ho to wahi command dobara chalao, purani value badal jaayegi.
