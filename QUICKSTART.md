# Quick Start Guide

Get your Supabase Flutter User Management app running in 5 minutes!

## Step 1: Install Flutter Dependencies

```bash
flutter pub get
```

## Step 2: Create Supabase Project

1. Go to https://supabase.com/dashboard
2. Click **"New Project"**
3. Fill in:
   - Project name: `flutter-user-management`
   - Database password: (create a strong password)
   - Region: (choose closest to you)
4. Click **"Create new project"** and wait 1-2 minutes

## Step 3: Set Up Database

1. In your Supabase project, go to **SQL Editor**
2. Click **"User Management Starter"** (under Community > Quickstarts)
3. Click **"Run"**
4. You should see: "Success. No rows returned"

## Step 4: Get Your Supabase Credentials

1. In Supabase Dashboard, go to **Settings** (gear icon) > **API**
2. Copy two values:
   - **Project URL** (looks like: `https://xxxxx.supabase.co`)
   - **anon public** key (under Project API keys)

## Step 5: Update Your App

Open `lib/main.dart` and replace:

```dart
await Supabase.initialize(
  url: 'YOUR_SUPABASE_URL',          // Paste your Project URL here
  anonKey: 'YOUR_SUPABASE_PUBLISHABLE_KEY',  // Paste your anon key here
);
```

## Step 6: Configure Authentication Redirect

1. In Supabase Dashboard, go to **Authentication** > **URL Configuration**
2. Under **Redirect URLs**, click **"Add URL"**
3. Add: `io.supabase.flutterquickstart://login-callback/`
4. Click **"Save"**

## Step 7: Set Up Storage for Avatars

1. In Supabase Dashboard, go to **Storage**
2. Click **"Create a new bucket"**
3. Name it: `avatars`
4. Make it **Public** (toggle the switch)
5. Click **"Create bucket"**

## Step 8: Run the App!

### For Android/iOS:
```bash
flutter run
```

### For Web:
```bash
flutter run -d chrome
```

### For specific device:
```bash
# List devices
flutter devices

# Run on specific device
flutter run -d <device-id>
```

## Step 9: Test It Out!

1. Enter your email address
2. Click **"Send Magic Link"**
3. Check your email
4. Click the magic link
5. You'll be redirected to the app
6. Update your profile!

## Troubleshooting

### "Supabase URL/Key not configured"
- Make sure you replaced `YOUR_SUPABASE_URL` and `YOUR_SUPABASE_PUBLISHABLE_KEY` in `lib/main.dart`

### Magic link doesn't redirect to app
- Verify the redirect URL in Supabase Dashboard matches: `io.supabase.flutterquickstart://login-callback/`
- On iOS simulator, try on a physical device
- On Android, make sure your AndroidManifest.xml is properly configured

### Profile doesn't load
- Confirm you ran the SQL script in Step 3
- Check Supabase Dashboard > Table Editor > profiles table exists

### Can't upload avatar
- Make sure the `avatars` bucket exists and is set to **Public**
- Check Supabase Dashboard > Storage

### Flutter pub get fails
- Make sure you have Flutter installed: `flutter doctor`
- Check your internet connection
- Try: `flutter pub cache repair`

## What's Next?

✅ You now have a working user management app!

Try these next steps:
- Add more profile fields (bio, location, etc.)
- Customize the theme colors
- Add password authentication
- Implement user settings
- Add social login (Google, GitHub, etc.)

## Need Help?

- 📖 Read the full [README.md](README.md)
- 🏗️ Check the [ARCHITECTURE.md](ARCHITECTURE.md) for code details
- 📚 Visit [Supabase Docs](https://supabase.com/docs)
- 💬 Join [Supabase Discord](https://discord.supabase.com)

Happy coding! 🚀
