using DataStructures, Test

# Shortest path from the left side to the right side of the first room, expanded `recursion` times.
function part_1(rooms, start, recursion=8)
    template = rooms[start].template
    blocks = [expand(r, rooms, recursion - 1) for r in template]
    starts = [(west, CartesianIndex(row, 1)) for row in axes(blocks, 1)]
    crossings(blocks, starts, (position, out) -> out == east)[east]
end
part_2(rooms, start) = 0

@enum Direction north east south west
const NEIGHBOR_OFFSETS = CartesianIndex.([(-1, 0), (0, 1), (1, 0), (0, -1)])
const DIRECTION_OFFSETS = Dict(zip(instances(Direction), NEIGHBOR_OFFSETS))

flip(direction::Direction) = Direction((Int(direction) + 2) % 4)

function solve(input)
    rooms = parserooms(input)
    start = match(r"Room \"(.)\"", input)[1][1]
    part_1(rooms, start), part_2(rooms, start)
end

struct Room
    name::Char
    template::Matrix{Char}
    paths::Dict{Direction,Dict{Direction,Int}}
end

parserooms(input) = Dict(room.name => room for room in map(parseroom, split(input, "\n\n\n")))

function parseroom(input)
    roomline, templatelines, diagramlines = split(input, "\n\n")
    template, grid = parsegrid.([templatelines, diagramlines])
    name, paths = roomline[end-2], findpaths(grid)
    Room(name, template, paths)
end

parsegrid(input) = stack(collect.(readlines(IOBuffer(input))); dims=1)

function findpaths(grid)
    dimension = size(grid, 1)
    middle = dimension ÷ 2
    exitindices = CartesianIndex.([(1, middle + 1), (middle + 1, dimension), (dimension, middle + 1), (middle + 1, 1)])
    exits = Dict(zip(instances(Direction), exitindices))

    Dict(direction => findpaths(grid, exit, exits) for (direction, exit) in exits)
end

function findpaths(grid, start, exits)
    distances = Dict{CartesianIndex,Int}(start => 0)
    visited = Set{CartesianIndex}(findall(==('#'), grid))

    queue = [start]

    while !isempty(queue)
        current = pop!(queue)
        current ∈ visited && continue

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

# Exit-to-exit distances of `letter`'s room after `recursion` levels of expansion,
# in the same shape as `Room.paths`: entry side => (exit side => distance).
function expand(letter, rooms, recursion, memo=Dict{Tuple{Char,Int},Dict{Direction,Dict{Direction,Int}}}())
    recursion == 0 && return rooms[letter].paths

    get!(memo, (letter, recursion)) do
        blocks = [expand(r, rooms, recursion - 1, memo) for r in rooms[letter].template]
        n = size(blocks, 1)
        middle = n ÷ 2 + 1
        gates = Dict(zip(instances(Direction), CartesianIndex.([(1, middle), (middle, n), (n, middle), (middle, 1)])))
        Dict(entry => crossings(blocks, [(entry, gates[entry])], (position, out) -> out != entry && position == gates[out])
             for entry in instances(Direction))
    end
end

# Dijkstra over (entry side, block) states. Returns, per side, the shortest distance from any
# of `starts` to leaving the grid of blocks on that side, where `isexit(position, out)` says
# whether leaving block `position` in direction `out` counts.
function crossings(blocks, starts, isexit)
    distances = Dict(start => 0 for start in starts)
    queue = BinaryMinHeap([(0, start) for start in starts])
    done = Set{Tuple{Direction,CartesianIndex{2}}}()
    result = Dict{Direction,Int}()

    while !isempty(queue)
        distance, current = pop!(queue)
        current ∈ done && continue
        push!(done, current)
        side, position = current

        for (out, cost) in blocks[position][side]
            next = position + DIRECTION_OFFSETS[out]

            if !checkbounds(Bool, blocks, next)
                if isexit(position, out)
                    result[out] = min(get(result, out, typemax(Int)), distance + cost)
                end
                continue
            end

            # step from this block's exit cell onto the neighbor's matching exit cell
            neighbor = (flip(out), next)
            newdistance = distance + cost + 1
            if newdistance < get(distances, neighbor, typemax(Int))
                distances[neighbor] = newdistance
                push!(queue, (newdistance, neighbor))
            end
        end
    end

    result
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
    part_1_sample, part_2_sample = solve(SAMPLE)
    part_1, part_2 = solve(read("day12.txt", String))

    @testset "part 1" begin
        @test part_1_sample == 19472200
        @test part_1 == 8523187
    end

    @testset "part 2" begin
        @test part_2_sample == 0
        @test part_2 == 0
    end
end
