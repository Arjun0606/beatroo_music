# 🎵 Beatroo - Social Network for Music Lovers

A viral iOS app for music lovers to track listening, share with friends, and compete on leaderboards. Built with SwiftUI and Firebase.

## 🚀 Features

- ✅ **Automatic Music Tracking** - Sync Spotify & Apple Music listening history
- ✅ **Live Now Playing Feed** - See what friends are listening to in real-time
- ✅ **Emoji Reactions** - React to friends' music with 6 custom emojis
- ✅ **Daily Review System** - Rate songs you listened to today and earn XP
- ✅ **Gamification** - 60 levels, 50+ achievements, 6 leaderboards
- ✅ **Beautiful Stats** - Genre breakdowns, top artists, listening time
- ✅ **Pro Subscription** - 1.5x XP boost, no ads, advanced features ($4.99/mo)
- ✅ **Push Notifications** - Daily reminders, achievement unlocks, reactions

## 📋 Prerequisites

Before you begin, ensure you have:

1. **Xcode 15.0+** with iOS 17.0+ SDK
2. **macOS 14.0+** (Sonoma or later)
3. **Apple Developer Account** ($99/year)
4. **Firebase Account** (free tier available)
5. **Spotify Developer Account** (free)

## 🛠️ Setup Instructions

### 1. Firebase Setup

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project named "Beatroo"
3. Add an iOS app with bundle ID: `com.yourcompany.beatroo`
4. Download `GoogleService-Info.plist`
5. Place it in `Beatroo/Beatroo/` directory

6. Enable Firebase services:
   - **Authentication**: Enable Email/Password and Apple Sign-In
   - **Firestore Database**: Create database in production mode
   - **Storage**: Enable for profile pictures

7. Set up Firestore Security Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId;
    }
    
    // Listening Sessions
    match /listening_sessions/{sessionId} {
      allow read: if request.auth != null;
      allow create: if request.auth.uid == request.resource.data.userID;
    }
    
    // Reactions
    match /reactions/{reactionId} {
      allow read: if request.auth != null;
      allow create: if request.auth.uid == request.resource.data.userID;
    }
    
    // Ratings
    match /ratings/{ratingId} {
      allow read: if request.auth != null;
      allow create: if request.auth.uid == request.resource.data.userID;
    }
    
    // Achievements
    match /unlocked_achievements/{achievementId} {
      allow read: if request.auth != null;
      allow create: if request.auth.uid == request.resource.data.userID;
    }
    
    // User Stats
    match /user_stats/{statId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null;
    }
  }
}
```

### 2. Spotify API Setup

1. Go to [Spotify Developer Dashboard](https://developer.spotify.com/dashboard)
2. Create a new app named "Beatroo"
3. Add redirect URI: `beatroo://spotify-callback`
4. Copy your **Client ID** and **Client Secret**
5. Update in `SpotifyManager.swift`:

```swift
private let clientID = "YOUR_SPOTIFY_CLIENT_ID"
private let clientSecret = "YOUR_SPOTIFY_CLIENT_SECRET"
```

### 3. Apple Music Setup

1. Enable **MusicKit** capability in Xcode:
   - Select your target → Signing & Capabilities
   - Click "+ Capability"
   - Add "MusicKit"
2. Request **Music User Token** from Apple Developer portal
3. No additional code changes needed (MusicKit is built-in)

### 4. App Store Connect Setup

1. Go to [App Store Connect](https://appstoreconnect.apple.com/)
2. Create a new app:
   - Name: Beatroo
   - Bundle ID: com.yourcompany.beatroo
   - SKU: BEATROO001
3. Set up **In-App Purchases**:
   - Monthly Subscription: `com.beatroo.pro.monthly` - $4.99/month
   - Annual Subscription: `com.beatroo.pro.annual` - $39.99/year
4. Update product IDs in `SubscriptionManager.swift`

### 5. Push Notifications Setup

1. Enable **Push Notifications** capability in Xcode
2. Create APNs Key in Apple Developer Portal:
   - Certificates, IDs & Profiles → Keys → Create a key
   - Enable "Apple Push Notifications service (APNs)"
   - Download `.p8` file
3. Upload to Firebase Console:
   - Project Settings → Cloud Messaging → APNs Authentication Key
   - Upload your `.p8` file

### 6. Background Modes

Already configured in Info.plist:
- Remote notifications
- Background fetch
- Background processing

Register background task in `AppDelegate` or `App.swift`:

```swift
BGTaskScheduler.shared.register(
    forTaskWithIdentifier: "com.beatroo.sync",
    using: nil
) { task in
    BackgroundSyncManager.shared.handleBackgroundSync(task: task as! BGAppRefreshTask)
}
```

### 7. Build & Run

1. Open `Beatroo.xcodeproj` in Xcode
2. Select your development team in Signing & Capabilities
3. Connect your iPhone or select a simulator
4. Click **Run** (⌘R)

## 📂 Project Structure

```
Beatroo/
├── BeatrooApp.swift              # Main app entry point
├── Models/                       # Data models
│   ├── User.swift
│   ├── ListeningSession.swift
│   ├── Rating.swift
│   ├── Achievement.swift
│   ├── Reaction.swift
│   └── ...
├── Views/                        # SwiftUI views
│   ├── Auth/                     # Authentication screens
│   ├── Onboarding/               # Onboarding flow
│   ├── Feed/                     # Feed & Now Playing
│   ├── Discover/                 # Friend discovery
│   ├── Stats/                    # Statistics dashboard
│   └── Profile/                  # User profile
├── Managers/                     # Business logic
│   ├── AuthenticationManager.swift
│   ├── UserManager.swift
│   ├── FirestoreManager.swift
│   ├── SpotifyManager.swift
│   ├── AppleMusicManager.swift
│   ├── BackgroundSyncManager.swift
│   ├── XPManager.swift
│   ├── AchievementManager.swift
│   ├── ReactionManager.swift
│   ├── SubscriptionManager.swift
│   ├── AdManager.swift
│   └── NotificationManager.swift
└── Resources/                    # Assets & config
    ├── Info.plist
    └── GoogleService-Info.plist
```

## 🎮 How It Works

### Music Tracking Flow

1. User connects Spotify/Apple Music during onboarding
2. App syncs listening history every 1 hour (active) or 4 hours (background)
3. Each track is saved as a `ListeningSession` in Firestore
4. Real-time feed shows friends' listening with live progress bars

### Gamification System

- **XP**: Earn XP by listening, rating songs, discovering artists
- **Levels**: 60 levels with increasing XP requirements
- **Achievements**: 50+ achievements across 5 categories
- **Leaderboards**: 6 leaderboards (3 free, 3 Pro)
- **Streak**: Daily listening streak with reminders

### Pro Subscription

- **1.5x XP Boost** (shown in feed with ⚡ badge)
- **No Ads** (banner and interstitial ads removed)
- **All 6 Leaderboards** (free users get 3)
- **Advanced Stats** (all-time data, not just monthly)
- **Ghost Mode** (listen privately)

## 🧪 Testing

### Test Accounts

Create test users in Firebase Console for testing:
- testuser1@beatroo.com / password123
- testuser2@beatroo.com / password123

### Simulating Music Playback

Since simulators can't access real Spotify/Apple Music:
1. Use mock data in development (already included)
2. Test on physical device for full experience
3. Use Spotify/Apple Music test accounts

### Testing Subscriptions

1. Enable Sandbox testing in App Store Connect
2. Create sandbox tester accounts
3. Sign in with sandbox account on device
4. Test purchases (no real charges)

## 📈 Deployment Checklist

Before launching:

- [ ] Replace all placeholder API keys
- [ ] Set up production Firebase project
- [ ] Configure RevenueCat for subscriptions (optional)
- [ ] Set up Google AdMob for ads
- [ ] Create App Store screenshots and preview video
- [ ] Write App Store description and keywords
- [ ] Set up TestFlight for beta testing
- [ ] Submit for App Store review

## 🐛 Troubleshooting

### Firebase won't connect
- Verify `GoogleService-Info.plist` is in correct location
- Check bundle ID matches Firebase iOS app

### Spotify OAuth fails
- Verify redirect URI is registered in Spotify Dashboard
- Check URL scheme in Info.plist matches

### Background sync not working
- Enable Background App Refresh in Settings
- Check that background modes are enabled in Xcode

### Notifications not received
- Request permission in app
- Upload APNs key to Firebase
- Test on physical device (won't work in simulator)

## 📝 TODO / Future Features

- [ ] Complete Daily Review swipe mode
- [ ] Advanced stats with charts (use Swift Charts)
- [ ] Shareable wrapped cards for Instagram Stories
- [ ] Friend recommendations algorithm
- [ ] Activity feed with ratings and achievements
- [ ] Cloud Functions for backend calculations
- [ ] Export data (CSV/JSON)
- [ ] Dark/Light mode toggle
- [ ] iPad support

## 🤝 Contributing

This is a production app. No contributions accepted.

## 📄 License

Proprietary - All Rights Reserved

## 🆘 Support

For issues:
1. Check Xcode console for detailed error logs
2. Verify all API keys are configured correctly
3. Ensure all Firebase services are enabled
4. Test on physical device, not just simulator

---

**Built with ❤️ and SwiftUI**

Target: 1M downloads in Month 1 🚀

