#include <iostream>

int x = 10;

double incBy1() {
  x++;
  return 5;
}

// Int -> (Double, Int)
// s -> (a, s)
std::pair<double, int> incBy1Pure(int x) {
  const int newX = x + 1;
  return {5, newX};
}

int main() {

  incBy1(); // x = 11
  incBy1(); // x = 12

  const int xc = 10;

  const auto [r1, x1] = incBy1Pure(xc);
  const auto [r2, x2] = incBy1Pure(x1);

  return 0;
}
