#include <iostream>
using namespace std;

int func(int a, int b) {
  if (a == b) {
    return 1;
  } else if (a < b) {
    return 0;
  } else {
    return func(a / 3, b) || func(a / 7, b);
  }
}

int main() {
  int T;
  cin >> T;
  while (T--) {
    int a, b;
    cin >> a >> b;
    if (func(a, b)) {
      cout << "Yes" << endl;
    } else {
      cout << "No" << endl;
    }
  }
  return 0;
}
