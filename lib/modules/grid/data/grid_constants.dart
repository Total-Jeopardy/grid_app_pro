const kGridRows = 100;
const kGridCols = 200;
const kGridPages = 10;

bool isSpecialColumn(int colIndex) => (colIndex + 1) % 6 == 0;

int cellKey(int row, int col) => row * kGridCols + col;
