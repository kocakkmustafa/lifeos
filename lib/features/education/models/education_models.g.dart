// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'education_models.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class SkillNodeAdapter extends TypeAdapter<SkillNode> {
  @override
  final typeId = 103;

  @override
  SkillNode read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SkillNode(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      parentId: fields[3] as String?,
      masteryLevel: fields[4] == null
          ? SkillMasteryLevel.novice
          : fields[4] as SkillMasteryLevel,
      progressPercent: fields[5] == null ? 0.0 : (fields[5] as num).toDouble(),
      isUnlocked: fields[6] == null ? false : fields[6] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, SkillNode obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.parentId)
      ..writeByte(4)
      ..write(obj.masteryLevel)
      ..writeByte(5)
      ..write(obj.progressPercent)
      ..writeByte(6)
      ..write(obj.isUnlocked);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SkillNodeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class EducationTaskAdapter extends TypeAdapter<EducationTask> {
  @override
  final typeId = 104;

  @override
  EducationTask read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EducationTask(
      id: fields[0] as String,
      title: fields[1] as String,
      courseId: fields[2] as String,
      dueDate: fields[3] as DateTime?,
      estimatedDuration: fields[4] == null
          ? const Duration(minutes: 30)
          : fields[4] as Duration,
      priority: fields[5] == null
          ? CoursePriority.medium
          : fields[5] as CoursePriority,
      status: fields[6] == null ? TaskStatus.todo : fields[6] as TaskStatus,
      difficultyTag: fields[7] as String?,
      isAssignment: fields[8] == null ? false : fields[8] as bool,
      createdAt: fields[9] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, EducationTask obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.courseId)
      ..writeByte(3)
      ..write(obj.dueDate)
      ..writeByte(4)
      ..write(obj.estimatedDuration)
      ..writeByte(5)
      ..write(obj.priority)
      ..writeByte(6)
      ..write(obj.status)
      ..writeByte(7)
      ..write(obj.difficultyTag)
      ..writeByte(8)
      ..write(obj.isAssignment)
      ..writeByte(9)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EducationTaskAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class EducationLessonAdapter extends TypeAdapter<EducationLesson> {
  @override
  final typeId = 105;

  @override
  EducationLesson read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EducationLesson(
      id: fields[0] as String,
      title: fields[1] as String,
      duration: fields[2] as Duration,
      isCompleted: fields[3] == null ? false : fields[3] as bool,
      contentSummary: fields[4] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, EducationLesson obj) {
    writer
      ..writeByte(5)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.duration)
      ..writeByte(3)
      ..write(obj.isCompleted)
      ..writeByte(4)
      ..write(obj.contentSummary);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EducationLessonAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class EducationModuleAdapter extends TypeAdapter<EducationModule> {
  @override
  final typeId = 106;

  @override
  EducationModule read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EducationModule(
      id: fields[0] as String,
      title: fields[1] as String,
      lessons: (fields[2] as List).cast<EducationLesson>(),
      progress: fields[3] == null ? 0.0 : (fields[3] as num).toDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, EducationModule obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.lessons)
      ..writeByte(3)
      ..write(obj.progress);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EducationModuleAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class EducationCourseAdapter extends TypeAdapter<EducationCourse> {
  @override
  final typeId = 107;

  @override
  EducationCourse read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EducationCourse(
      id: fields[0] as String,
      title: fields[1] as String,
      description: fields[2] as String,
      weeklyHoursTarget: fields[3] == null
          ? 5.0
          : (fields[3] as num).toDouble(),
      completedHoursThisWeek: fields[4] == null
          ? 0.0
          : (fields[4] as num).toDouble(),
      estimatedCompletionDate: fields[5] as DateTime?,
      modules: fields[6] == null
          ? const []
          : (fields[6] as List).cast<EducationModule>(),
      skillTree: fields[7] == null
          ? const []
          : (fields[7] as List).cast<SkillNode>(),
      priority: fields[8] == null
          ? CoursePriority.medium
          : fields[8] as CoursePriority,
      iconEmoji: fields[9] as String?,
      isArchived: fields[10] == null ? false : fields[10] as bool,
      manualProgress: fields[11] == null ? 0.0 : (fields[11] as num).toDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, EducationCourse obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.weeklyHoursTarget)
      ..writeByte(4)
      ..write(obj.completedHoursThisWeek)
      ..writeByte(5)
      ..write(obj.estimatedCompletionDate)
      ..writeByte(6)
      ..write(obj.modules)
      ..writeByte(7)
      ..write(obj.skillTree)
      ..writeByte(8)
      ..write(obj.priority)
      ..writeByte(9)
      ..write(obj.iconEmoji)
      ..writeByte(10)
      ..write(obj.isArchived)
      ..writeByte(11)
      ..write(obj.manualProgress);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EducationCourseAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class FocusSessionAdapter extends TypeAdapter<FocusSession> {
  @override
  final typeId = 108;

  @override
  FocusSession read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FocusSession(
      id: fields[0] as String,
      courseId: fields[1] as String?,
      taskId: fields[2] as String?,
      startTime: fields[3] as DateTime,
      endTime: fields[4] as DateTime,
      focusScore: fields[5] == null ? 5 : (fields[5] as num).toInt(),
      notes: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, FocusSession obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.courseId)
      ..writeByte(2)
      ..write(obj.taskId)
      ..writeByte(3)
      ..write(obj.startTime)
      ..writeByte(4)
      ..write(obj.endTime)
      ..writeByte(5)
      ..write(obj.focusScore)
      ..writeByte(6)
      ..write(obj.notes);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FocusSessionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class EducationDailySnapshotAdapter
    extends TypeAdapter<EducationDailySnapshot> {
  @override
  final typeId = 109;

  @override
  EducationDailySnapshot read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return EducationDailySnapshot(
      date: fields[0] as DateTime,
      totalStudyTimeHours: fields[1] == null
          ? 0.0
          : (fields[1] as num).toDouble(),
      tasksCompleted: fields[2] == null ? 0 : (fields[2] as num).toInt(),
      tasksTotal: fields[3] == null ? 0 : (fields[3] as num).toInt(),
      completedTaskIds: fields[4] == null
          ? const []
          : (fields[4] as List).cast<String>(),
      moodScore: fields[5] == null ? 0.0 : (fields[5] as num).toDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, EducationDailySnapshot obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.totalStudyTimeHours)
      ..writeByte(2)
      ..write(obj.tasksCompleted)
      ..writeByte(3)
      ..write(obj.tasksTotal)
      ..writeByte(4)
      ..write(obj.completedTaskIds)
      ..writeByte(5)
      ..write(obj.moodScore);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EducationDailySnapshotAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class PlannedScheduleItemAdapter extends TypeAdapter<PlannedScheduleItem> {
  @override
  final typeId = 110;

  @override
  PlannedScheduleItem read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PlannedScheduleItem(
      id: fields[0] as String,
      courseId: fields[1] as String,
      dayOfWeek: (fields[2] as num).toInt(),
      startTime: fields[3] as DateTime,
      endTime: fields[4] as DateTime,
      isRecurring: fields[5] == null ? true : fields[5] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, PlannedScheduleItem obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.courseId)
      ..writeByte(2)
      ..write(obj.dayOfWeek)
      ..writeByte(3)
      ..write(obj.startTime)
      ..writeByte(4)
      ..write(obj.endTime)
      ..writeByte(5)
      ..write(obj.isRecurring);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PlannedScheduleItemAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class CoursePriorityAdapter extends TypeAdapter<CoursePriority> {
  @override
  final typeId = 100;

  @override
  CoursePriority read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return CoursePriority.high;
      case 1:
        return CoursePriority.medium;
      case 2:
        return CoursePriority.low;
      default:
        return CoursePriority.high;
    }
  }

  @override
  void write(BinaryWriter writer, CoursePriority obj) {
    switch (obj) {
      case CoursePriority.high:
        writer.writeByte(0);
      case CoursePriority.medium:
        writer.writeByte(1);
      case CoursePriority.low:
        writer.writeByte(2);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CoursePriorityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TaskStatusAdapter extends TypeAdapter<TaskStatus> {
  @override
  final typeId = 101;

  @override
  TaskStatus read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TaskStatus.todo;
      case 1:
        return TaskStatus.inProgress;
      case 2:
        return TaskStatus.completed;
      case 3:
        return TaskStatus.archived;
      default:
        return TaskStatus.todo;
    }
  }

  @override
  void write(BinaryWriter writer, TaskStatus obj) {
    switch (obj) {
      case TaskStatus.todo:
        writer.writeByte(0);
      case TaskStatus.inProgress:
        writer.writeByte(1);
      case TaskStatus.completed:
        writer.writeByte(2);
      case TaskStatus.archived:
        writer.writeByte(3);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskStatusAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class SkillMasteryLevelAdapter extends TypeAdapter<SkillMasteryLevel> {
  @override
  final typeId = 102;

  @override
  SkillMasteryLevel read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return SkillMasteryLevel.novice;
      case 1:
        return SkillMasteryLevel.beginner;
      case 2:
        return SkillMasteryLevel.competent;
      case 3:
        return SkillMasteryLevel.proficient;
      case 4:
        return SkillMasteryLevel.expert;
      default:
        return SkillMasteryLevel.novice;
    }
  }

  @override
  void write(BinaryWriter writer, SkillMasteryLevel obj) {
    switch (obj) {
      case SkillMasteryLevel.novice:
        writer.writeByte(0);
      case SkillMasteryLevel.beginner:
        writer.writeByte(1);
      case SkillMasteryLevel.competent:
        writer.writeByte(2);
      case SkillMasteryLevel.proficient:
        writer.writeByte(3);
      case SkillMasteryLevel.expert:
        writer.writeByte(4);
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SkillMasteryLevelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
