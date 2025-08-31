// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TaskAdapter extends TypeAdapter<Task> {
  @override
  final int typeId = 2;

  @override
  Task read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Task(
      id: fields[0] as String,
      title: fields[1] as String,
      subtitle: fields[2] as String?,
      isCompleted: fields[3] as bool,
      createdAtDate: fields[4] as DateTime,
      createdAtTime: fields[5] as DateTime,
      username: fields[6] as String,
      priority: fields[7] as TaskPriority,
      category: fields[8] as String,
      dueDate: fields[9] as DateTime?,
      repeatPattern: fields[10] as RepeatPattern,
    );
  }

  @override
  void write(BinaryWriter writer, Task obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.subtitle)
      ..writeByte(3)
      ..write(obj.isCompleted)
      ..writeByte(4)
      ..write(obj.createdAtDate)
      ..writeByte(5)
      ..write(obj.createdAtTime)
      ..writeByte(6)
      ..write(obj.username)
      ..writeByte(7)
      ..write(obj.priority)
      ..writeByte(8)
      ..write(obj.category)
      ..writeByte(9)
      ..write(obj.dueDate)
      ..writeByte(10)
      ..write(obj.repeatPattern);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TaskPriorityAdapter extends TypeAdapter<TaskPriority> {
  @override
  final int typeId = 0;

  @override
  TaskPriority read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TaskPriority.low;
      case 1:
        return TaskPriority.medium;
      case 2:
        return TaskPriority.high;
      default:
        return TaskPriority.low;
    }
  }

  @override
  void write(BinaryWriter writer, TaskPriority obj) {
    switch (obj) {
      case TaskPriority.low:
        writer.writeByte(0);
        break;
      case TaskPriority.medium:
        writer.writeByte(1);
        break;
      case TaskPriority.high:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskPriorityAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class RepeatPatternAdapter extends TypeAdapter<RepeatPattern> {
  @override
  final int typeId = 1;

  @override
  RepeatPattern read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return RepeatPattern.none;
      case 1:
        return RepeatPattern.daily;
      case 2:
        return RepeatPattern.weekly;
      case 3:
        return RepeatPattern.monthly;
      case 4:
        return RepeatPattern.yearly;
      default:
        return RepeatPattern.none;
    }
  }

  @override
  void write(BinaryWriter writer, RepeatPattern obj) {
    switch (obj) {
      case RepeatPattern.none:
        writer.writeByte(0);
        break;
      case RepeatPattern.daily:
        writer.writeByte(1);
        break;
      case RepeatPattern.weekly:
        writer.writeByte(2);
        break;
      case RepeatPattern.monthly:
        writer.writeByte(3);
        break;
      case RepeatPattern.yearly:
        writer.writeByte(4);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RepeatPatternAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
