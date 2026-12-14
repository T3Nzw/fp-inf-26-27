#include <iostream>

double money = 120.0;

void deposit(double amount) {
  money += amount;  // страничен ефект
}

void withdraw(double amount) {
  if (money >= amount)
    money -= amount; // страничен ефект
}

// std::pair<void, double>
double depositPure(double money, double amount) {
  return money + amount;
}

double withdrawPure(double money, double amount) {
  return money >= amount ? money - amount : money;
}

// Double -> Double -> Double

int main() {

  deposit(15);
  withdraw(20);
  withdraw(10);
  deposit(5);

  std::cout << money << '\n';

  const double initMoney = 120.0;
  const double m1 = depositPure(initMoney, 15);
  const double m2 = withdrawPure(m1, 15);
  const double m3 = withdrawPure(m2, 15);
  const double m4 = depositPure(m3, 15);

  return 0;
}
