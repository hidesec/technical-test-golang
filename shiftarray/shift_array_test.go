package shiftarray

import (
	"reflect"
	"testing"
)

func TestShiftArray(t *testing.T) {
	tests := []struct {
		name  string
		array []int
		i     int
		want  []int
	}{
		{
			name:  "shift 1 - from test",
			array: []int{1, 2, 3, 4, 5, 6, 7, 8, 9},
			i:     1,
			want:  []int{4, 1, 2, 7, 5, 3, 8, 9, 6},
		},
		{
			name:  "shift 2 - from test",
			array: []int{1, 2, 3, 4, 5, 6, 7, 8, 9},
			i:     2,
			want:  []int{7, 4, 1, 8, 5, 2, 9, 6, 3},
		},
		{
			name:  "shift 0 - no change",
			array: []int{1, 2, 3, 4, 5, 6, 7, 8, 9},
			i:     0,
			want:  []int{1, 2, 3, 4, 5, 6, 7, 8, 9},
		},
		{
			name:  "shift 8 - full rotation (ring has 8 elements)",
			array: []int{1, 2, 3, 4, 5, 6, 7, 8, 9},
			i:     8,
			want:  []int{1, 2, 3, 4, 5, 6, 7, 8, 9},
		},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			got := ShiftArray(tt.array, tt.i)
			if !reflect.DeepEqual(got, tt.want) {
				t.Errorf("ShiftArray(%v, %d) = %v, want %v", tt.array, tt.i, got, tt.want)
			}
		})
	}
}
