#include <iostream>
#include <vector>
using namespace std;

int main() {
  int n;
  cin >> n;
  vector<int> a(n);
  for (int i = 0; i < n; i++) {
    cin >> a[i];
  }

  int max_sum = a[0], sum = 0;
  for (int i = 0; i < n; i++) {
    sum += a[i];
    if (sum > max_sum)
      max_sum = sum;
    if (sum < 0)
      sum = 0;
  }
  cout << max_sum << endl;
}