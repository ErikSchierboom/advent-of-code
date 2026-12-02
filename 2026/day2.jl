using IterTools, Test

part_1(input) = sum(distance(a, b) for (a, b) in partition(parseprogram(input), 2, 1))

parseprogram(input) = indexin(collect('r' * input), collect("roygbv"))

distance(a, b) = mod1(b - a, 6)

part_2(input) = length(input) * 6 - 5

solve(input) = part_1(input), part_2(input)

const SAMPLE = "roygbvroygbvroygbvroygbvroygbvroygbvroygbvroygbv"

function test()
    part_1_sample, part_2_sample = solve(SAMPLE)
    part_1, part_2 = solve(read("day2.txt", String))

    @testset "part 1" begin
        @test part_1_sample == 16
        @test part_1 == 3397
    end

    @testset "part 2" begin
        @test part_2_sample == 25
        @test part_2 == 5515
    end
end
