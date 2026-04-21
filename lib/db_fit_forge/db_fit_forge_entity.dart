class Exercise {
  final int? id;
  final String name;
  final String category;
  final String? subCategory;
  final String equipmentType;
  final int? difficulty;
  final int? popularity;
  final String? imageUrl;
  final String? videoUrl;
  final String? keyPoints;
  final String? precautions;
  final String? primaryMuscles;
  final String? secondaryMuscles;
  final String recordType;
  final int isCustom;
  final String? userNote;
  const Exercise({
    this.id,
    required this.name,
    required this.category,
    this.subCategory,
    required this.equipmentType,
    this.difficulty,
    this.popularity,
    this.imageUrl,
    this.videoUrl,
    this.keyPoints,
    this.precautions,
    this.primaryMuscles,
    this.secondaryMuscles,
    required this.recordType,
    this.isCustom = 0,
    this.userNote,
  });
  factory Exercise.fromMap(Map<String, dynamic> map) {
    return Exercise(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String,
      subCategory: map['sub_category'] as String?,
      equipmentType: map['equipment_type'] as String,
      difficulty: map['difficulty'] as int?,
      popularity: map['popularity'] as int?,
      imageUrl: map['image_url'] as String?,
      videoUrl: map['video_url'] as String?,
      keyPoints: map['key_points'] as String?,
      precautions: map['precautions'] as String?,
      primaryMuscles: map['primary_muscles'] as String?,
      secondaryMuscles: map['secondary_muscles'] as String?,
      recordType: map['record_type'] as String,
      isCustom: map['is_custom'] as int? ?? 0,
      userNote: map['user_note'] as String?,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'category': category,
      'sub_category': subCategory,
      'equipment_type': equipmentType,
      'difficulty': difficulty,
      'popularity': popularity,
      'image_url': imageUrl,
      'video_url': videoUrl,
      'key_points': keyPoints,
      'precautions': precautions,
      'primary_muscles': primaryMuscles,
      'secondary_muscles': secondaryMuscles,
      'record_type': recordType,
      'is_custom': isCustom,
      'user_note': userNote,
    };
  }
}
class ExerciseAlternative {
  final int? id;
  final int exerciseId;
  final int alternativeExerciseId;
  const ExerciseAlternative({
    this.id,
    required this.exerciseId,
    required this.alternativeExerciseId,
  });
  factory ExerciseAlternative.fromMap(Map<String, dynamic> map) {
    return ExerciseAlternative(
      id: map['id'] as int?,
      exerciseId: map['exercise_id'] as int,
      alternativeExerciseId: map['alternative_exercise_id'] as int,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'exercise_id': exerciseId,
      'alternative_exercise_id': alternativeExerciseId,
    };
  }
}
class TrainingPlan {
  final int? id;
  final String name;
  final String goal;
  final String difficulty;
  final String gender;
  final String? description;
  final String? coverImage;
  final String? introduction;
  final int isBuiltIn;
  const TrainingPlan({
    this.id,
    required this.name,
    required this.goal,
    required this.difficulty,
    required this.gender,
    this.description,
    this.coverImage,
    this.introduction,
    this.isBuiltIn = 1,
  });
  factory TrainingPlan.fromMap(Map<String, dynamic> map) {
    return TrainingPlan(
      id: map['id'] as int?,
      name: map['name'] as String,
      goal: map['goal'] as String,
      difficulty: map['difficulty'] as String,
      gender: map['gender'] as String,
      description: map['description'] as String?,
      coverImage: map['cover_image'] as String?,
      introduction: map['introduction'] as String?,
      isBuiltIn: map['is_built_in'] as int? ?? 1,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'goal': goal,
      'difficulty': difficulty,
      'gender': gender,
      'description': description,
      'cover_image': coverImage,
      'introduction': introduction,
      'is_built_in': isBuiltIn,
    };
  }
}
class PlanVersion {
  final int? id;
  final int planId;
  final String versionName;
  final String versionType;
  final String? description;
  final String? coverImage;
  final int effectRanking;
  const PlanVersion({
    this.id,
    required this.planId,
    required this.versionName,
    required this.versionType,
    this.description,
    this.coverImage,
    required this.effectRanking,
  });
  factory PlanVersion.fromMap(Map<String, dynamic> map) {
    return PlanVersion(
      id: map['id'] as int?,
      planId: map['plan_id'] as int,
      versionName: map['version_name'] as String,
      versionType: map['version_type'] as String,
      description: map['description'] as String?,
      coverImage: map['cover_image'] as String?,
      effectRanking: map['effect_ranking'] as int,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'plan_id': planId,
      'version_name': versionName,
      'version_type': versionType,
      'description': description,
      'cover_image': coverImage,
      'effect_ranking': effectRanking,
    };
  }
}
class PlanDay {
  final int? id;
  final int versionId;
  final int dayNumber;
  final String dayName;
  final int isRestDay;
  final String? coverImage;
  const PlanDay({
    this.id,
    required this.versionId,
    required this.dayNumber,
    required this.dayName,
    this.isRestDay = 0,
    this.coverImage,
  });
  factory PlanDay.fromMap(Map<String, dynamic> map) {
    return PlanDay(
      id: map['id'] as int?,
      versionId: map['version_id'] as int,
      dayNumber: map['day_number'] as int,
      dayName: map['day_name'] as String,
      isRestDay: map['is_rest_day'] as int? ?? 0,
      coverImage: map['cover_image'] as String?,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'version_id': versionId,
      'day_number': dayNumber,
      'day_name': dayName,
      'is_rest_day': isRestDay,
      'cover_image': coverImage,
    };
  }
}
class PlanExercise {
  final int? id;
  final int dayId;
  final int exerciseId;
  final int orderIndex;
  final int defaultSets;
  final int? defaultReps;
  final double? defaultWeight;
  const PlanExercise({
    this.id,
    required this.dayId,
    required this.exerciseId,
    required this.orderIndex,
    required this.defaultSets,
    this.defaultReps,
    this.defaultWeight,
  });
  factory PlanExercise.fromMap(Map<String, dynamic> map) {
    return PlanExercise(
      id: map['id'] as int?,
      dayId: map['day_id'] as int,
      exerciseId: map['exercise_id'] as int,
      orderIndex: map['order_index'] as int,
      defaultSets: map['default_sets'] as int,
      defaultReps: map['default_reps'] as int?,
      defaultWeight: map['default_weight'] as double?,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'day_id': dayId,
      'exercise_id': exerciseId,
      'order_index': orderIndex,
      'default_sets': defaultSets,
      'default_reps': defaultReps,
      'default_weight': defaultWeight,
    };
  }
}
class UserPlan {
  final int? id;
  final int planId;
  final int versionId;
  final String startDate;
  final String? endDate;
  final int completedSessions;
  final int currentDayIndex;
  const UserPlan({
    this.id,
    required this.planId,
    required this.versionId,
    required this.startDate,
    this.endDate,
    this.completedSessions = 0,
    this.currentDayIndex = 0,
  });
  factory UserPlan.fromMap(Map<String, dynamic> map) {
    return UserPlan(
      id: map['id'] as int?,
      planId: map['plan_id'] as int,
      versionId: map['version_id'] as int,
      startDate: map['start_date'] as String,
      endDate: map['end_date'] as String?,
      completedSessions: map['completed_sessions'] as int? ?? 0,
      currentDayIndex: map['current_day_index'] as int? ?? 0,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'plan_id': planId,
      'version_id': versionId,
      'start_date': startDate,
      'end_date': endDate,
      'completed_sessions': completedSessions,
      'current_day_index': currentDayIndex,
    };
  }
}
class TrainingSession {
  final int? id;
  final String sessionName;
  final String createdAt;
  final int durationSeconds;
  final int caloriesBurned;
  final String? colorTag;
  final int? planId;
  final int? dayId;
  const TrainingSession({
    this.id,
    required this.sessionName,
    required this.createdAt,
    required this.durationSeconds,
    this.caloriesBurned = 0,
    this.colorTag,
    this.planId,
    this.dayId,
  });
  factory TrainingSession.fromMap(Map<String, dynamic> map) {
    return TrainingSession(
      id: map['id'] as int?,
      sessionName: map['session_name'] as String,
      createdAt: map['created_at'] as String,
      durationSeconds: map['duration_seconds'] as int,
      caloriesBurned: map['calories_burned'] as int? ?? 0,
      colorTag: map['color_tag'] as String?,
      planId: map['plan_id'] as int?,
      dayId: map['day_id'] as int?,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'session_name': sessionName,
      'created_at': createdAt,
      'duration_seconds': durationSeconds,
      'calories_burned': caloriesBurned,
      'color_tag': colorTag,
      'plan_id': planId,
      'day_id': dayId,
    };
  }
}
class SessionExercise {
  final int? id;
  final int sessionId;
  final int exerciseId;
  final int orderIndex;
  final String? weightFeeling;
  final String? exerciseNote;
  const SessionExercise({
    this.id,
    required this.sessionId,
    required this.exerciseId,
    required this.orderIndex,
    this.weightFeeling,
    this.exerciseNote,
  });
  factory SessionExercise.fromMap(Map<String, dynamic> map) {
    return SessionExercise(
      id: map['id'] as int?,
      sessionId: map['session_id'] as int,
      exerciseId: map['exercise_id'] as int,
      orderIndex: map['order_index'] as int,
      weightFeeling: map['weight_feeling'] as String?,
      exerciseNote: map['exercise_note'] as String?,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'session_id': sessionId,
      'exercise_id': exerciseId,
      'order_index': orderIndex,
      'weight_feeling': weightFeeling,
      'exercise_note': exerciseNote,
    };
  }
}
class ExerciseSet {
  final int? id;
  final int sessionExerciseId;
  final int setNumber;
  final double? weight;
  final int? reps;
  final int? durationSeconds;
  final int isCompleted;
  const ExerciseSet({
    this.id,
    required this.sessionExerciseId,
    required this.setNumber,
    this.weight,
    this.reps,
    this.durationSeconds,
    this.isCompleted = 1,
  });
  factory ExerciseSet.fromMap(Map<String, dynamic> map) {
    return ExerciseSet(
      id: map['id'] as int?,
      sessionExerciseId: map['session_exercise_id'] as int,
      setNumber: map['set_number'] as int,
      weight: map['weight'] as double?,
      reps: map['reps'] as int?,
      durationSeconds: map['duration_seconds'] as int?,
      isCompleted: map['is_completed'] as int? ?? 1,
    );
  }
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'session_exercise_id': sessionExerciseId,
      'set_number': setNumber,
      'weight': weight,
      'reps': reps,
      'duration_seconds': durationSeconds,
      'is_completed': isCompleted,
    };
  }
}
