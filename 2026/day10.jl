using DataStructures, Test

part_1(regions) = prod(map(shortest_independent_pathtoshelters, regions))
part_2(regions) = prod(map(shortest_synchronized_path_to_shelters, regions))

const NEIGHBOR_OFFSETS = CartesianIndex.([(-1, 0), (0, 1), (1, 0), (0, -1)])

function shortest_independent_pathtoshelters(region)
    shortestpathsfromstarts = shortestpaths(region, region.starts)
    sum(shortestpathsfromstarts[shelter] for shelter in region.shelters)
end

function shortest_synchronized_path_to_shelters(region)
    starts = sort(collect(region.starts))
    shelters = sort(collect(region.shelters))
    fromshelters = shortestpaths(region, region.shelters)

    move(state, offset) = sort([c + offset ∈ region.crystals ? c : c + offset for c in state])
    heuristic(state) = maximum(fromshelters[c] for c in state)
    isgoal(state) = state == shelters
    neighbors(state) = (move(state, offset) for offset in NEIGHBOR_OFFSETS)

    distances = search([starts], neighbors, isgoal, heuristic)
    distances[shelters]
end

function shortestpaths(region, from)
    isgoal(_) = false
    heuristic(_) = 0
    neighbors = position -> (n for n in NEIGHBOR_OFFSETS .+ position if n ∉ region.crystals)
    search(from, neighbors, isgoal, heuristic)
end

function search(starts, neighbors, isgoal, heuristic)
    T = eltype(starts)
    distances = Dict{T,Int}(start => 0 for start in starts)
    queue = BinaryMinHeap{Tuple{Int,T}}([(heuristic(start), start) for start in starts])
    visited = Set{T}()

    while !isempty(queue)
        _, current = pop!(queue)
        current ∈ visited && continue
        isgoal(current) && break

        push!(visited, current)

        for neighbor in neighbors(current)
            neighbor ∈ visited && continue

            distance = distances[current] + 1
            if distance < get(distances, neighbor, typemax(Int))
                distances[neighbor] = distance
                push!(queue, (distance + heuristic(neighbor), neighbor))
            end
        end
    end

    distances
end

struct Region
    grid::Matrix{Char}
    starts::Set{CartesianIndex{2}}
    shelters::Set{CartesianIndex{2}}
    crystals::Set{CartesianIndex{2}}
end

function parseregion(input)
    grid = stack(collect.(readlines(IOBuffer(input))); dims=1)
    starts = Set(findall(grid .== '@'))
    shelters = Set(findall(grid .== 'S'))
    crystals = Set(findall(grid .== '#'))
    Region(grid, starts, shelters, crystals)
end

parseregions(input) = map(parseregion, split(input, "\n\n"))

function solve(input)
    regions = parseregions(input)
    part_1(regions), part_2(regions)
end

const SAMPLE = """
    ###################
    #@#...#@....#@....#
    #.#.#.#.###.#.#####
    #...#.#.#.#.#.#...#
    #.#####.#.#.#.#.#.#
    #....S#...#S#...#S#
    ###################

    #########################
    #@..#.#@....#@..#.#@....#
    #.###.#.#####.#.#.#####.#
    #.....#.#...#.#.#.#.#...#
    #####.#.#.###.###.#.#.###
    #....S#....S#....S#....S#
    #########################

    #########################
    #@..#...#@....#.#@......#
    #.#.#.#.#.#####.#.#.#####
    #.#...#.#.#.....#.#.....#
    #.#######.#.###.#.#####.#
    #...#...#.#...#.#.#...#.#
    #.#.#.###.###.#.#.###.#.#
    #.#....S#.....#S#...#..S#
    #########################
    """

function test()
    part_1_sample, part_2_sample = solve(SAMPLE)
    part_1, part_2 = solve(read("day10.txt", String))

    @testset "part 1" begin
        @test part_1_sample == 48384
        @test part_1 == 32170844160
    end

    @testset "part 2" begin
        @test part_2_sample == 11424
        @test part_2 == 730422000
    end
end
