package main

import (
	"bufio"
	"fmt"
	"os"
)

func readLines(path string) ([]string, error) {
	file, err := os.Open(path)
	if err != nil {
		return nil, err
	}
	defer file.Close()

	var lines []string
	scanner := bufio.NewScanner(file)
	for scanner.Scan() {
		lines = append(lines, scanner.Text())
	}
	return lines, scanner.Err()
}

func main() {
	if len(os.Args) != 2 {
		fmt.Fprintf(os.Stderr, "Usage: %s filename\n", os.Args[0])
		os.Exit(1)
	}
	data, err := readLines(os.Args[1])
	if err != nil {
		fmt.Fprintf(os.Stderr, "%s: readLines(%s) failed: %v\n", 
								os.Args[0], os.Args[1], err)
	 	os.Exit(2)
	}
	for _, line := range data {
		fmt.Println(line)
	}
}
