using Test

const DIRECTIONS = CartesianIndex.([(-1, 0), (0, 1), (1, 0), (0, -1)]) # north, east, south, west
const RECURSIVE_EXPANSIONS = 8

struct Room
    name::Char
    recursive::Matrix{Char}
    mundane::Matrix{Char}
end

function solve(input)
    rooms = parserooms(input)
    memo = Dict()
    grid = map(letter -> findrecursivepaths(letter, rooms, RECURSIVE_EXPANSIONS, memo), rooms['T'].recursive)
    distances = findexitdistances(grid, [(CartesianIndex(row, 1), CartesianIndex(0, -1)) for row in axes(grid, 1)])
    minimum(distance for ((_, direction), distance) in distances if direction == CartesianIndex(0, 1))
end

parserooms(input) = Dict(room.name => room for room in map(parseroom, split(input, "\n\n\n")))

function parseroom(input)
    roomline, templatelines, diagramlines = split(input, "\n\n")
    recursive, mundane = parsegrid.([templatelines, diagramlines])
    name = roomline[end-2]
    Room(name, recursive, mundane)
end

parsegrid(input) = stack(collect.(readlines(IOBuffer(input))); dims=1)

function findexits(grid)
    radius = size(grid, 1) ÷ 2
    center = CartesianIndex(radius + 1, radius + 1)
    Dict(direction => center + radius * direction for direction in DIRECTIONS)
end

function findmundanepaths(grid)
    exits = findexits(grid)
    Dict(direction => findmundanepaths(grid, exit, exits) for (direction, exit) in exits)
end

function findmundanepaths(grid, start, exits)
    distances = Dict{CartesianIndex,Int}(start => 0)
    visited = Set{CartesianIndex}()
    queue = [start]

    while !isempty(queue)
        current = popfirst!(queue)
        push!(visited, current)

        for neighbor in DIRECTIONS .+ current
            checkbounds(Bool, grid, neighbor) || continue
            grid[neighbor] == '#' && continue
            neighbor ∈ visited && continue

            distance = distances[current] + 1
            if distance < get(distances, neighbor, typemax(Int))
                distances[neighbor] = distance
                push!(queue, neighbor)
            end
        end
    end

    Dict(direction => distances[exit] for (direction, exit) in exits if exit != start && haskey(distances, exit))
end

function findrecursivepaths(letter, rooms, recursion, memo)
    room = rooms[letter]

    recursion == 0 && return findmundanepaths(room.mundane)

    get!(memo, (letter, recursion)) do
        grid = map(templateletter -> findrecursivepaths(templateletter, rooms, recursion - 1, memo), room.recursive)
        exits = findexits(grid)

        Dict(entry => begin
            distances = findexitdistances(grid, [(exits[entry], entry)])
            Dict(direction => distances[(exits[direction], direction)]
                 for direction in DIRECTIONS if direction != entry && haskey(distances, (exits[direction], direction)))
        end for entry in DIRECTIONS)
    end
end

function findexitdistances(grid, starts)
    distances = Dict{Tuple{CartesianIndex{2},CartesianIndex{2}},Int}(start => 0 for start in starts)
    exitdistances = Dict{Tuple{CartesianIndex{2},CartesianIndex{2}},Int}()

    queue = copy(starts)

    while !isempty(queue)
        current = popfirst!(queue)
        current_index, current_direction = current

        for (neighbor_direction, distance_to_neighbor) in grid[current_index][current_direction]
            distance = distances[current] + distance_to_neighbor
            neighbor_index = current_index + neighbor_direction

            if !checkbounds(Bool, grid, neighbor_index)
                exit = (current_index, neighbor_direction)
                exitdistances[exit] = min(get(exitdistances, exit, typemax(Int)), distance)
                continue
            end

            neighbor = (neighbor_index, -neighbor_direction)
            distance += 1 # this is the step between the rooms
            if distance < get(distances, neighbor, typemax(Int))
                distances[neighbor] = distance
                push!(queue, neighbor)
            end
        end
    end

    exitdistances
end

const SAMPLE = """
    Room "T":

    92tt9
    2929t
    TTt2T
    ttt29
    99t9t

    ##.##
    ##..#
    ..#..
    #...#
    ##.##


    Room "t":

    t9tt9
    9t2tt
    t9t9t
    tt22t
    9tt29

    ##.##
    ##..#
    ..#..
    #..##
    ##.##


    Room "9":

    92229
    ttt9t
    t2ttt
    t9t29
    9tt9t

    ##.##
    ###.#
    ..#..
    #.###
    ##.##


    Room "2":

    92299
    222t2
    222t2
    9t222
    29229

    ##.##
    #..##
    ..#..
    ##..#
    ##.##
    """

function test()
    part_1_sample = solve(SAMPLE)
    part_1 = solve(read("day12.txt", String))

    @testset "part 1" begin
        @test part_1_sample == 19472200
        @test part_1 == 797942033276968
    end
end
