package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"strings"
)

type Light struct {
	Number int
	Connections map[int]*Light
}

type Coords struct {
	I, J int
}

var LightMap map[int]*Light

func printLight(light *Light) {
	var neighbor int
	for neighbor, _ = range light.Connections {
		break
	}
	fmt.Printf("%d -> [ %d", light.Number, neighbor)
	for key, _ := range light.Connections {
		if key != neighbor {
			fmt.Printf(", %d", key)
		}
	}
	fmt.Println(" ]")
}

func getLight(key int) *Light {
	light, ok := LightMap[key]
	if ! ok {
		light = &Light{ Number: key, Connections: map[int]*Light{} }
		LightMap[key] = light
	}
	return light
}

func readLights(path string) error {
	file, err := os.Open(path)
	if err != nil {
		return  err
	}
	defer file.Close()

	LightMap =  make(map[int]*Light)
	scanner := bufio.NewScanner(file)
	for scanner.Scan() {
		line := scanner.Text()
		result := strings.Split(line,"-")
		label, err := strconv.Atoi(result[0])
		if err != nil {
			return err
	  }
		light := getLight(label)
		neighbors := strings.Split(result[1], ",")

		for _, n := range neighbors {
			link, err := strconv.Atoi(n)
			if err != nil {
				return err
			}
			neighbor, ok := light.Connections[link]
			if ! ok {
				neighbor = getLight(link)
				light.Connections[link] = neighbor
			}
			neighbor.Connections[label] = light
		}
	}
	return scanner.Err()
}

func main() {
	if len(os.Args) != 2 {
		fmt.Fprintf(os.Stderr, "Usage: %s filename\n", os.Args[0])
		os.Exit(1)
	}
	err := readLights(os.Args[1])
	if err != nil {
		fmt.Fprintf(os.Stderr, "%s: readLights(%s) failed: %v\n", 
								os.Args[0], os.Args[1], err)
		os.Exit(2)
	}

  // print out the lights
	// for _, light := range LightMap {
		// printLight(light)
	// }

	// walk the perimeter from a corner, turning right at each corner
	grid := make(map[Coords]*Light)
	var start *Light
	for _, start = range LightMap {
		if len(start.Connections) == 2 {
			break
		}
	}
	pos := Coords{0, 0}
	dir := Coords{0, 1}
	var prev *Light
	light := start
	for {
		grid[pos] = light
		if light != start && len(light.Connections) == 2 {
			dir = Coords{dir.J, -dir.I} // corner: turn right
		}
		var next *Light
		for _, c := range light.Connections {
			// edge nodes have at most 3 connections
			if c != prev && len(c.Connections) <= 3 {
				next = c
				break
			}
		}
		if next == start {
			break
		}
		pos = Coords{pos.I + dir.I, pos.J + dir.J}
		prev, light = light, next
	}

	// size of the grid, from the perimeter
	height, width := 0, 0
	for c := range grid {
		height = max(height, c.I+1)
		width = max(width, c.J+1)
	}
	// fmt.Printf("width is %d, height is %d\n", width, height)

	// fill in the interior row by row: the cell at (i,j) is the unplaced
	// common neighbor of the cells above it and to its left
	placed := make(map[*Light]bool)
	for _, l := range grid {
		placed[l] = true
	}
	for i := 1; i < height-1; i++ {
		for j := 1; j < width-1; j++ {
			left := grid[Coords{i, j - 1}]
			for _, c := range grid[Coords{i - 1, j}].Connections {
				if !placed[c] && left.Connections[c.Number] == c {
					grid[Coords{i, j}] = c
					placed[c] = true
					break
				}
			}
			if grid[Coords{i, j}] == nil {
				fmt.Fprintf(os.Stderr, "%s: no node found for %d,%d\n", os.Args[0], i, j)
				os.Exit(3)
			}
		}
	}

	// for i := 0; i < height; i++ {
		// for j := 0; j < width; j++ {
			// if j > 0 {
				// fmt.Print(" ")
			// }
			// fmt.Printf("%d", grid[Coords{i, j}].Number)
		// }
		// fmt.Println()
	// }
  if height % 2 == 1 && width % 2 == 1 {
		ci := height / 2
		cj := width / 2
		fmt.Printf("%d\n", grid[Coords{ci, cj}].Number)
	}
}
