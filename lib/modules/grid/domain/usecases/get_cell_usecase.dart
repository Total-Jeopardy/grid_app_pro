import '../../data/cell_address.dart';
import '../grid_repository.dart';
import '../grid_validators.dart';

class GetCellUseCase {
  GetCellUseCase(this._repository);

  final GridRepository _repository;

  int? call({required int pageIndex, required CellAddress address}) {
    validatePageIndex(pageIndex);
    validateRowCol(address.row, address.col);
    return _repository.getCell(pageIndex: pageIndex, address: address);
  }
}
