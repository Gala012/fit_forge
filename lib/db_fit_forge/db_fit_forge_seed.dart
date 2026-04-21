import 'dart:convert';
import 'package:sqflite/sqflite.dart';
Future<void> seedDatabase(Database db, String exercisesJson) async {
  final result = await db.rawQuery('SELECT COUNT(*) as cnt FROM exercises');
  final count = result.first['cnt'] as int;
  if (count == 0) {
    final jsonData = jsonDecode(exercisesJson) as Map<String, dynamic>;
    final exercisesData = jsonData['exercises'] as List<dynamic>;
    final batch = db.batch();
    for (final e in exercisesData) {
      final img = e['image_url'] as String?;
      final imageUrl =
          (img != null && img.trim().isNotEmpty) ? img.trim() : null;
      batch.insert('exercises', {
        'name': e['name'] as String,
        'category': e['body_part'] as String,
        'equipment_type': e['equipment'] as String,
        'difficulty': e['difficulty'] as int,
        'key_points': jsonEncode(e['instructions']),
        'primary_muscles': e['target_muscle'] as String,
        'secondary_muscles': jsonEncode(e['secondary_muscles']),
        'record_type': e['record_type'] as String,
        'image_url': imageUrl,
        'is_custom': 0,
      });
    }
    await batch.commit(noResult: true);
    await _seedTrainingPlans(db);
  }
  await ensurePopularGenderPlans(db);
}
Future<int?> _getExId(Database db, String name) async {
  final r = await db.query('exercises',
      columns: ['id'], where: 'name = ?', whereArgs: [name], limit: 1);
  if (r.isEmpty) return null;
  return r.first['id'] as int;
}
double starterWeightKgForExerciseName(String name) {
  final n = name.toLowerCase();
  if (n.contains('deadlift')) return 60;
  if (n.contains('squat')) return 40;
  if (n.contains('incline') && n.contains('bench')) return 35;
  if (n.contains('bench')) return 40;
  if (n.contains('pulldown') || n.contains('row')) return 35;
  if (n.contains('calf')) {
    if (n.contains('lever') || n.contains('seated')) return 30;
    return 20;
  }
  if (n.contains('curl')) return 15;
  if (n.contains('triceps') ||
      (n.contains('extension') && !n.contains('bench'))) {
    return 20;
  }
  if (n.contains('overhead')) return 25;
  if (n.contains('delt')) return 15;
  if (n.contains('dumbbell')) {
    if (n.contains('press')) return 20;
    return 15;
  }
  if (n.contains('cable')) return 25;
  if (n.contains('lever')) return 35;
  if (n.contains('barbell')) return 30;
  return 20;
}
Future<void> _seedTrainingPlans(Database db) async {
  final plan1 = await db.insert('training_plans', {
    'name': 'Full Body',
    'goal': 'muscle',
    'difficulty': 'beginner',
    'gender': 'both',
    'description': '3-day full-body workout for beginners.',
    'introduction':
        'This plan is designed for beginners. Each session activates your '
            'entire body, building a solid foundation for advanced programs. '
            'Use light weight with higher reps to master form first.\n\n'
            'Train 3 days per week (Mon / Wed / Fri) with rest days in between.',
    'is_built_in': 1,
  });
  final v1 = await db.insert('plan_versions', {
    'plan_id': plan1,
    'version_name': 'Gym Version',
    'version_type': 'gym',
    'description': 'Full equipment, best results.',
    'effect_ranking': 1,
  });
  await _seedFullBodyDays(db, v1,
      dayAExercises: [
        'barbell full squat',
        'barbell bench press',
        'barbell bent over row',
        'barbell seated overhead press',
        'barbell curl',
        'lever seated calf raise',
      ],
      dayBExercises: [
        'barbell deadlift',
        'barbell incline bench press',
        'cable pulldown',
        'barbell rear delt raise',
        'barbell seated overhead triceps extension',
        'barbell standing leg calf raise',
      ]);
  final v2 = await db.insert('plan_versions', {
    'plan_id': plan1,
    'version_name': 'Dumbbell Version',
    'version_type': 'dumbbell',
    'description': 'Dumbbell & cable, home-gym friendly.',
    'effect_ranking': 2,
  });
  await _seedFullBodyDays(db, v2,
      dayAExercises: [
        'barbell full squat',
        'dumbbell bench press',
        'cable pulldown',
        'dumbbell alternate side press',
        'barbell curl',
        'dumbbell standing calf raise',
      ],
      dayBExercises: [
        'barbell deadlift',
        'dumbbell incline bench press',
        'cable low seated row',
        'barbell rear delt raise',
        'barbell seated overhead triceps extension',
        'dumbbell seated calf raise',
      ]);
  final plan2 = await db.insert('training_plans', {
    'name': 'Upper/Lower Split',
    'goal': 'muscle',
    'difficulty': 'beginner',
    'gender': 'both',
    'description': '4-day upper/lower split for beginners.',
    'introduction':
        'A classic 4-day upper/lower split that allows each muscle group '
            'to be trained twice per week with adequate recovery time. '
            'Ideal after completing the Full Body program.',
    'is_built_in': 1,
  });
  final v3 = await db.insert('plan_versions', {
    'plan_id': plan2,
    'version_name': 'Gym Version',
    'version_type': 'gym',
    'description': 'Full barbell & cable setup.',
    'effect_ranking': 1,
  });
  await _seedUpperLowerDays(db, v3);
  final plan3 = await db.insert('training_plans', {
    'name': 'Fat Loss Circuit',
    'goal': 'fat_loss',
    'difficulty': 'beginner',
    'gender': 'both',
    'description': '3-day circuit training for fat loss.',
    'introduction':
        'High-rep, low-rest circuit training designed to maximize calorie '
            'burn while preserving muscle. Each circuit covers multiple muscle '
            'groups to keep your heart rate elevated throughout.',
    'is_built_in': 1,
  });
  final v4 = await db.insert('plan_versions', {
    'plan_id': plan3,
    'version_name': 'Gym Version',
    'version_type': 'gym',
    'description': 'Full equipment circuit.',
    'effect_ranking': 1,
  });
  await _seedFatLossDays(db, v4);
  final plan4 = await db.insert('training_plans', {
    'name': 'PPL Split',
    'goal': 'muscle',
    'difficulty': 'intermediate',
    'gender': 'both',
    'description': 'Push/Pull/Legs 6-day program for intermediate lifters.',
    'introduction':
        'The Push/Pull/Legs split is one of the most popular intermediate '
            'programs. Each muscle group is trained twice per week for optimal '
            'hypertrophy. Requires 6 training days per week.',
    'is_built_in': 1,
  });
  final v5 = await db.insert('plan_versions', {
    'plan_id': plan4,
    'version_name': 'Gym Version',
    'version_type': 'gym',
    'description': 'Full barbell & cable setup.',
    'effect_ranking': 1,
  });
  await _seedPPLDays(db, v5);
}
Future<void> _seedFullBodyDays(
  Database db,
  int versionId, {
  required List<String> dayAExercises,
  required List<String> dayBExercises,
}) async {
  final dayNames = [
    'Full Body A',
    'Rest',
    'Full Body B',
    'Rest',
    'Full Body A',
    'Rest',
    'Rest',
  ];
  final isRest = [false, true, false, true, false, true, true];
  for (int i = 0; i < 7; i++) {
    final dayId = await db.insert('plan_days', {
      'version_id': versionId,
      'day_number': i + 1,
      'day_name': dayNames[i],
      'is_rest_day': isRest[i] ? 1 : 0,
    });
    if (!isRest[i]) {
      final exList = (i == 0 || i == 4) ? dayAExercises : dayBExercises;
      await _insertPlanExercises(db, dayId, exList);
    }
  }
}
Future<void> _seedUpperLowerDays(Database db, int versionId) async {
  final days = [
    {'name': 'Upper Body A', 'rest': false},
    {'name': 'Lower Body A', 'rest': false},
    {'name': 'Rest', 'rest': true},
    {'name': 'Upper Body B', 'rest': false},
    {'name': 'Lower Body B', 'rest': false},
    {'name': 'Rest', 'rest': true},
    {'name': 'Rest', 'rest': true},
  ];
  final upperAEx = [
    'barbell bench press',
    'barbell bent over row',
    'barbell seated overhead press',
    'barbell incline bench press',
    'barbell curl',
    'barbell seated overhead triceps extension',
  ];
  final lowerAEx = [
    'barbell full squat',
    'barbell deadlift',
    'barbell lunge',
    'lever seated calf raise',
  ];
  final upperBEx = [
    'cable bench press',
    'cable pulldown',
    'cable shoulder press',
    'cable incline bench press',
    'barbell drag curl',
    'barbell lying triceps extension',
  ];
  final lowerBEx = [
    'barbell hack squat',
    'barbell good morning',
    'barbell rear lunge',
    'barbell standing leg calf raise',
  ];
  for (int i = 0; i < days.length; i++) {
    final isRest = days[i]['rest'] as bool;
    final dayId = await db.insert('plan_days', {
      'version_id': versionId,
      'day_number': i + 1,
      'day_name': days[i]['name'],
      'is_rest_day': isRest ? 1 : 0,
    });
    if (!isRest) {
      List<String> exList;
      if (i == 0) { exList = upperAEx; }
      else if (i == 1) { exList = lowerAEx; }
      else if (i == 3) { exList = upperBEx; }
      else { exList = lowerBEx; }
      await _insertPlanExercises(db, dayId, exList);
    }
  }
}
Future<void> _seedFatLossDays(Database db, int versionId) async {
  final days = [
    {'name': 'Circuit A', 'rest': false},
    {'name': 'Rest', 'rest': true},
    {'name': 'Circuit B', 'rest': false},
    {'name': 'Rest', 'rest': true},
    {'name': 'Circuit A', 'rest': false},
    {'name': 'Rest', 'rest': true},
    {'name': 'Rest', 'rest': true},
  ];
  final circuitA = [
    'barbell full squat',
    'barbell bench press',
    'barbell bent over row',
    'barbell seated overhead press',
    'barbell lunge',
    'barbell curl',
  ];
  final circuitB = [
    'barbell deadlift',
    'barbell incline bench press',
    'cable pulldown',
    'cable lateral raise',
    'barbell rear lunge',
    'barbell seated overhead triceps extension',
  ];
  for (int i = 0; i < days.length; i++) {
    final isRest = days[i]['rest'] as bool;
    final dayId = await db.insert('plan_days', {
      'version_id': versionId,
      'day_number': i + 1,
      'day_name': days[i]['name'],
      'is_rest_day': isRest ? 1 : 0,
    });
    if (!isRest) {
      final exList = (i == 0 || i == 4) ? circuitA : circuitB;
      await _insertPlanExercises(db, dayId, exList, defaultSets: 4, defaultReps: 15);
    }
  }
}
Future<void> _seedPPLDays(Database db, int versionId) async {
  final days = [
    {'name': 'Push A', 'rest': false},
    {'name': 'Pull A', 'rest': false},
    {'name': 'Legs A', 'rest': false},
    {'name': 'Push B', 'rest': false},
    {'name': 'Pull B', 'rest': false},
    {'name': 'Legs B', 'rest': false},
    {'name': 'Rest', 'rest': true},
  ];
  final pushA = [
    'barbell bench press',
    'barbell incline bench press',
    'barbell seated overhead press',
    'barbell seated overhead triceps extension',
    'cable standing fly',
  ];
  final pullA = [
    'barbell bent over row',
    'cable pulldown',
    'barbell curl',
    'cable low seated row',
    'barbell rear delt raise',
  ];
  final legsA = [
    'barbell full squat',
    'barbell deadlift',
    'barbell lunge',
    'lever seated calf raise',
  ];
  final pushB = [
    'cable bench press',
    'cable incline bench press',
    'cable shoulder press',
    'cable alternate triceps extension',
    'cable low fly',
  ];
  final pullB = [
    'cable pulldown',
    'cable seated wide-grip row',
    'barbell drag curl',
    'barbell reverse curl',
    'cable rear delt row (with rope)',
  ];
  final legsB = [
    'barbell hack squat',
    'barbell good morning',
    'barbell rear lunge',
    'barbell standing leg calf raise',
  ];
  final exLists = [pushA, pullA, legsA, pushB, pullB, legsB];
  for (int i = 0; i < days.length; i++) {
    final isRest = days[i]['rest'] as bool;
    final dayId = await db.insert('plan_days', {
      'version_id': versionId,
      'day_number': i + 1,
      'day_name': days[i]['name'],
      'is_rest_day': isRest ? 1 : 0,
    });
    if (!isRest) {
      await _insertPlanExercises(db, dayId, exLists[i], defaultSets: 4);
    }
  }
}
Future<void> _insertPlanExercises(
  Database db,
  int dayId,
  List<String> names, {
  int defaultSets = 3,
  int defaultReps = 12,
}) async {
  for (int i = 0; i < names.length; i++) {
    final exId = await _getExId(db, names[i]);
    if (exId == null) continue;
    await db.insert('plan_exercises', {
      'day_id': dayId,
      'exercise_id': exId,
      'order_index': i,
      'default_sets': defaultSets,
      'default_reps': defaultReps,
      'default_weight': starterWeightKgForExerciseName(names[i]),
    });
  }
}
Future<void> backfillPlanExerciseDefaultWeights(Database db) async {
  final rows = await db.rawQuery('''
    SELECT pe.id AS id, e.name AS name
    FROM plan_exercises pe
    INNER JOIN exercises e ON e.id = pe.exercise_id
    WHERE pe.default_weight IS NULL
  ''');
  if (rows.isEmpty) return;
  final batch = db.batch();
  for (final r in rows) {
    final id = r['id'] as int;
    final name = r['name'] as String;
    batch.update(
      'plan_exercises',
      {'default_weight': starterWeightKgForExerciseName(name)},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
  await batch.commit(noResult: true);
}
Future<bool> _trainingPlanKeyExists(
  Database db,
  String name,
  String goal,
  String gender,
) async {
  final r = await db.query(
    'training_plans',
    columns: ['id'],
    where: 'name = ? AND goal = ? AND gender = ?',
    whereArgs: [name, goal, gender],
    limit: 1,
  );
  return r.isNotEmpty;
}
Future<void> _insertPlanWithVersionAndWeeklyDays(
  Database db, {
  required String name,
  required String goal,
  required String gender,
  required String difficulty,
  required String description,
  required String introduction,
  required List<Map<String, dynamic>> weekDays,
}) async {
  final planId = await db.insert('training_plans', {
    'name': name,
    'goal': goal,
    'difficulty': difficulty,
    'gender': gender,
    'description': description,
    'introduction': introduction,
    'is_built_in': 1,
  });
  final versionId = await db.insert('plan_versions', {
    'plan_id': planId,
    'version_name': 'Standard',
    'version_type': 'gym',
    'description': 'Built-in popular template.',
    'effect_ranking': 1,
  });
  for (int i = 0; i < weekDays.length; i++) {
    final d = weekDays[i];
    final isRest = d['rest'] as bool;
    final dayId = await db.insert('plan_days', {
      'version_id': versionId,
      'day_number': i + 1,
      'day_name': d['name'] as String,
      'is_rest_day': isRest ? 1 : 0,
    });
    if (!isRest) {
      final names = d['exercises'] as List<String>;
      final sets = d['default_sets'] as int? ?? 3;
      final reps = d['default_reps'] as int? ?? 12;
      await _insertPlanExercises(db, dayId, names,
          defaultSets: sets, defaultReps: reps);
    }
  }
}
Future<void> replaceStaleGenderPlanCycles(Database db) async {
  final targets = <(String, String, String, int)>[
    ("Men's Strength Starter", 'muscle', 'male', 2),
    ("Men's Shred Circuit", 'fat_loss', 'male', 3),
    ("Women's Shape Studio", 'muscle', 'female', 3),
    ("Women's Lean Circuit", 'fat_loss', 'female', 3),
    ("Men's Body Part Split", 'muscle', 'male', 5),
    ("Men's Upper/Lower Pro", 'muscle', 'male', 4),
    ("Men's Advanced Shred", 'fat_loss', 'male', 4),
    ("Women's Glute Builder", 'muscle', 'female', 4),
    ("Women's Upper Sculpt", 'muscle', 'female', 3),
    ("Women's Advanced Burn", 'fat_loss', 'female', 4),
  ];
  for (final t in targets) {
    final maps = await db.query(
      'training_plans',
      columns: ['id'],
      where: 'name = ? AND goal = ? AND gender = ? AND is_built_in = 1',
      whereArgs: [t.$1, t.$2, t.$3],
      limit: 1,
    );
    if (maps.isEmpty) continue;
    final planId = maps.first['id'] as int;
    final cnt = Sqflite.firstIntValue(await db.rawQuery('''
      SELECT COUNT(*) FROM plan_days pd
      INNER JOIN plan_versions pv ON pd.version_id = pv.id
      WHERE pv.plan_id = ?
    ''', [planId]));
    if (cnt == t.$4) continue;
    await db.update(
      'training_sessions',
      {'plan_id': null, 'day_id': null},
      where: 'plan_id = ?',
      whereArgs: [planId],
    );
    final versionMaps = await db.query(
      'plan_versions',
      columns: ['id'],
      where: 'plan_id = ?',
      whereArgs: [planId],
    );
    for (final vm in versionMaps) {
      final vid = vm['id'] as int;
      final dayMaps = await db.query(
        'plan_days',
        columns: ['id'],
        where: 'version_id = ?',
        whereArgs: [vid],
      );
      for (final dm in dayMaps) {
        final did = dm['id'] as int;
        await db.update(
          'training_sessions',
          {'day_id': null},
          where: 'day_id = ?',
          whereArgs: [did],
        );
        await db.delete('plan_exercises', where: 'day_id = ?', whereArgs: [did]);
      }
      await db.delete('plan_days', where: 'version_id = ?', whereArgs: [vid]);
      await db.delete('user_plans', where: 'version_id = ?', whereArgs: [vid]);
      await db.delete('plan_versions', where: 'id = ?', whereArgs: [vid]);
    }
    await db.delete('training_plans', where: 'id = ?', whereArgs: [planId]);
  }
}
Future<void> ensurePopularGenderPlans(Database db) async {
  await replaceStaleGenderPlanCycles(db);
  if (!await _trainingPlanKeyExists(
    db,
    "Men's Strength Starter",
    'muscle',
    'male',
  )) {
    await _insertPlanWithVersionAndWeeklyDays(
      db,
      name: "Men's Strength Starter",
      goal: 'muscle',
      gender: 'male',
      difficulty: 'beginner',
      description: 'Popular upper/lower template focused on compound lifts.',
      introduction:
          'Two full-body-style sessions per week built around heavy compound '
          'movements. Ideal if you want a simple, proven muscle-gain rhythm. '
          'Progress load or reps when the last set feels easy.\n\n'
          'Repeat this 2-day cycle; take rest days between sessions as needed.',
      weekDays: [
        {
          'name': 'Strength A',
          'rest': false,
          'exercises': [
            'barbell bench press',
            'barbell bent over row',
            'barbell seated overhead press',
            'barbell full squat',
            'barbell incline bench press',
            'cable bar lateral pulldown',
            'barbell curl',
            'lever seated calf raise',
          ],
        },
        {
          'name': 'Strength B',
          'rest': false,
          'exercises': [
            'barbell deadlift',
            'cable bench press',
            'cable low seated row',
            'barbell rear lunge',
            'barbell seated overhead triceps extension',
            'barbell rear delt raise',
            'barbell drag curl',
            'barbell standing leg calf raise',
          ],
        },
      ],
    );
  }
  if (!await _trainingPlanKeyExists(
    db,
    "Men's Shred Circuit",
    'fat_loss',
    'male',
  )) {
    await _insertPlanWithVersionAndWeeklyDays(
      db,
      name: "Men's Shred Circuit",
      goal: 'fat_loss',
      gender: 'male',
      difficulty: 'beginner',
      description: 'High-density circuits to burn calories and keep strength.',
      introduction:
          'Alternate two full-body circuits with short rest. Prioritize '
          'consistent pace and form; add weight only when you can complete '
          'all sets with clean reps.\n\n'
          'This is a 3-day rotation (A / B / A); schedule rest between days.',
      weekDays: [
        {
          'name': 'Circuit A',
          'rest': false,
          'default_sets': 4,
          'default_reps': 15,
          'exercises': [
            'barbell full squat',
            'barbell bench press',
            'barbell bent over row',
            'barbell seated overhead press',
            'barbell rear lunge',
            'barbell curl',
            'cable bar lateral pulldown',
            'barbell standing leg calf raise',
          ],
        },
        {
          'name': 'Circuit B',
          'rest': false,
          'default_sets': 4,
          'default_reps': 15,
          'exercises': [
            'barbell deadlift',
            'cable bench press',
            'cable low seated row',
            'cable shoulder press',
            'barbell rear lunge',
            'barbell seated overhead triceps extension',
            'cable lateral raise',
            'lever seated calf raise',
          ],
        },
        {
          'name': 'Circuit A (repeat)',
          'rest': false,
          'default_sets': 4,
          'default_reps': 15,
          'exercises': [
            'barbell full squat',
            'barbell bench press',
            'barbell bent over row',
            'barbell seated overhead press',
            'barbell rear lunge',
            'barbell curl',
            'cable bar lateral pulldown',
            'barbell standing leg calf raise',
          ],
        },
      ],
    );
  }
  if (!await _trainingPlanKeyExists(
    db,
    "Women's Shape Studio",
    'muscle',
    'female',
  )) {
    await _insertPlanWithVersionAndWeeklyDays(
      db,
      name: "Women's Shape Studio",
      goal: 'muscle',
      gender: 'female',
      difficulty: 'beginner',
      description: 'Full-body strength with dumbbell and cable emphasis.',
      introduction:
          'Balances lower-body strength with upper-body shaping work. '
          'Dumbbells and cables keep joints friendly while you build muscle.\n\n'
          '3-day rotation (A / B / A); add rest days between sessions.',
      weekDays: [
        {
          'name': 'Studio A',
          'rest': false,
          'exercises': [
            'dumbbell bench press',
            'dumbbell fly',
            'cable bar lateral pulldown',
            'cable low seated row',
            'cable lateral raise',
            'barbell full squat',
            'barbell deadlift',
            'dumbbell standing calf raise',
            'barbell seated overhead triceps extension',
          ],
        },
        {
          'name': 'Studio B',
          'rest': false,
          'exercises': [
            'dumbbell incline bench press',
            'cable standing fly',
            'cable shoulder press',
            'barbell bent over row',
            'barbell seated overhead press',
            'barbell rear lunge',
            'barbell hack squat',
            'dumbbell seated calf raise',
            'barbell curl',
          ],
        },
        {
          'name': 'Studio A (repeat)',
          'rest': false,
          'exercises': [
            'dumbbell bench press',
            'dumbbell fly',
            'cable bar lateral pulldown',
            'cable low seated row',
            'cable lateral raise',
            'barbell full squat',
            'barbell deadlift',
            'dumbbell standing calf raise',
            'barbell seated overhead triceps extension',
          ],
        },
      ],
    );
  }
  if (!await _trainingPlanKeyExists(
    db,
    "Women's Lean Circuit",
    'fat_loss',
    'female',
  )) {
    await _insertPlanWithVersionAndWeeklyDays(
      db,
      name: "Women's Lean Circuit",
      goal: 'fat_loss',
      gender: 'female',
      difficulty: 'beginner',
      description: 'Metabolic full-body circuits for fat loss.',
      introduction:
          'Higher reps and full-body circuits to raise calorie burn while '
          'keeping resistance training in the mix. Control the lowering phase '
          'on every rep.\n\n'
          '3-day rotation (A / B / A); schedule rest as needed.',
      weekDays: [
        {
          'name': 'Lean A',
          'rest': false,
          'default_sets': 4,
          'default_reps': 15,
          'exercises': [
            'dumbbell bench press',
            'cable bar lateral pulldown',
            'barbell full squat',
            'dumbbell fly',
            'cable lateral raise',
            'barbell rear lunge',
            'barbell curl',
            'dumbbell standing calf raise',
            'cable low seated row',
          ],
        },
        {
          'name': 'Lean B',
          'rest': false,
          'default_sets': 4,
          'default_reps': 15,
          'exercises': [
            'dumbbell incline bench press',
            'cable shoulder press',
            'barbell deadlift',
            'cable standing fly',
            'barbell bent over row',
            'barbell seated overhead triceps extension',
            'dumbbell seated calf raise',
            'cable bench press',
            'barbell hack squat',
          ],
        },
        {
          'name': 'Lean A (repeat)',
          'rest': false,
          'default_sets': 4,
          'default_reps': 15,
          'exercises': [
            'dumbbell bench press',
            'cable bar lateral pulldown',
            'barbell full squat',
            'dumbbell fly',
            'cable lateral raise',
            'barbell rear lunge',
            'barbell curl',
            'dumbbell standing calf raise',
            'cable low seated row',
          ],
        },
      ],
    );
  }
  if (!await _trainingPlanKeyExists(db, "Men's Body Part Split", 'muscle', 'male')) {
    await _insertPlanWithVersionAndWeeklyDays(
      db,
      name: "Men's Body Part Split",
      goal: 'muscle',
      gender: 'male',
      difficulty: 'intermediate',
      description: '5-day chest/back/legs/shoulders/arms split.',
      introduction:
          'Dedicate each session to one muscle group for maximum focus and '
          'volume. Rest 90–120 s between sets on compound lifts, 60 s on '
          'isolation work. Increase load by 2.5 kg when all sets are '
          'completed cleanly.\n\n'
          'This cycle is 5 training days; add weekend or off days between weeks.',
      weekDays: [
        {
          'name': 'Chest + Triceps',
          'rest': false,
          'exercises': [
            'barbell bench press',
            'barbell incline bench press',
            'barbell wide bench press',
            'cable middle fly',
            'cable low fly',
            'barbell close-grip bench press',
            'barbell lying triceps extension skull crusher',
            'cable alternate triceps extension',
          ],
        },
        {
          'name': 'Back + Biceps',
          'rest': false,
          'exercises': [
            'barbell bent over row',
            'cable bar lateral pulldown',
            'cable seated wide-grip row',
            'barbell incline row',
            'barbell reverse grip bent over row',
            'barbell preacher curl',
            'barbell drag curl',
            'barbell reverse curl',
          ],
        },
        {
          'name': 'Legs',
          'rest': false,
          'exercises': [
            'barbell full squat',
            'barbell deadlift',
            'barbell hack squat',
            'barbell front squat',
            'barbell rear lunge',
            'barbell good morning',
            'lever seated calf raise',
            'barbell standing leg calf raise',
          ],
        },
        {
          'name': 'Shoulders',
          'rest': false,
          'exercises': [
            'barbell seated overhead press',
            'cable upright row',
            'cable lateral raise',
            'barbell rear delt raise',
            'cable front raise',
            'cable seated rear lateral raise',
            'barbell upright row',
          ],
        },
        {
          'name': 'Arms',
          'rest': false,
          'exercises': [
            'barbell curl',
            'barbell alternate biceps curl',
            'barbell preacher curl',
            'barbell drag curl',
            'barbell seated overhead triceps extension',
            'barbell lying triceps extension skull crusher',
            'barbell close-grip bench press',
            'cable alternate triceps extension',
          ],
        },
      ],
    );
  }
  if (!await _trainingPlanKeyExists(db, "Men's Upper/Lower Pro", 'muscle', 'male')) {
    await _insertPlanWithVersionAndWeeklyDays(
      db,
      name: "Men's Upper/Lower Pro",
      goal: 'muscle',
      gender: 'male',
      difficulty: 'intermediate',
      description: '4-day upper/lower split with heavy + volume days.',
      introduction:
          'Pairs one heavy strength day with one higher-volume day for each '
          'movement pattern, training each muscle group twice a week. '
          'Heavy days: 4–5 sets × 5–8 reps. Volume days: 3–4 sets × 10–12 '
          'reps with 60 s rest.\n\n'
          '4-day cycle: upper heavy → lower squat → upper volume → lower hinge.',
      weekDays: [
        {
          'name': 'Upper A – Heavy',
          'rest': false,
          'exercises': [
            'barbell bench press',
            'barbell bent over row',
            'barbell seated overhead press',
            'cable bar lateral pulldown',
            'barbell incline bench press',
            'cable lateral raise',
            'barbell curl',
            'barbell seated overhead triceps extension',
          ],
        },
        {
          'name': 'Lower A – Squat Focus',
          'rest': false,
          'exercises': [
            'barbell full squat',
            'barbell front squat',
            'barbell hack squat',
            'barbell rear lunge',
            'barbell good morning',
            'lever seated calf raise',
          ],
        },
        {
          'name': 'Upper B – Volume',
          'rest': false,
          'exercises': [
            'cable bench press',
            'cable seated wide-grip row',
            'cable incline bench press',
            'cable rear pulldown',
            'cable shoulder press',
            'cable lateral raise',
            'barbell drag curl',
            'cable alternate triceps extension',
          ],
        },
        {
          'name': 'Lower B – Hinge Focus',
          'rest': false,
          'exercises': [
            'barbell deadlift',
            'barbell good morning',
            'barbell rear lunge v. 2',
            'barbell hack squat',
            'barbell front squat',
            'lever standing calf raise',
          ],
        },
      ],
    );
  }
  if (!await _trainingPlanKeyExists(db, "Men's Advanced Shred", 'fat_loss', 'male')) {
    await _insertPlanWithVersionAndWeeklyDays(
      db,
      name: "Men's Advanced Shred",
      goal: 'fat_loss',
      gender: 'male',
      difficulty: 'intermediate',
      description: '4-day push/pull/legs + full-body circuit for fat loss.',
      introduction:
          'High-density training: 4 sets × 15 reps with 45 s rest. Keep '
          'intensity up across all exercises. The full-body finisher combines '
          'the cycle\'s key lifts at lighter load for extra calorie burn.\n\n'
          '4-day cycle: push → pull → legs → full body.',
      weekDays: [
        {
          'name': 'Push Circuit',
          'rest': false,
          'default_sets': 4,
          'default_reps': 15,
          'exercises': [
            'barbell bench press',
            'barbell incline bench press',
            'barbell seated overhead press',
            'cable lateral raise',
            'cable low fly',
            'barbell close-grip bench press',
            'cable alternate triceps extension',
            'barbell upright row',
          ],
        },
        {
          'name': 'Pull Circuit',
          'rest': false,
          'default_sets': 4,
          'default_reps': 15,
          'exercises': [
            'barbell bent over row',
            'cable bar lateral pulldown',
            'barbell reverse grip bent over row',
            'cable seated wide-grip row',
            'barbell rear delt raise',
            'barbell curl',
            'barbell drag curl',
            'cable seated rear lateral raise',
          ],
        },
        {
          'name': 'Legs Circuit',
          'rest': false,
          'default_sets': 4,
          'default_reps': 15,
          'exercises': [
            'barbell full squat',
            'barbell deadlift',
            'barbell front squat',
            'barbell hack squat',
            'barbell rear lunge',
            'barbell good morning',
            'lever seated calf raise',
          ],
        },
        {
          'name': 'Full Body Finisher',
          'rest': false,
          'default_sets': 4,
          'default_reps': 15,
          'exercises': [
            'barbell full squat',
            'barbell bench press',
            'barbell bent over row',
            'barbell seated overhead press',
            'barbell deadlift',
            'barbell curl',
            'barbell rear lunge',
            'lever seated calf raise',
          ],
        },
      ],
    );
  }
  if (!await _trainingPlanKeyExists(db, "Women's Glute Builder", 'muscle', 'female')) {
    await _insertPlanWithVersionAndWeeklyDays(
      db,
      name: "Women's Glute Builder",
      goal: 'muscle',
      gender: 'female',
      difficulty: 'intermediate',
      description: '4-day lower-focus split with glute & leg emphasis.',
      introduction:
          'Two lower-body sessions each week give extra attention to glutes '
          'and hamstrings. Upper-body days keep the physique balanced. '
          'Focus on mind-muscle connection during every hip-hinge rep.\n\n'
          '4-day cycle: lower squat → upper → lower hinge → upper.',
      weekDays: [
        {
          'name': 'Lower A – Squat & Glute',
          'rest': false,
          'exercises': [
            'barbell full squat',
            'barbell deadlift',
            'barbell hack squat',
            'barbell rear lunge',
            'barbell front squat',
            'barbell good morning',
            'lever seated calf raise',
            'dumbbell standing calf raise',
          ],
        },
        {
          'name': 'Upper A',
          'rest': false,
          'exercises': [
            'dumbbell bench press',
            'cable bar lateral pulldown',
            'dumbbell fly',
            'cable low seated row',
            'cable shoulder press',
            'cable lateral raise',
            'barbell curl',
            'cable alternate triceps extension',
          ],
        },
        {
          'name': 'Lower B – Hinge & Glute',
          'rest': false,
          'exercises': [
            'barbell deadlift',
            'barbell good morning',
            'barbell rear lunge v. 2',
            'barbell hack squat',
            'barbell front squat',
            'lever standing calf raise',
            'dumbbell seated calf raise',
          ],
        },
        {
          'name': 'Upper B',
          'rest': false,
          'exercises': [
            'dumbbell incline bench press',
            'cable seated wide-grip row',
            'cable middle fly',
            'cable rear pulldown',
            'cable shoulder press',
            'cable seated rear lateral raise',
            'barbell drag curl',
            'barbell lying triceps extension skull crusher',
          ],
        },
      ],
    );
  }
  if (!await _trainingPlanKeyExists(db, "Women's Upper Sculpt", 'muscle', 'female')) {
    await _insertPlanWithVersionAndWeeklyDays(
      db,
      name: "Women's Upper Sculpt",
      goal: 'muscle',
      gender: 'female',
      difficulty: 'beginner',
      description: '3-day upper-focus plan for arms, shoulders & chest.',
      introduction:
          'Prioritises shoulder shaping, chest tone and arm definition. '
          'Each session hits upper body from a different angle; leg work '
          'on Day 3 keeps the metabolism elevated.\n\n'
          '3-day cycle: chest & shoulders → back & arms → full upper + legs.',
      weekDays: [
        {
          'name': 'Chest + Shoulders',
          'rest': false,
          'exercises': [
            'dumbbell bench press',
            'dumbbell fly',
            'dumbbell incline bench press',
            'cable shoulder press',
            'cable lateral raise',
            'cable front raise',
            'barbell curl',
            'cable alternate triceps extension',
          ],
        },
        {
          'name': 'Back + Arms',
          'rest': false,
          'exercises': [
            'cable bar lateral pulldown',
            'cable low seated row',
            'cable seated wide-grip row',
            'barbell rear delt raise',
            'cable seated rear lateral raise',
            'barbell preacher curl',
            'barbell seated overhead triceps extension',
          ],
        },
        {
          'name': 'Full Upper + Legs',
          'rest': false,
          'exercises': [
            'dumbbell incline bench press',
            'cable rear pulldown',
            'cable upright row',
            'barbell full squat',
            'barbell rear lunge',
            'dumbbell standing calf raise',
            'barbell drag curl',
            'cable alternate triceps extension',
          ],
        },
      ],
    );
  }
  if (!await _trainingPlanKeyExists(db, "Women's Advanced Burn", 'fat_loss', 'female')) {
    await _insertPlanWithVersionAndWeeklyDays(
      db,
      name: "Women's Advanced Burn",
      goal: 'fat_loss',
      gender: 'female',
      difficulty: 'intermediate',
      description: '4-day upper/lower + full-body burn circuits.',
      introduction:
          'Four dense circuit sessions per week with 4 × 15 reps and 45 s '
          'rest. Upper days alternate push and pull emphasis; the lower day '
          'stacks glute and quad movements; the full-body day finishes the '
          'week with high calorie burn.\n\n'
          '4-day cycle: upper A → lower → upper B → full body.',
      weekDays: [
        {
          'name': 'Upper Burn A',
          'rest': false,
          'default_sets': 4,
          'default_reps': 15,
          'exercises': [
            'dumbbell bench press',
            'cable bar lateral pulldown',
            'dumbbell fly',
            'cable low seated row',
            'cable shoulder press',
            'cable lateral raise',
            'barbell curl',
            'cable alternate triceps extension',
          ],
        },
        {
          'name': 'Lower Burn',
          'rest': false,
          'default_sets': 4,
          'default_reps': 15,
          'exercises': [
            'barbell full squat',
            'barbell deadlift',
            'barbell hack squat',
            'barbell rear lunge',
            'barbell good morning',
            'lever seated calf raise',
            'dumbbell standing calf raise',
          ],
        },
        {
          'name': 'Upper Burn B',
          'rest': false,
          'default_sets': 4,
          'default_reps': 15,
          'exercises': [
            'dumbbell incline bench press',
            'cable seated wide-grip row',
            'cable middle fly',
            'cable rear pulldown',
            'cable upright row',
            'cable seated rear lateral raise',
            'barbell drag curl',
            'barbell lying triceps extension skull crusher',
          ],
        },
        {
          'name': 'Full Body Burn',
          'rest': false,
          'default_sets': 4,
          'default_reps': 15,
          'exercises': [
            'barbell full squat',
            'dumbbell bench press',
            'cable bar lateral pulldown',
            'cable shoulder press',
            'barbell deadlift',
            'barbell rear lunge',
            'barbell curl',
            'dumbbell standing calf raise',
          ],
        },
      ],
    );
  }
}
