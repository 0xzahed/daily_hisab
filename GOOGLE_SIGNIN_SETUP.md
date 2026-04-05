# Google Sign-In Setup Guide

## ⚠️ Important: Complete these steps for Google Sign-In to work

### Your SHA-1 Fingerprint:

```
F2:6E:49:16:C9:46:85:0D:2A:9A:FA:68:E3:98:E4:A9:45:14:50:52
```

---

## Step 1: Firebase Console Configuration

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **daily-hisab-88fb6**

### Enable Google Sign-In:

1. Navigate to **Authentication** → **Sign-in method**
2. Click on **Google**
3. **Enable** the toggle
4. Add support email (your email)
5. Click **Save**

---

## Step 2: Add SHA-1 to Firebase (CRITICAL for Android)

1. In Firebase Console, go to **Project Settings** (⚙️ icon)
2. Scroll down to **Your apps** section
3. Click on your Android app (com.example.dailyHisab)
4. Click **Add fingerprint**
5. Paste this SHA-1:
   ```
   F2:6E:49:16:C9:46:85:0D:2A:9A:FA:68:E3:98:E4:A9:45:14:50:52
   ```
6. Click **Save**

---

## Step 3: Download Updated google-services.json

1. After adding SHA-1, Firebase will generate a new **google-services.json**
2. Download it from **Project Settings** → **Your apps** → **Android app**
3. Replace the existing file at:
   ```
   /media/panda/Data1/daily_hisab/android/app/google-services.json
   ```

---

## Step 4: Test Google Sign-In

After completing above steps:

1. Stop the app completely
2. Run: `flutter clean`
3. Run: `flutter run -d 9cf4cd15`
4. Try **Continue with Google** button
5. Select your Google account
6. It should work! ✅

---

## Troubleshooting

### Error: "ClientID not set"

- Make sure you added the SHA-1 fingerprint to Firebase
- Download new google-services.json file
- Run `flutter clean` and rebuild

### Error: "Sign in failed"

- Check if Google Sign-In is enabled in Firebase Authentication
- Verify support email is set
- Make sure you're using the latest google-services.json

### Error: "API not enabled"

- Go to [Google Cloud Console](https://console.cloud.google.com/)
- Enable **Google+ API** for your project

---

## Alternative: Test with Email/Password First

Google Sign-In requires Firebase configuration. You can test the app with **Email/Password** authentication which is already working:

1. Click **Sign Up**
2. Enter Name, Email, Password
3. Create account
4. Login and test transactions

Google Sign-In can be configured later when needed.

---

## Current Status

✅ Google Sign-In button added  
✅ Code implementation complete  
⏳ Firebase configuration pending (follow steps above)  
✅ Email/Password authentication working

---

**Quick Setup Commands:**

```bash
# Get SHA-1 fingerprint (already done)
cd android && ./gradlew signingReport | grep SHA1

# Clean and rebuild after Firebase update
flutter clean
flutter pub get
flutter run -d 9cf4cd15
```
