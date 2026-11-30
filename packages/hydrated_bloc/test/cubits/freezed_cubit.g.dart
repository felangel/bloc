// GENERATED CODE - DO NOT MODIFY BY HAND

// ignore_for_file: implicit_dynamic_parameter, unnecessary_null_checks

part of 'freezed_cubit.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Question _$QuestionFromJson(Map<String, dynamic> json) => _Question(
  id: (json['id'] as num?)?.toInt(),
  question: json['question'] as String?,
);

Map<String, dynamic> _$QuestionToJson(_Question instance) => <String, dynamic>{
  'id': instance.id,
  'question': instance.question,
};

_Tree _$TreeFromJson(Map<String, dynamic> json) => _Tree(
  question: json['question'] == null
      ? null
      : Question.fromJson(json['question'] as Map<String, dynamic>),
  left: json['left'] == null
      ? null
      : Tree.fromJson(json['left'] as Map<String, dynamic>),
  right: json['right'] == null
      ? null
      : Tree.fromJson(json['right'] as Map<String, dynamic>),
);

Map<String, dynamic> _$TreeToJson(_Tree instance) => <String, dynamic>{
  'question': instance.question?.toJson(),
  'left': instance.left?.toJson(),
  'right': instance.right?.toJson(),
};
