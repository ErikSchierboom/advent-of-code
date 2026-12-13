using Test

@enum Direction north east south west
const NEIGHBOR_OFFSETS = CartesianIndex.([(-1, 0), (0, 1), (1, 0), (0, -1)])
const DIRECTION_OFFSETS = Dict(zip(instances(Direction), NEIGHBOR_OFFSETS))

struct Room
    name::Char
    recursive::Matrix{Char}
    mundane::Matrix{Char}
    mundanepaths::Dict{Direction,Dict{Direction,Int}}
end

flip(direction::Direction) = Direction((Int(direction) + 2) % 4)

function solve(input)
    rooms = parserooms(input)
    memo = Dict()
    grid = map(letter -> findrecursivepaths(letter, rooms, 8, memo), rooms['T'].recursive)
    distances = findexitdistances(grid, [(CartesianIndex(row, 1), west) for row in axes(grid, 1)])
    minimum(distance for ((_, direction), distance) in distances if direction == east)
end

parserooms(input) = Dict(room.name => room for room in map(parseroom, split(input, "\n\n\n")))

function parseroom(input)
    roomline, templatelines, diagramlines = split(input, "\n\n")
    recursive, mundane = parsegrid.([templatelines, diagramlines])
    name, mundanepaths = roomline[end-2], findmundanepaths(mundane)
    Room(name, recursive, mundane, mundanepaths)
end

parsegrid(input) = stack(collect.(readlines(IOBuffer(input))); dims=1)

function findexits(grid)
    dimension = size(grid, 1)
    middle = dimension ÷ 2
    exitindices = CartesianIndex.([(1, middle + 1), (middle + 1, dimension), (dimension, middle + 1), (middle + 1, 1)])
    Dict(zip(instances(Direction), exitindices))
end

function findmundanepaths(grid)
    exits = findexits(grid)
    Dict(direction => findmundanepaths(grid, exit, exits) for (direction, exit) in exits)
end

function findmundanepaths(grid, start, exits)
    distances = Dict{CartesianIndex,Int}(start => 0)
    visited = Set{CartesianIndex}(findall(==('#'), grid))

    queue = [start]

    while !isempty(queue)
        current = popfirst!(queue)
        push!(visited, current)

        for neighbor in NEIGHBOR_OFFSETS .+ current
            neighbor ∈ visited && continue
            checkbounds(Bool, grid, neighbor) || continue

            distance = distances[current] + 1
            if distance < get(distances, neighbor, typemax(Int))
                distances[neighbor] = distance
                push!(queue, neighbor)
            end
        end
    end

    Dict(direction => distances[exit] for (direction, exit) in exits if exit != start && haskey(distances, exit))
end

# Door-to-door distances of `letter`'s room after `recursion` expansions, in the same shape as
# `mundanepaths`. An expanded room's doors are the doors of the middle room on each side.
function findrecursivepaths(letter, rooms, recursion, memo)
    room = rooms[letter]

    if recursion == 0
        return room.mundanepaths
    end

    get!(memo, (letter, recursion)) do
        grid = map(templateletter -> findrecursivepaths(templateletter, rooms, recursion - 1, memo), room.recursive)
        exits = findexits(grid)

        Dict(entry => begin
            distances = findexitdistances(grid, [(exits[entry], entry)])
            Dict(direction => distances[(exits[direction], direction)]
                 for direction in instances(Direction) if direction != entry && haskey(distances, (exits[direction], direction)))
        end for entry in instances(Direction))
    end
end

# Shortest distances over (room index, side entered from) states in a grid of path summaries, from
# any of `starts` to leaving the grid. Keyed by (room index left from, direction left in).
function findexitdistances(grid, starts)
    distances = Dict{Tuple{CartesianIndex,Direction},Int}(start => 0 for start in starts)
    exitdistances = Dict{Tuple{CartesianIndex,Direction},Int}()

    queue = copy(starts)

    # no visited set: steps differ in cost, so a state can still improve after it was popped
    while !isempty(queue)
        current = popfirst!(queue)
        current_index, current_direction = current

        for (neighbor_direction, distance_to_neighbor) in grid[current_index][current_direction]
            distance = distances[current] + distance_to_neighbor
            neighbor_index = current_index + DIRECTION_OFFSETS[neighbor_direction]

            if !checkbounds(Bool, grid, neighbor_index)
                exit = (current_index, neighbor_direction)
                exitdistances[exit] = min(get(exitdistances, exit, typemax(Int)), distance)
                continue
            end

            # one step from this room's door onto the facing door of the neighbor
            neighbor = (neighbor_index, flip(neighbor_direction))
            distance += 1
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
