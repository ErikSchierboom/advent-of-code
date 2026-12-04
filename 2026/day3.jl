using Combinatorics, Test

function countsquares(corners, comparison)
    squares = 0

    for (c1, c2) in combinations(corners, 2)
        y1, x1, y2, x2 = c1[1], c1[2], c2[1], c2[2]

        x1 < x2 || continue
        comparison(y1, y2) || continue

        dx = abs(x2 - x1)
        dy = abs(y2 - y1)
        c3 = CartesianIndex(y1 + dx, x1 - dy)
        c4 = CartesianIndex(y2 + dx, x2 - dy)
        squares += c3 in corners && c4 in corners
    end

    squares
end

part_1(corners) = countsquares(corners, ==)
part_2(corners) = countsquares(corners, <=)

parsegrid(input) = permutedims(reduce(hcat, collect.(split(input))))
findcorners(grid) = findall(grid .== '#')

function solve(input)
    corners = input |> parsegrid |> findcorners
    part_1(corners), part_2(corners)
end

const SAMPLE = """
    #######
    #######
    #######
    #######
    #######
    #######
    #######
    """

function test()
    part_1_sample, part_2_sample = solve(SAMPLE)
    part_1, part_2 = solve(read("day3.txt", String))

    @testset "part 1" begin
        @test part_1_sample == 91
        @test part_1 == 415
    end

    @testset "part 2" begin
        @test part_2_sample == 196
        @test part_2 == 2553
    end
end
