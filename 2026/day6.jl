using Combinatorics, IterTools, Test

function part_1(grid)
    middle = size(grid)[1] ÷ 2 + 1
    grid[middle, middle]
end

function part_2(grid, placed, target)
    for flip in (false, true), turns in 0:3
        oriented = rotl90(flip ? reverse(grid, dims=1) : grid, turns)

        found = [findfirst(==(id), oriented) for id in eachindex(placed)]
        shift = CartesianIndex(placed[1]) - found[1]

        if all(found[i] + shift == CartesianIndex(placed[i]) for i in eachindex(placed))
            return Tuple(findfirst(==(target), oriented) + shift)
        end
    end
end

function parsegrid(input)
    neighbors = parseneighbors(input)
    degree(node) = length(neighbors[node])
    n = neighbors |> length |> isqrt
    grid = Array{Int}(undef, n, n)

    grid[1, 1] = first(node for node in keys(neighbors) if degree(node) == 2)
    visited = Set(grid[1, 1])
    for x in 2:n
        expecteddegree = x == n ? 2 : 3
        prev = grid[1, x-1]
        grid[1, x] = first(setdiff(c for c in neighbors[prev] if degree(c) == expecteddegree, visited))
        push!(visited, grid[1, x])
    end

    for y in 2:n, x in 1:n
        grid[y, x] = first(setdiff(neighbors[grid[y-1, x]], visited))
        push!(visited, grid[y, x])
    end

    grid
end


function parseneighbors(input)
    grid = Dict{Int,Vector{Int}}()
    for line in readlines(input)
        from, neighbors = split(line, '-')
        from = parse(Int, from)
        for to in parse.(Int, split(neighbors, ','))
            push!(get!(grid, from, Int[]), to)
            push!(get!(grid, to, Int[]), from)
        end
    end
    grid
end

function solve(input, repositioned, target)
    grid = parsegrid(input)
    part_1(grid), part_2(grid, repositioned, target)
end

const SAMPLE = """
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
    """

function test()
    part_1_sample, part_2_sample = solve(IOBuffer(SAMPLE), [(11, 20), (10, 22), (12, 20)], 7)
    part_1, part_2 = solve("day6.txt", [(47, 30), (29, 59), (56, 35)], 2026)

    @testset "part 1" begin
        @test part_1_sample == 6
        @test part_1 == 1072
    end

    @testset "part 2" begin
        @test part_2_sample == (12, 22)
        @test part_2 == (31, 38)
    end
end
