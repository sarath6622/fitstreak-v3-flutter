# FitStreak v2 - Next.js Project Analysis for Flutter Migration

## Executive Summary
FitStreak is a fitness tracking application built with Next.js 15 that focuses on workout planning, exercise logging, and streak tracking. It uses Firebase as the backend, Groq AI for workout recommendations, and Tailwind CSS for styling. The project follows a feature-based architecture with clear separation of concerns.

---

## 1. OVERALL PROJECT STRUCTURE

### Tech Stack
- **Frontend Framework**: Next.js 15 (React 19)
- **Backend**: Firebase (Authentication + Firestore Database)
- **AI/ML**: Groq API for workout recommendations
- **UI Library**: shadcn/ui (Radix UI components)
- **Styling**: Tailwind CSS v4 + custom CSS variables
- **State Management**: React hooks + Context API (built-in)
- **Forms**: React Hook Form + Zod validation
- **Icons**: Lucide React, React Icons
- **Animations**: Framer Motion, Canvas Confetti
- **PWA**: next-pwa (service workers for offline support)
- **Notifications**: Firebase Cloud Messaging (FCM)

### Directory Organization (Feature-Based)
```
src/
├── app/                          # Next.js 15 App Router
│   ├── api/                      # Backend API routes
│   ├── workouts/                 # Workout pages
│   ├── diet/                     # Diet tracking
│   ├── profile/                  # User profile
│   ├── friends/                  # Social features
│   ├── page.tsx                  # Home page
│   └── layout.tsx                # Root layout
│
├── features/                     # Feature-based modules
│   ├── auth/                     # Authentication
│   ├── workout/                  # Workout management (largest feature)
│   ├── diet/                     # Diet tracking
│   ├── history/                  # Workout history
│   ├── profile/                  # User profile
│   ├── friends/                  # Social features
│   └── shared/                   # Shared resources
│       ├── ui/                   # shadcn/ui components
│       ├── components/           # Navbar, Layout, etc.
│       ├── services/             # Firebase operations
│       ├── hooks/                # Shared hooks
│       ├── utils/                # Helpers, validations
│       ├── types/                # TypeScript types
│       └── data/                 # Static exercise data
│
├── config/
│   └── firebase.ts               # Firebase configuration
└── constants/
```

---

## 2. FIRST TWO PAGES/ROUTES

### Page 1: Home Page (`/` - src/app/page.tsx)
**Purpose**: Dashboard showing user workout summary and metrics

**Key Features**:
- User authentication check (Firebase)
- Profile picture display with welcome message
- **Streak Tracker Component**: Shows current/longest streak and weekly progress
- **Workout Calendar**: Interactive monthly calendar with workout indicators
- **PR (Personal Record) Section**: Displays best lifts for each exercise
- Fade-in animations on load
- Navigation link to start workout

**Data Fetched**:
- User profile from Firestore (`users/{uid}`)
- All workouts from subcollection (`users/{uid}/workouts`)
- Weekly frequency target from profile

**Key Components Used**:
- `StreakTracker`: Real-time streak calculation
- `WorkoutCalendar`: Date visualization
- `PRSection`: Exercise performance metrics
- Skeleton loaders for loading states

### Page 2: Workouts Page (`/workouts` - src/app/workouts/page.tsx)
**Purpose**: Workout planning and management hub

**Key Features**:
- Check if today has a workout plan
- **Today's Workout Card**: Shows if workout exists for today
- **Plan New Workout Button**: Expandable workout planner section
- **Suggestion Section**: AI-powered workout generator
  - Muscle group selector with history analysis
  - Duration selector (30-120 min)
  - Generate workout plan using Groq AI
  - Preview and save workout
- **Quick Actions**: Links to history and today's workout
- Conditional rendering based on plan existence
- Overwrite confirmation modal for existing workouts

**Data Flow**:
1. Check Firestore for today's workout plan
2. Fetch muscle group training history (when generator opens)
3. Call Groq API with selected muscle groups and duration
4. Save generated plan back to Firestore
5. Navigate to today's workout execution page

**Key Components Used**:
- `SuggestionSection`: Main workout generator component
- `MuscleGroupSelector`: Multi-select with training frequency hints
- `WorkoutPreviewModal`: Preview before saving
- `AILoader`: Animated loading state during AI generation

---

## 3. KEY FEATURES & FUNCTIONALITY

### Workout Management
1. **Plan Generation** (AI-Powered)
   - Analyzes user's last 7 workouts
   - Suggests personalized exercises based on muscle groups
   - Targets specific workout duration (30-120 min)
   - Respects progressive overload principles
   
2. **Workout Execution**
   - Exercise card display with details
   - Weight/reps input for each set
   - Rest timer between sets
   - Real-time completion meter
   - Save individual exercise logs
   - Session notes and duration tracking

3. **Workout History**
   - Calendar view of past workouts
   - Exercise history with progress charts
   - Filter by muscle group
   - View individual exercise progression

### Streak Tracking
- **Weekly Frequency Model**: Target workouts per week (default: 5)
- **Streak Calculation**: Consecutive weeks meeting target
- **Current vs Longest**: Dual streak metrics
- **This Week Progress**: Visual progress bar

### Data Structure

#### Firestore Collections
```
users/
├── {uid}/
│   ├── profile data
│   ├── weeklyFrequency: number
│   ├── workouts/
│   │   ├── {YYYY-MM-DD}/
│   │   │   ├── plans/
│   │   │   │   └── current/
│   │   │   │       ├── muscleGroups: string[]
│   │   │   │       └── exercises: ExerciseData[]
│   │   │   ├── date: string
│   │   │   ├── duration: number
│   │   │   ├── exercises: Exercise[]
│   │   │   └── createdAt: timestamp
│   │
│   ├── exerciseIndex/
│   │   └── {exerciseId}/
│   │       └── history: string[] (array of dates)
│
exercises/
├── {exerciseId}/
│   ├── name: string
│   ├── muscleGroup: string
│   ├── equipment: string[]
│   ├── difficulty: string
│   └── ... (metadata)
```

---

## 4. SHARED COMPONENTS, UTILITIES & STATE MANAGEMENT

### Shared Components (`/features/shared/components/`)
- **Navbar**: Bottom navigation (mobile) / Top navigation (desktop)
- **AuthenticatedLayout**: Wraps authenticated pages
- **ErrorBoundary**: Error handling
- **PageTransition**: Page animations
- **ServiceWorkerRegistrar**: PWA registration
- **AILoader**: Animated loading spinner
- **StatCard**: Reusable stat display card

### Shared UI Components (`/features/shared/ui/`)
Radix UI-based shadcn components:
- Button, Card, Dialog, Input, Label
- Select, Slider, Accordion, Alert
- Tooltip, Popover, Progress, Command
- Skeleton, Sonner (Toast notifications)

### State Management Approach
- **React Hooks**: useState for local state
- **useRouter**: Navigation state
- **usePathname**: Route awareness
- **Firebase Auth**: User authentication state
- **useEffect**: Side effects and data fetching
- **localStorage**: Client-side persistence (muscle summary caching)
- **No Redux/Zustand**: Simple application doesn't require global state management

### Key Utilities
```
validations.ts:
- Zod schemas for all API endpoints
- Request body and query param validation
- Consistent error handling

utils.ts:
- cn() helper for Tailwind classes
- Type utilities

notificationService.ts:
- Toast notifications (sonner)
- Push notification handling (FCM)

workoutService.ts:
- Firestore queries and mutations
- Streak calculations
- Exercise history analysis
```

### Shared Hooks
```
useFCM.ts:
- Firebase Cloud Messaging setup
- Push notification listeners
- Registration token management
```

---

## 5. STYLING APPROACH

### Primary System: Tailwind CSS v4
- Utility-first CSS framework
- Dark mode enabled via class strategy
- Custom color palette with CSS variables

### Custom CSS Variables (`globals.css`)
```css
Dark theme colors:
--background: oklch(0.145 0 0)        # Dark gray background
--foreground: oklch(0.985 0 0)        # Light text
--card: oklch(0.205 0 0)              # Card backgrounds
--primary: oklch(0.922 0 0)           # Light accents
--accent: oklch(0.269 0 0)            # Muted accents
--destructive: oklch(0.704 0.191 22)  # Red for errors
--sidebar: oklch(0.205 0 0)           # Sidebar backgrounds
--chart-1 through --chart-5           # Chart colors
```

### Component Styling Patterns
- **CSS Classes**: Inline Tailwind with clsx/cn() for conditionals
- **No CSS Modules**: All styling via Tailwind utilities
- **Animations**: Framer Motion for complex animations, Tailwind for transitions
- **Responsive Design**: Mobile-first with `sm:`, `md:`, `lg:` breakpoints
- **Safe Area Handling**: Uses `env(safe-area-inset-*)` for mobile notch support

### Example Theme Integration
```tsx
// Cards use CSS variables
<div className="bg-[var(--card-background)] border border-[var(--card-border)]">
  
// Color gradients
<div className="bg-gradient-to-r from-blue-500/10 to-blue-500/5">

// Animations
<div className="animate-in slide-in-from-top duration-300">
```

---

## 6. API CALLS & DATA FETCHING PATTERNS

### API Architecture
- **Backend**: Firebase (NoSQL database + auth)
- **AI Service**: Groq API for workout recommendations
- **Food Database**: OpenFoodFacts API for nutrition info
- **Custom Routes**: Next.js API routes for server-side logic

### Key API Endpoints

#### Workout APIs
```
POST /api/recommend
- Input: userId, muscleGroups[], duration
- Uses Groq AI to generate personalized workout
- Returns: Array of Exercise objects

POST /api/save-workout
- Input: userId, muscleGroups[], workoutPlan[]
- Saves generated plan to Firestore
- Returns: { success: true }

POST /api/add-exercise
- Input: userId, dateStr, planId, exercise
- Adds single exercise to existing plan
- Returns: { success: true }

POST /api/edit-exercise
- Input: userId, dateStr, planId, exerciseIndex, updatedExercise
- Updates exercise in plan
- Returns: { success: true }

POST /api/delete-exercise
- Input: userId, dateStr, planId, exerciseId
- Removes exercise from plan
- Returns: { success: true }

POST /api/analyze-muscles
- Input: userId
- Analyzes workout history for muscle groups
- Returns: Array of MuscleSummary objects with last training date
```

#### Nutrition APIs
```
POST /api/food/save-meal
- Input: userId, mealType, foodName, nutrients
- Logs meal to today's nutrition
- Returns: { success: true }

GET /api/food/get-meals?userId=&date=
- Returns meals logged for date
- Returns: Array of Meal objects

GET /api/food/search?q=
- Searches OpenFoodFacts database
- Returns: Array of food items

POST /api/food/save-water
- Input: userId, amount (ml), date
- Logs water intake
- Returns: { success: true }

GET /api/food/get-water?userId=&date=
- Returns water intake for date
- Returns: { totalMl: number }
```

### Data Fetching Patterns

#### Pattern 1: useEffect with Firebase Direct Access
```tsx
useEffect(() => {
  const fetchData = async () => {
    const snapshot = await getDocs(collection(db, "users", uid, "workouts"));
    // Process data
  };
  fetchData();
}, []);
```

#### Pattern 2: API Route with Request Body
```tsx
const response = await fetch("/api/recommend", {
  method: "POST",
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify({ userId, muscleGroups, duration }),
});
const data = await response.json();
```

#### Pattern 3: API Route with Query Parameters
```tsx
const response = await fetch(`/api/food/get-meals?userId=${uid}&date=${date}`);
const data = await response.json();
```

### Error Handling
- Validation with Zod before API calls
- HTTP error status codes (400, 500)
- JSON error responses with details
- Toast notifications (sonner) for user feedback
- Try-catch blocks for async operations

### Caching Strategy
- **Client-side**: localStorage for muscle group analysis (daily invalidation)
- **Firebase Realtime**: No real-time listeners (polling approach)
- **No API response caching**: Each request fresh from backend

---

## 7. MIGRATION CONSIDERATIONS FOR FLUTTER

### Critical Features to Migrate

#### 1. Authentication
- Firebase Auth (Email/Password + Google Sign-In)
- User session management
- Redirect on auth state change

#### 2. Real-Time Data Operations
- Firestore queries (complex nested structures)
- Server timestamps
- Document reference management
- Array operations in Firestore

#### 3. AI Integration
- Groq API calls with structured prompts
- JSON parsing of AI responses
- Context building from historical data

#### 4. UI/UX Elements to Preserve
- Tab/bottom navigation with active states
- Smooth page transitions
- Skeleton loaders for async data
- Toast notifications
- Modal dialogs
- Calendar widget
- Progress bars and charts

#### 5. Responsive Design
- Mobile-first approach
- Safe area handling for notched devices
- Adaptive layouts

### Challenges & Solutions

#### Challenge 1: Firestore Data Structure Complexity
- **Issue**: Deep nested collections (workouts → date → plans)
- **Solution**: Use Firebase Flutter plugin with proper query patterns

#### Challenge 2: AI Response Parsing
- **Issue**: Groq returns JSON that needs validation
- **Solution**: Use same Zod schemas or equivalent validation in Dart

#### Challenge 3: Service Workers (PWA)
- **Issue**: Next.js uses service workers for offline support
- **Solution**: Implement Flutter offline persistence with Hive/SQLite

#### Challenge 4: Styling Consistency
- **Issue**: Tailwind's utility-first approach is web-specific
- **Solution**: Map Tailwind values to Flutter Color/TextStyle
- **CSS Variables Mapping**:
  ```
  --card: oklch(0.205 0 0)          → Color.fromARGB(255, 52, 52, 52)
  --foreground: oklch(0.985 0 0)    → Color.fromARGB(255, 251, 251, 251)
  --primary: oklch(0.922 0 0)       → Color.fromARGB(255, 235, 235, 235)
  --destructive: oklch(0.704...)    → Colors.red[400]
  ```

#### Challenge 5: Component Library
- **Issue**: shadcn/ui (React) not available for Flutter
- **Solution**: Use Flutter packages like:
  - flutter_material_design: Material Design components
  - cupertino_icons: iOS-style components
  - custom_widget_lib: Build custom components matching design

#### Challenge 6: Form Handling
- **Issue**: React Hook Form not in Flutter
- **Solution**: Use:
  - flutter_form_builder
  - provider for form state
  - Custom Form widgets

#### Challenge 7: HTTP Client & API Management
- **Issue**: Fetch API on web maps to HTTP package in Flutter
- **Solution**: Use http package or dio for API calls with same validation logic

### Code Patterns to Preserve

```dart
// Pattern: API call with validation (Dart equivalent)
Future<WorkoutPlan> recommendWorkout(String userId, List<String> muscleGroups) async {
  final request = RecommendWorkoutRequest(
    userId: userId,
    muscleGroups: muscleGroups,
    duration: '60 min',
  );
  
  // Validate before sending
  request.validate(); // Using Equatable/Freezed
  
  final response = await _apiClient.post('/api/recommend', request.toJson());
  
  if (!response.statusCode.isSuccessful) {
    throw ApiException(response.body);
  }
  
  return WorkoutPlan.fromJson(response.body);
}
```

### File-by-File Migration Priority

**High Priority (Core Features)**:
1. Authentication system
2. Firestore data models and services
3. Home page (dashboard)
4. Workouts page (planning)
5. Workout execution (logging)
6. Streak calculation

**Medium Priority (Enhancement)**:
1. Workout history
2. Muscle group analysis
3. PR tracking
4. Calendar widget
5. Notifications

**Lower Priority (Nice-to-Have)**:
1. Diet tracking
2. Friends/social features
3. PWA offline support
4. Analytics

---

## Key Files Reference

### Entry Points
- `/src/app/page.tsx` - Home/Dashboard
- `/src/app/workouts/page.tsx` - Workout Planning
- `/src/app/layout.tsx` - Root Layout

### Core Services
- `/src/features/shared/services/workoutService.ts` - Firestore operations
- `/src/config/firebase.ts` - Firebase configuration
- `/src/features/shared/utils/validations.ts` - Zod schemas

### Key Components
- `/src/features/workout/components/index.tsx` - AI suggestion engine
- `/src/features/workout/components/StreakTracker.tsx` - Streak display
- `/src/features/shared/components/Navbar.tsx` - Navigation

### API Routes
- `/src/app/api/recommend/route.ts` - Workout generation
- `/src/app/api/save-workout/route.ts` - Save workout plan
- `/src/app/api/analyze-muscles/route.ts` - History analysis

---

## Summary

FitStreak v2 is a well-structured fitness tracking app with:
- Clear feature-based architecture
- Firebase as the single source of truth
- AI-powered workout recommendations
- Comprehensive streak and progress tracking
- Mobile-friendly responsive design

The migration to Flutter will require:
1. Replicating Firebase integration
2. Building equivalent UI components
3. Converting API calls to Dart
4. Maintaining the same data validation patterns
5. Preserving the user experience and animations

The feature complexity is moderate, with AI integration being the main technical challenge.

