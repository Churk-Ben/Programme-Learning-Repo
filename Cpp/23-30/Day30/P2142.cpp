#include <algorithm>
#include <climits>
#include <iostream>
#include <vector>
using namespace std;

// ============================================================
// 通用 DP 范式（脱离题目情景）
//
//   1. 定义状态   dp[state] = 子问题 state 的最优值
//   2. 初始化     dp[base1..baseK] = 基准值
//   3. 状态转移   dp[state] = optimize( dp[state], dp[prev] + gain )
//   4. 取答案     answer = dp[target] 或 max(dp[0..n])
//
//   核心模式：
//     for 阶段:
//       for 状态:
//         决定(选) / 决定(跳过) → 取优
// ============================================================

// ---- 工具：求较小 &amp; 较大值 ----
int min2(int a, int b) { return a < b ? a : b; }
int max2(int a, int b) { return a > b ? a : b; }

// ============================================================
// 范式 A — 一维背包（0-1）
//   state  = 已消耗的资源量
//   dp[s]  = 资源量为 s 时的最大收益
//   转移   = 决定(选): dp[s] ← dp[s - cost] + gain
//           决定(跳过): dp[s] 不变
//   方向   = 状态倒序（每阶段至多选一次）
// ============================================================
template <typename Gain>
vector<Gain> dp_knapsack_01(int bound, const vector<int> &costs,
                            const vector<Gain> &gains) {
  vector<Gain> dp(bound + 1, Gain(0));
  int n = costs.size();
  for (int i = 0; i < n; i++) { // 阶段：逐个考虑元素
    int cost = costs[i];
    Gain gain = gains[i];
    for (int s = bound; s >= cost; s--) // 状态倒序
      dp[s] = max2(dp[s], dp[s - cost] + gain);
  }
  return dp;
}
// 答案 = dp[bound]

// ----------------------------------------------------------
// 范式 A&#39; — 一维背包（完全，每阶段可选无限次）
//   唯一区别：状态正序
// ----------------------------------------------------------
template <typename Gain>
vector<Gain> dp_knapsack_complete(int bound, const vector<int> &costs,
                                  const vector<Gain> &gains) {
  vector<Gain> dp(bound + 1, Gain(0));
  int n = costs.size();
  for (int i = 0; i < n; i++) {
    int cost = costs[i];
    Gain gain = gains[i];
    for (int s = cost; s <= bound; s++) // 正序 → 允许重复用
      dp[s] = max2(dp[s], dp[s - cost] + gain);
  }
  return dp;
}

// ============================================================
// 范式 B — 二维背包（0-1）
//   state = (s1, s2)  两维资源消耗
//   dp[s1][s2] = 最大收益
// ============================================================
template <typename Gain>
vector<vector<Gain>> dp_knapsack_2d(int b1, int b2, const vector<int> &c1,
                                    const vector<int> &c2,
                                    const vector<Gain> &gains) {
  vector dp(b1 + 1, vector<Gain>(b2 + 1, Gain(0)));
  int n = c1.size();
  for (int i = 0; i < n; i++) {
    for (int s1 = b1; s1 >= c1[i]; s1--)
      for (int s2 = b2; s2 >= c2[i]; s2--)
        dp[s1][s2] = max2(dp[s1][s2], dp[s1 - c1[i]][s2 - c2[i]] + gains[i]);
  }
  return dp;
}

// ============================================================
// 范式 C — 序列 DP（LIS / 最长上升子序列）
//   state  = 以第 i 个位置结尾
//   dp[i]  = 长度
//   转移   = dp[i] = max( dp[j] + 1 )  对所有 j &lt; i 且满足条件
// ============================================================
vector<int> dp_lis(const vector<int> &a) {
  int n = a.size();
  vector<int> dp(n, 1);           // 初始化：每个位置至少长度 1
  for (int i = 0; i < n; i++) {   // 阶段
    for (int j = 0; j < i; j++) { // 前驱状态
      if (a[j] < a[i])
        dp[i] = max2(dp[i], dp[j] + 1);
    }
  }
  return dp;
}
// 答案 = max(dp[0..n-1])

// ============================================================
// 范式 D — 序列 DP（LCS / 最长公共子序列）
//   state  = (i, j)  第一序列前 i 个 &amp; 第二序列前 j 个
//   dp[i][j] = 该子问题的最长公共子序列长度
//   转移   = 匹配: dp[i-1][j-1] + 1
//           不匹配: max(dp[i-1][j], dp[i][j-1])
// ============================================================
int dp_lcs(const vector<int> &a, const vector<int> &b) {
  int n = a.size(), m = b.size();
  vector dp(n + 1, vector<int>(m + 1, 0));
  for (int i = 1; i <= n; i++) {
    for (int j = 1; j <= m; j++) {
      if (a[i - 1] == b[j - 1])
        dp[i][j] = dp[i - 1][j - 1] + 1; // 决定(匹配)
      else
        dp[i][j] = max2(dp[i - 1][j], dp[i][j - 1]); // 决定(跳过一个)
    }
  }
  return dp[n][m];
}

// ============================================================
// 范式 E — 恰好 vs 不超过
//   若要求「恰好用完」资源，初始化改用 -INF / +INF：
//     dp[0] = 0; dp[1..bound] = -INF  (最大化)
//     dp[0] = 0; dp[1..bound] = +INF  (最小化)
//   若要求「不超过」，全初始化为 0。
// ============================================================

// ============================================================
// 范式 F — 区间 DP
//   state  = [l, r] 区间
//   dp[l][r] = 该区间的最优值
//   转移   = 枚举分割点 k，合并 dp[l][k] + dp[k+1][r]
//   遍历   = 按区间长度从小到大
// ============================================================

// ——————————————————————————————————————————————————————————
// 回到本题：用范式 A 解决
// ——————————————————————————————————————————————————————————
int main() {
  const int TIME_LIMIT = 120;

  int n, diff_limit;
  cin >> n >> diff_limit;

  vector<int> costs, gains;
  for (int i = 0; i < n; i++) {
    int diff, time;
    cin >> diff >> time;
    if (diff <= diff_limit) {
      costs.push_back(time); // cost = 耗时
      gains.push_back(1);    // gain = 1 道题
    }
  }

  auto dp = dp_knapsack_01(TIME_LIMIT, costs, gains);
  cout << dp[TIME_LIMIT] << endl;
  return 0;
}
