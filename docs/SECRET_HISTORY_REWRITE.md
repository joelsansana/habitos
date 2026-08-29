# Secret-leak history rewrite — BFG recipe

The audit (Q6 answer: full history rewrite) and the source-level fix
on `fix/secret-extraction` together leave one remaining step: scrubbing
the leaked secrets from historical commits.

## What leaked

| Commit-era | Path | Leaked value |
|---|---|---|
| pre-`fix/secret-extraction` | `android/app/build.gradle.kts` | `storePassword = "habitos123"` and `keyPassword = "habitos123"` (now extracted to `local.properties`) |
| pre-`fix/secret-extraction` | `lib/services/firebase_service.dart` | The web `FirebaseOptions(...)` block with API key + project IDs (now removed; web init is a no-op pending flutterfire configure) |

`key.jks` and `google-services.json` were never committed (the latter
is gitignored from day one).

## BFG recipe

BFG Repo-Cleaner rewrites history without touching the working tree of
the current HEAD. The flow below preserves the most recent
`fix/secret-extraction` commit (which already removed the secrets) and
strips the strings from older commits.

### 1. Install BFG

```bash
# Linux / macOS — Homebrew / Linuxbrew
brew install bfg

# Or grab the JAR directly
# https://rtyley.github.io/bfg-repo-cleaner/
```

### 2. Clone a fresh mirror

Working on the live clone risks corrupting the working tree if BFG
aborts. Mirror to a bare clone, scrub there, push back.

```bash
cd /tmp
git clone --mirror git@github.com:joelsansana/habitos.git habitos-mirror
cd habitos-mirror
```

### 3. Replace the secrets everywhere they appear

The strings BFG needs to find:

- `habitos123` (keystore password; appears twice in the old `build.gradle.kts`)
- `AIzaSyDRHItRZumZM2dQWIKdHxbCTREdPbMNQzE` (Firebase web API key)
- `habits-app-915f2` (Firebase project ID; appears multiple times)
- `1:66957835605:android:1e10ef9228c6bdda6403dc` (Firebase appId)

BFG's `--replace-text` rewrites every blob that contains a literal
match — ideal for short, distinctive strings. For the Firebase block
you can either replace each literal, or do a `git filter-branch`
pass to delete the whole inline `FirebaseOptions` block.

```bash
# Keystore password (most impactful)
bfg --replace-text <(printf 'habitos123\n') --no-blob-protection

# Firebase API key
bfg --replace-text <(printf 'AIzaSyDRHItRZumZM2dQWIKdHxbCTREdPbMNQzE\n')

# Project ID + appId
bfg --replace-text <(printf 'habits-app-915f2\n')
bfg --replace-text <(printf '1:66957835605:android:1e10ef9228c6bdda6403dc\n')
```

`--no-blob-protection` is required because some of the older commits
were signed; without it BFG aborts on the first signed commit rather
than skipping it.

### 4. Clean up

```bash
git reflog expire --expire=now --all
git gc --prune=now --aggressive
```

### 5. Force-push

```bash
git push --force --all
git push --force --tags  # only if you have tags pointing into rewritten history
```

### 6. Rotate the keystore (still required)

Even after the history rewrite, anyone who saw the leak before the
push should be considered in possession of the keystore password.
Rotate:

```bash
keytool -genkey -v -keystore ~/keystores/habitos-new.jks \
        -keyalg RSA -keysize 2048 -validity 10000 -alias habitos
```

Update `android/local.properties` with the new path + password. The
next release APK will be signed by the new key; Google Play handles
the key upgrade on upload (signature migration prompt).

### 7. Verify

```bash
# Clone fresh
git clone git@github.com:joelsansana/habitos.git habitos-verify
cd habitos-verify

# Grep should turn up nothing in any checked-out blob
git log --all -p | grep -E 'habitos123|AIzaSy' || echo OK

# But pack files may still contain the old blobs until BFG rewrites them.
# If `git log --all -p` is clean, you're done. If pack-grep finds a match,
# re-run steps 3–5.
git verify-pack -v .git/objects/pack/*.idx | grep -E 'habitos123|AIzaSy' || echo OK
```

## Why not git filter-branch?

`git filter-branch` is slower, runs out of memory on large repos, and
has no built-in text-replace semantics — you'd end up piping through
`sed` for each commit, which is exactly what BFG does but with less
safety. BFG is the standard tool for this kind of scrubbing.

## After the rewrite

- Notify any forks / collaborators that history changed.
- The commit SHAs of every commit before the rewrite will change;
  any open PRs will need to be rebased or closed-and-reopened.
- Tag the new HEAD as a checkpoint so future contributors can see
  when the rewrite happened.
