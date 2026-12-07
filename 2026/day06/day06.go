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
}
