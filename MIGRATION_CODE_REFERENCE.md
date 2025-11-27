# FitStreak v2 to Flutter Migration - Code Reference & Examples

## Quick Reference: Key Data Models

### Exercise Model
```typescript
interface Exercise {
  name: string;
  muscleGroup: string;
  subGroup?: string;
  equipment: string[];
  movementType?: string;
  difficulty?: string;
  secondaryMuscleGroups: string[];
  sets: number;
  reps: string | number;
  notes?: string;
  exerciseId?: string;
}
```

### Workout Session Model
```typescript
interface WorkoutSession {
  date: string; // YYYY-MM-DD
  duration: number; // minutes
  notes?: string;
  exercises: Exercise[];
}
```

### User Profile Model
```typescript
interface UserProfile {
  uid: string;
  email: string;
  displayName?: string;
  photoURL?: string;
  weeklyFrequency: number; // target workouts per week
  createdAt: Timestamp;
  updatedAt: Timestamp;
}
```

### Muscle Summary Model
```typescript
interface MuscleSummary {
  muscleGroup: string;
  lastTrained: string; // YYYY-MM-DD
  daysAgo: number;
}
```

---

## Core Component Implementations to Reference

### 1. Home Page - Key Logic

```typescript
// src/app/page.tsx
export default function Home() {
  const [user, setUser] = useState<User | null>(null);
  const [prs, setPrs] = useState<Record<string, number>>({});
  const [workouts, setWorkouts] = useState<WorkoutSession[]>([]);
  const [weeklyFrequency, setWeeklyFrequency] = useState<number | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const unsubscribe = onAuthStateChanged(auth, async (firebaseUser) => {
      setUser(firebaseUser);

      if (firebaseUser) {
        // Fetch all workouts for the user
        const workoutsRef = collection(db, "users", firebaseUser.uid, "workouts");
        const snapshot = await getDocs(workoutsRef);

        const workoutData: WorkoutSession[] = snapshot.docs.map((doc) => ({
          date: doc.id, // Document ID is the date
          duration: doc.data().duration || 0,
          notes: doc.data().notes || "",
          exercises: doc.data().exercises || [],
        }));

        setWorkouts(workoutData);
        setPrs(calculatePRs(workoutData));

        // Fetch user profile for weekly frequency
        const userRef = doc(db, "users", firebaseUser.uid);
        const userDoc = await getDoc(userRef);
        if (userDoc.exists()) {
          const profile = userDoc.data() as UserProfile;
          setWeeklyFrequency(profile.weeklyFrequency ?? null);
        }
      }

      setLoading(false);
    });

    return unsubscribe;
  }, []);

  // ... rest of component
}
```

### 2. Streak Calculation - Core Algorithm

```typescript
// src/features/shared/services/workoutService.ts
export function calculateWeeklyFrequencyStreak(
  dates: string[],
  weeklyFrequency: number
): { currentStreak: number; longestStreak: number; workoutsThisWeek: number } {
  if (!dates.length) {
    return { currentStreak: 0, longestStreak: 0, workoutsThisWeek: 0 };
  }

  const sortedDates = dates
    .map((d) => new Date(d))
    .sort((a, b) => a.getTime() - b.getTime());

  const startOfISOWeek = (date: Date) => {
    const d = new Date(date);
    const day = (d.getDay() + 6) % 7; // 0 = Monday
    d.setDate(d.getDate() - day);
    d.setHours(0, 0, 0, 0);
    return d;
  };

  const getYearWeek = (date: Date) => {
    const s = startOfISOWeek(date);
    const week1 = startOfISOWeek(new Date(s.getFullYear(), 0, 4));
    const diffDays = Math.round((s.getTime() - week1.getTime()) / 86400000);
    const weekNum = Math.floor(diffDays / 7) + 1;
    return `${s.getFullYear()}-W${weekNum}`;
  };

  // Group workouts by ISO week
  const weeksMap: Record<string, Date[]> = {};
  sortedDates.forEach((d) => {
    const key = getYearWeek(d);
    if (!weeksMap[key]) weeksMap[key] = [];
    weeksMap[key].push(d);
  });

  const sortedWeeks = Object.keys(weeksMap).sort((a, b) => {
    const [aYear, aWeek] = a.split("-W").map(Number);
    const [bYear, bWeek] = b.split("-W").map(Number);
    return aYear === bYear ? aWeek - bWeek : aYear - bYear;
  });

  let currentStreak = 0;
  let longestStreak = 0;
  const today = new Date();
  const currentWeekKey = getYearWeek(today);
  const workoutsThisWeek = weeksMap[currentWeekKey]?.length || 0;

  // Calculate streak: consecutive weeks with sufficient workouts
  for (let i = 0; i < sortedWeeks.length; i++) {
    const weekKey = sortedWeeks[i];
    const workouts = weeksMap[weekKey].length;

    if (weekKey !== currentWeekKey) {
      // Past weeks: reset if didn't meet target
      if (workouts >= weeklyFrequency) {
        currentStreak += workouts;
      } else {
        currentStreak = 0;
      }
    } else {
      // Current week: check if target is still achievable
      const daysLeft = 6; // simplified
      const stillPossible = workouts + daysLeft >= weeklyFrequency;
      if (workouts >= weeklyFrequency || stillPossible) {
        currentStreak += workouts;
      } else {
        currentStreak = 0;
      }
    }

    longestStreak = Math.max(longestStreak, currentStreak);
  }

  return { currentStreak, longestStreak, workoutsThisWeek };
}
```

### 3. AI Workout Generation Request

```typescript
// src/app/api/recommend/route.ts (simplified)
export async function POST(req: NextRequest) {
  const { userId, muscleGroups, duration } = await req.json();

  // Get user's last 7 workouts for context
  const previousWorkouts = await getWorkoutsForUser(userId, { limit: 7 });
  const exerciseList = await getExerciseNamesByMuscleGroup(muscleGroups);

  // Build workout history context
  const workoutSummary = previousWorkouts
    .map((w, i) => `${i + 1}) ${w.date} – ${w.muscleGroup} – ${w.sets} sets`)
    .join("\n");

  // Create prompt for Groq API
  const prompt = `
You are a virtual fitness coach.
Here are the user's last 7 workouts:

${workoutSummary}

Task:
Suggest a personalized workout plan for TODAY focused ONLY on: "${muscleGroups.join(", ")}".
The workout must last AT LEAST ${duration} minutes.
Available exercises: ${exerciseList}

Rules:
- Suggest realistic sets & reps based on user's history
- Make sure workout duration is AT LEAST ${duration} minutes
- Assume each set takes ~90 seconds (including rest)
- Return ONLY valid JSON array

Output Format:
[
  {
    "name": "Exercise Name",
    "muscleGroup": "Chest",
    "sets": 4,
    "reps": "8-10",
    "difficulty": "intermediate",
    ...
  }
]
`;

  const groq = new Groq({ apiKey: process.env.GROQ_API_KEY });
  const completion = await groq.chat.completions.create({
    model: "mixtral-8x7b-32768",
    messages: [{ role: "user", content: prompt }],
  });

  const recommendation = completion.choices[0]?.message?.content;
  return NextResponse.json({ recommendation });
}
```

### 4. Firestore Queries - Common Patterns

```typescript
// Pattern 1: Get all workouts for a user
const workoutsRef = collection(db, "users", userId, "workouts");
const snapshot = await getDocs(workoutsRef);
const dates = snapshot.docs.map(doc => doc.id); // doc IDs are dates

// Pattern 2: Get workout for specific date
const workoutRef = doc(db, "users", userId, "workouts", dateStr);
const workoutSnap = await getDoc(workoutRef);
const workout = workoutSnap.data();

// Pattern 3: Get today's workout plan
const today = new Date().toISOString().split("T")[0];
const plansRef = collection(db, "users", userId, "workouts", today, "plans");
const plansSnap = await getDocs(plansRef);
const plan = plansSnap.docs[0]?.data();

// Pattern 4: Save/Update workout
const workoutRef = doc(db, "users", userId, "workouts", dateStr);
await setDoc(workoutRef, {
  date: dateStr,
  duration: 60,
  exercises: [...],
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
}, { merge: true });

// Pattern 5: Get exercise history for user
const userRef = doc(db, "users", userId, "exerciseIndex", exerciseId);
const userSnap = await getDoc(userRef);
const history = userSnap.data()?.history; // Array of dates
```

### 5. Form Validation (Zod Schemas)

```typescript
// src/features/shared/utils/validations.ts
import { z } from 'zod';

export const exerciseSchema = z.object({
  name: z.string().min(1).max(200),
  muscleGroup: z.string().min(1).max(100),
  subGroup: z.string().optional().nullable(),
  equipment: z.array(z.string()).optional().default([]),
  movementType: z.string().optional().nullable(),
  difficulty: z.string().optional().nullable(),
  sets: z.number().int().min(1).max(20).optional().nullable(),
  reps: z.union([z.string(), z.number()]).optional().nullable(),
  notes: z.string().optional().nullable(),
});

export const recommendWorkoutSchema = z.object({
  userId: z.string().min(1),
  muscleGroups: z.array(z.string()).min(1).max(8).optional(),
  duration: z.union([z.string(), z.number()]).optional(),
});

export function validateRequestBody<T>(
  schema: z.ZodSchema<T>,
  data: unknown
): { success: true; data: T } | { success: false; error: string } {
  try {
    const validated = schema.parse(data);
    return { success: true, data: validated };
  } catch (error) {
    if (error instanceof z.ZodError) {
      const errorMessage = error.errors
        .map(e => `${e.path.join('.')}: ${e.message}`)
        .join(', ');
      return { success: false, error: errorMessage };
    }
    return { success: false, error: 'Validation failed' };
  }
}
```

### 6. Authentication Pattern

```typescript
// src/features/auth/components/Auth.tsx
const handleSubmit = async (e: React.FormEvent) => {
  e.preventDefault();
  setLoading(true);

  try {
    if (mode === "signup") {
      // Create new user
      await createUserWithEmailAndPassword(auth, email, password);
      
      // Initialize user profile in Firestore
      const newUserRef = doc(db, "users", auth.currentUser!.uid);
      await setDoc(newUserRef, {
        email,
        displayName: email.split("@")[0],
        weeklyFrequency: 5, // default
        createdAt: serverTimestamp(),
      });

      router.push("/setup-profile");
    } else {
      // Sign in existing user
      await signInWithEmailAndPassword(auth, email, password);
      router.push("/");
    }
  } catch (err: any) {
    setError(err.message);
  } finally {
    setLoading(false);
  }
};
```

### 7. Navigation with Auth State

```typescript
// src/features/shared/components/AuthenticatedLayout.tsx
const AuthenticatedLayout = ({ children }: { children: React.ReactNode }) => {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);
  const router = useRouter();

  useEffect(() => {
    const unsubscribe = onAuthStateChanged(auth, (currentUser) => {
      if (!currentUser) {
        router.push("/"); // Redirect to auth page
      }
      setUser(currentUser);
      setLoading(false);
    });

    return unsubscribe;
  }, [router]);

  if (loading) {
    return <LoadingSpinner />;
  }

  if (!user) {
    return null; // Will redirect via useEffect
  }

  return (
    <>
      <Navbar />
      <main className="pb-20 sm:pt-20">
        {children}
      </main>
    </>
  );
};
```

### 8. API Call Pattern (Client-Side)

```typescript
// src/features/workout/components/index.tsx
const handleGenerate = async () => {
  setLoading(true);
  setError(null);

  try {
    // Call API endpoint
    const res = await fetch("/api/recommend", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        userId: auth.currentUser?.uid,
        muscleGroups: selectedGroups,
        duration: selectedDuration,
      }),
    });

    if (!res.ok) {
      throw new Error("Failed to generate workout");
    }

    const data = await res.json();
    
    // Parse AI response
    const parsed = typeof data.recommendation === "string"
      ? JSON.parse(data.recommendation)
      : data.recommendation;

    // Validate response shape
    const exercises = exerciseSchema.array().parse(parsed);
    setWorkoutPlan(exercises);
    setShowPreview(true);
  } catch (err: any) {
    setError(err.message);
  } finally {
    setLoading(false);
  }
};

const handleSaveWorkout = async () => {
  setSaving(true);

  try {
    const res = await fetch("/api/save-workout", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        userId: auth.currentUser?.uid,
        muscleGroups: selectedGroups,
        workoutPlan: workoutPlan,
      }),
    });

    if (!res.ok) {
      throw new Error("Failed to save workout");
    }

    router.push("/workouts/todays-workouts");
  } catch (err: any) {
    setError(err.message);
  } finally {
    setSaving(false);
  }
};
```

---

## Flutter Equivalents

### Authentication (Firebase + Dart)
```dart
// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<UserCredential> signUpWithEmail(String email, String password) async {
    try {
      UserCredential userCredential =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Create user profile in Firestore
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'email': email,
        'displayName': email.split('@')[0],
        'weeklyFrequency': 5,
        'createdAt': FieldValue.serverTimestamp(),
      });

      return userCredential;
    } catch (e) {
      rethrow;
    }
  }

  Future<UserCredential> signInWithEmail(String email, String password) async {
    return await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();
}
```

### Firestore Service (Dart)
```dart
// lib/services/firestore_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all workouts for user
  Future<List<String>> getWorkoutDates(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('workouts')
          .get();

      return snapshot.docs.map((doc) => doc.id).toList();
    } catch (e) {
      rethrow;
    }
  }

  // Get workout for specific date
  Future<Map<String, dynamic>?> getWorkout(String userId, String dateStr) async {
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('workouts')
          .doc(dateStr)
          .get();

      return doc.data();
    } catch (e) {
      rethrow;
    }
  }

  // Save workout
  Future<void> saveWorkout(
    String userId,
    String dateStr,
    Map<String, dynamic> workoutData,
  ) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('workouts')
          .doc(dateStr)
          .set(
            {
              ...workoutData,
              'updatedAt': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
    } catch (e) {
      rethrow;
    }
  }
}
```

### Streak Calculation (Dart)
```dart
// lib/services/streak_service.dart
class StreakService {
  static const int daysPerWeek = 7;

  static StreakData calculateWeeklyFrequencyStreak(
    List<String> dates,
    int weeklyFrequency,
  ) {
    if (dates.isEmpty) {
      return StreakData(currentStreak: 0, longestStreak: 0, workoutsThisWeek: 0);
    }

    final sortedDates = dates
        .map((d) => DateTime.parse(d))
        .toList()
      ..sort((a, b) => a.compareTo(b));

    Map<String, List<DateTime>> weeksMap = {};

    for (var date in sortedDates) {
      String weekKey = _getWeekKey(date);
      if (!weeksMap.containsKey(weekKey)) {
        weeksMap[weekKey] = [];
      }
      weeksMap[weekKey]!.add(date);
    }

    final sortedWeeks = weeksMap.keys.toList()..sort();

    int currentStreak = 0;
    int longestStreak = 0;
    final now = DateTime.now();
    final currentWeekKey = _getWeekKey(now);
    final workoutsThisWeek = weeksMap[currentWeekKey]?.length ?? 0;

    for (int i = 0; i < sortedWeeks.length; i++) {
      String weekKey = sortedWeeks[i];
      int workouts = weeksMap[weekKey]!.length;

      if (weekKey != currentWeekKey) {
        if (workouts >= weeklyFrequency) {
          currentStreak += workouts;
        } else {
          currentStreak = 0;
        }
      } else {
        final daysLeft = 6;
        final stillPossible = workouts + daysLeft >= weeklyFrequency;
        if (workouts >= weeklyFrequency || stillPossible) {
          currentStreak += workouts;
        } else {
          currentStreak = 0;
        }
      }

      longestStreak = max(longestStreak, currentStreak);
    }

    return StreakData(
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      workoutsThisWeek: workoutsThisWeek,
    );
  }

  static String _getWeekKey(DateTime date) {
    final iso = date.toIso8601String();
    // Simplified: just return year-week string
    return '${date.year}-W${_getWeekNumber(date)}';
  }

  static int _getWeekNumber(DateTime date) {
    final jan4 = DateTime(date.year, 1, 4);
    final daysBetween = date.difference(jan4).inDays;
    return (daysBetween / 7).floor() + 1;
  }
}

class StreakData {
  final int currentStreak;
  final int longestStreak;
  final int workoutsThisWeek;

  StreakData({
    required this.currentStreak,
    required this.longestStreak,
    required this.workoutsThisWeek,
  });
}
```

### API Call (Dio package)
```dart
// lib/services/api_service.dart
import 'package:dio/dio.dart';

class ApiService {
  final Dio _dio;

  ApiService(String baseUrl) : _dio = Dio(BaseOptions(baseUrl: baseUrl));

  Future<List<Exercise>> recommendWorkout({
    required String userId,
    required List<String> muscleGroups,
    required String duration,
  }) async {
    try {
      final response = await _dio.post(
        '/api/recommend',
        data: {
          'userId': userId,
          'muscleGroups': muscleGroups,
          'duration': duration,
        },
      );

      if (response.statusCode != 200) {
        throw ApiException('Failed to recommend workout');
      }

      final recommendation = response.data['recommendation'];
      final exercises = jsonDecode(recommendation) as List;
      
      return exercises
          .map((e) => Exercise.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiException(e.message ?? 'Network error');
    }
  }
}

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
  
  @override
  String toString() => message;
}
```

---

## Summary Table: TypeScript to Dart Mapping

| TypeScript | Dart | Notes |
|-----------|------|-------|
| `interface` | `class` with `@freezed` or `extends Equatable` | Use freezed_annotation for immutability |
| `async/await` | `async/await` | Same syntax |
| `Promise<T>` | `Future<T>` | Same async pattern |
| `fetch()` | `http.post()` or `dio.post()` | Use http or dio package |
| `JSON.parse()` | `jsonDecode()` | Use dart:convert |
| `useState` | `StatefulWidget` + `Provider` | Use provider or riverpod |
| `useEffect` | `initState()` + `dispose()` | Lifecycle methods |
| `Firestore.collection()` | `FirebaseFirestore.instance.collection()` | Same API |
| `serverTimestamp()` | `FieldValue.serverTimestamp()` | Same concept |
| `Zod` schema | `json_serializable` + validation | Use freezed for code generation |
| React component | Widget (Stateless or Stateful) | Core Flutter building block |
| Tailwind classes | Material/Cupertino theming + custom colors | Theme system |

---

## Key Implementation Notes

1. **Dates**: Always use `YYYY-MM-DD` format for consistency with Firestore document IDs
2. **Timestamps**: Use `serverTimestamp()` for created/updated fields
3. **User ID**: Always derive from `auth.currentUser?.uid` or equivalent
4. **Collections Structure**: Mirror the exact Firestore structure when querying
5. **Validation**: Keep validation logic on both client and server
6. **Error Handling**: Use specific exception types for different error scenarios
7. **Caching**: Use local storage (SharedPreferences in Flutter) for frequently accessed data

