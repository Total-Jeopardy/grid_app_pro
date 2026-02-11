import '../../data/cell_address.dart';
import '../grid_repository.dart';
import '../grid_validators.dart';

class SetCellUseCase {
  SetCellUseCase(this._repository);

  final GridRepository _repository;

  void call({
    required int pageIndex,
    required CellAddress address,
    required int? value,
  }) {
    validatePageIndex(pageIndex);
    validateRowCol(address.row, address.col);
    validateCellValue(value);
    _repository.setCell(pageIndex: pageIndex, address: address, value: value);
  }
}
