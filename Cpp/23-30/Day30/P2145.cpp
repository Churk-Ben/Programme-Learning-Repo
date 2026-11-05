#include <iostream>
#include <vector>
typedef long long ll;
using namespace std;

int main() {
  int a, b;
  cin >> a >> b;
  vector<ll> dp(b + 1, 0);
  dp[a] = 1;
  for (int i = a + 2; i <= b; i++) {
    dp[i] = dp[i - 2] + dp[i - 3];
  }
  cout << dp[b] << endl;
  return 0;
}