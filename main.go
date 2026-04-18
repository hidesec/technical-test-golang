package main

import (
	"fmt"

	"folkatech-test/maxprofit"
	"folkatech-test/shiftarray"
)

func main() {
	prices := []int{4, 11, 2, 20, 59, 80}
	fmt.Printf("MaxProfit(%v, 2) = %d\n", prices, maxprofit.MaxProfit(prices, 2))

	arr := []int{1, 2, 3, 4, 5, 6, 7, 8, 9}
	fmt.Printf("ShiftArray(%v, 1) = %v\n", arr, shiftarray.ShiftArray(arr, 1))
	fmt.Printf("ShiftArray(%v, 2) = %v\n", arr, shiftarray.ShiftArray(arr, 2))
}
