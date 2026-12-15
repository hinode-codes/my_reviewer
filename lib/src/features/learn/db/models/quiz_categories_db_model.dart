import 'package:drift/drift.dart';
import 'package:my_reviewer/src/shared/db/models/date_metadata_mixin.dart';
import 'package:my_reviewer/src/shared/db/models/id_metadata_mixin.dart';
import 'package:my_reviewer/src/shared/db/models/name_metadata_mixin.dart'
    show NameMetadataMixin;

class QuizCategoriesDbModel extends Table
    with IdMetadataMixin, DateMetadataMixin, NameMetadataMixin {
  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {name},
  ];
}
