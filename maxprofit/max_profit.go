package maxprofit

func MaxProfit(prices []int, k int) int {
	n := len(prices)
	if n == 0 || k == 0 {
		return 0
	}

	if k >= n/2 {
		profit := 0
		for i := 1; i < n; i++ {
			if prices[i] > prices[i-1] {
				profit += prices[i] - prices[i-1]
			}
		}
		return profit
	}

	dp := make([][]int, k+1)
	for t := range dp {
		dp[t] = make([]int, n)
	}

	for t := 1; t <= k; t++ {
		maxSoFar := -prices[0]
		for d := 1; d < n; d++ {
			dp[t][d] = dp[t][d-1]
			if prices[d]+maxSoFar > dp[t][d] {
				dp[t][d] = prices[d] + maxSoFar
			}
			if dp[t-1][d]-prices[d] > maxSoFar {
				maxSoFar = dp[t-1][d] - prices[d]
			}
		}
	}

	return dp[k][n-1]
}
