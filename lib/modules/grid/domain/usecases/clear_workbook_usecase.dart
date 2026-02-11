import '../grid_repository.dart';

class ClearWorkbookUseCase {
  ClearWorkbookUseCase(this._repository);

  final GridRepository _repository;

  void call() {
    _repository.clearWorkbook();
  }
}
