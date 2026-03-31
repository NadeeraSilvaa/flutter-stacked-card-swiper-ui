# Night Pulse Mock

Night Pulse Mock is a Flutter-only **mock frontend** that recreates a premium, dark event-discovery experience with stacked swipe cards.

> This app is **not connected to a backend** and is intended only as a UI/interaction prototype.

## What This App Does

- Shows a cinematic dark event-discovery screen with layered gradients/glow background
- Displays a stacked card deck with visible depth (multiple cards peeking behind)
- Supports horizontal swipe gesture on the top card
- Animates card rotation, swipe-out transitions, and next-card promotion
- Keeps a fixed bottom navigation bar while cards animate independently
- Uses mock event data and placeholder network images

## Mock-Only Notice

This project is intentionally a dummy UI implementation:

- No authentication
- No APIs
- No persistent storage
- No real user/profile/events backend
- Bottom navigation items are visual only

## Project Structure

- `lib/main.dart` - app entry point and theme setup
- `lib/screens/discovery_screen.dart` - main screen composition
- `lib/widgets/card_swiper.dart` - swipe gesture + stack animation behavior
- `lib/widgets/event_card.dart` - event card UI
- `lib/widgets/premium_background.dart` - background visuals/glow layers
- `lib/widgets/bottom_nav_bar.dart` - fixed bottom menu UI
- `lib/models/event_model.dart` - mock event model and mock data list

## Run Locally

```bash
flutter pub get
flutter run
```

## Target

Built for mobile UI prototyping and animation reference matching.
