using IterTools, Test

function part_1(grid)
    middle = size(grid)[1] ÷ 2 + 1
    grid[middle, middle]
end

function part_2(grid)
    0
end

function parsegrid(input)
    neighbors = parseneighbors(input)
    corners = Set(node for (node, neighbors) in neighbors if length(neighbors) == 2)
    edges = Set(node for (node, neighbors) in neighbors if length(neighbors) == 3)

    dimension = union(keys(neighbors), values(neighbors)...) |> length |> isqrt
    grid = zeros(Int, dimension, dimension)

    coord = Dict{Int,Tuple{Int,Int}}()

    topnode = first(corners)
    topx = 1
    grid[1, topx] = topnode
    coord[topnode] = (1, topx)
    visited = Set([topnode])

    while true
        topx += 1
        neighboredges = setdiff(intersect(edges, neighbors[topnode]), visited)
        if isempty(neighboredges)
            corner = first(setdiff(intersect(corners, neighbors[topnode]), visited))
            grid[1, topx] = corner
            coord[corner] = (1, topx)
            push!(visited, corner)
            break
        else
            edge = first(neighboredges)
            grid[1, topx] = edge
            coord[edge] = (1, topx)
            push!(visited, edge)
            topnode = edge
        end
    end

    queue = collect(visited)

    while !isempty(queue)
        node = popfirst!(queue)
        push!(visited, node)
        for neighbor in setdiff(neighbors[node], visited)
            y, x = coord[node]
            grid[y+1, x] = neighbor
            coord[neighbor] = (y + 1, x)
            push!(visited, neighbor)
            push!(queue, neighbor)
        end
    end

    grid
end

function buildgrid(edges)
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

function solve(input)
    grid = parsegrid(input)



    # part_1(grid), part_2(grid)
end

function bla(grid)
    for (rev, rotations) in collect(Iterators.product([true, false], 0:3))
        check = grid
        if rev
            check = reverse(check, dims=1)
        end
        for _ in 1:rotations
            check = rotl90(check)
        end

        # println("rev=$rev, rotations=$rotations")

        idx1 = findfirst(==(1), check)
        idx2 = findfirst(==(2), check)
        idx3 = findfirst(==(3), check)

        # The light with ID 1 goes at coordinates 47,30.
        # The light with ID 2 goes at coordinates 29,59.
        # The light with ID 3 goes at coordinates 56,35.

        # println("idx1: $idx1")
        # println("idx2: $idx2")
        # println("idx3: $idx3")
        # println("idx2[1] < idx1[1] < idx3[1]: $(idx2[1] < idx1[1] < idx3[1])")
        # println("idx1[2] < idx3[2] < idx2[2]: $(idx1[2] < idx3[2] < idx2[2])")

        # if (idx2[1] < idx1[1] < idx3[1] && idx1[2] < idx3[2] < idx2[2])
        #     println("part2: $(findfirst(==(2026), check))")
        # end


        # 

        if (idx2[1] < idx1[1] < idx3[1] && idx1[2] <= idx3[2] < idx2[2])
            # println("idx1: $idx1")
            # println("idx2: $idx2")
            # println("idx3: $idx3")
            # println("idx2[1] < idx1[1] < idx3[1]: $(idx2[1] < idx1[1] < idx3[1])")
            # println("idx1[2] <= idx3[2] < idx2[2]: $(idx1[2] <= idx3[2] < idx2[2])")

            # println("new idx1: $idx1")
            # dx = 20 - idx1[2]
            # dy = 11 - idx1[1]
            # println("dx: $dx, dy: $dy")
            # idx7 = findfirst(==(7), check)
            # idx7new = (idx7[1] + dy, idx7[2] + dx)
            # println("old idx7: $idx7")
            # println("new idx7: $idx7new")
            # println("part2: $(findfirst(==(7), check))")

            println("new idx1: $idx1")
            dx = 30 - idx1[2]
            dy = 47 - idx1[1]
            println("dx: $dx, dy: $dy")
            idx7 = findfirst(==(2026), check)
            idx7new = (idx7[1] + dy, idx7[2] + dx)
            println("old 2026: $idx7")
            println("new 2026: $idx7new")
        end

        # ID 1 at 11,20, place the light with ID 2 at 10,22, and place the light with ID 3 at 12,20,

        println()
    end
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

parsegrid(IOBuffer(SAMPLE))

function test()
    part_1_sample, part_2_sample = solve(IOBuffer(SAMPLE))
    part_1, part_2 = solve("day6.txt")

    @testset "part 1" begin
        @test part_1_sample == 6
        @test part_1 == 1072
    end

    @testset "part 2" begin
        @test part_2_sample == 35332647
        @test part_2 == 40602650
    end
end
