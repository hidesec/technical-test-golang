package shiftarray

func ShiftArray(array []int, i int) []int {
	n := 0
	for n*n < len(array) {
		n++
	}
	if n*n != len(array) || n == 0 {
		return array
	}

	mat := make([][]int, n)
	for r := 0; r < n; r++ {
		mat[r] = make([]int, n)
		for c := 0; c < n; c++ {
			mat[r][c] = array[r*n+c]
		}
	}

	for ring := 0; ring < n/2; ring++ {
		top, left := ring, ring
		bottom, right := n-1-ring, n-1-ring

		var elems []int
		for c := left; c <= right; c++ {
			elems = append(elems, mat[top][c])
		}
		for r := top + 1; r <= bottom; r++ {
			elems = append(elems, mat[r][right])
		}
		for c := right - 1; c >= left; c-- {
			elems = append(elems, mat[bottom][c])
		}
		for r := bottom - 1; r >= top+1; r-- {
			elems = append(elems, mat[r][left])
		}

		ringLen := len(elems)
		shift := i % ringLen
		rotated := make([]int, ringLen)
		for idx := 0; idx < ringLen; idx++ {
			rotated[(idx+shift)%ringLen] = elems[idx]
		}

		idx := 0
		for c := left; c <= right; c++ {
			mat[top][c] = rotated[idx]
			idx++
		}
		for r := top + 1; r <= bottom; r++ {
			mat[r][right] = rotated[idx]
			idx++
		}
		for c := right - 1; c >= left; c-- {
			mat[bottom][c] = rotated[idx]
			idx++
		}
		for r := bottom - 1; r >= top+1; r-- {
			mat[r][left] = rotated[idx]
			idx++
		}
	}

	result := make([]int, n*n)
	for r := 0; r < n; r++ {
		for c := 0; c < n; c++ {
			result[r*n+c] = mat[r][c]
		}
	}
	return result
}
