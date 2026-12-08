package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"strings"
)

type Coords struct {
	I, J int
}

type Light struct {
	Number int
	Connections map[int]*Light
	Position Coords
}

var LightMap map[int]*Light
var LightGrid map[Coords]*Light

func printCoords(pos Coords) {
	fmt.Printf("(%d, %d)\n", pos.I, pos.J)
}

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

func placeLight(pos Coords, light *Light) {
		LightGrid[pos] = light
		light.Position = pos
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

	// walk the perimeter from a corner, turning right at each corner
	LightGrid = make(map[Coords]*Light)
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
		placeLight(pos, light)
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

	// size of the LightGrid, from the perimeter
	height, width := 0, 0
	for c := range LightGrid {
		height = max(height, c.I+1)
		width = max(width, c.J+1)
	}

	// fill in the interior row by row: the cell at (i,j) is the unplaced
	// common neighbor of the cells above it and to its left
	placed := make(map[*Light]bool)
	for _, l := range LightGrid {
		placed[l] = true
	}
	for i := 1; i < height-1; i++ {
		for j := 1; j < width-1; j++ {
			left := LightGrid[Coords{i, j - 1}]
			for _, c := range LightGrid[Coords{i - 1, j}].Connections {
				if !placed[c] && left.Connections[c.Number] == c {
					placeLight(Coords{i, j}, c)
					placed[c] = true
					break
				}
			}
			if LightGrid[Coords{i, j}] == nil {
				fmt.Fprintf(os.Stderr, "%s: no node found for %d,%d\n", os.Args[0], i, j)
				os.Exit(3)
			}
		}
	}

	// part 1: find center
  if height % 2 == 1 && width % 2 == 1 {
		ci := height / 2
		cj := width / 2
		fmt.Printf("%d\n", LightGrid[Coords{ci, cj}].Number)
	}

	// part 2: find coordinate transformation to transform IDs 1, 2, and 3's
	// coordinates to match the requirement:
	requirements := map[int]Coords{}
	target := 2026
	if width < 10 {
		requirements[1] = Coords{11, 20}
		requirements[2] = Coords{10, 22}
		requirements[3] = Coords{12, 20}
		target = 7
	} else {
		requirements[1] = Coords{47, 30}
		requirements[2] = Coords{29, 59}
		requirements[3] = Coords{56, 35}
		target = 2026
	}

	// the allowed transformations are the 8 rotations/reflections followed by
	// a translation; try each and keep the one that satisfies the requirements
	orientations := []func(Coords) Coords{
		func(c Coords) Coords { return Coords{c.I, c.J} },
		func(c Coords) Coords { return Coords{c.J, -c.I} },
		func(c Coords) Coords { return Coords{-c.I, -c.J} },
		func(c Coords) Coords { return Coords{-c.J, c.I} },
		func(c Coords) Coords { return Coords{c.J, c.I} },
		func(c Coords) Coords { return Coords{c.I, -c.J} },
		func(c Coords) Coords { return Coords{-c.J, -c.I} },
		func(c Coords) Coords { return Coords{-c.I, c.J} },
	}
	found := false
	for _, orient := range orientations {
		o1 := orient(LightMap[1].Position)
		shift := Coords{requirements[1].I - o1.I, requirements[1].J - o1.J}
		ok := true
		for id, want := range requirements {
			o := orient(LightMap[id].Position)
			if (Coords{o.I + shift.I, o.J + shift.J}) != want {
				ok = false
				break
			}
		}
		if !ok {
			continue
		}
		newGrid := make(map[Coords]*Light, len(LightGrid))
		for _, l := range LightGrid {
			o := orient(l.Position)
			l.Position = Coords{o.I + shift.I, o.J + shift.J}
			newGrid[l.Position] = l
		}
		LightGrid = newGrid
		found = true
		break
	}
	if !found {
		fmt.Fprintf(os.Stderr, "%s: no transformation satisfies the requirements\n", os.Args[0])
		os.Exit(4)
	}
	printCoords(LightMap[target].Position)
}
