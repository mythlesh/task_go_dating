# Task Go Dating

A Flutter app that shows how to handle data from multiple sources with proper caching. Uses GetX for state management.

## How it works

The app loads data from cache first (so it's fast), then fetches fresh data from the network. If the network fails, it falls back to cached data.

**Repository Pattern**: The ProductRepository handles both cache and network data sources. It shows cached data immediately, then updates with fresh network data when available.

**GetX State Management**: I used GetX because it makes reactive updates simple. The ProductController manages the app state and automatically updates the UI when data changes.

**Caching**: Data is cached for 5 minutes. After that, it's considered stale and triggers a network refresh.

## Running the app

1. `flutter pub get`
2. `flutter run`

## Testing different states

- **Cache loading**: App shows "Loading from cache..." and displays data immediately
- **Network refresh**: Shows "Fetching from network..." as it gets fresh data
- **Error handling**: very few chance of network failure - shows error with retry button
- **Pull to refresh**: Swipe down to manually refresh
- **Status indicators**: App bar shows current state (orange=loading, green=success, red=error)

The network simulation has a 2-second delay so you can see the loading states. In a real app, you'd replace this with actual API calls.

This approach makes the app feel fast and handles network issues gracefully.
