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

type Coords struct {
	I, J int
}

var LightMap map[int]*Light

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
	for _, light := range LightMap {
		printLight(light)
	}

	// ok, find the coordinate layout
	// first, the corners
	grid := make(map[Coords]*Light)
	width := 0
	var light *Light
	var neighbor *Light
	for _, light = range LightMap {
		if len(light.Connections) == 2 {
			break
		}
	}
	fmt.Printf("0,%d is %d\n", width, light.Number)
	grid[Coords{I:0,J:width}] = light
	width = width + 1
	for _, neighbor = range light.Connections {
	fmt.Printf("0,%d is %d\n", width, neighbor.Number)
		grid[Coords{I:0,J:width}] = neighbor
		width = width + 1
		break
	}
	prev := light
	for len(neighbor.Connections) == 3  {
		// fmt.Printf("looking at %d\n", neighbor.Number)
		var next *Light
		for _, next = range neighbor.Connections {
			// fmt.Printf("considering %d...", next.Number)
			if next == prev {
				// fmt.Printf("but that's where we came from\n")
				continue
			}
			if len(next.Connections) > 3 {
				// fmt.Printf("but that's not an edge node\n")
				continue
			}
			break
		}
		fmt.Printf("0,%d is %d\n", width, next.Number)
		grid[Coords{I:0,J:width}] = next
		width = width + 1
		prev = neighbor
		neighbor = next
	}
	light = neighbor
	fmt.Printf("width is %d\n", width)
	height := 1
	for _, neighbor = range light.Connections {
		if neighbor == prev {
			continue
		}
		fmt.Printf("%d,%d is %d\n", height, width-1, neighbor.Number)
		grid[Coords{I:height,J:width-1}] = neighbor
		height = height + 1
		break
	}
	prev = light
	for len(neighbor.Connections) == 3  {
		// fmt.Printf("looking at %d\n", neighbor.Number)
		var next *Light
		for _, next = range neighbor.Connections {
			// fmt.Printf("considering %d...", next.Number)
			if next == prev {
				// fmt.Printf("but that's where we came from\n")
				continue
			}
			if len(next.Connections) > 3 {
				// fmt.Printf("but that's not an edge node\n")
				continue
			}
			break
		}
		fmt.Printf("%d,%d is %d\n", height, width-1, next.Number)
		grid[Coords{I:height,J:width-1}] = next
		height = height + 1
		prev = neighbor
		neighbor = next
	}
	fmt.Printf("height is %d\n", height)

	j := width - 1
	light = neighbor
	for _, neighbor = range light.Connections {
		if neighbor == prev {
			continue
		}
		j = j - 1
		fmt.Printf("%d,%d is %d\n", height-1, j, neighbor.Number)
		grid[Coords{I:height-1,J:j}] = neighbor
		break
	}
	prev = light
	for len(neighbor.Connections) == 3  {
		// fmt.Printf("looking at %d\n", neighbor.Number)
		var next *Light
		for _, next = range neighbor.Connections {
			// fmt.Printf("considering %d...", next.Number)
			if next == prev {
				// fmt.Printf("but that's where we came from\n")
				continue
			}
			if len(next.Connections) > 3 {
				// fmt.Printf("but that's not an edge node\n")
				continue
			}
			break
		}
		j = j - 1
		fmt.Printf("%d,%d is %d\n", height-1, j, next.Number)
		grid[Coords{I:height-1,J:j}] = next
		prev = neighbor
		neighbor = next
	}

	i := height - 1
	light = neighbor
	for _, neighbor = range light.Connections {
		if neighbor == prev {
			continue
		}
		i = i - 1
		fmt.Printf("%d,%d is %d\n", i, 0, neighbor.Number)
		grid[Coords{I:i,J:0}] = neighbor
		break
	}
	prev = light
	// printLight(neighbor)
	for len(neighbor.Connections) == 3  {
		// fmt.Printf("looking at %d\n", neighbor.Number)
		var next *Light
		for _, next = range neighbor.Connections {
			// fmt.Printf("considering %d...", next.Number)
			if next == prev {
				// fmt.Printf("but that's where we came from\n")
				continue
			}
			if len(next.Connections) > 3 {
				// fmt.Printf("but that's not an edge node\n")
				continue
			}
			// fmt.Printf("choosing %d\n", next.Number)
			break
		}
		i = i - 1
		if i==0 {
			if next != grid[Coords{I:0,J:0}] {
				fmt.Fprintf(os.Stderr, "%s: 0,0 doesn't match!\n", os.Args[0])
				os.Exit(1)
			}
			break
		}
		fmt.Printf("%d,%d is %d\n", i, 0, next.Number)
		prev = neighbor
		neighbor = next
	}
}
