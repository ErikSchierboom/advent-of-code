using Test

part_1(rooms) = execute(2026, instructions)
part_2(rooms) = 0

function solve(input)
    instructions = parserooms(input)
    part_1(instructions), part_2(instructions)
end

struct Room
    name::Char
    template::Matrix{Char}
    paths::Vector{Dict{CartesianIndex{2},Int}}
end

parsegrid(input) = stack(collect.(readlines(IOBuffer(input))); dims=1)

function parseroom(input)
    roomline, templatelines, diagramlines = split(input, "\n\n")
    name = roomline[end-2]
    template, grid = parsegrid.([templatelines, diagramlines])
    rows, cols = size(grid)
    exits = CartesianIndex.([(1, cols ÷ 2 + 1), (rows ÷ 2 + 1, cols), (rows, cols ÷ 2 + 1), (rows ÷ 2 + 1, 1)])
    exitpaths = [findexitpaths(grid, exit, exits) for exit in exits]

    Room(name, template, exitpaths)
end

parserooms(input) = Dict(room.name => room for room in map(parseroom, split(input, "\n\n\n")))

function findexitpaths(grid, start, exits)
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
