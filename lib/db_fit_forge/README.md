# FitForge Database Schema

## Database Tables

### 1. exercises
Store all exercises (built-in + user-created)

| Column | Type | Description |
|--------|------|-------------|
| id | INTEGER PRIMARY KEY | Auto-increment ID |
| name | TEXT NOT NULL | Exercise name |
| category | TEXT NOT NULL | Main category (chest, back, legs, etc.) |
| sub_category | TEXT | Sub-category (optional) |
| equipment_type | TEXT NOT NULL | Equipment type (machine, dumbbell, barbell, bodyweight) |
| difficulty | INTEGER | Difficulty level (1-5) |
| popularity | INTEGER | Popularity level (1-5) |
| image_url | TEXT | Exercise demonstration image URL |
| video_url | TEXT | Exercise video URL |
| key_points | TEXT | Key points (JSON array string) |
| precautions | TEXT | Precautions (JSON array string) |
| primary_muscles | TEXT | Primary muscles (JSON array string) |
| secondary_muscles | TEXT | Secondary muscles (JSON array string) |
| record_type | TEXT NOT NULL | Record type (sets_reps_weight, sets_reps, duration) |
| is_custom | INTEGER DEFAULT 0 | Whether user-created (0=built-in, 1=custom) |
| user_note | TEXT | User personal note |

**Indexes:**
- idx_exercises_category ON (category)
- idx_exercises_equipment ON (equipment_type)

---

### 2. exercise_alternatives
Store alternative exercises mapping

| Column | Type | Description |
|--------|------|-------------|
| id | INTEGER PRIMARY KEY | Auto-increment ID |
| exercise_id | INTEGER NOT NULL | Original exercise ID |
| alternative_exercise_id | INTEGER NOT NULL | Alternative exercise ID |

**Foreign Keys:**
- exercise_id → exercises(id) ON DELETE CASCADE
- alternative_exercise_id → exercises(id) ON DELETE CASCADE

---

### 3. training_plans
Store training plans (built-in plans)

| Column | Type | Description |
|--------|------|-------------|
| id | INTEGER PRIMARY KEY | Auto-increment ID |
| name | TEXT NOT NULL | Plan name |
| goal | TEXT NOT NULL | Training goal (muscle_gain, fat_loss) |
| difficulty | TEXT NOT NULL | Difficulty level (beginner, intermediate, advanced) |
| gender | TEXT NOT NULL | Target gender (male, female, both) |
| description | TEXT | Plan description |
| cover_image | TEXT | Plan cover image URL |
| introduction | TEXT | Plan introduction content |
| is_built_in | INTEGER DEFAULT 1 | Whether built-in plan (1=built-in, 0=custom) |

---

### 4. plan_versions
Store plan versions (gym, dumbbell, home, etc.)

| Column | Type | Description |
|--------|------|-------------|
| id | INTEGER PRIMARY KEY | Auto-increment ID |
| plan_id | INTEGER NOT NULL | Training plan ID |
| version_name | TEXT NOT NULL | Version name |
| version_type | TEXT NOT NULL | Version type (gym, barbell_dumbbell, dumbbell, home) |
| description | TEXT | Version description |
| cover_image | TEXT | Version cover image URL |
| effect_ranking | INTEGER NOT NULL | Effect ranking (1=best, larger=worse) |

**Foreign Keys:**
- plan_id → training_plans(id) ON DELETE CASCADE

---

### 5. plan_days
Store daily training schedule for each plan version

| Column | Type | Description |
|--------|------|-------------|
| id | INTEGER PRIMARY KEY | Auto-increment ID |
| version_id | INTEGER NOT NULL | Plan version ID |
| day_number | INTEGER NOT NULL | Day number in the plan |
| day_name | TEXT NOT NULL | Training day name (e.g., "Full Body A") |
| is_rest_day | INTEGER DEFAULT 0 | Whether rest day (0=training, 1=rest) |
| cover_image | TEXT | Day cover image URL |

**Foreign Keys:**
- version_id → plan_versions(id) ON DELETE CASCADE

---

### 6. plan_exercises
Store exercises for each training day

| Column | Type | Description |
|--------|------|-------------|
| id | INTEGER PRIMARY KEY | Auto-increment ID |
| day_id | INTEGER NOT NULL | Plan day ID |
| exercise_id | INTEGER NOT NULL | Exercise ID |
| order_index | INTEGER NOT NULL | Display order in the day |
| default_sets | INTEGER NOT NULL | Default number of sets |
| default_reps | INTEGER | Default reps per set (optional) |
| default_weight | REAL | Default weight in kg (optional) |

**Foreign Keys:**
- day_id → plan_days(id) ON DELETE CASCADE
- exercise_id → exercises(id) ON DELETE CASCADE

---

### 7. user_plans
Store user's active training plan

| Column | Type | Description |
|--------|------|-------------|
| id | INTEGER PRIMARY KEY | Auto-increment ID |
| plan_id | INTEGER NOT NULL | Training plan ID |
| version_id | INTEGER NOT NULL | Plan version ID |
| start_date | TEXT NOT NULL | Plan start date (ISO 8601 format) |
| end_date | TEXT | Plan end date (NULL if active) |
| completed_sessions | INTEGER DEFAULT 0 | Number of completed training sessions |
| current_day_index | INTEGER DEFAULT 0 | Current day index in the plan cycle |

**Foreign Keys:**
- plan_id → training_plans(id) ON DELETE CASCADE
- version_id → plan_versions(id) ON DELETE CASCADE

---

### 8. training_sessions
Store training session records

| Column | Type | Description |
|--------|------|-------------|
| id | INTEGER PRIMARY KEY | Auto-increment ID |
| session_name | TEXT NOT NULL | Session name |
| created_at | TEXT NOT NULL | Session creation time (ISO 8601 format) |
| duration_seconds | INTEGER NOT NULL | Total duration in seconds |
| calories_burned | INTEGER DEFAULT 0 | Estimated calories burned |
| color_tag | TEXT | Color tag for categorization |
| plan_id | INTEGER | Related training plan ID (NULL for free sessions) |
| day_id | INTEGER | Related plan day ID (NULL for free sessions) |

**Foreign Keys:**
- plan_id → training_plans(id) ON DELETE SET NULL
- day_id → plan_days(id) ON DELETE SET NULL

**Indexes:**
- idx_training_sessions_created_at ON (created_at)

---

### 9. session_exercises
Store exercises performed in a training session

| Column | Type | Description |
|--------|------|-------------|
| id | INTEGER PRIMARY KEY | Auto-increment ID |
| session_id | INTEGER NOT NULL | Training session ID |
| exercise_id | INTEGER NOT NULL | Exercise ID |
| order_index | INTEGER NOT NULL | Display order in the session |
| weight_feeling | TEXT | Weight feeling (easy, appropriate, heavy) |
| exercise_note | TEXT | Exercise note |

**Foreign Keys:**
- session_id → training_sessions(id) ON DELETE CASCADE
- exercise_id → exercises(id) ON DELETE CASCADE

**Indexes:**
- idx_session_exercises_session_id ON (session_id)

---

### 10. exercise_sets
Store set data for each exercise in a session

| Column | Type | Description |
|--------|------|-------------|
| id | INTEGER PRIMARY KEY | Auto-increment ID |
| session_exercise_id | INTEGER NOT NULL | Session exercise ID |
| set_number | INTEGER NOT NULL | Set number (1, 2, 3, ...) |
| weight | REAL | Weight in kg (optional) |
| reps | INTEGER | Number of reps (optional) |
| duration_seconds | INTEGER | Duration in seconds (for time-based exercises) |
| is_completed | INTEGER DEFAULT 1 | Whether the set is completed (0=incomplete, 1=complete) |

**Foreign Keys:**
- session_exercise_id → session_exercises(id) ON DELETE CASCADE

---

## Database Usage

### Initialization

```dart
import 'package:get/get.dart';
import 'db_fit_forge/data.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Get.putAsync(() => FitForgeDatabase().onInit());
  runApp(MyApp());
}
```

### Example Operations

```dart
final db = Get.find<FitForgeDatabase>();

// Get exercises by category
final exercises = await db.getExercisesByCategory('chest');

// Insert a new exercise
final exerciseId = await db.insertExercise(
  Exercise(
    name: 'Bench Press',
    category: 'chest',
    equipmentType: 'barbell',
    recordType: 'sets_reps_weight',
  ),
);

// Get training sessions
final sessions = await db.getTrainingSessions();

// Insert training session with exercises and sets
final sessionId = await db.insertTrainingSession(
  TrainingSession(
    sessionName: 'Upper Body',
    createdAt: DateTime.now().toIso8601String(),
    durationSeconds: 3600,
  ),
);

final sessionExerciseId = await db.insertSessionExercise(
  SessionExercise(
    sessionId: sessionId,
    exerciseId: 1,
    orderIndex: 0,
  ),
);

await db.insertExerciseSet(
  ExerciseSet(
    sessionExerciseId: sessionExerciseId,
    setNumber: 1,
    weight: 60.0,
    reps: 10,
  ),
);
```

---

## Data Flow

1. **Training Plan Selection:**
   - User selects plan → plan_versions → plan_days → plan_exercises
   - User starts training → Creates training_session with plan_id and day_id

2. **Training Execution:**
   - Create training_session record
   - For each exercise: create session_exercises record
   - For each set: create exercise_sets record

3. **Training History:**
   - Query training_sessions ordered by created_at DESC
   - Join with session_exercises and exercise_sets to get complete data

4. **Exercise Library:**
   - Query exercises filtered by category and equipment_type
   - Get alternative exercises via exercise_alternatives table

---

## Notes

- All date fields use ISO 8601 format strings (e.g., "2026-04-11T10:30:00.000Z")
- JSON arrays in TEXT fields should be encoded/decoded using `jsonEncode()` and `jsonDecode()`
- Foreign key constraints use CASCADE for automatic cleanup
- Indexes are created on frequently queried columns for performance
