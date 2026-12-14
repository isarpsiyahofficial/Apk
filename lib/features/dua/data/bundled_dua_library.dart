import 'package:islami_hayat/features/dua/data/dua_content.dart';
import 'package:islami_hayat/features/dua/data/dua_dataset_review.dart';
import 'package:islami_hayat/features/dua/data/dua_library_repository.dart';

// Intentionally empty until exact production records have real religious,
// Turkish, English and Arabic review evidence. Research references under docs/
// do not enter the app bundle, notifications or daily cards.
const _records = <DuaContent>[];
const _reviewEvidence = <DuaDatasetReviewEvidence>[];

DuaLibraryRepository loadBundledDuaLibrary() {
  try {
    final approved = const DuaDatasetReviewGate().approve(
      records: _records,
      evidence: _reviewEvidence,
    );
    return DuaLibraryRepository(approved);
  } on StateError {
    // An inconsistent production bundle exposes no records.
    return DuaLibraryRepository(const []);
  }
}
