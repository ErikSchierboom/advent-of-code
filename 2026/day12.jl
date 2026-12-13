using Test

part_1(rooms) = execute(2026, instructions)
part_2(rooms) = 0

@enum Direction north east south west
const NEIGHBOR_OFFSETS = CartesianIndex.([(-1, 0), (0, 1), (1, 0), (0, -1)])
const DIRECTION_OFFSETS = Dict(zip(instances(Direction), NEIGHBOR_OFFSETS))

function solve(input)
    instructions = parserooms(input)
    part_1(instructions), part_2(instructions)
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

    Dict(direction => distances[exit]
         for (direction, exit) in exits
         if exit != start && haskey(distances, exit))
end

function expand(letter, rooms)
    room = rooms[letter]




    if recursion == 0
        return room.template
    end

    blocks = [expand(r, rooms, recursion - 1) for r in room.template]
    reduce(vcat, [reduce(hcat, row) for row in eachrow(blocks)])
end



function shortestpathtoworkshop(letter, rooms)
    room = rooms[letter]
    neighbor_offsets = CartesianIndex.([(-1, 0), (0, 1), (1, 0), (0, -1)])
    indices = collect(CartesianIndices(rooms[letter].template))

    starts = collect(indices[:, begin])
    ends = collect(indices[:, end])

    for start in starts
        distances = Dict{CartesianIndex,Int}(start => 0)
        visited = Set{CartesianIndex}()

        queue = [start]

        while !isempty(queue)
            current = pop!(queue)
            current ∈ visited && continue

            push!(visited, current)

            for neighbor in neighbor_offsets .+ current
                if !haskey(room.paths, neighbor)
                    continue
                end
                neighbor ∈ visited && continue
                checkbounds(Bool, grid, neighbor) || continue

                distance_to_neighbor = room.paths[neighbor]
                distance = distances[current] + distance_to_neighbor
                if distance < get(distances, neighbor, typemax(Int))
                    distances[neighbor] = distance
                    push!(queue, neighbor)
                end
            end
        end

    end
end

function shortestpathtoworkshop(letter, rooms, start)
    neighbor_offsets = CartesianIndex.([(-1, 0), (0, 1), (1, 0), (0, -1)])
    distances = Dict{CartesianIndex,Int}(start => 0)
    visited = Set{CartesianIndex}(findall(==('#'), grid))

    queue = [start]

    while !isempty(queue)
        current = pop!(queue)
        current ∈ visited && continue

        push!(visited, current)

        for neighbor in neighbor_offsets .+ current
            neighbor ∈ visited && continue
            checkbounds(Bool, grid, neighbor) || continue

            distance = distances[current] + 1
            if distance < get(distances, neighbor, typemax(Int))
                distances[neighbor] = distance
                push!(queue, neighbor)
            end
        end
    end

    Dict(offset => distances[exit] for (exit, offset) in zip(exits, neighbor_offsets) if exit ∈ visited && exit != start)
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
        @test part_1_sample == 3545
        @test part_1 == 8523187
    end

    @testset "part 2" begin
        @test part_2_sample == 0
        @test part_2 == 0
    end
end
