import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'db_fit_forge_entity.dart';
import 'db_fit_forge_seed.dart';
class FitForgeDatabase extends GetxService {
  static Database? _database;
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'fit_forge.db');
    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE workout_drafts (
          id TEXT PRIMARY KEY NOT NULL,
          payload TEXT NOT NULL,
          updated_at INTEGER NOT NULL
        )
      ''');
    }
    if (oldVersion < 3) {
      await backfillPlanExerciseDefaultWeights(db);
    }
  }
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        sub_category TEXT,
        equipment_type TEXT NOT NULL,
        difficulty INTEGER,
        popularity INTEGER,
        image_url TEXT,
        video_url TEXT,
        key_points TEXT,
        precautions TEXT,
        primary_muscles TEXT,
        secondary_muscles TEXT,
        record_type TEXT NOT NULL,
        is_custom INTEGER DEFAULT 0,
        user_note TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE exercise_alternatives (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        exercise_id INTEGER NOT NULL,
        alternative_exercise_id INTEGER NOT NULL,
        FOREIGN KEY (exercise_id) REFERENCES exercises (id) ON DELETE CASCADE,
        FOREIGN KEY (alternative_exercise_id) REFERENCES exercises (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE training_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        goal TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        gender TEXT NOT NULL,
        description TEXT,
        cover_image TEXT,
        introduction TEXT,
        is_built_in INTEGER DEFAULT 1
      )
    ''');
    await db.execute('''
      CREATE TABLE plan_versions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id INTEGER NOT NULL,
        version_name TEXT NOT NULL,
        version_type TEXT NOT NULL,
        description TEXT,
        cover_image TEXT,
        effect_ranking INTEGER NOT NULL,
        FOREIGN KEY (plan_id) REFERENCES training_plans (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE plan_days (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        version_id INTEGER NOT NULL,
        day_number INTEGER NOT NULL,
        day_name TEXT NOT NULL,
        is_rest_day INTEGER DEFAULT 0,
        cover_image TEXT,
        FOREIGN KEY (version_id) REFERENCES plan_versions (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE plan_exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        day_id INTEGER NOT NULL,
        exercise_id INTEGER NOT NULL,
        order_index INTEGER NOT NULL,
        default_sets INTEGER NOT NULL,
        default_reps INTEGER,
        default_weight REAL,
        FOREIGN KEY (day_id) REFERENCES plan_days (id) ON DELETE CASCADE,
        FOREIGN KEY (exercise_id) REFERENCES exercises (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE user_plans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        plan_id INTEGER NOT NULL,
        version_id INTEGER NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT,
        completed_sessions INTEGER DEFAULT 0,
        current_day_index INTEGER DEFAULT 0,
        FOREIGN KEY (plan_id) REFERENCES training_plans (id) ON DELETE CASCADE,
        FOREIGN KEY (version_id) REFERENCES plan_versions (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE training_sessions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_name TEXT NOT NULL,
        created_at TEXT NOT NULL,
        duration_seconds INTEGER NOT NULL,
        calories_burned INTEGER DEFAULT 0,
        color_tag TEXT,
        plan_id INTEGER,
        day_id INTEGER,
        FOREIGN KEY (plan_id) REFERENCES training_plans (id) ON DELETE SET NULL,
        FOREIGN KEY (day_id) REFERENCES plan_days (id) ON DELETE SET NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE session_exercises (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_id INTEGER NOT NULL,
        exercise_id INTEGER NOT NULL,
        order_index INTEGER NOT NULL,
        weight_feeling TEXT,
        exercise_note TEXT,
        FOREIGN KEY (session_id) REFERENCES training_sessions (id) ON DELETE CASCADE,
        FOREIGN KEY (exercise_id) REFERENCES exercises (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE exercise_sets (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        session_exercise_id INTEGER NOT NULL,
        set_number INTEGER NOT NULL,
        weight REAL,
        reps INTEGER,
        duration_seconds INTEGER,
        is_completed INTEGER DEFAULT 1,
        FOREIGN KEY (session_exercise_id) REFERENCES session_exercises (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE INDEX idx_exercises_category ON exercises (category)
    ''');
    await db.execute('''
      CREATE INDEX idx_exercises_equipment ON exercises (equipment_type)
    ''');
    await db.execute('''
      CREATE INDEX idx_training_sessions_created_at ON training_sessions (created_at)
    ''');
    await db.execute('''
      CREATE INDEX idx_session_exercises_session_id ON session_exercises (session_id)
    ''');
    await db.execute('''
      CREATE TABLE workout_drafts (
        id TEXT PRIMARY KEY NOT NULL,
        payload TEXT NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');
  }
  Future<List<Exercise>> getExercises() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query('exercises');
      return List.generate(maps.length, (i) => Exercise.fromMap(maps[i]));
    } catch (e) {
      print('Error getting exercises: $e');
      return [];
    }
  }
  Future<List<Exercise>> getExercisesByCategory(String category) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'exercises',
        where: 'category = ?',
        whereArgs: [category],
      );
      return List.generate(maps.length, (i) => Exercise.fromMap(maps[i]));
    } catch (e) {
      print('Error getting exercises by category: $e');
      return [];
    }
  }
  Future<List<Exercise>> getExercisesByEquipment(String equipmentType) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'exercises',
        where: 'equipment_type = ?',
        whereArgs: [equipmentType],
      );
      return List.generate(maps.length, (i) => Exercise.fromMap(maps[i]));
    } catch (e) {
      print('Error getting exercises by equipment: $e');
      return [];
    }
  }
  Future<List<Exercise>> searchExercises(String keyword) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'exercises',
        where: 'name LIKE ?',
        whereArgs: ['%$keyword%'],
      );
      return List.generate(maps.length, (i) => Exercise.fromMap(maps[i]));
    } catch (e) {
      print('Error searching exercises: $e');
      return [];
    }
  }
  Future<Exercise?> getExerciseById(int id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'exercises',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isEmpty) return null;
      return Exercise.fromMap(maps.first);
    } catch (e) {
      print('Error getting exercise by id: $e');
      return null;
    }
  }
  Future<int> insertExercise(Exercise exercise) async {
    try {
      final db = await database;
      return await db.insert('exercises', exercise.toMap());
    } catch (e) {
      print('Error inserting exercise: $e');
      return -1;
    }
  }
  Future<int> updateExercise(Exercise exercise) async {
    try {
      final db = await database;
      return await db.update(
        'exercises',
        exercise.toMap(),
        where: 'id = ?',
        whereArgs: [exercise.id],
      );
    } catch (e) {
      print('Error updating exercise: $e');
      return -1;
    }
  }
  Future<int> deleteExercise(int id) async {
    try {
      final db = await database;
      return await db.delete(
        'exercises',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('Error deleting exercise: $e');
      return -1;
    }
  }
  Future<List<Exercise>> getAlternativeExercises(int exerciseId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT e.* FROM exercises e
        INNER JOIN exercise_alternatives ea ON e.id = ea.alternative_exercise_id
        WHERE ea.exercise_id = ?
      ''', [exerciseId]);
      return List.generate(maps.length, (i) => Exercise.fromMap(maps[i]));
    } catch (e) {
      print('Error getting alternative exercises: $e');
      return [];
    }
  }
  Future<int> insertExerciseAlternative(ExerciseAlternative alternative) async {
    try {
      final db = await database;
      return await db.insert('exercise_alternatives', alternative.toMap());
    } catch (e) {
      print('Error inserting exercise alternative: $e');
      return -1;
    }
  }
  Future<List<TrainingPlan>> getTrainingPlans() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query('training_plans');
      return List.generate(maps.length, (i) => TrainingPlan.fromMap(maps[i]));
    } catch (e) {
      print('Error getting training plans: $e');
      return [];
    }
  }
  Future<List<TrainingPlan>> getTrainingPlansByGoalAndGender(
      String goal, String gender) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'training_plans',
        where: 'goal = ? AND (gender = ? OR gender = ?)',
        whereArgs: [goal, gender, 'both'],
      );
      return List.generate(maps.length, (i) => TrainingPlan.fromMap(maps[i]));
    } catch (e) {
      print('Error getting training plans by goal and gender: $e');
      return [];
    }
  }
  Future<TrainingPlan?> getTrainingPlanById(int id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'training_plans',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isEmpty) return null;
      return TrainingPlan.fromMap(maps.first);
    } catch (e) {
      print('Error getting training plan by id: $e');
      return null;
    }
  }
  Future<int> insertTrainingPlan(TrainingPlan plan) async {
    try {
      final db = await database;
      return await db.insert('training_plans', plan.toMap());
    } catch (e) {
      print('Error inserting training plan: $e');
      return -1;
    }
  }
  Future<List<PlanVersion>> getPlanVersions(int planId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'plan_versions',
        where: 'plan_id = ?',
        whereArgs: [planId],
        orderBy: 'effect_ranking ASC',
      );
      return List.generate(maps.length, (i) => PlanVersion.fromMap(maps[i]));
    } catch (e) {
      print('Error getting plan versions: $e');
      return [];
    }
  }
  Future<PlanVersion?> getPlanVersionById(int id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'plan_versions',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isEmpty) return null;
      return PlanVersion.fromMap(maps.first);
    } catch (e) {
      print('Error getting plan version by id: $e');
      return null;
    }
  }
  Future<int> insertPlanVersion(PlanVersion version) async {
    try {
      final db = await database;
      return await db.insert('plan_versions', version.toMap());
    } catch (e) {
      print('Error inserting plan version: $e');
      return -1;
    }
  }
  Future<List<PlanDay>> getPlanDays(int versionId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'plan_days',
        where: 'version_id = ?',
        whereArgs: [versionId],
        orderBy: 'day_number ASC',
      );
      return List.generate(maps.length, (i) => PlanDay.fromMap(maps[i]));
    } catch (e) {
      print('Error getting plan days: $e');
      return [];
    }
  }
  Future<PlanDay?> getPlanDayById(int id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'plan_days',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isEmpty) return null;
      return PlanDay.fromMap(maps.first);
    } catch (e) {
      print('Error getting plan day by id: $e');
      return null;
    }
  }
  Future<int> insertPlanDay(PlanDay day) async {
    try {
      final db = await database;
      return await db.insert('plan_days', day.toMap());
    } catch (e) {
      print('Error inserting plan day: $e');
      return -1;
    }
  }
  Future<List<PlanExercise>> getPlanExercises(int dayId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'plan_exercises',
        where: 'day_id = ?',
        whereArgs: [dayId],
        orderBy: 'order_index ASC',
      );
      return List.generate(maps.length, (i) => PlanExercise.fromMap(maps[i]));
    } catch (e) {
      print('Error getting plan exercises: $e');
      return [];
    }
  }
  Future<int> insertPlanExercise(PlanExercise exercise) async {
    try {
      final db = await database;
      return await db.insert('plan_exercises', exercise.toMap());
    } catch (e) {
      print('Error inserting plan exercise: $e');
      return -1;
    }
  }
  Future<int> updatePlanExercise(PlanExercise exercise) async {
    try {
      final db = await database;
      return await db.update(
        'plan_exercises',
        exercise.toMap(),
        where: 'id = ?',
        whereArgs: [exercise.id],
      );
    } catch (e) {
      print('Error updating plan exercise: $e');
      return -1;
    }
  }
  Future<int> deletePlanExercise(int id) async {
    try {
      final db = await database;
      return await db.delete(
        'plan_exercises',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('Error deleting plan exercise: $e');
      return -1;
    }
  }
  Future<UserPlan?> getActiveUserPlan() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'user_plans',
        where: 'end_date IS NULL',
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return UserPlan.fromMap(maps.first);
    } catch (e) {
      print('Error getting active user plan: $e');
      return null;
    }
  }
  Future<UserPlan?> getUserPlanForVersion(int versionId) async {
    try {
      final db = await database;
      final maps = await db.query(
        'user_plans',
        where: 'version_id = ? AND end_date IS NULL',
        whereArgs: [versionId],
        limit: 1,
      );
      if (maps.isEmpty) return null;
      return UserPlan.fromMap(maps.first);
    } catch (e) {
      print('Error getting user plan for version: $e');
      return null;
    }
  }
  Future<int> insertUserPlan(UserPlan plan) async {
    try {
      final db = await database;
      return await db.insert('user_plans', plan.toMap());
    } catch (e) {
      print('Error inserting user plan: $e');
      return -1;
    }
  }
  Future<int> updateUserPlan(UserPlan plan) async {
    try {
      final db = await database;
      return await db.update(
        'user_plans',
        plan.toMap(),
        where: 'id = ?',
        whereArgs: [plan.id],
      );
    } catch (e) {
      print('Error updating user plan: $e');
      return -1;
    }
  }
  Future<List<TrainingSession>> getTrainingSessions() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'training_sessions',
        orderBy: 'created_at DESC, id DESC',
      );
      return List.generate(
          maps.length, (i) => TrainingSession.fromMap(maps[i]));
    } catch (e) {
      print('Error getting training sessions: $e');
      return [];
    }
  }
  Future<List<TrainingSession>> getTrainingSessionsByName(
      String sessionName) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'training_sessions',
        where: 'session_name = ?',
        whereArgs: [sessionName],
        orderBy: 'created_at DESC, id DESC',
      );
      return List.generate(
          maps.length, (i) => TrainingSession.fromMap(maps[i]));
    } catch (e) {
      print('Error getting training sessions by name: $e');
      return [];
    }
  }
  Future<TrainingSession?> getTrainingSessionById(int id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'training_sessions',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isEmpty) return null;
      return TrainingSession.fromMap(maps.first);
    } catch (e) {
      print('Error getting training session by id: $e');
      return null;
    }
  }
  Future<int> insertTrainingSession(TrainingSession session) async {
    try {
      final db = await database;
      return await db.insert('training_sessions', session.toMap());
    } catch (e) {
      print('Error inserting training session: $e');
      return -1;
    }
  }
  Future<int> updateTrainingSession(TrainingSession session) async {
    try {
      final db = await database;
      return await db.update(
        'training_sessions',
        session.toMap(),
        where: 'id = ?',
        whereArgs: [session.id],
      );
    } catch (e) {
      print('Error updating training session: $e');
      return -1;
    }
  }
  Future<int> deleteTrainingSession(int id) async {
    try {
      final db = await database;
      return await db.delete(
        'training_sessions',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('Error deleting training session: $e');
      return -1;
    }
  }
  Future<List<SessionExercise>> getSessionExercises(int sessionId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'session_exercises',
        where: 'session_id = ?',
        whereArgs: [sessionId],
        orderBy: 'order_index ASC',
      );
      return List.generate(
          maps.length, (i) => SessionExercise.fromMap(maps[i]));
    } catch (e) {
      print('Error getting session exercises: $e');
      return [];
    }
  }
  Future<int> insertSessionExercise(SessionExercise exercise) async {
    try {
      final db = await database;
      return await db.insert('session_exercises', exercise.toMap());
    } catch (e) {
      print('Error inserting session exercise: $e');
      return -1;
    }
  }
  Future<int> updateSessionExercise(SessionExercise exercise) async {
    try {
      final db = await database;
      return await db.update(
        'session_exercises',
        exercise.toMap(),
        where: 'id = ?',
        whereArgs: [exercise.id],
      );
    } catch (e) {
      print('Error updating session exercise: $e');
      return -1;
    }
  }
  Future<int> deleteSessionExercise(int id) async {
    try {
      final db = await database;
      return await db.delete(
        'session_exercises',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('Error deleting session exercise: $e');
      return -1;
    }
  }
  Future<List<ExerciseSet>> getExerciseSets(int sessionExerciseId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'exercise_sets',
        where: 'session_exercise_id = ?',
        whereArgs: [sessionExerciseId],
        orderBy: 'set_number ASC',
      );
      return List.generate(maps.length, (i) => ExerciseSet.fromMap(maps[i]));
    } catch (e) {
      print('Error getting exercise sets: $e');
      return [];
    }
  }
  Future<int> insertExerciseSet(ExerciseSet set) async {
    try {
      final db = await database;
      return await db.insert('exercise_sets', set.toMap());
    } catch (e) {
      print('Error inserting exercise set: $e');
      return -1;
    }
  }
  Future<int> updateExerciseSet(ExerciseSet set) async {
    try {
      final db = await database;
      return await db.update(
        'exercise_sets',
        set.toMap(),
        where: 'id = ?',
        whereArgs: [set.id],
      );
    } catch (e) {
      print('Error updating exercise set: $e');
      return -1;
    }
  }
  Future<int> deleteExerciseSet(int id) async {
    try {
      final db = await database;
      return await db.delete(
        'exercise_sets',
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      print('Error deleting exercise set: $e');
      return -1;
    }
  }
  Future<void> insertExerciseSets(List<ExerciseSet> sets) async {
    try {
      final db = await database;
      final batch = db.batch();
      for (var set in sets) {
        batch.insert('exercise_sets', set.toMap());
      }
      await batch.commit(noResult: true);
    } catch (e) {
      print('Error batch inserting exercise sets: $e');
    }
  }
  Future<List<Map<String, dynamic>>> getExerciseHistory(int exerciseId) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.rawQuery('''
        SELECT
          ts.created_at,
          es.weight,
          es.reps,
          es.duration_seconds
        FROM exercise_sets es
        INNER JOIN session_exercises se ON es.session_exercise_id = se.id
        INNER JOIN training_sessions ts ON se.session_id = ts.id
        WHERE se.exercise_id = ?
        ORDER BY ts.created_at DESC, es.set_number ASC
      ''', [exerciseId]);
      return maps;
    } catch (e) {
      print('Error getting exercise history: $e');
      return [];
    }
  }
  Future<void> seedData(String exercisesJson) async {
    try {
      final db = await database;
      await seedDatabase(db, exercisesJson);
    } catch (e) {
      print('Error seeding database: $e');
    }
  }
  Future<Map<String, List<Exercise>>> getExercisesGroupedByEquipment(
      String category) async {
    try {
      final exercises = await getExercisesByCategory(category);
      final grouped = <String, List<Exercise>>{};
      for (final e in exercises) {
        grouped.putIfAbsent(e.equipmentType, () => []).add(e);
      }
      return grouped;
    } catch (e) {
      print('Error grouping exercises: $e');
      return {};
    }
  }
  Future<List<String>> getExerciseCategories() async {
    try {
      final db = await database;
      final maps = await db.rawQuery(
          'SELECT DISTINCT category FROM exercises ORDER BY category ASC');
      return maps.map((m) => m['category'] as String).toList();
    } catch (e) {
      print('Error getting categories: $e');
      return [];
    }
  }
  Future<void> updateExerciseNote(int exerciseId, String note) async {
    try {
      final db = await database;
      await db.update('exercises', {'user_note': note},
          where: 'id = ?', whereArgs: [exerciseId]);
    } catch (e) {
      print('Error updating exercise note: $e');
    }
  }
  Future<List<Map<String, dynamic>>> getPlanDayExercisesWithDetails(
      int dayId) async {
    try {
      final db = await database;
      return await db.rawQuery('''
        SELECT pe.id, pe.exercise_id, pe.order_index, pe.default_sets, pe.default_reps, pe.default_weight,
               e.name, e.category, e.equipment_type, e.image_url, e.record_type,
               e.primary_muscles, e.key_points, e.precautions, e.difficulty,
               e.secondary_muscles
        FROM plan_exercises pe
        INNER JOIN exercises e ON pe.exercise_id = e.id
        WHERE pe.day_id = ?
        ORDER BY pe.order_index ASC
      ''', [dayId]);
    } catch (e) {
      print('Error getting plan day exercises: $e');
      return [];
    }
  }
  Future<List<Exercise>> searchExercisesInCategory(
      String keyword, String category) async {
    try {
      final db = await database;
      final maps = await db.query('exercises',
          where: 'name LIKE ? AND category = ?',
          whereArgs: ['%$keyword%', category]);
      return maps.map((m) => Exercise.fromMap(m)).toList();
    } catch (e) {
      return [];
    }
  }
  Future<void> upsertWorkoutDraft(
      String id, String payloadJson, int updatedAtMs) async {
    final db = await database;
    await db.insert(
      'workout_drafts',
      {
        'id': id,
        'payload': payloadJson,
        'updated_at': updatedAtMs,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
  Future<void> deleteWorkoutDraft(String id) async {
    final db = await database;
    await db.delete('workout_drafts', where: 'id = ?', whereArgs: [id]);
  }
  Future<List<Map<String, dynamic>>> getAllWorkoutDrafts() async {
    final db = await database;
    return db.query('workout_drafts', orderBy: 'updated_at DESC');
  }
  Future<Map<String, dynamic>?> getWorkoutDraftById(String id) async {
    final db = await database;
    final rows =
        await db.query('workout_drafts', where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return rows.first;
  }
}
