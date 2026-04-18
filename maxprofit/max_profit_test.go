package maxprofit

import "testing"

func TestMaxProfit(t *testing.T) {
	tests := []struct {
		name   string
		prices []int
		k      int
		want   int
	}{
		{
			name:   "example from test",
			prices: []int{4, 11, 2, 20, 59, 80},
			k:      2,
			want:   85,
		},
		{
			name:   "single transaction",
			prices: []int{3, 2, 6, 5, 0, 3},
			k:      1,
			want:   4,
		},
		{
			name:   "unlimited transactions (k >= n/2)",
			prices: []int{1, 2, 3, 4, 5},
			k:      10,
			want:   4,
		},
		{
			name:   "no profit possible",
			prices: []int{7, 6, 4, 3, 1},
			k:      2,
			want:   0,
		},
		{
			name:   "empty prices",
			prices: []int{},
			k:      2,
			want:   0,
		},
		{
			name:   "k=0",
			prices: []int{4, 11, 2, 20},
			k:      0,
			want:   0,
		},
		{
			name:   "two transactions better than one",
			prices: []int{3, 3, 5, 0, 0, 3, 1, 4},
			k:      2,
			want:   6,
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := MaxProfit(tt.prices, tt.k)
			if got != tt.want {
				t.Errorf("MaxProfit(%v, %d) = %d, want %d", tt.prices, tt.k, got, tt.want)
			}
		})
	}
}
