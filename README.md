# Product List App

A Flutter application that demonstrates a robust data fetching and caching system with multiple data sources.

## Features

### 🚀 Robust Data Fetching & Caching System

The app implements a sophisticated data repository layer that handles multiple data sources intelligently:

#### Data Sources
1. **Local Cache (Source 1)**: In-memory cache for instant data access
2. **Remote API (Source 2)**: Simulated network API with configurable delay and failure rate

#### Data Fetching Strategy
- **Immediate Cache Display**: Shows cached data instantly on app launch
- **Concurrent Network Fetch**: Initiates network request immediately after cache display
- **Intelligent Updates**: Updates UI with fresh data when network response arrives
- **Graceful Fallbacks**: Uses cached data if network fails

#### Advanced Features
- **Data Staleness Detection**: Cache considered stale after 5 minutes
- **Error Handling**: Graceful fallback to cached data on network failures
- **State Management**: Clear loading states with visual indicators
- **Pull-to-Refresh**: Manual refresh capability

### 🎨 Modern UI Components

#### Base Widgets
- `BaseLoadingWidget`: Customizable loading indicators
- `BaseErrorWidget`: Error display with retry functionality
- `BaseEmptyWidget`: Empty state displays
- `BaseStatusIndicator`: Status badges with icons
- `BaseCard`: Consistent card styling
- `BaseSnackBar`: Utility for showing notifications

#### Product Display
- Beautiful product cards with images
- Stock status indicators
- Rating and review display
- Price formatting
- Category labels

### 📱 User Experience

#### Loading States
- "Loading from cache..." - Initial cache load
- "Fetching from network..." - Network request in progress
- "Up-to-date" - Fresh data loaded

#### Error Handling
- Network failure notifications
- Retry functionality
- Fallback to cached data
- User-friendly error messages

#### Visual Feedback
- Status indicators in app bar
- Loading spinners
- Success/error snackbars
- Pull-to-refresh functionality

## Architecture

### Core Components

```
lib/
├── models/
│   └── product.dart          # Product data model
├── data/
│   └── product_repository.dart # Data repository with caching
├── ui/
│   └── base_widgets.dart     # Reusable UI components
├── screens/
│   └── product_list_screen.dart # Main product list screen
└── main.dart                 # App entry point
```

### Data Flow

1. **App Launch**: Repository checks local cache
2. **Cache Hit**: Display cached data immediately
3. **Network Request**: Concurrently fetch fresh data
4. **Data Update**: Update cache and refresh UI
5. **Error Handling**: Fallback to cache if network fails

### Repository Features

- **Intelligent Caching**: 5-minute staleness threshold
- **Network Simulation**: 2-second delay with 10% failure rate
- **Stream-based Updates**: Real-time data flow
- **Error Recovery**: Graceful degradation
- **Cache Management**: Clear and refresh capabilities

## Technical Implementation

### Caching Strategy
```dart
class CacheEntry {
  final List<Product> data;
  final DateTime timestamp;
  
  bool get isStale => 
    DateTime.now().difference(timestamp).inMinutes >= 5;
}
```

### Data Fetching
```dart
Stream<List<Product>> getProducts() async* {
  // Yield cached data first
  if (_cache != null && !_cache!.isStale) {
    yield _cache!.data;
  }
  
  // Then fetch from network
  try {
    final networkData = await _fetchFromNetwork();
    _cache = CacheEntry(data: networkData, timestamp: DateTime.now());
    yield networkData;
  } catch (e) {
    // Fallback to cache if available
    if (_cache != null) yield _cache!.data;
    else rethrow;
  }
}
```

### State Management
```dart
enum LoadingState { 
  initial, 
  loadingFromCache, 
  fetchingFromNetwork, 
  loaded, 
  error 
}
```

## Getting Started

1. **Clone the repository**
2. **Install dependencies**: `flutter pub get`
3. **Run the app**: `flutter run`

## Testing Scenarios

### Network Conditions
- **Fast Network**: Data loads quickly from cache, then updates from network
- **Slow Network**: Cache provides instant data, network updates arrive later
- **No Network**: App gracefully falls back to cached data
- **Network Failure**: Error handling with retry options

### Cache Scenarios
- **Fresh Cache**: Data loads instantly
- **Stale Cache**: Triggers network refresh
- **Empty Cache**: Shows loading until network data arrives

## Performance Features

- **Instant Loading**: Cache provides immediate data access
- **Background Updates**: Network requests don't block UI
- **Memory Efficient**: In-memory cache with staleness detection
- **Error Resilient**: Multiple fallback strategies

## Future Enhancements

- Persistent cache storage (Hive/Isar)
- Offline-first architecture
- Background sync capabilities
- Advanced error recovery
- Analytics and monitoring
# task_go_dating
